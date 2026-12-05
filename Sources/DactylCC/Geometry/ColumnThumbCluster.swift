import KeyGeometry
import ScadKit

/// A thumb cluster of `ThumbColumn`s. The plate, the walls, the screws and the bridge to the bowl are
/// worked out from the key positions.
///
/// Keys are named `key_thumb_<column>_<key>`, counting from the bottom left. The walls go around the
/// top of each column, down the right side of the last column and back along the bottom of each
/// column, stepping up or down between columns. The left side of the first column joins the bowl.
final class ColumnThumbClusterGeometry: ThumbClusterGeometry {
    /// Left to right, each bottom to top.
    let columns: [[Key]]
    let keys: [Key]
    let notch: BowlNotch
    /// The corners of `notch` the bridge joins. The walls go along the corners before and after them.
    private(set) var bridgeRange: ClosedRange<Int>

    var clearanceOrigin: TransformList {
        columns[0][0].topLeft()
    }

    init(
        _ layout: [ThumbColumn],
        padding: Padding,
        anchor: Placement,
        origin: TransformList,
        grid: KeyGrid,
        bowlOutline: BowlOutline
    ) {
        let parent = TransformList([anchor.transform]).appending(origin)
        var x: Double = 0
        var columns: [[Key]] = []
        for (index, column) in layout.enumerated() {
            if index > 0 {
                x += column.spacing
            }
            columns.append(column.keys.enumerated().map { number, y in
                let key = Key()
                key.name = "key_thumb_\(index)_\(number)"
                key.setParent(parent)
                key.setPosition(x, y, 0)
                key.disableSwitchZOffset = true
                return key
            })
        }
        precondition(
            !columns.isEmpty && columns.allSatisfy { !$0.isEmpty },
            "a thumb cluster needs at least one column, and every column a key"
        )

        for column in columns {
            column[column.count - 1].extraWidthTop = padding.top
            column[0].extraWidthBottom = padding.bottom
        }
        for key in columns[0] {
            key.extraWidthLeft = padding.left
        }
        for key in columns[columns.count - 1] {
            key.extraWidthRight = padding.right
        }

        self.columns = columns
        keys = columns.flatMap { $0 }
        notch = BowlNotch(grid)
        bridgeRange = BowlNotch.bridgeRanges[0]

        // The widest bridge with the fewest problems; ideally none.
        var fewestProblems = Int.max
        for range in BowlNotch.bridgeRanges {
            let problemCount = GeometryCheck.bridgeProblems(
                outline: CaseOutline(bowl: bowlOutline, thumb: outline(bridgeRange: range)),
                keys: grid.keys + keys,
                bridgeTriangles: bridgeTriangles(range: range)
            ).count
            if problemCount < fewestProblems {
                fewestProblems = problemCount
                bridgeRange = range
            }
            if problemCount == 0 {
                break
            }
        }
    }

    func plateConnectors() -> [Shape] {
        var shapes: [Shape] = []
        for column in columns {
            for (lower, upper) in zip(column, column.dropFirst()) {
                shapes.append(connectVertical(upper, lower))
            }
        }
        for (left, right) in zip(columns, columns.dropFirst()) {
            shapes.append(triangleShapes(zipperTriangles(rightSide(left), leftSide(right))))
        }
        return shapes
    }

    func bridge() -> [Shape] {
        [triangleShapes(bridgeTriangles())]
    }

    func bridgeTriangles() -> [[TransformList]] {
        bridgeTriangles(range: bridgeRange)
    }

    func outline() -> ThumbOutline {
        outline(bridgeRange: bridgeRange)
    }

    private func bridgeTriangles(range: ClosedRange<Int>) -> [[TransformList]] {
        zipperTriangles(Array(notch.corners[range]), leftSide(columns[0]))
    }

    /// The walls along the notch up to the bridge, around the cluster, and along the notch after it.
    private func outline(bridgeRange range: ClosedRange<Int>) -> ThumbOutline {
        var wallPoints = notch.walls(before: range.lowerBound) + clusterWalls()
            + notch.walls(after: range.upperBound)
        for index in wallPoints.indices {
            wallPoints[index].uniqueID = "thumb_wall_\(index)"
        }

        let lastColumn = columns[columns.count - 1]
        return ThumbOutline(
            wallPoints: wallPoints,
            entryID: wallPoints[0].uniqueID,
            exitID: wallPoints[wallPoints.count - 1].uniqueID,
            // Moved in from the corners so the screw holes are inside the walls.
            screws: [
                WallPoint(lastColumn[lastColumn.count - 1].topRight().translateFront(-2, -2, 0), .up),
                WallPoint(lastColumn[0].bottomRight().translateFront(-2, 2, 0), .up),
            ]
        )
    }

    /// Clockwise from the top left corner of the first column to its bottom left corner. Corners that
    /// point out get a little extra wall, like the bowl's corners.
    private func clusterWalls() -> [WallPoint] {
        let corner: Float = 0.5
        var walls: [WallPoint] = []
        let lastIndex = columns.count - 1

        // The tops, left to right.
        var nextCornerWidth: Float = 0
        for (index, column) in columns.enumerated() {
            let top = column[column.count - 1]
            walls.append(WallPoint(top.topLeft(), .up, extraWidth: nextCornerWidth))
            nextCornerWidth = 0
            if index == lastIndex {
                walls.append(WallPoint(top.topRight(), .up, extraWidth: corner))
                walls.append(WallPoint(top.topRight(), .right, extraWidth: corner))
                break
            }
            let nextTop = columns[index + 1][columns[index + 1].count - 1]
            switch compare(nextTop, top) {
            case .higher:
                walls.append(WallPoint(top.topRight(), .up))
                walls.append(WallPoint(top.topRight(), .left))
                walls.append(WallPoint(nextTop.topLeft(), .left, extraWidth: corner))
                nextCornerWidth = corner
            case .lower:
                walls.append(WallPoint(top.topRight(), .up, extraWidth: corner))
                walls.append(WallPoint(top.topRight(), .right, extraWidth: corner))
                walls.append(WallPoint(nextTop.topLeft(), .right))
            case .level:
                walls.append(WallPoint(top.topRight(), .up))
            }
        }

        // The right side, top to bottom.
        let lastColumn = columns[lastIndex]
        for (number, key) in lastColumn.enumerated().reversed() {
            if number != lastColumn.count - 1 {
                walls.append(WallPoint(key.topRight(), .right))
            }
            if number != 0 {
                walls.append(WallPoint(key.bottomRight(), .right))
            }
        }
        walls.append(WallPoint(lastColumn[0].bottomRight(), .right, extraWidth: corner))
        walls.append(WallPoint(lastColumn[0].bottomRight(), .down, extraWidth: corner))

        // The bottoms, right to left.
        for index in stride(from: lastIndex, through: 0, by: -1) {
            let bottom = columns[index][0]
            if index != lastIndex {
                walls.append(WallPoint(bottom.bottomRight(), .down, extraWidth: nextCornerWidth))
                nextCornerWidth = 0
            }
            if index == 0 {
                walls.append(WallPoint(bottom.bottomLeft(), .down))
                break
            }
            let nextBottom = columns[index - 1][0]
            switch compare(nextBottom, bottom) {
            case .lower:
                walls.append(WallPoint(bottom.bottomLeft(), .down))
                walls.append(WallPoint(bottom.bottomLeft(), .right))
                walls.append(WallPoint(nextBottom.bottomRight(), .right, extraWidth: corner))
                nextCornerWidth = corner
            case .higher:
                walls.append(WallPoint(bottom.bottomLeft(), .down, extraWidth: corner))
                walls.append(WallPoint(bottom.bottomLeft(), .left, extraWidth: corner))
                walls.append(WallPoint(nextBottom.bottomRight(), .left))
            case .level:
                walls.append(WallPoint(bottom.bottomLeft(), .down))
            }
        }
        return walls
    }

    private enum Height {
        case higher
        case lower
        case level
    }

    /// Where `key` is along the columns compared with `other`.
    private func compare(_ key: Key, _ other: Key) -> Height {
        let difference = key.t.y - other.t.y
        if difference > 0.01 {
            return .higher
        }
        return difference < -0.01 ? .lower : .level
    }

    /// The corners of a column's left side, top to bottom.
    private func leftSide(_ column: [Key]) -> [TransformList] {
        column.reversed().flatMap { [$0.topLeft(), $0.bottomLeft()] }
    }

    /// The corners of a column's right side, top to bottom.
    private func rightSide(_ column: [Key]) -> [TransformList] {
        column.reversed().flatMap { [$0.topRight(), $0.bottomRight()] }
    }
}

/// The bowl keys around the empty bottom right corner, where a generated thumb cluster joins the bowl.
struct BowlNotch {
    /// Above the empty corner.
    let up: Key
    /// Left of the empty corner.
    let left: Key
    /// Two keys left of the empty corner.
    let leftLeft: Key

    init(_ grid: KeyGrid) {
        guard let up = grid.keyUp(grid.cornerBottomRight),
            let left = grid.keyLeft(grid.cornerBottomRight),
            let leftLeft = grid.keyLeft(grid.cornerBottomRight, offset: 2)
        else {
            preconditionFailure("The thumb cluster connects to the keys around the bottom right corner")
        }
        self.up = up
        self.left = left
        self.leftLeft = leftLeft
    }

    /// The corners a bridge can join, clockwise: from the top right of `up`, where the bowl walls leave
    /// for the thumb cluster, to the bottom left of `leftLeft`, where they come back.
    var corners: [TransformList] {
        [
            up.topRight(),
            up.bottomRight(),
            left.bottomRight(),
            left.bottomLeft(),
            leftLeft.bottomRight(),
            leftLeft.bottomLeft(),
        ]
    }

    /// Every range of `corners` with at least two corners, widest first, then from the top.
    static let bridgeRanges: [ClosedRange<Int>] = (2...6).reversed().flatMap { count in
        (0...(6 - count)).map { $0...($0 + count - 1) }
    }

    /// The bowl's walls from where they leave the bowl to corner `start` of the bridge.
    func walls(before start: Int) -> [WallPoint] {
        notchWalls.filter { $0.isBeforeBridge(startingAt: start) }.map(\.wallPoint)
    }

    /// The bowl's walls from corner `end` of the bridge to where they come back to the bowl.
    func walls(after end: Int) -> [WallPoint] {
        notchWalls.filter { $0.isAfterBridge(endingAt: end) }.map(\.wallPoint)
    }

    private struct NotchWall {
        var wallPoint: WallPoint
        /// The wall is needed before a bridge that starts at this corner or later.
        var beforeFrom: Int?
        /// The wall is needed after a bridge that ends at this corner or earlier.
        var afterUntil: Int?

        func isBeforeBridge(startingAt start: Int) -> Bool {
            beforeFrom.map { start >= $0 } ?? false
        }

        func isAfterBridge(endingAt end: Int) -> Bool {
            afterUntil.map { end <= $0 } ?? false
        }
    }

    /// The walls around the empty corner, clockwise like the bowl's walls.
    private var notchWalls: [NotchWall] {
        [
            NotchWall(wallPoint: WallPoint(up.middleRight(), .right), beforeFrom: 1),
            NotchWall(wallPoint: WallPoint(up.bottomRight(), .right, extraWidth: 0.75), beforeFrom: 1),
            NotchWall(wallPoint: WallPoint(up.bottomRight(), .down, extraWidth: 0.5), beforeFrom: 2, afterUntil: 1),
            NotchWall(wallPoint: WallPoint(left.bottomRight(), .down, extraWidth: 0.5), beforeFrom: 2, afterUntil: 2),
            NotchWall(wallPoint: WallPoint(left.middleBottom(), .down), beforeFrom: 3, afterUntil: 2),
            NotchWall(wallPoint: WallPoint(left.bottomLeft(), .down), beforeFrom: 3, afterUntil: 3),
            NotchWall(wallPoint: WallPoint(leftLeft.bottomRight(), .down), beforeFrom: 4, afterUntil: 4),
            NotchWall(wallPoint: WallPoint(leftLeft.middleBottom(), .down), afterUntil: 4),
        ]
    }
}
