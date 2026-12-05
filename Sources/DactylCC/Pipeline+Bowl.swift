import KeyGeometry
import ScadKit

extension DactylPipeline {
    /// Connects every bowl key to its left, top and top-left neighbors.
    func connectBowlKeysInternalStructure(_ data: KeyData) -> Shape {
        var shapes: [Shape] = []
        let grid = data.grid
        for r in 0..<grid.numRows {
            for c in 0..<grid.numColumns {
                guard let key = grid.key(row: r, column: c) else {
                    continue  // No key at this location.
                }
                let keyOnLeft = grid.key(row: r, column: c - 1)
                let keyOnTopLeft = grid.key(row: r - 1, column: c - 1)
                let keyOnTop = grid.key(row: r - 1, column: c)

                if let keyOnLeft {
                    shapes.append(connectHorizontal(keyOnLeft, key))
                }
                if let keyOnTop {
                    shapes.append(connectVertical(keyOnTop, key))
                    if let keyOnLeft, let keyOnTopLeft {
                        shapes.append(
                            connectDiagonal(
                                topLeft: keyOnTopLeft,
                                topRight: keyOnTop,
                                bottomRight: key,
                                bottomLeft: keyOnLeft
                            )
                        )
                    }
                }
            }
        }
        return unionAll(shapes)
    }

    /// Fills the gap left by an empty corner slot with a triangle fan between its neighbors.
    func connectBowlCornerKeys(_ data: KeyData, _ corner: GridCorner) -> Shape {
        var shapes: [Shape] = []
        let grid = data.grid
        let row = corner.row
        let column = corner.column

        if corner.key == nil {
            let keyLeft = grid.keyLeft(row: row, column: column)
            let keyRight = grid.keyRight(row: row, column: column)
            let keyTop = grid.keyUp(row: row, column: column)
            let keyBottom = grid.keyDown(row: row, column: column)

            let keyDiagonalTopLeft = grid.keyDiagonalTopLeft(row: row, column: column)
            let keyDiagonalTopRight = grid.keyDiagonalTopRight(row: row, column: column)
            let keyDiagonalBottomRight = grid.keyDiagonalBottomRight(row: row, column: column)
            let keyDiagonalBottomLeft = grid.keyDiagonalBottomLeft(row: row, column: column)

            switch corner.location {
            case .topLeft:
                shapes.append(triFan(keyBottom!.topRight(), [
                    keyDiagonalBottomRight!.topLeft(),
                    keyRight!.bottomLeft(),
                    keyRight!.topLeft(),
                    keyBottom!.topLeft(),
                ]))
            case .topRight:
                shapes.append(triFan(keyBottom!.topLeft(), [
                    keyDiagonalBottomLeft!.topRight(),
                    keyLeft!.bottomRight(),
                    keyLeft!.topRight(),
                    keyBottom!.topRight(),
                ]))
            case .bottomRight:
                shapes.append(triFan(keyTop!.bottomLeft(), [
                    keyDiagonalTopLeft!.bottomRight(),
                    keyLeft!.topRight(),
                    keyLeft!.bottomRight(),
                    keyTop!.bottomRight(),
                ]))
            case .bottomLeft:
                shapes.append(triFan(keyTop!.bottomRight(), [
                    keyDiagonalTopRight!.bottomLeft(),
                    keyRight!.topLeft(),
                    keyRight!.bottomLeft(),
                    keyTop!.bottomLeft(),
                ]))
            }
        }
        return unionAll(shapes)
    }

    /// Fills the empty corners and the gaps between the padded keys of the top and bottom rows.
    func connectBowlKeysGridToWall(_ data: KeyData) -> Shape {
        var shapes: [Shape] = []
        let grid = data.grid

        for corner in grid.corners {
            shapes.append(connectBowlCornerKeys(data, corner))
        }

        // Top row.
        for i in 0..<grid.numColumns {
            if let key = grid.key(row: 0, column: i), let keyPrevious = grid.key(row: 0, column: i - 1) {
                shapes.append(triFan(key.topLeft().translateFront(0, 0, 0), [
                    key.topLeft(),
                    keyPrevious.topRight(),
                    keyPrevious.topLeft(),
                ]))
            }
        }

        // Bottom row in reverse order.
        let lastRowIndex = grid.numRows - 1
        for i in stride(from: grid.numColumns - 1, through: 0, by: -1) {
            // Going backwards, so the next key is the one that was already visited.
            if let key = grid.key(row: lastRowIndex, column: i),
                let keyNext = grid.key(row: lastRowIndex, column: i + 1)
            {
                shapes.append(triFan(key.bottomRight().translateFront(0, 0, 0), [
                    key.bottomRight(),
                    keyNext.bottomLeft(),
                    keyNext.bottomRight(),
                ]))
            }
        }

        return unionAll(shapes)
    }
}
