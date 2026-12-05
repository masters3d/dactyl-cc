import DactylCC
import DactylCLI
import XCTest

final class ArgumentParserTests: XCTestCase {
    func testNoArgumentsGenerateIntoTheCurrentDirectory() throws {
        XCTAssertEqual(try Invocation.parse([]), Invocation())
    }

    func testGenerateOptions() throws {
        XCTAssertEqual(
            try Invocation.parse(["--thumb-cluster", "manuform", "--caps", "-o", "out", "-q", "--no-intermediate"]),
            Invocation(
                options: DactylOptions(addCaps: true, thumbCluster: .manuform, createIntermediateArtifacts: false),
                outputDirectory: "out",
                quiet: true
            )
        )
    }

    func testInlineValuesAndOnlyLists() throws {
        let invocation = try Invocation.parse([
            "generate", "--thumb-cluster=manuform", "--bowl=level-pinky", "--output=out/models",
            "--only=product_right.scad,validate_01_BowlKeysOnly", "--only", "product_left",
        ])
        XCTAssertEqual(invocation.options.thumbCluster, .manuform)
        XCTAssertEqual(invocation.options.bowl, BowlLayout.preset(named: "level-pinky"))
        XCTAssertEqual(invocation.outputDirectory, "out/models")
        XCTAssertEqual(invocation.only, ["product_right", "validate_01_BowlKeysOnly", "product_left"])
        // Selected files come in write order, whatever the order on the command line.
        XCTAssertEqual(
            invocation.selectedArtifactNames,
            [ArtifactName.bowlKeysOnly, ArtifactName.productLeft, ArtifactName.productRight]
        )
    }

    func testVerifyAndDigest() throws {
        XCTAssertEqual(
            try Invocation.parse(["verify", "reference", "--stdout", "log.txt", "--test-keys"]),
            Invocation(
                command: .verify,
                options: DactylOptions(writeTestKeys: true),
                referenceDirectory: "reference",
                stdoutReference: "log.txt"
            )
        )
        XCTAssertEqual(
            try Invocation.parse(["digest", "--check", "golden.sha256"]),
            Invocation(command: .digest, manifestToCheck: "golden.sha256")
        )
    }

    func testHelpFlagWinsOverTheCommand() throws {
        XCTAssertEqual(try Invocation.parse(["help"]).command, .help)
        XCTAssertEqual(try Invocation.parse(["verify", "--help"]).command, .help)
        XCTAssertEqual(try Invocation.parse(["list", "--caps", "-h"]).command, .help)
    }

    func testUsageErrors() {
        let cases: [([String], String)] = [
            (["--bogus"], "unknown option '--bogus'"),
            (["build"], "unknown command 'build'"),
            (["generate", "extra"], "unexpected argument 'extra'"),
            (
                ["--thumb-cluster", "split"],
                "unknown thumb cluster 'split', expected one of: dactyl, manuform, three-keys, four-keys, five-keys, six-keys"
            ),
            (["--bowl", "flat"], "unknown bowl 'flat', expected one of: classic, level-pinky"),
            (["-o"], "missing value for -o"),
            (["-o", ""], "the output directory is empty"),
            (["--caps=yes"], "option --caps doesn't take a value"),
            (["verify"], "verify needs the directory with the reference files"),
            (["list", "-o", "out"], "--output only applies to generate"),
            (["generate", "--stdout", "log.txt"], "--stdout only applies to verify"),
            (["verify", "reference", "--check", "golden.sha256"], "--check only applies to digest"),
            (
                ["--no-intermediate", "--only", "validate_01_BowlKeysOnly"],
                "unknown artifact 'validate_01_BowlKeysOnly' for these options; see 'dactyl list'"
            ),
        ]
        for (arguments, message) in cases {
            XCTAssertThrowsError(try Invocation.parse(arguments), "\(arguments)") { error in
                XCTAssertEqual(error as? UsageError, UsageError(message), "\(arguments)")
            }
        }
    }
}
