import DactylCC
import ScadKit
import XCTest

final class DactylGeneratorTests: XCTestCase {
    /// `ArtifactName.all(for:)` drives `dactyl list` and `--only` validation, so it must list exactly
    /// the artifacts the pipeline emits. Update it when the pipeline writes a new file.
    func testArtifactNamesListWhatThePipelineEmits() {
        let optionSets = [
            DactylOptions(),
            DactylOptions(createIntermediateArtifacts: false),
            DactylOptions(writeTestKeys: true),
            DactylOptions(writeTestKeys: true, createIntermediateArtifacts: false),
            DactylOptions(thumbCluster: ThumbClusterLayout.preset(named: "five-keys")!),
        ]
        for options in optionSets {
            let names = DactylGenerator(options: options).generate().artifacts.map(\.name)
            XCTAssertEqual(names, ArtifactName.all(for: options), "\(options)")
        }
    }

    /// Keys are reference types, so the pipeline must not keep state between runs.
    func testGeneratingAgainGivesTheSameOutput() {
        let generator = DactylGenerator(options: DactylOptions(addCaps: true, thumbCluster: .manuform))
        let first = generator.generate()
        let second = generator.generate()
        XCTAssertEqual(first.log, second.log)
        XCTAssertEqual(first.artifacts.map(\.name), second.artifacts.map(\.name))
        for (firstArtifact, secondArtifact) in zip(first.artifacts, second.artifacts) {
            // XCTAssertEqual would print both (huge) trees on failure.
            XCTAssertTrue(firstArtifact.shape == secondArtifact.shape, firstArtifact.name)
        }
    }
}
