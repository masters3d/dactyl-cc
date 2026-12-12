import DactylCC

/// A parsed `dactyl` command line.
public struct Invocation: Equatable, Sendable {
    public enum Command: String, CaseIterable, Sendable {
        /// Write the .scad files and print the generator log (the C++ program's behavior).
        case generate
        /// Compare the generated files with a directory of reference files.
        case verify
        /// Print a SHA-256 manifest of the generated files, or check one with `--check`.
        case digest
        /// Print the names of the files a run writes.
        case list
        /// Check the layout for a case that can't be built.
        case check
        /// Print the layout presets.
        case layouts
        case help
    }

    public var command: Command
    public var options: DactylOptions
    public var outputDirectory: String
    /// Artifact names (without `.scad`) to write, verify or digest; nil selects all of them.
    public var only: [String]?
    public var quiet: Bool
    /// `verify`: the directory with the reference .scad files.
    public var referenceDirectory: String?
    /// `verify`: the file with the expected log; defaults to `stdout.txt` in the reference directory.
    public var stdoutReference: String?
    /// `digest`: the manifest to check against.
    public var manifestToCheck: String?

    public init(
        command: Command = .generate,
        options: DactylOptions = DactylOptions(),
        outputDirectory: String = ".",
        only: [String]? = nil,
        quiet: Bool = false,
        referenceDirectory: String? = nil,
        stdoutReference: String? = nil,
        manifestToCheck: String? = nil
    ) {
        self.command = command
        self.options = options
        self.outputDirectory = outputDirectory
        self.only = only
        self.quiet = quiet
        self.referenceDirectory = referenceDirectory
        self.stdoutReference = stdoutReference
        self.manifestToCheck = manifestToCheck
    }

    public func includes(_ artifactName: String) -> Bool {
        only?.contains(artifactName) ?? true
    }

    /// The artifact names this invocation selects, in write order.
    public var selectedArtifactNames: [String] {
        ArtifactName.all(for: options).filter(includes)
    }

    public static func parse(_ arguments: [String]) throws -> Invocation {
        var invocation = Invocation()
        var positionals: [String] = []
        var isHelpRequested = false
        var isOutputDirectoryGiven = false
        var index = 0

        while index < arguments.count {
            let argument = arguments[index]
            var name = argument
            var inlineValue: String?
            if argument.hasPrefix("--"), let equals = argument.firstIndex(of: "=") {
                name = String(argument[..<equals])
                inlineValue = String(argument[argument.index(after: equals)...])
            }

            func flag() throws {
                if inlineValue != nil {
                    throw UsageError("option \(name) doesn't take a value")
                }
            }
            func value() throws -> String {
                if let inlineValue {
                    return inlineValue
                }
                index += 1
                guard index < arguments.count else {
                    throw UsageError("missing value for \(name)")
                }
                return arguments[index]
            }

            switch name {
            case "-h", "--help":
                try flag()
                isHelpRequested = true
            case "-q", "--quiet":
                try flag()
                invocation.quiet = true
            case "--caps":
                try flag()
                invocation.options.addCaps = true
            case "--test-keys":
                try flag()
                invocation.options.writeTestKeys = true
            case "--no-intermediate":
                try flag()
                invocation.options.createIntermediateArtifacts = false
            case "--bowl":
                let name = try value()
                guard let bowl = BowlLayout.preset(named: name) else {
                    let names = BowlLayout.presets.map(\.name).joined(separator: ", ")
                    throw UsageError("unknown bowl '\(name)', expected one of: \(names)")
                }
                invocation.options.bowl = bowl
            case "--thumb-cluster":
                let name = try value()
                guard let thumbCluster = ThumbClusterLayout.preset(named: name) else {
                    let names = ThumbClusterLayout.presets.map(\.name).joined(separator: ", ")
                    throw UsageError("unknown thumb cluster '\(name)', expected one of: \(names)")
                }
                invocation.options.thumbCluster = thumbCluster
            case "-o", "--output":
                invocation.outputDirectory = try value()
                isOutputDirectoryGiven = true
                if invocation.outputDirectory.isEmpty {
                    throw UsageError("the output directory is empty")
                }
            case "--only":
                let names = try value().split(separator: ",", omittingEmptySubsequences: false).map { name in
                    name.hasSuffix(".scad") ? String(name.dropLast(5)) : String(name)
                }
                invocation.only = (invocation.only ?? []) + names
            case "--stdout":
                invocation.stdoutReference = try value()
            case "--check":
                invocation.manifestToCheck = try value()
            default:
                if argument.hasPrefix("-"), argument != "-" {
                    throw UsageError("unknown option '\(argument)'")
                }
                positionals.append(argument)
            }
            index += 1
        }

        if isHelpRequested {
            invocation.command = .help
            return invocation
        }

        if let first = positionals.first {
            guard let command = Command(rawValue: first) else {
                throw UsageError("unknown command '\(first)'")
            }
            invocation.command = command
            positionals.removeFirst()
        }
        if invocation.command == .verify, !positionals.isEmpty {
            invocation.referenceDirectory = positionals.removeFirst()
        }
        if let unexpected = positionals.first {
            throw UsageError("unexpected argument '\(unexpected)'")
        }

        try invocation.validate(isOutputDirectoryGiven: isOutputDirectoryGiven)
        return invocation
    }

    private func validate(isOutputDirectoryGiven: Bool) throws {
        if command == .verify, referenceDirectory == nil {
            throw UsageError("verify needs the directory with the reference files")
        }
        if isOutputDirectoryGiven, command != .generate {
            throw UsageError("--output only applies to generate")
        }
        if stdoutReference != nil, command != .verify {
            throw UsageError("--stdout only applies to verify")
        }
        if manifestToCheck != nil, command != .digest {
            throw UsageError("--check only applies to digest")
        }
        if let only {
            let available = ArtifactName.all(for: options)
            for name in only where !available.contains(name) {
                throw UsageError("unknown artifact '\(name)' for these options; see 'dactyl list'")
            }
        }
    }
}

public struct UsageError: Error, Equatable, CustomStringConvertible {
    public var description: String

    public init(_ description: String) {
        self.description = description
    }
}
