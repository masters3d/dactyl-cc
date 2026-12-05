import DactylCC
import DactylCLI
import XCTest

/// Checks the Swift output against SHA-256 manifests of the C++ program's output (files and stdout),
/// one test per variant of `scripts/parity.sh`. Run `scripts/parity.sh --update-goldens` after
/// changing the C++ design, then port the change until these pass again.
final class GoldenManifestTests: XCTestCase {
    func testDefault() throws {
        try check("default", DactylOptions())
    }

    func testManuformThumbCluster() throws {
        try check("manuform", DactylOptions(thumbCluster: .manuform))
    }

    func testCaps() throws {
        try check("caps", DactylOptions(addCaps: true))
    }

    func testManuformThumbClusterWithCaps() throws {
        try check("manuform-caps", DactylOptions(addCaps: true, thumbCluster: .manuform))
    }

    func testNoIntermediateArtifacts() throws {
        try check("no-intermediate", DactylOptions(createIntermediateArtifacts: false))
    }

    func testTestKeys() throws {
        try check("test-keys", DactylOptions(writeTestKeys: true))
    }

    func testTestKeysWithCaps() throws {
        try check("test-keys-caps", DactylOptions(writeTestKeys: true, addCaps: true))
    }

    private func check(_ variant: String, _ options: DactylOptions, line: UInt = #line) throws {
        let expected = try readGoldenManifest(variant)
        let problems = Parity.compareManifests(expected: expected, actual: Parity.manifest(options: options))
        XCTAssertEqual(problems, [], "\(variant) doesn't match the C++ output", line: line)
    }
}
