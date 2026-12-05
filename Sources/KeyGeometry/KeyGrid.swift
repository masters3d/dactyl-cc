/// A key at one of the four corners of a `KeyGrid`. `key` is nil when that grid slot is empty.
public struct GridCorner {
    public let key: Key?
    public let location: CornerLocation
    public let row: Int
    public let column: Int

    public init(key: Key?, location: CornerLocation, row: Int, column: Int) {
        self.key = key
        self.location = location
        self.row = row
        self.column = column
    }

    public func isSame(row: Int, column: Int) -> Bool {
        row == self.row && column == self.column
    }
}

/// A row-major grid of keys with optional holes (the C++ `scad::KeyGrid`).
public struct KeyGrid {
    public var rows: [[Key?]]

    public init(_ rows: [[Key?]]) {
        self.rows = rows
    }

    public var numRows: Int {
        rows.count
    }

    public var numColumns: Int {
        rows[0].count
    }

    public func row(_ index: Int) -> [Key?] {
        rows[index]
    }

    public func column(_ index: Int) -> [Key?] {
        rows.map { $0[index] }
    }

    /// The key at `row`, `column`, or nil when out of bounds or empty.
    public func key(row: Int, column: Int) -> Key? {
        guard row >= 0, row < numRows else {
            return nil
        }
        let keys = rows[row]
        guard column >= 0, column < keys.count else {
            return nil
        }
        return keys[column]
    }

    /// All keys, row by row, skipping empty slots.
    public var keys: [Key] {
        rows.flatMap { $0.compactMap { $0 } }
    }

    // MARK: Neighbors

    public func keyUp(row: Int, column: Int, offset: Int = 1) -> Key? {
        key(row: row + (-1 * offset), column: column)
    }

    public func keyDown(row: Int, column: Int, offset: Int = 1) -> Key? {
        key(row: row + offset, column: column)
    }

    public func keyLeft(row: Int, column: Int, offset: Int = 1) -> Key? {
        key(row: row, column: column + (-1 * offset))
    }

    public func keyRight(row: Int, column: Int, offset: Int = 1) -> Key? {
        key(row: row, column: column + offset)
    }

    public func keyDiagonalTopLeft(row: Int, column: Int) -> Key? {
        key(row: row - 1, column: column - 1)
    }

    public func keyDiagonalTopRight(row: Int, column: Int) -> Key? {
        key(row: row - 1, column: column + 1)
    }

    public func keyDiagonalBottomLeft(row: Int, column: Int) -> Key? {
        key(row: row + 1, column: column - 1)
    }

    public func keyDiagonalBottomRight(row: Int, column: Int) -> Key? {
        key(row: row + 1, column: column + 1)
    }

    public func keyUp(_ corner: GridCorner, offset: Int = 1) -> Key? {
        keyUp(row: corner.row, column: corner.column, offset: offset)
    }

    public func keyDown(_ corner: GridCorner, offset: Int = 1) -> Key? {
        keyDown(row: corner.row, column: corner.column, offset: offset)
    }

    public func keyLeft(_ corner: GridCorner, offset: Int = 1) -> Key? {
        keyLeft(row: corner.row, column: corner.column, offset: offset)
    }

    public func keyRight(_ corner: GridCorner, offset: Int = 1) -> Key? {
        keyRight(row: corner.row, column: corner.column, offset: offset)
    }

    public func keyDiagonalTopLeft(_ corner: GridCorner) -> Key? {
        keyDiagonalTopLeft(row: corner.row, column: corner.column)
    }

    public func keyDiagonalTopRight(_ corner: GridCorner) -> Key? {
        keyDiagonalTopRight(row: corner.row, column: corner.column)
    }

    public func keyDiagonalBottomLeft(_ corner: GridCorner) -> Key? {
        keyDiagonalBottomLeft(row: corner.row, column: corner.column)
    }

    public func keyDiagonalBottomRight(_ corner: GridCorner) -> Key? {
        keyDiagonalBottomRight(row: corner.row, column: corner.column)
    }

    // MARK: Corners

    /// The grid corners clockwise starting at the top left.
    public var corners: [GridCorner] {
        let lastRow = numRows - 1
        let lastColumn = numColumns - 1
        return [
            GridCorner(key: key(row: 0, column: 0), location: .topLeft, row: 0, column: 0),
            GridCorner(key: key(row: 0, column: lastColumn), location: .topRight, row: 0, column: lastColumn),
            GridCorner(
                key: key(row: lastRow, column: lastColumn),
                location: .bottomRight,
                row: lastRow,
                column: lastColumn
            ),
            GridCorner(key: key(row: lastRow, column: 0), location: .bottomLeft, row: lastRow, column: 0),
        ]
    }

    public var cornerTopLeft: GridCorner {
        corners[0]
    }

    public var cornerTopRight: GridCorner {
        corners[1]
    }

    /// In a dactyl this slot is empty on the left half; it is the key next to the thumb cluster.
    public var cornerBottomRight: GridCorner {
        corners[2]
    }

    public var cornerBottomLeft: GridCorner {
        corners[3]
    }
}
