import KeyGeometry
import ScadKit

/// One generator run: builds the case around the keys of a `KeyboardModel` (the C++ `main()`).
///
/// The steps live in extensions: `Pipeline+Bowl.swift`, `Pipeline+ThumbCluster.swift` and
/// `Pipeline+Walls.swift`. The walls come from `CaseOutline`.
final class DactylPipeline {
    /// The box cut out above the thumb plate, centered on the top left corner of the first thumb
    /// key, so the bowl doesn't stick up into it: this wide and deep, and this high above the corner.
    static let thumbClearanceWidth: Double = 70
    static let thumbClearanceHeight: Double = 6

    let options: DactylOptions
    let log: (String) -> Void
    let emit: (Artifact) -> Void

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

        let layout = options.layout
        // All of the logic to position the keys. Everything below is cosmetic, building the case.
        let grid = BowlBuilder.placeKeys(layout.bowl, origin: layout.originTransforms, log: log)

        if options.writeTestKeys {
            writeTestKeys(grid, layout.bowl)
            return
        }

        // Pads the bowl and places the thumb keys. All changes to the keys need to be done before
        // the next steps.
        let model = KeyboardModel(layout: layout, grid: grid)
        let thumbCluster = model.thumbCluster

        var shapes: [Shape] = []

        // The switch drop ins, which take the padding into account.
        for key in grid.keys {
            shapes.append(key.switchShape())
            if options.addCaps {
                shapes.append(key.capShape().color("red"))
            }
        }
        writeIntermediate(unionAll(shapes), ArtifactName.bowlKeysOnly)

        shapes.append(connectBowlKeysInternalStructure(grid))
        writeIntermediate(unionAll(shapes), ArtifactName.bowlKeysAndGrid)

        shapes.append(connectBowlKeysGridToWall(grid))
        writeIntermediate(unionAll(shapes), ArtifactName.bowlAndPadding)

        shapes.append(connectThumbCluster(thumbCluster))
        writeIntermediate(unionAll(shapes), ArtifactName.thumbCluster)

        // A subtraction only for previewing the thumb cluster.
        writeIntermediate(
            unionAll(shapes).subtract(
                thumbCluster.clearanceOrigin.apply(cube(50, 50, 6).translateZ(3)).color("green")
            ),
            ArtifactName.thumbPreview
        )

        let outline = model.outline
        shapes.append(unionAll([connectCreateWalls(outline.wallPoints)]))
        writeIntermediate(unionAll(shapes), ArtifactName.bowlAndWalls)

        addScrewInserts(at: outline.screws, to: &shapes)
        writeIntermediate(unionAll(shapes), ArtifactName.keebAndPlateScrews)

        var negativeShapes: [Shape] = []
        // Cut off the parts sticking up into the thumb plate.
        let clearance = cube(Self.thumbClearanceWidth, Self.thumbClearanceWidth, Self.thumbClearanceHeight)
            .translateZ(Self.thumbClearanceHeight / 2)
        negativeShapes.append(thumbCluster.clearanceOrigin.apply(clearance).color("red"))

        // Cut out a hole for the holder.
        let holderHole = cube(29.0, 20.0, 12.5).translateZ(Double(12 / 2))
        guard let holderKey = grid.keyLeft(grid.cornerTopRight) else {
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
        let allKeys = model.allKeys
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

    /// A few keys with taller switches, for checking switch and cap geometry: the top two keys of the
    /// anchor column, the top keys of the two columns to its right and the anchor's home row key.
    private func writeTestKeys(_ grid: KeyGrid, _ bowl: BowlLayout) {
        guard let anchor = bowl.anchorIndex else {
            preconditionFailure("the bowl layout has problems: \(bowl.problems)")
        }
        let slots = [(0, anchor), (1, anchor), (0, anchor + 1), (0, anchor + 2), (bowl.homeRow, anchor)]
        var testShapes: [Shape] = []
        for key in slots.compactMap({ grid.key(row: $0.0, column: $0.1) }) {
            key.addSideNub = false
            key.extraZ = 4
            testShapes.append(key.switchShape())
            if options.addCaps {
                testShapes.append(key.capShape().color("red"))
            }
        }
        write(unionAll(testShapes), ArtifactName.testKeys)
    }

    private func addScrewInserts(at screws: [WallPoint], to shapes: inout [Shape]) {
        let screwHeight: Double = 5
        let screwRadius = 4.4 / 2.0
        // Holes for the screws are not subtracted yet; the C++ code builds and ignores them too.
        let screwInsert = cylinder(screwHeight, screwRadius + 1.65, fn: 30).translateZ(screwHeight / 2)
        for wallPoint in screws {
            var location = wallPoint.transforms.apply(Vec3.zero)
            location.z = 0
            shapes.append(screwInsert.translate(location))
        }
    }
}
