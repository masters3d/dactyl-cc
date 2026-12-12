@testable import DactylCC
import KeyGeometry
import XCTest

final class LayoutTests: XCTestCase {
    /// Every bowl and thumb cluster the command line offers makes a case without problems.
    func testEveryPresetCombinationPassesTheGeometryCheck() {
        for bowl in BowlLayout.presets {
            for thumbCluster in ThumbClusterLayout.presets {
                let layout = KeyboardLayout(bowl: bowl.layout, thumbCluster: thumbCluster.layout)
                XCTAssertEqual(layout.geometryProblems(), [], "\(bowl.name) + \(thumbCluster.name)")
            }
        }
    }

    func testLevelPinkyMovesBothPinkyColumnsStraightDownToTheRingColumn() throws {
        let classic = homeRowSwitchTops(.classic)
        let level = homeRowSwitchTops(try XCTUnwrap(BowlLayout.preset(named: "level-pinky")))
        let ring = 2
        for column in [0, 1] {
            XCTAssertGreaterThan(classic[column].z - classic[ring].z, 5, "column \(column)")
            XCTAssertEqual(level[column].z, level[ring].z, accuracy: 0.001, "column \(column)")
            XCTAssertEqual(level[column].x, classic[column].x, accuracy: 0.001, "column \(column)")
            XCTAssertEqual(level[column].y, classic[column].y, accuracy: 0.001, "column \(column)")
        }
        XCTAssertEqual(Array(level[ring...]), Array(classic[ring...]))
    }

    func testGeometryCheckFindsLayoutsThatBreakTheCase() {
        func problems(_ change: (inout KeyboardLayout) -> Void) -> [String] {
            var layout = KeyboardLayout.classic
            change(&layout)
            return layout.geometryProblems()
        }

        let thumbsInBowl = problems { $0.thumbCluster.anchor.y += 30 }
        XCTAssertTrue(thumbsInBowl.contains("key_thumb_0_0 overlaps key_3_5 seen from above"), "\(thumbsInBowl)")
        XCTAssertTrue(
            thumbsInBowl.contains("the plate between the bowl and the thumb cluster runs over key_3_5"),
            "\(thumbsInBowl)"
        )

        let columnsInBowl = problems {
            $0.thumbCluster = ThumbClusterLayout.preset(named: "six-keys")!
            $0.thumbCluster.anchor.x -= 60
        }
        XCTAssertTrue(columnsInBowl.contains { $0.hasPrefix("the walls cross each other near ") }, "\(columnsInBowl)")
        XCTAssertTrue(columnsInBowl.contains { $0.hasSuffix(" mm outside the walls") }, "\(columnsInBowl)")

        let pinkyTooLow = problems { $0.bowl[column: "pinky"].height = .level(with: "ring", raisedBy: -5) }
        XCTAssertTrue(pinkyTooLow.contains { $0.hasPrefix("the switch in key_2_1 reaches ") }, "\(pinkyTooLow)")

        let thumbsTooLow = problems { $0.thumbCluster.anchor.z -= 5 }
        XCTAssertTrue(
            thumbsTooLow.contains { $0.hasPrefix("the cut that clears the thumb plate takes ") },
            "\(thumbsTooLow)"
        )
    }

    func testLayoutProblemsSayWhatToFix() {
        var missingAnchor = BowlLayout.classic
        missingAnchor.anchorColumn = "thumb"
        XCTAssertEqual(missingAnchor.problems, ["bowl: the anchor column 'thumb' isn't one of the columns"])

        var circle = BowlLayout.classic
        circle[column: "pinky"].height = .level(with: "outer pinky")
        XCTAssertEqual(circle.problems, ["bowl: the column heights depend on each other in a circle"])

        let crowded = ThumbClusterLayout(anchor: ThumbClusterLayout.dactyl.anchor, keys: .columns([ThumbColumn(0, 10)]))
        XCTAssertEqual(
            crowded.problems,
            ["thumb cluster: column 1 has keys at 0 and 10; keys go bottom to top, at least 18.4 mm apart"]
        )

        // Without building the case.
        XCTAssertEqual(
            KeyboardLayout(bowl: circle, thumbCluster: crowded).geometryProblems(),
            circle.problems + crowded.problems
        )
    }

    private func homeRowSwitchTops(_ bowl: BowlLayout) -> [Vec3] {
        let model = KeyboardModel(layout: KeyboardLayout(bowl: bowl), log: { _ in })
        return model.grid.row(bowl.homeRow).compactMap { $0?.switchTransforms.apply(Vec3.zero) }
    }
}
