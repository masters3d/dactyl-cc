import KeyGeometry
import ScadKit

/// The C++ thumb clusters, with their hand made plate, walls and bridge to the bowl.
final class ClassicThumbClusterGeometry: ThumbClusterGeometry {
    let style: ClassicThumbCluster

    let key_thumb_0_0 = Key()
    let key_thumb_0_1 = Key()
    let key_thumb_0_2 = Key()
    let key_thumb_0_3 = Key()
    let key_thumb_0_4 = Key()
    let key_thumb_0_5 = Key()

    // The bowl keys around its empty bottom right corner.
    private let keyBowlEdgeUp: Key
    private let keyBowlEdgeLeft: Key
    private let keyBowlEdgeLeftLeft: Key

    var keys: [Key] {
        [key_thumb_0_1, key_thumb_0_0, key_thumb_0_5, key_thumb_0_4, key_thumb_0_3, key_thumb_0_2]
    }

    var clearanceOrigin: TransformList {
        key_thumb_0_0.topLeft()
    }

    /// Positions the thumb keys independently of the bowl, relative to `origin`.
    init(_ style: ClassicThumbCluster, anchor: Placement, origin: TransformList, grid: KeyGrid) {
        self.style = style
        guard let up = grid.keyUp(grid.cornerBottomRight),
            let left = grid.keyLeft(grid.cornerBottomRight),
            let leftLeft = grid.keyLeft(grid.cornerBottomRight, offset: 2)
        else {
            preconditionFailure("The thumb cluster connects to the keys around the bottom right corner")
        }
        keyBowlEdgeUp = up
        keyBowlEdgeLeft = left
        keyBowlEdgeLeftLeft = leftLeft

        let defaultKeySpacing: Double = 19
        let defaultKeyHalfSpacing: Double = 9.5

        for key in keys {
            key.disableSwitchZOffset = true
        }

        key_thumb_0_0.configure { k in
            k.name = "key_thumb_0_0"
            k.setParent(origin)
            k.localTransforms = TransformList([anchor.transform])
        }

        // Second thumb key.
        key_thumb_0_1.configure { k in
            k.name = "key_thumb_0_1"
            k.setParent(key_thumb_0_0)
            k.setPosition(defaultKeySpacing, 0, 0)
        }

        // Bottom side key.
        key_thumb_0_2.configure { k in
            k.name = "key_thumb_0_2"
            k.setParent(key_thumb_0_1)
            k.setPosition(defaultKeySpacing, defaultKeyHalfSpacing * -1, 0)
        }

        key_thumb_0_0.extraWidthBottom = 12.5
        key_thumb_0_0.extraWidthLeft = 1  // Originally 3.
        key_thumb_0_1.extraWidthBottom = 12.5
        key_thumb_0_2.extraWidthBottom = 3
        key_thumb_0_2.extraWidthTop = 1  // Originally 3.
        key_thumb_0_2.extraWidthRight = 3
        key_thumb_0_2.extraWidthLeft = 2.5  // Originally 3.

        switch style {
        case .dactyl:
            // Middle side key.
            key_thumb_0_3.configure { k in
                k.name = "key_thumb_0_3"
                k.setParent(key_thumb_0_1)
                k.setPosition(defaultKeySpacing, defaultKeyHalfSpacing, 0)
            }

            // Top side key.
            key_thumb_0_4.configure { k in
                k.name = "key_thumb_0_4"
                k.setParent(key_thumb_0_1)
                k.setPosition(defaultKeySpacing, defaultKeyHalfSpacing + defaultKeySpacing, 0)
            }

            // Top left key.
            key_thumb_0_5.configure { k in
                k.name = "key_thumb_0_5"
                k.setParent(key_thumb_0_1)
                k.setPosition(0, defaultKeyHalfSpacing + defaultKeySpacing, 0)
            }

            // All widths must be set before using any of the corners (topLeft() etc).
            key_thumb_0_5.extraWidthTop = 3
            key_thumb_0_4.extraWidthTop = 3
            key_thumb_0_4.extraWidthRight = 3
            key_thumb_0_4.extraWidthLeft = 3
            key_thumb_0_3.extraWidthRight = 3
            key_thumb_0_3.extraWidthLeft = 2.5
            key_thumb_0_3.extraWidthTop = 3

        case .manuform:
            // Mirrors the dactyl manuform more or less.

            // Top left key.
            key_thumb_0_5.configure { k in
                k.name = "key_thumb_0_5"
                k.setParent(key_thumb_0_0)
                k.setPosition(0, defaultKeySpacing + defaultKeyHalfSpacing, 0)
            }

            // Top middle key.
            key_thumb_0_4.configure { k in
                k.name = "key_thumb_0_4"
                k.setParent(key_thumb_0_5)
                k.setPosition(defaultKeySpacing, defaultKeyHalfSpacing * -1, 0)
            }

            // Top right key.
            key_thumb_0_3.configure { k in
                k.name = "key_thumb_0_3"
                k.setParent(key_thumb_0_4)
                k.setPosition(defaultKeySpacing, defaultKeyHalfSpacing * -1, 0)
            }

            key_thumb_0_5.extraWidthBottom = 10
            key_thumb_0_5.extraWidthTop = 4
            key_thumb_0_4.extraWidthTop = 4
            key_thumb_0_3.extraWidthTop = 4
            key_thumb_0_3.extraWidthRight = 4
        }
    }

    func plateConnectors() -> [Shape] {
        switch style {
        case .dactyl:
            return [
                union(
                    connectHorizontal(key_thumb_0_5, key_thumb_0_4),
                    connectHorizontal(key_thumb_0_0, key_thumb_0_1),
                    connectVertical(key_thumb_0_5, key_thumb_0_1),
                    tri(key_thumb_0_2.bottomLeft(), key_thumb_0_1.bottomRight(), key_thumb_0_0.bottomLeft())
                ),
                triFan(key_thumb_0_1.topLeft(), [
                    key_thumb_0_0.topRight(),
                    key_thumb_0_0.topLeft(),
                    key_thumb_0_5.topLeft(),
                ]),
            ]
        case .manuform:
            return [
                union(
                    connectHorizontal(key_thumb_0_4, key_thumb_0_3),
                    connectHorizontal(key_thumb_0_0, key_thumb_0_1),
                    connectVertical(key_thumb_0_4, key_thumb_0_1)
                ),
            ]
        }
    }

    func bridge() -> [Shape] {
        bridgeFans.map { triFan($0.center, $0.points) }
    }

    func bridgeTriangles() -> [[TransformList]] {
        bridgeFans.flatMap { fanTriangles($0.center, $0.points) }
    }

    private var bridgeFans: [(center: TransformList, points: [TransformList])] {
        [
            (key_thumb_0_0.bottomLeft(), [
                keyBowlEdgeLeftLeft.bottomLeft(),
                keyBowlEdgeLeftLeft.bottomRight(),
                keyBowlEdgeLeft.bottomLeft(),
                keyBowlEdgeLeft.bottomRight(),
                key_thumb_0_0.topLeft(),
            ]),
            (key_thumb_0_5.topLeft(), [
                keyBowlEdgeUp.topRight(),
                keyBowlEdgeUp.bottomRight(),
                keyBowlEdgeLeft.bottomRight(),
                key_thumb_0_0.topLeft(),
            ]),
        ]
    }

    /// Clockwise from the top left, with two screw locations.
    func outline() -> ThumbOutline {
        var wallPoints: [WallPoint] = []
        var screws: [WallPoint] = []

        let cornerKeyTopLeftPointTopLeft = key_thumb_0_5.name + "_top_left"
        let cornerKeyBottomLeftPointBottomLeft = key_thumb_0_0.name + "_bottom_left"
        let cornerKeyBottomLeftPointTopLeft = key_thumb_0_0.name + "_top_left"

        wallPoints.append(WallPoint(key_thumb_0_5.topLeft(), .up, uniqueID: cornerKeyTopLeftPointTopLeft))
        wallPoints.append(WallPoint(key_thumb_0_5.topRight(), .up, uniqueID: key_thumb_0_5.name))
        wallPoints.append(
            WallPoint(key_thumb_0_4.topRight(), .up, extraWidth: 0.75, uniqueID: key_thumb_0_4.name)
        )

        var thumbTopRightCorner = WallPoint(key_thumb_0_4.topRight(), .right, uniqueID: key_thumb_0_4.name)
        wallPoints.append(thumbTopRightCorner)

        if style != .dactyl {
            wallPoints.append(
                WallPoint(key_thumb_0_3.topRight(), .up, extraWidth: 0.75, uniqueID: key_thumb_0_3.name)
            )
        }

        wallPoints.append(
            WallPoint(key_thumb_0_3.topRight(), .right, extraWidth: 0.75, uniqueID: key_thumb_0_3.name)
        )
        wallPoints.append(
            WallPoint(key_thumb_0_3.bottomRight(), .right, extraWidth: 0.75, uniqueID: key_thumb_0_3.name)
        )

        thumbTopRightCorner.transforms = thumbTopRightCorner.transforms.translateX(-4).translateY(-2)
        screws.append(thumbTopRightCorner)

        wallPoints.append(
            WallPoint(key_thumb_0_2.bottomRight(), .right, extraWidth: 0.75, uniqueID: key_thumb_0_2.name)
        )

        var bottomRightCorner = WallPoint(key_thumb_0_2.bottomRight(), .down, uniqueID: key_thumb_0_2.name)
        wallPoints.append(bottomRightCorner)

        // Moved so the screw hole is inside the wall.
        bottomRightCorner.transforms = bottomRightCorner.transforms.translateX(-3).translateY(3)
        screws.append(bottomRightCorner)

        wallPoints.append(
            WallPoint(
                key_thumb_0_1.middleBottom(),
                .down,
                extraDistance: 2,
                extraWidth: 0.75,
                uniqueID: key_thumb_0_1.name
            )
        )

        wallPoints.append(WallPoint(key_thumb_0_0.bottomLeft(), .up, uniqueID: cornerKeyBottomLeftPointBottomLeft))
        wallPoints.append(WallPoint(key_thumb_0_0.topLeft(), .up, uniqueID: cornerKeyBottomLeftPointTopLeft))

        return ThumbOutline(
            wallPoints: wallPoints,
            entryID: cornerKeyTopLeftPointTopLeft,
            exitID: cornerKeyBottomLeftPointBottomLeft,
            screws: screws
        )
    }
}
