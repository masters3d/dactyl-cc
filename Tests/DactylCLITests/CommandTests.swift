import DactylCC
import DactylCLI
import XCTest

/// End-to-end runs of the `dactyl` commands (only the fast test keys variant writes files).
final class CommandTests: XCTestCase {
    func testHelp() {
        let result = runDactyl("help")
        XCTAssertEqual(result.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(result.output, DactylCLI.usage)
        XCTAssertEqual(result.error, "")
    }

    func testListPrintsTheFileNamesInWriteOrder() {
        let result = runDactyl("list", "--no-intermediate")
        XCTAssertEqual(result.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(
            result.output,
            "product_left.scad\nproduct_right.scad\nproduct_left_bottom.scad\nproduct_right_bottom.scad\n"
        )
    }

    func testUsageErrorsExitWith64() {
        let result = runDactyl("generate", "--bogus")
        XCTAssertEqual(result.exitCode, DactylCLI.ExitCode.usage)
        XCTAssertEqual(result.output, "")
        XCTAssertEqual(result.error, "error: unknown option '--bogus'\nRun 'dactyl help' for usage.\n")
    }

    func testCheckAndLayouts() {
        let checked = runDactyl("check", "--bowl", "level-pinky", "--thumb-cluster", "five-keys")
        XCTAssertEqual(checked.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(checked.output, "ok: the layout makes a case without problems\n")
        XCTAssertEqual(checked.error, "")

        let listed = runDactyl("layouts")
        XCTAssertEqual(listed.exitCode, DactylCLI.ExitCode.success)
        for name in BowlLayout.presets.map(\.name) + ThumbClusterLayout.presets.map(\.name) {
            XCTAssertTrue(listed.output.contains("\n  \(name) "), name)
        }
    }

    func testGenerateWritesTheCppFilesAndVerifyChecksThem() throws {
        let directory = try TemporaryDirectory()
        let scadFile = ArtifactName.testKeys + ".scad"

        let generated = runDactyl("generate", "--test-keys", "-o", directory.path)
        XCTAssertEqual(generated.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(generated.error, "")

        // The file and the printed log are what the C++ program writes.
        try FileSystem.writeFile(Array(generated.output.utf8), to: directory.file(Parity.logFileName))
        let written = try [scadFile, Parity.logFileName].map { name in
            Parity.ManifestEntry(digest: SHA256.hexDigest(try FileSystem.readFile(directory.file(name))), fileName: name)
        }
        XCTAssertEqual(Parity.compareManifests(expected: try readGoldenManifest("test-keys"), actual: written), [])

        let verified = runDactyl("verify", directory.path, "--test-keys")
        XCTAssertEqual(verified.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(
            verified.output,
            """
            ok        \(scadFile)
            ok        log (\(directory.file(Parity.logFileName)))
            2 of 2 files match \(directory.path)

            """
        )

        // verify reports the first line that differs.
        let original = String(decoding: try FileSystem.readFile(directory.file(scadFile)), as: UTF8.self)
        var lines = original.split(separator: "\n", omittingEmptySubsequences: false)
        let originalLine = lines[1]
        lines[1] = "  changed"
        try FileSystem.writeFile(Array(lines.joined(separator: "\n").utf8), to: directory.file(scadFile))
        let changed = runDactyl("verify", "--quiet", directory.path, "--test-keys")
        XCTAssertEqual(changed.exitCode, DactylCLI.ExitCode.failure)
        XCTAssertEqual(
            changed.output,
            """
            DIFFERENT \(scadFile) at line 2
              expected:   changed
              actual:   \(originalLine)
            1 of 2 files don't match \(directory.path)

            """
        )

        XCTAssertEqual(unlink(directory.file(scadFile)), 0)
        let missing = runDactyl("verify", "-q", directory.path, "--test-keys")
        XCTAssertEqual(missing.exitCode, DactylCLI.ExitCode.failure)
        XCTAssertTrue(
            missing.output.hasPrefix("MISSING   \(scadFile): cannot open \(directory.file(scadFile)): "),
            missing.output
        )
    }

    func testGenerateOnlyWritesTheSelectedFiles() throws {
        let directory = try TemporaryDirectory()
        let fileName = "product_right_bottom.scad"
        let result = runDactyl("generate", "-q", "--no-intermediate", "--only", fileName, "-o", directory.path)
        XCTAssertEqual(result.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(result.output, "")

        XCTAssertFalse(FileSystem.isFile(directory.file("product_left.scad")))
        let digest = SHA256.hexDigest(try FileSystem.readFile(directory.file(fileName)))
        XCTAssertEqual(digest, try goldenDigest("no-intermediate", fileName))
    }

    func testDigestPrintsAndChecksManifests() throws {
        let manifestPath = goldenManifestPath("test-keys")
        let printed = runDactyl("digest", "--test-keys")
        XCTAssertEqual(printed.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(printed.output, String(decoding: try FileSystem.readFile(manifestPath), as: UTF8.self))

        let checked = runDactyl("digest", "--test-keys", "--check", manifestPath)
        XCTAssertEqual(checked.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(checked.output, "2 of 2 digests match \(manifestPath)\n")

        // The caps change the test keys file, not the log.
        let mismatched = runDactyl("digest", "--test-keys", "--caps", "--check", manifestPath)
        XCTAssertEqual(mismatched.exitCode, DactylCLI.ExitCode.failure)
        let scadFile = ArtifactName.testKeys + ".scad"
        let expected = try XCTUnwrap(goldenDigest("test-keys", scadFile))
        let actual = try XCTUnwrap(goldenDigest("test-keys-caps", scadFile))
        XCTAssertEqual(
            mismatched.output,
            """
            DIFFERENT \(scadFile): digest \(actual), expected \(expected)
            1 problem checking \(manifestPath)

            """
        )
    }

    private func goldenDigest(_ variant: String, _ fileName: String) throws -> String? {
        try readGoldenManifest(variant).first { $0.fileName == fileName }?.digest
    }
}
