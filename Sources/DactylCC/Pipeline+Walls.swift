import KeyGeometry
import ScadKit

extension DactylPipeline {
    /// Builds the walls around the bowl and the thumb cluster, joined into a single outline.
    func connectBowlKeysAndThumbClusterWallPosts(_ data: KeyData) -> Shape {
        var shapes: [Shape] = []

        let wallPointsForBowl = createWallPointsForBowlKeys(data)
        let wallPointsForThumbCluster = createWallPointsForThumbCluster(data)

        var combinedWallPoints: [WallPoint] = []

        // The first part of the bowl, up to where the thumb cluster starts.
        for each in wallPointsForBowl {
            combinedWallPoints.append(each)
            if each.uniqueID == connectPoint1SourceBowl {
                break
            }
        }

        // The thumb cluster.
        var isIncludedThumbCluster = false
        for each in wallPointsForThumbCluster {
            if each.uniqueID == connectPoint1DestinationThumb {
                isIncludedThumbCluster = true
                plateScrewLocations.append(each)
            }
            if isIncludedThumbCluster {
                combinedWallPoints.append(each)
            }
            if each.uniqueID == connectPoint2SourceThumb {
                isIncludedThumbCluster = false
            }
        }

        // The rest of the bowl.
        var isIncludedBowl = false
        for each in wallPointsForBowl {
            if each.uniqueID == connectPoint2DestinationBowl {
                isIncludedBowl = true
                // The C++ code passes the extra width and distance swapped; only the transforms
                // matter for a screw location.
                plateScrewLocations.append(
                    WallPoint(
                        each.transforms.translateX(-3).translateY(-2),
                        each.outDirection,
                        extraDistance: each.extraWidth,
                        extraWidth: each.extraDistance,
                        uniqueID: connectPoint1DestinationThumb
                    )
                )
            }
            if isIncludedBowl {
                combinedWallPoints.append(each)
            }
        }

        shapes.append(connectCreateWalls(combinedWallPoints))

        return unionAll(shapes)
    }

    /// Hulls a wall segment between every pair of consecutive wall points (wrapping around).
    func connectCreateWalls(_ wallPoints: [WallPoint]) -> Shape {
        var shapes: [Shape] = []

        // Much faster and easier to visualize: only adds the posts where the walls connect.
        let isOnlyPostEnabled = false

        var wallSlices: [[Shape]] = []
        for point in wallPoints {
            let s1 = point.transforms.apply(postConnector())

            let distance = Float(4.8 + Double(point.extraDistance))
            let outward: TransformList
            switch point.outDirection {
            case .up:
                outward = TransformList().translate(0, distance, 0).rotateX(-20)
            case .down:
                outward = TransformList().translate(0, -1 * distance, 0).rotateX(20)
            case .left:
                outward = TransformList().translate(-1 * distance, 0, 0).rotateY(-20)
            case .right:
                outward = TransformList().translate(distance, 0, 0).rotateY(20)
            }
            let t = point.transforms.appendingFront(outward)

            // Make sure the section extruded to the bottom is thick enough. With certain angles the
            // projection is very small if just the post connector is used, so compute an explicit
            // shape.
            let postOffset = Vec3(0, 0, -4)
            let p = point.transforms.apply(postOffset)
            let p2 = t.apply(postOffset)

            var outVector = p2 - p
            outVector.z = 0
            let inVector = -1 * GLM.normalize(outVector)

            let width = Float(3.3 + Double(point.extraWidth))
            let s2 = hull(cube(0.1).translate(p2), cube(0.1).translate(p2 + width * inVector))

            wallSlices.append([
                hull(s1, s2),
                hull(s2, s2.projection().linearExtrude(height: 0.1).translateZ(0.05)),
            ])
        }

        for i in wallSlices.indices {
            let slice = wallSlices[i]
            let nextSlice = wallSlices[(i + 1) % wallSlices.count]
            for j in slice.indices {
                if isOnlyPostEnabled {
                    shapes.append(slice[j])
                } else {
                    shapes.append(hull(slice[j], nextSlice[j]))
                }
            }
        }
        return unionAll(shapes)
    }

    /// The outline of the bowl, clockwise from the top left: top row left to right, right column
    /// top to bottom, bottom row right to left and left column bottom to top. Also records screw
    /// locations at the corners and the ids where the thumb cluster wall connects.
    func createWallPointsForBowlKeys(_ data: KeyData) -> [WallPoint] {
        let directionTopRowIsUp = WallPoint.Direction.up
        let directionBottomRowIsDown = WallPoint.Direction.down
        let directionLeftColumnIsLeft = WallPoint.Direction.left
        let directionRightColumnIsRight = WallPoint.Direction.right

        let grid = data.grid
        let corners = grid.corners

        // Clockwise.
        let cornerTopLeft = corners[0]
        let cornerTopRight = corners[1]
        let cornerBottomRight = corners[2]
        let cornerBottomLeft = corners[3]

        let isDoublePostEnabled = true

        let suffixTopRight = "_top_right"
        let suffixBottomRight = "_bottom_right"
        let suffixTopLeft = "_top_left"
        let suffixBottomLeft = "_bottom_left"

        let suffixMiddleTop = "_middle_top"
        let suffixMiddleBottom = "_middle_bottom"
        let suffixMiddleLeft = "_middle_left"
        let suffixMiddleRight = "_middle_right"

        // Connection points for the thumb cluster.
        connectPoint1SourceBowl = grid.keyUp(cornerBottomRight)!.name + suffixTopRight
        connectPoint2DestinationBowl = grid.keyLeft(cornerBottomRight, offset: 2)!.name + suffixBottomLeft

        var wallPoints: [WallPoint] = []

        // Top row, left to right.
        for key in grid.row(0) {
            if let key {
                wallPoints.append(WallPoint(key.topLeft(), directionTopRowIsUp, uniqueID: key.name + suffixTopLeft))
                if isDoublePostEnabled {
                    wallPoints.append(
                        WallPoint(key.middleTop(), directionTopRowIsUp, uniqueID: key.name + suffixMiddleTop)
                    )
                }
            }
        }

        // Top right corner.
        if cornerTopRight.key == nil {
            let keyToTheBottom = grid.keyDown(row: cornerTopRight.row, column: cornerTopRight.column)!
            let keyToTheLeft = grid.keyLeft(row: cornerTopRight.row, column: cornerTopRight.column)!

            wallPoints.append(WallPoint(keyToTheLeft.topRight(), directionTopRowIsUp, extraWidth: 0.75))
            wallPoints.append(WallPoint(keyToTheLeft.topRight(), directionRightColumnIsRight, extraWidth: 0.5))
            wallPoints.append(WallPoint(keyToTheBottom.topRight(), directionRightColumnIsRight, extraWidth: 0.5))
        }

        if let currentKey = cornerTopRight.key {
            // Removes the sharp corner.
            let cornerTopRightWallPoint = WallPoint(currentKey.topRight(), directionTopRowIsUp, extraWidth: 0.5)
            wallPoints.append(cornerTopRightWallPoint)
            wallPoints.append(WallPoint(currentKey.topRight(), directionRightColumnIsRight, extraWidth: 0.5))

            plateScrewLocations.append(cornerTopRightWallPoint)
        }

        // Right column, top to bottom.
        for i in 0..<(grid.numRows - 1) {
            if let key = grid.key(row: i, column: grid.numColumns - 1) {
                let wallPointIDTopRight = key.name + suffixTopRight
                let wallPointIDBottomRight = key.name + suffixBottomRight

                wallPoints.append(WallPoint(key.topRight(), directionRightColumnIsRight, uniqueID: wallPointIDTopRight))

                if isDoublePostEnabled {
                    wallPoints.append(
                        WallPoint(key.middleRight(), directionRightColumnIsRight, uniqueID: key.name + suffixMiddleRight)
                    )
                }

                if wallPointIDBottomRight == connectPoint1SourceBowl {
                    wallPoints.append(
                        WallPoint(key.bottomRight(), directionRightColumnIsRight, uniqueID: wallPointIDBottomRight)
                    )
                }
            }
        }

        // Bottom right corner.
        if cornerBottomRight.key == nil {
            let keyToTheTop = grid.keyUp(row: cornerBottomRight.row, column: cornerBottomRight.column)!
            let keyToTheLeft = grid.keyLeft(row: cornerBottomRight.row, column: cornerBottomRight.column)!

            wallPoints.append(WallPoint(keyToTheTop.bottomRight(), directionRightColumnIsRight, extraWidth: 0.75))
            wallPoints.append(WallPoint(keyToTheTop.bottomRight(), directionBottomRowIsDown, extraWidth: 0.5))
            wallPoints.append(WallPoint(keyToTheLeft.bottomRight(), directionBottomRowIsDown, extraWidth: 0.5))
        }

        if let currentKey = cornerBottomRight.key {
            // Removes the sharp corner.
            wallPoints.append(WallPoint(currentKey.bottomRight(), directionRightColumnIsRight, extraWidth: 0.5))
            wallPoints.append(WallPoint(currentKey.bottomRight(), directionBottomRowIsDown, extraWidth: 0.5))
        }

        // Bottom row, right to left.
        for i in stride(from: grid.numColumns - 1, through: 0, by: -1) {
            if let key = grid.key(row: grid.numRows - 1, column: i) {
                let bottomLeftID = key.name + suffixBottomLeft
                wallPoints.append(
                    WallPoint(key.bottomRight(), directionBottomRowIsDown, uniqueID: key.name + suffixBottomRight)
                )

                if isDoublePostEnabled {
                    wallPoints.append(
                        WallPoint(key.middleBottom(), directionBottomRowIsDown, uniqueID: key.name + suffixMiddleBottom)
                    )
                }

                if bottomLeftID == connectPoint2DestinationBowl {
                    wallPoints.append(WallPoint(key.bottomLeft(), directionBottomRowIsDown, uniqueID: bottomLeftID))
                }
            }
        }

        // Bottom left corner.
        if cornerBottomLeft.key == nil {
            let keyToTheTop = grid.keyUp(row: cornerBottomLeft.row, column: cornerBottomLeft.column)!
            let keyToTheRight = grid.keyRight(row: cornerBottomLeft.row, column: cornerBottomLeft.column)!

            wallPoints.append(WallPoint(keyToTheRight.bottomLeft(), directionBottomRowIsDown, extraWidth: 0.75))
            wallPoints.append(WallPoint(keyToTheRight.bottomLeft(), directionLeftColumnIsLeft, extraWidth: 0.5))
            wallPoints.append(WallPoint(keyToTheTop.bottomLeft(), directionLeftColumnIsLeft, extraWidth: 0.5))
        }
        if let currentKey = cornerBottomLeft.key {
            // Removes the sharp corner.
            var cornerBottomLeftWallPoint = WallPoint(
                currentKey.bottomLeft(),
                directionBottomRowIsDown,
                extraWidth: 0.5
            )
            wallPoints.append(cornerBottomLeftWallPoint)
            wallPoints.append(WallPoint(currentKey.bottomLeft(), directionLeftColumnIsLeft, extraWidth: 0.5))

            // Moved to the screw plate location.
            cornerBottomLeftWallPoint.transforms = cornerBottomLeftWallPoint.transforms.translateX(3)
            plateScrewLocations.append(cornerBottomLeftWallPoint)
        }

        // Left column, bottom to top.
        for i in stride(from: grid.numRows - 1, through: 0, by: -1) {
            if let key = grid.key(row: i, column: 0) {
                wallPoints.append(
                    WallPoint(key.bottomLeft(), directionLeftColumnIsLeft, uniqueID: key.name + suffixBottomLeft)
                )

                if isDoublePostEnabled {
                    wallPoints.append(
                        WallPoint(key.middleLeft(), directionLeftColumnIsLeft, uniqueID: key.name + suffixMiddleLeft)
                    )
                }
            }
        }

        // Top left corner.
        if cornerTopLeft.key == nil {
            let keyToTheBottom = grid.keyDown(row: cornerTopLeft.row, column: cornerTopLeft.column)!
            let keyToTheRight = grid.keyRight(row: cornerTopLeft.row, column: cornerTopLeft.column)!

            wallPoints.append(WallPoint(keyToTheBottom.topLeft(), directionLeftColumnIsLeft, extraWidth: 0.75))
            wallPoints.append(WallPoint(keyToTheBottom.topLeft(), directionTopRowIsUp, extraWidth: 0.5))
            wallPoints.append(WallPoint(keyToTheRight.topLeft(), directionTopRowIsUp, extraWidth: 0.5))
        }

        if let currentKey = cornerTopLeft.key {
            // Removes the sharp corner.
            var cornerTopLeftWallPoint = WallPoint(currentKey.topLeft(), directionLeftColumnIsLeft, extraWidth: 0.5)
            wallPoints.append(cornerTopLeftWallPoint)
            wallPoints.append(WallPoint(currentKey.topLeft(), directionTopRowIsUp, extraWidth: 0.5))

            cornerTopLeftWallPoint.transforms = cornerTopLeftWallPoint.transforms.translateX(3)
            plateScrewLocations.append(cornerTopLeftWallPoint)
        }

        return wallPoints
    }
}
