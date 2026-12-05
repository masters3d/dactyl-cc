import DactylCC
import ScadKit

/// Helpers to check the generated files against the C++ program's output, either byte by byte or
/// through a SHA-256 manifest in `sha256sum` format.
public enum Parity {
    /// Name of the generator log (the C++ program's stdout) in manifests and reference directories.
    public static let logFileName = "stdout.txt"

    public struct ManifestEntry: Equatable, Sendable, CustomStringConvertible {
        public var digest: String
        public var fileName: String

        public init(digest: String, fileName: String) {
            self.digest = digest
            self.fileName = fileName
        }

        public var description: String {
            "\(digest)  \(fileName)"
        }
    }

    /// The first line where two files differ. A nil line means that file ended before it.
    public struct LineDifference: Equatable, Sendable {
        public var lineNumber: Int
        public var expected: String?
        public var actual: String?

        public init(lineNumber: Int, expected: String?, actual: String?) {
            self.lineNumber = lineNumber
            self.expected = expected
            self.actual = actual
        }
    }

    /// Runs the generator and hashes the selected artifacts and the log, sorted by file name in byte
    /// order (what `LC_ALL=C sha256sum *` prints).
    public static func manifest(options: DactylOptions, including: (String) -> Bool = { _ in true })
        -> [ManifestEntry]
    {
        var entries: [ManifestEntry] = []
        var log = SHA256()
        DactylGenerator(options: options).run(
            log: { log.update($0) },
            emit: { artifact in
                if including(artifact.name) {
                    let digest = SHA256.hexDigest(artifact.shape.scadBytes())
                    entries.append(ManifestEntry(digest: digest, fileName: artifact.fileName))
                }
            }
        )
        entries.append(ManifestEntry(digest: log.hexDigest(), fileName: logFileName))
        return sorted(entries)
    }

    public static func sorted(_ entries: [ManifestEntry]) -> [ManifestEntry] {
        entries.sorted { $0.fileName.utf8.lexicographicallyPrecedes($1.fileName.utf8) }
    }

    public static func formatManifest(_ entries: [ManifestEntry]) -> String {
        entries.map { $0.description + "\n" }.joined()
    }

    /// Parses `sha256sum` output: `<64 hex digits>  <file name>` (or ` *<file name>`) per line.
    public static func parseManifest(_ text: String) throws -> [ManifestEntry] {
        var entries: [ManifestEntry] = []
        for (index, line) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            if line.isEmpty {
                continue
            }
            let characters = Array(line.utf8)
            let isHex = characters.prefix(64).allSatisfy { (0x30...0x39).contains($0) || (0x61...0x66).contains($0) }
            guard characters.count > 66, isHex, characters[64] == 0x20,
                characters[65] == 0x20 || characters[65] == 0x2a
            else {
                throw ManifestError("line \(index + 1) is not '<sha256>  <file name>': \(line)")
            }
            entries.append(
                ManifestEntry(
                    digest: String(decoding: characters[0..<64], as: UTF8.self),
                    fileName: String(decoding: characters[66...], as: UTF8.self)
                )
            )
        }
        return entries
    }

    /// Describes every difference between two manifests; empty when they match.
    public static func compareManifests(expected: [ManifestEntry], actual: [ManifestEntry]) -> [String] {
        var problems: [String] = []
        for entry in expected {
            guard let match = actual.first(where: { $0.fileName == entry.fileName }) else {
                problems.append("\(entry.fileName): not generated")
                continue
            }
            if match.digest != entry.digest {
                problems.append("\(entry.fileName): digest \(match.digest), expected \(entry.digest)")
            }
        }
        for entry in actual where !expected.contains(where: { $0.fileName == entry.fileName }) {
            problems.append("\(entry.fileName): not in the manifest")
        }
        return problems
    }

    /// Finds the first line that differs, or nil when the bytes are identical.
    public static func firstDifference(expected: [UInt8], actual: [UInt8]) -> LineDifference? {
        if expected == actual {
            return nil
        }
        let expectedLines = expected.split(separator: 0x0a, omittingEmptySubsequences: false)
        let actualLines = actual.split(separator: 0x0a, omittingEmptySubsequences: false)
        var index = 0
        while index < expectedLines.count, index < actualLines.count, expectedLines[index] == actualLines[index] {
            index += 1
        }
        func line(_ lines: [ArraySlice<UInt8>]) -> String? {
            index < lines.count ? String(decoding: lines[index], as: UTF8.self) : nil
        }
        return LineDifference(lineNumber: index + 1, expected: line(expectedLines), actual: line(actualLines))
    }
}

public struct ManifestError: Error, Equatable, CustomStringConvertible {
    public var description: String

    public init(_ description: String) {
        self.description = description
    }
}
