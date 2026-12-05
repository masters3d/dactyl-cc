import KeyGeometry
import ScadKit

/// One generator run (the C++ `main()` plus the globals it shares with its helper functions).
///
/// The steps live in extensions: `Pipeline+Bowl.swift`, `Pipeline+ThumbCluster.swift` and
/// `Pipeline+Walls.swift`.
final class DactylPipeline {
    let options: DactylOptions
    let log: (String) -> Void
    let emit: (Artifact) -> Void

    /// Where the screw inserts for the bottom plate go (C++ `plate_screw_locations`).
    var plateScrewLocations: [WallPoint] = []

    // Wall point ids where the bowl wall hands over to the thumb cluster wall and back.
    var connectPoint1SourceBowl = "NOT_SET"
    var connectPoint1DestinationThumb = "NOT_SET"
    var connectPoint2SourceThumb = "NOT_SET"
    var connectPoint2DestinationBowl = "NOT_SET"

    init(options: DactylOptions, log: @escaping (String) -> Void, emit: @escaping (Artifact) -> Void) {
        self.options = options
        self.log = log
        self.emit = emit
    }

    func write(_ shape: Shape, _ name: String) {
        emit(Artifact(name: name, shape: shape))
    }

    /// Writes a `validate_*` step file when intermediate artifacts are enabled.
    func writeIntermediate(_ shape: @autoclosure () -> Shape, _ name: String) {
        if options.createIntermediateArtifacts {
            write(shape(), name)
        }
    }

    func run() {
        log("generating..\n")

        // RotateY(15) gives the bowl anchor key zero rotation, but the thumb cluster gains the angle.
        // Depending on the y rotation the starting height may need adjusting.
        let adjustHeightForOrigin: Double = 3
        let keyOrigin = TransformList().translate(-20, -40, Float(3 + adjustHeightForOrigin))

        // All of the logic to position the keys. Everything below is cosmetic, building the case.
        let data = KeyData(keyOrigin: keyOrigin, log: log)

        if options.writeTestKeys {
            writeTestKeys(data)
            return
        }

        var shapes: [Shape] = []

        // Padding around the bowl.
        let defaultPadding: Double = 4
        for key in data.grid.column(0) {
            key?.extraWidthLeft = defaultPadding
        }
        for key in data.grid.column(data.grid.numColumns - 1) {
            key?.extraWidthRight = defaultPadding
        }
        for key in data.grid.row(0) {
            key?.extraWidthTop = defaultPadding + 1
        }
        for key in data.grid.row(data.grid.numRows - 1) {
            key?.extraWidthBottom = defaultPadding + 1
        }
        // No extra padding on the key left of the (empty) bottom right corner.
        if let key = data.grid.keyLeft(data.grid.cornerBottomRight) {
            key.extraWidthBottom = 0
        }

        // All changes to `data` need to be done before the next steps.

        // The switch drop ins, which take the padding into account.
        for key in data.bowlKeys {
            shapes.append(key.switchShape())
            if options.addCaps {
                shapes.append(key.capShape().color("red"))
            }
        }
        writeIntermediate(unionAll(shapes), ArtifactName.bowlKeysOnly)

        shapes.append(connectBowlKeysInternalStructure(data))
        writeIntermediate(unionAll(shapes), ArtifactName.bowlKeysAndGrid)

        shapes.append(connectBowlKeysGridToWall(data))
        writeIntermediate(unionAll(shapes), ArtifactName.bowlAndPadding)

        shapes.append(connectThumbCluster(data))
        writeIntermediate(unionAll(shapes), ArtifactName.thumbCluster)

        // A subtraction only for previewing the thumb cluster.
        writeIntermediate(
            unionAll(shapes).subtract(
                data.key_thumb_0_0.topLeft().apply(cube(50, 50, 6).translateZ(3)).color("green")
            ),
            ArtifactName.thumbPreview
        )

        shapes.append(connectBowlKeysAndThumbClusterWallPosts(data))
        writeIntermediate(unionAll(shapes), ArtifactName.bowlAndWalls)

        addScrewInserts(to: &shapes)
        writeIntermediate(unionAll(shapes), ArtifactName.keebAndPlateScrews)

        var negativeShapes: [Shape] = []
        // Cut off the parts sticking up into the thumb plate.
        negativeShapes.append(data.key_thumb_0_0.topLeft().apply(cube(70, 70, 6).translateZ(3)).color("red"))

        // Cut out a hole for the holder.
        let holderHole = cube(29.0, 20.0, 12.5).translateZ(Double(12 / 2))
        guard let holderKey = data.grid.keyLeft(data.grid.cornerTopRight) else {
            preconditionFailure("The holder is placed relative to the key left of the top right corner")
        }
        var holderLocation = holderKey.topLeft().apply(Vec3.zero)
        holderLocation.z = -0.5
        holderLocation.x = Float(Double(holderLocation.x) + 17.5)  // C++ `float += double`.
        negativeShapes.append(holderHole.translate(holderLocation))

        // Subtracting is expensive to preview in OpenSCAD.
        let result = unionAll(shapes).subtract(unionAll(negativeShapes))
        write(result, ArtifactName.productLeft)
        write(result.mirrorX(), ArtifactName.productRight)

        // Bottom plate.
        var bottomPlateShapes = [result]
        let allKeys = data.allKeys
        for key in allKeys {
            log(key.descriptionText)
        }
        for key in allKeys {
            bottomPlateShapes.append(hull(key.switchShape()))
        }
        let bottomPlate = unionAll(bottomPlateShapes).projection().linearExtrude(height: 1.5)
        write(bottomPlate, ArtifactName.productLeftBottom)
        write(bottomPlate.mirrorX(), ArtifactName.productRightBottom)

        log("done generating\n")
    }

    /// A few keys with taller switches, for checking switch and cap geometry.
    private func writeTestKeys(_ data: KeyData) {
        var testShapes: [Shape] = []
        for key in [data.key_0_3, data.key_1_3, data.key_0_4, data.key_0_5, data.key_2_3] {
            key.addSideNub = false
            key.extraZ = 4
            testShapes.append(key.switchShape())
            if options.addCaps {
                testShapes.append(key.capShape().color("red"))
            }
        }
        write(unionAll(testShapes), ArtifactName.testKeys)
    }

    private func addScrewInserts(to shapes: inout [Shape]) {
        let screwHeight: Double = 5
        let screwRadius = 4.4 / 2.0
        // Holes for the screws are not subtracted yet; the C++ code builds and ignores them too.
        let screwInsert = cylinder(screwHeight, screwRadius + 1.65, fn: 30).translateZ(screwHeight / 2)
        for wallPoint in plateScrewLocations {
            var location = wallPoint.transforms.apply(Vec3.zero)
            location.z = 0
            shapes.append(screwInsert.translate(location))
        }
    }
}
