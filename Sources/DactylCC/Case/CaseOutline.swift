import KeyGeometry

/// The walls around the bowl, and where they hand over to the thumb cluster.
struct BowlOutline {
    /// Clockwise from the top left: top row left to right, right column top to bottom, bottom row
    /// right to left and left column bottom to top.
    var wallPoints: [WallPoint]
    /// Where the bottom plate screws go: the top right, bottom left and top left corners.
    var screws: [WallPoint]
    /// The wall point where the walls leave the bowl for the thumb cluster: the top right corner of
    /// the key above the empty bottom right corner.
    var exitID: String
    /// The wall point where the walls come back from the thumb cluster: the bottom left corner of
    /// the key two keys left of the empty bottom right corner.
    var reentryID: String

    /// The C++ `CreateWallPointsForBowlKeys`.
    init(grid: KeyGrid) {
        let directionTopRowIsUp = WallPoint.Direction.up
        let directionBottomRowIsDown = WallPoint.Direction.down
        let directionLeftColumnIsLeft = WallPoint.Direction.left
        let directionRightColumnIsRight = WallPoint.Direction.right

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
        let exitID = grid.keyUp(cornerBottomRight)!.name + suffixTopRight
        let reentryID = grid.keyLeft(cornerBottomRight, offset: 2)!.name + suffixBottomLeft

        var wallPoints: [WallPoint] = []
        var screws: [WallPoint] = []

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

            screws.append(cornerTopRightWallPoint)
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

                if wallPointIDBottomRight == exitID {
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

                if bottomLeftID == reentryID {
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
            screws.append(cornerBottomLeftWallPoint)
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
            screws.append(cornerTopLeftWallPoint)
        }


        self.wallPoints = wallPoints
        self.screws = screws
        self.exitID = exitID
        self.reentryID = reentryID
    }
}

/// The walls around the whole case: the bowl's, with the thumb cluster's in place of the bowl's
/// bottom right corner.
struct CaseOutline {
    var wallPoints: [WallPoint]
    /// Where the bottom plate screws go.
    var screws: [WallPoint]

    /// The C++ `ConnectBowlKeysAndThumbClusterWallPosts`.
    init(bowl: BowlOutline, thumb: ThumbOutline) {
        var wallPoints: [WallPoint] = []
        var entryScrews: [WallPoint] = []
        var reentryScrews: [WallPoint] = []

        // The first part of the bowl, up to where the thumb cluster starts.
        for each in bowl.wallPoints {
            wallPoints.append(each)
            if each.uniqueID == bowl.exitID {
                break
            }
        }

        // The thumb cluster.
        var isIncludedThumbCluster = false
        for each in thumb.wallPoints {
            if each.uniqueID == thumb.entryID {
                isIncludedThumbCluster = true
                entryScrews.append(each)
            }
            if isIncludedThumbCluster {
                wallPoints.append(each)
            }
            if each.uniqueID == thumb.exitID {
                isIncludedThumbCluster = false
            }
        }

        // The rest of the bowl.
        var isIncludedBowl = false
        for each in bowl.wallPoints {
            if each.uniqueID == bowl.reentryID {
                isIncludedBowl = true
                // The C++ code passes the extra width and distance swapped; only the transforms
                // matter for a screw location.
                reentryScrews.append(
                    WallPoint(
                        each.transforms.translateX(-3).translateY(-2),
                        each.outDirection,
                        extraDistance: each.extraWidth,
                        extraWidth: each.extraDistance,
                        uniqueID: thumb.entryID
                    )
                )
            }
            if isIncludedBowl {
                wallPoints.append(each)
            }
        }

        self.wallPoints = wallPoints
        // In the order the C++ code adds them.
        screws = bowl.screws + thumb.screws + entryScrews + reentryScrews
    }
}
