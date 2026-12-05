import KeyGeometry
import ScadKit

extension DactylPipeline {
    /// Positions the thumb keys (independently of the bowl) and connects them to each other and to
    /// the bowl.
    func connectThumbCluster(_ data: KeyData) -> Shape {
        var shapes: [Shape] = []

        let defaultKeySpacing: Double = 19
        let defaultKeyHalfSpacing: Double = 9.5

        let grid = data.grid
        let keyBowlEdgeUp = grid.keyUp(grid.cornerBottomRight)
        let keyBowlEdgeLeft = grid.keyLeft(grid.cornerBottomRight)
        let keyBowlEdgeLeftLeft = grid.keyLeft(grid.cornerBottomRight, offset: 2)

        // Depending on the rotation, both x and y need to change to move the keys away from the bowl.
        let adjustThumbDistance: Double = 6
        let anchorThumbX = 60 + adjustThumbDistance
        let anchorThumbY = -9.18 - adjustThumbDistance
        // Originally 42.83; 10 lower since the key cap offset is not added.
        let anchorThumbZ = 32.83
        let anchorThumbRotateX: Double = options.thumbCluster == .dactyl ? -21 : -33
        let anchorThumbRotateY: Double = 12
        let anchorThumbRotateZ: Double = -4.5

        // These names don't match the axes; kept as in the C++ code.
        data.key_thumb_0_0.configure { k in
            k.name = "key_thumb_0_0"
            k.setParent(data.originForBowl)
            k.setPosition(anchorThumbX, anchorThumbY, anchorThumbZ)
            k.t.rz = anchorThumbRotateX
            k.t.rx = anchorThumbRotateY
            k.t.ry = anchorThumbRotateZ
        }

        // Second thumb key.
        data.key_thumb_0_1.configure { k in
            k.name = "key_thumb_0_1"
            k.setParent(data.key_thumb_0_0)
            k.setPosition(defaultKeySpacing, 0, 0)
        }

        // Bottom side key.
        data.key_thumb_0_2.configure { k in
            k.name = "key_thumb_0_2"
            k.setParent(data.key_thumb_0_1)
            k.setPosition(defaultKeySpacing, defaultKeyHalfSpacing * -1, 0)
        }

        data.key_thumb_0_0.extraWidthBottom = 12.5
        data.key_thumb_0_0.extraWidthLeft = 1  // Originally 3.
        data.key_thumb_0_1.extraWidthBottom = 12.5
        data.key_thumb_0_2.extraWidthBottom = 3
        data.key_thumb_0_2.extraWidthTop = 1  // Originally 3.
        data.key_thumb_0_2.extraWidthRight = 3
        data.key_thumb_0_2.extraWidthLeft = 2.5  // Originally 3.

        switch options.thumbCluster {
        case .dactyl:
            // Middle side key.
            data.key_thumb_0_3.configure { k in
                k.name = "key_thumb_0_3"
                k.setParent(data.key_thumb_0_1)
                k.setPosition(defaultKeySpacing, defaultKeyHalfSpacing, 0)
            }

            // Top side key.
            data.key_thumb_0_4.configure { k in
                k.name = "key_thumb_0_4"
                k.setParent(data.key_thumb_0_1)
                k.setPosition(defaultKeySpacing, defaultKeyHalfSpacing + defaultKeySpacing, 0)
            }

            // Top left key.
            data.key_thumb_0_5.configure { k in
                k.name = "key_thumb_0_5"
                k.setParent(data.key_thumb_0_1)
                k.setPosition(0, defaultKeyHalfSpacing + defaultKeySpacing, 0)
            }

            // All widths must be set before using any of the corners (topLeft() etc).
            data.key_thumb_0_5.extraWidthTop = 3
            data.key_thumb_0_4.extraWidthTop = 3
            data.key_thumb_0_4.extraWidthRight = 3
            data.key_thumb_0_4.extraWidthLeft = 3
            data.key_thumb_0_3.extraWidthRight = 3
            data.key_thumb_0_3.extraWidthLeft = 2.5
            data.key_thumb_0_3.extraWidthTop = 3

            shapes.append(union(
                connectHorizontal(data.key_thumb_0_5, data.key_thumb_0_4),
                connectHorizontal(data.key_thumb_0_0, data.key_thumb_0_1),
                connectVertical(data.key_thumb_0_5, data.key_thumb_0_1),
                tri(
                    data.key_thumb_0_2.bottomLeft(),
                    data.key_thumb_0_1.bottomRight(),
                    data.key_thumb_0_0.bottomLeft()
                )
            ))

            shapes.append(triFan(data.key_thumb_0_1.topLeft(), [
                data.key_thumb_0_0.topRight(),
                data.key_thumb_0_0.topLeft(),
                data.key_thumb_0_5.topLeft(),
            ]))

        case .manuform:
            // Mirrors the dactyl manuform more or less.

            // Top left key.
            data.key_thumb_0_5.configure { k in
                k.name = "key_thumb_0_5"
                k.setParent(data.key_thumb_0_0)
                k.setPosition(0, defaultKeySpacing + defaultKeyHalfSpacing, 0)
            }

            // Top middle key.
            data.key_thumb_0_4.configure { k in
                k.name = "key_thumb_0_4"
                k.setParent(data.key_thumb_0_5)
                k.setPosition(defaultKeySpacing, defaultKeyHalfSpacing * -1, 0)
            }

            // Top right key.
            data.key_thumb_0_3.configure { k in
                k.name = "key_thumb_0_3"
                k.setParent(data.key_thumb_0_4)
                k.setPosition(defaultKeySpacing, defaultKeyHalfSpacing * -1, 0)
            }

            data.key_thumb_0_5.extraWidthBottom = 10
            data.key_thumb_0_5.extraWidthTop = 4
            data.key_thumb_0_4.extraWidthTop = 4
            data.key_thumb_0_3.extraWidthTop = 4
            data.key_thumb_0_3.extraWidthRight = 4

            shapes.append(union(
                connectHorizontal(data.key_thumb_0_4, data.key_thumb_0_3),
                connectHorizontal(data.key_thumb_0_0, data.key_thumb_0_1),
                connectVertical(data.key_thumb_0_4, data.key_thumb_0_1)
            ))
        }

        for key in data.thumbKeys {
            shapes.append(key.switchShape())
            if options.addCaps {
                shapes.append(key.capShape().color("red"))
            }
        }
        writeIntermediate(unionAll(shapes), ArtifactName.thumbClusterOnlyKeys)

        guard let keyBowlEdgeUp, let keyBowlEdgeLeft, let keyBowlEdgeLeftLeft else {
            preconditionFailure("The thumb cluster connects to the keys around the bottom right corner")
        }

        shapes.append(triFan(data.key_thumb_0_0.bottomLeft(), [
            keyBowlEdgeLeftLeft.bottomLeft(),
            keyBowlEdgeLeftLeft.bottomRight(),
            keyBowlEdgeLeft.bottomLeft(),
            keyBowlEdgeLeft.bottomRight(),
            data.key_thumb_0_0.topLeft(),
        ]))

        shapes.append(triFan(data.key_thumb_0_5.topLeft(), [
            keyBowlEdgeUp.topRight(),
            keyBowlEdgeUp.bottomRight(),
            keyBowlEdgeLeft.bottomRight(),
            data.key_thumb_0_0.topLeft(),
        ]))

        writeIntermediate(unionAll(shapes), ArtifactName.thumbClusterTopConnectors)

        return unionAll(shapes)
    }

    /// The outline of the thumb cluster, clockwise from the top left. Also records two screw
    /// locations and the ids where the bowl wall connects.
    func createWallPointsForThumbCluster(_ data: KeyData) -> [WallPoint] {
        var wallPoints: [WallPoint] = []

        let cornerKeyTopLeftPointTopLeft = data.key_thumb_0_5.name + "_top_left"
        let cornerKeyBottomLeftPointBottomLeft = data.key_thumb_0_0.name + "_bottom_left"
        let cornerKeyBottomLeftPointTopLeft = data.key_thumb_0_0.name + "_top_left"

        wallPoints.append(WallPoint(data.key_thumb_0_5.topLeft(), .up, uniqueID: cornerKeyTopLeftPointTopLeft))
        wallPoints.append(WallPoint(data.key_thumb_0_5.topRight(), .up, uniqueID: data.key_thumb_0_5.name))
        wallPoints.append(
            WallPoint(data.key_thumb_0_4.topRight(), .up, extraWidth: 0.75, uniqueID: data.key_thumb_0_4.name)
        )

        var thumbTopRightCorner = WallPoint(data.key_thumb_0_4.topRight(), .right, uniqueID: data.key_thumb_0_4.name)
        wallPoints.append(thumbTopRightCorner)

        if options.thumbCluster != .dactyl {
            wallPoints.append(
                WallPoint(data.key_thumb_0_3.topRight(), .up, extraWidth: 0.75, uniqueID: data.key_thumb_0_3.name)
            )
        }

        wallPoints.append(
            WallPoint(data.key_thumb_0_3.topRight(), .right, extraWidth: 0.75, uniqueID: data.key_thumb_0_3.name)
        )
        wallPoints.append(
            WallPoint(data.key_thumb_0_3.bottomRight(), .right, extraWidth: 0.75, uniqueID: data.key_thumb_0_3.name)
        )

        thumbTopRightCorner.transforms = thumbTopRightCorner.transforms.translateX(-4).translateY(-2)
        plateScrewLocations.append(thumbTopRightCorner)

        wallPoints.append(
            WallPoint(data.key_thumb_0_2.bottomRight(), .right, extraWidth: 0.75, uniqueID: data.key_thumb_0_2.name)
        )

        var bottomRightCorner = WallPoint(data.key_thumb_0_2.bottomRight(), .down, uniqueID: data.key_thumb_0_2.name)
        wallPoints.append(bottomRightCorner)

        // Moved so the screw hole is inside the wall.
        bottomRightCorner.transforms = bottomRightCorner.transforms.translateX(-3).translateY(3)
        plateScrewLocations.append(bottomRightCorner)

        wallPoints.append(
            WallPoint(
                data.key_thumb_0_1.middleBottom(),
                .down,
                extraDistance: 2,
                extraWidth: 0.75,
                uniqueID: data.key_thumb_0_1.name
            )
        )

        wallPoints.append(
            WallPoint(data.key_thumb_0_0.bottomLeft(), .up, uniqueID: cornerKeyBottomLeftPointBottomLeft)
        )
        wallPoints.append(WallPoint(data.key_thumb_0_0.topLeft(), .up, uniqueID: cornerKeyBottomLeftPointTopLeft))

        connectPoint1DestinationThumb = cornerKeyTopLeftPointTopLeft
        connectPoint2SourceThumb = cornerKeyBottomLeftPointBottomLeft

        return wallPoints
    }
}
