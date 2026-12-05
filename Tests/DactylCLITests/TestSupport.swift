#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif
import DactylCLI

/// `Tests/DactylCLITests/Golden/<variant>.sha256`, written by `scripts/parity.sh --update-goldens`.
func goldenManifestPath(_ variant: String) -> String {
    var directory = #filePath
    while let last = directory.last, last != "/" {
        directory.removeLast()
    }
    return directory + "Golden/" + variant + ".sha256"
}

func readGoldenManifest(_ variant: String) throws -> [Parity.ManifestEntry] {
    try Parity.parseManifest(String(decoding: FileSystem.readFile(goldenManifestPath(variant)), as: UTF8.self))
}

/// What a `dactyl` invocation printed and returned.
struct CommandResult {
    var exitCode: Int32
    var output = ""
    var error = ""
}

func runDactyl(_ arguments: String...) -> CommandResult {
    var result = CommandResult(exitCode: -1)
    result.exitCode = DactylCLI.run(arguments, output: { result.output += $0 }, error: { result.error += $0 })
    return result
}

/// A new empty directory, deleted with its files when released.
final class TemporaryDirectory {
    let path: String

    init() throws {
        let base = getenv("TMPDIR").map { String(cString: $0) } ?? "/tmp"
        var template = Array(FileSystem.joinPath(base, "dactyl-tests.XXXXXX").utf8CString)
        let created = template.withUnsafeMutableBufferPointer { buffer -> String? in
            mkdtemp(buffer.baseAddress!).map { String(cString: $0) }
        }
        guard let created else {
            throw FileSystemError("cannot create a temporary directory in \(base)")
        }
        path = created
    }

    func file(_ name: String) -> String {
        FileSystem.joinPath(path, name)
    }

    deinit {
        var names: [String] = []
        if let directory = opendir(path) {
            while let entry = readdir(directory) {
                let name = withUnsafeBytes(of: entry.pointee.d_name) { bytes in
                    String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
                }
                if name != ".", name != ".." {
                    names.append(name)
                }
            }
            closedir(directory)
        }
        for name in names {
            unlink(file(name))
        }
        rmdir(path)
    }
}
