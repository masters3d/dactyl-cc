import DactylCC
import ScadKit

/// The `dactyl` command line tool: an adaptation layer that runs `DactylGenerator` and writes or
/// checks the same files as the C++ program.
public enum DactylCLI {
    public enum ExitCode {
        public static let success: Int32 = 0
        /// Files differ from the reference, or reading or writing files failed.
        public static let failure: Int32 = 1
        /// Invalid command line (`EX_USAGE`).
        public static let usage: Int32 = 64
    }

    public static let usage = """
        USAGE: dactyl [generate] [options]
               dactyl verify <reference-dir> [options]
               dactyl digest [options] [--check <manifest>]
               dactyl list [options]
               dactyl help

        Generates the dactyl-cc keyboard case as OpenSCAD files, byte for byte the same as
        the C++ dactyl-cc program built with the same flags.

        COMMANDS:
          generate             Write the .scad files and print the generator log (default).
          verify <dir>         Compare the generated files with the ones in <dir>, plus the
                               log with <dir>/stdout.txt when that file exists.
          digest               Print the SHA-256 of every file and of the log (stdout.txt),
                               like 'LC_ALL=C sha256sum *'.
          list                 Print the names of the files that would be written.
          help                 Show this help.

        OPTIONS:
          --thumb-cluster <style>
                               dactyl (default) or manuform.
          --caps               Add the key caps to the models (C++ kAddCaps).
          --test-keys          Only write validate_00_test_keys.scad (C++ kWriteTestKeys).
          --no-intermediate    Skip the validate_* files (C++ kCreateIntermediateArtifacts).
          --only <names>       Comma separated file names to write, verify or digest.
          -o, --output <dir>   generate: directory for the .scad files (default: .).
          --stdout <file>      verify: file with the expected log.
          --check <manifest>   digest: compare with a manifest instead of printing one.
          -q, --quiet          generate: don't print the log. verify: only print problems.
          -h, --help           Show this help.

        """

    /// Runs the tool with the process's standard output and error.
    public static func main(_ arguments: [String]) -> Int32 {
        run(arguments, output: Console.standardOutput, error: Console.standardError)
    }

    /// Runs the tool, sending what it prints to `output` and `error`, and returns the exit code.
    public static func run(_ arguments: [String], output: (String) -> Void, error: (String) -> Void) -> Int32 {
        let invocation: Invocation
        do {
            invocation = try Invocation.parse(arguments)
        } catch let usageError as UsageError {
            error("error: \(usageError)\nRun 'dactyl help' for usage.\n")
            return ExitCode.usage
        } catch let otherError {
            error("error: \(otherError)\n")
            return ExitCode.usage
        }

        switch invocation.command {
        case .help:
            output(usage)
            return ExitCode.success
        case .list:
            for name in invocation.selectedArtifactNames {
                output(name + ".scad\n")
            }
            return ExitCode.success
        case .generate:
            return generate(invocation, output: output, error: error)
        case .verify:
            return verify(invocation, output: output, error: error)
        case .digest:
            return digest(invocation, output: output, error: error)
        }
    }

    private static func generate(_ invocation: Invocation, output: (String) -> Void, error: (String) -> Void)
        -> Int32
    {
        do {
            try FileSystem.createDirectories(invocation.outputDirectory)
        } catch let failure {
            error("error: \(failure)\n")
            return ExitCode.failure
        }

        var firstFailure: Error?
        DactylGenerator(options: invocation.options).run(
            log: { text in
                if !invocation.quiet {
                    output(text)
                }
            },
            emit: { artifact in
                guard firstFailure == nil, invocation.includes(artifact.name) else {
                    return
                }
                do {
                    let path = FileSystem.joinPath(invocation.outputDirectory, artifact.fileName)
                    try FileSystem.writeFile(artifact.shape.scadBytes(), to: path)
                } catch let failure {
                    firstFailure = failure
                }
            }
        )
        if let firstFailure {
            error("error: \(firstFailure)\n")
            return ExitCode.failure
        }
        return ExitCode.success
    }

    private static func verify(_ invocation: Invocation, output: (String) -> Void, error: (String) -> Void)
        -> Int32
    {
        let referenceDirectory = invocation.referenceDirectory ?? "."
        guard FileSystem.isDirectory(referenceDirectory) else {
            error("error: \(referenceDirectory) is not a directory\n")
            return ExitCode.failure
        }

        var checkedCount = 0
        var problemCount = 0
        func check(_ fileName: String, expectedPath: String, actual: [UInt8]) {
            checkedCount += 1
            let expected: [UInt8]
            do {
                expected = try FileSystem.readFile(expectedPath)
            } catch let failure {
                problemCount += 1
                output("MISSING   \(fileName): \(failure)\n")
                return
            }
            guard let difference = Parity.firstDifference(expected: expected, actual: actual) else {
                if !invocation.quiet {
                    output("ok        \(fileName)\n")
                }
                return
            }
            problemCount += 1
            output("DIFFERENT \(fileName) at line \(difference.lineNumber)\n")
            output("  expected: \(excerpt(difference.expected))\n")
            output("  actual:   \(excerpt(difference.actual))\n")
        }

        var log = ""
        DactylGenerator(options: invocation.options).run(
            log: { log += $0 },
            emit: { artifact in
                if invocation.includes(artifact.name) {
                    let path = FileSystem.joinPath(referenceDirectory, artifact.fileName)
                    check(artifact.fileName, expectedPath: path, actual: artifact.shape.scadBytes())
                }
            }
        )

        let defaultLogPath = FileSystem.joinPath(referenceDirectory, Parity.logFileName)
        if let logPath = invocation.stdoutReference ?? (FileSystem.isFile(defaultLogPath) ? defaultLogPath : nil) {
            check("log (\(logPath))", expectedPath: logPath, actual: Array(log.utf8))
        }

        if problemCount == 0 {
            output("\(checkedCount) of \(checkedCount) files match \(referenceDirectory)\n")
            return ExitCode.success
        }
        output("\(problemCount) of \(checkedCount) files don't match \(referenceDirectory)\n")
        return ExitCode.failure
    }

    private static func digest(_ invocation: Invocation, output: (String) -> Void, error: (String) -> Void)
        -> Int32
    {
        let entries = Parity.manifest(options: invocation.options, including: invocation.includes)
        guard let manifestPath = invocation.manifestToCheck else {
            output(Parity.formatManifest(entries))
            return ExitCode.success
        }

        let expected: [Parity.ManifestEntry]
        do {
            expected = try Parity.parseManifest(String(decoding: FileSystem.readFile(manifestPath), as: UTF8.self))
        } catch let failure {
            error("error: \(failure)\n")
            return ExitCode.failure
        }
        // With --only, check just the selected files against the manifest.
        let selected = invocation.only == nil
            ? expected
            : expected.filter { entry in entries.contains { $0.fileName == entry.fileName } }
        let problems = Parity.compareManifests(expected: selected, actual: entries)
        for problem in problems {
            output("DIFFERENT \(problem)\n")
        }
        if problems.isEmpty {
            output("\(entries.count) of \(entries.count) digests match \(manifestPath)\n")
            return ExitCode.success
        }
        output("\(problems.count) problem\(problems.count == 1 ? "" : "s") checking \(manifestPath)\n")
        return ExitCode.failure
    }

    private static func excerpt(_ line: String?) -> String {
        guard let line else {
            return "<end of file>"
        }
        let limit = 160
        return line.count > limit ? String(line.prefix(limit)) + "..." : line
    }
}
