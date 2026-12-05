/// The keys under the fingers: columns of keys that curve around the finger tips.
///
/// Every column places its home row key relative to the home row key of its neighbor toward the
/// anchor column (the anchor column relative to the keyboard origin), then curves its other rows up
/// and down around `radius`. So moving a column also moves the columns further from the anchor.
///
/// ```swift
/// var bowl = BowlLayout.classic
/// bowl[column: "pinky"].height = .level(with: "ring")  // as low as the ring finger
/// bowl[column: "outer pinky"].height = .level(with: "pinky")
/// bowl[column: "index"].position.z += 2
/// ```
public struct BowlLayout: Sendable, Equatable {
    /// Left to right, for the left hand. The right hand is a mirror image.
    public var columns: [BowlColumn]
    /// The name of the column that is placed relative to the keyboard origin.
    public var anchorColumn: String
    /// The row whose keys the columns are placed with; the other rows curve away from it.
    public var homeRow: Int
    /// The straight distance between neighboring switch tops in a column, in millimeters.
    public var keySpacing: Double
    /// Extra plate around the bowl: `top` on the first row, `bottom` on the last row (except next to
    /// the thumb cluster), `left` and `right` on the outer columns.
    public var padding: Padding

    public init(
        columns: [BowlColumn],
        anchorColumn: String,
        homeRow: Int = 2,
        keySpacing: Double = 18,
        padding: Padding = Padding(top: 5, bottom: 5, left: 4, right: 4)
    ) {
        self.columns = columns
        self.anchorColumn = anchorColumn
        self.homeRow = homeRow
        self.keySpacing = keySpacing
        self.padding = padding
    }

    /// The column named `name`. Stops the program when there's no such column.
    public subscript(column name: String) -> BowlColumn {
        get {
            columns[index(ofColumn: name)]
        }
        set {
            columns[index(ofColumn: name)] = newValue
        }
    }

    /// One more than the last row of any column.
    public var rowCount: Int {
        (columns.map(\.rows.upperBound).max() ?? -1) + 1
    }

    /// What keeps the generator from building a case with this bowl; empty when nothing does.
    public var problems: [String] {
        var problems: [String] = []
        func problem(_ text: String) {
            problems.append("bowl: " + text)
        }

        if columns.count < 3 {
            problem("needs at least 3 columns")
        }
        if rowCount < 3 {
            problem("needs at least 3 rows")
        }
        if !(keySpacing > 0) {
            problem("the key spacing must be more than 0")
        }
        for text in padding.problems {
            problem(text)
        }

        var names: Set<String> = []
        for column in columns {
            if column.name.isEmpty {
                problem("every column needs a name")
            } else if !names.insert(column.name).inserted {
                problem("there are two columns named '\(column.name)'")
            }
        }
        if columnIndex(named: anchorColumn) == nil {
            problem("the anchor column '\(anchorColumn)' isn't one of the columns")
        }

        let lastRow = rowCount - 1
        for (index, column) in columns.enumerated() {
            let label = "column '\(column.name)'"
            if column.rows.lowerBound < 0 {
                problem("\(label) starts at row \(column.rows.lowerBound); the first row is 0")
            }
            if !column.rows.contains(homeRow) {
                problem("\(label) has no key in the home row (\(homeRow))")
            }
            if !(column.radius > keySpacing / 2) {
                problem("\(label) needs a radius of more than half the key spacing")
            }
            for (row, radius) in column.rowRadius.sorted(by: { $0.key < $1.key }) {
                if row == homeRow || !column.rows.contains(row) {
                    problem("\(label) has a radius for row \(row), which isn't one of its rows above or below the home row")
                } else if !(radius > keySpacing / 2) {
                    problem("\(label) needs a radius of more than half the key spacing in row \(row)")
                }
            }

            // The walls go around one missing key in each outer corner, and the thumb cluster takes
            // the bottom right corner. It connects to the last keys of the two columns to its left.
            if index == 0 {
                if columns.count == 3 {
                    if column.rows.lowerBound > 1 || column.rows.upperBound != lastRow {
                        problem("the first column ('\(column.name)') must go from row 0 or 1 to row \(lastRow), where the thumb cluster connects")
                    }
                } else if column.rows.lowerBound > 1 || column.rows.upperBound < lastRow - 1 {
                    problem("the first column ('\(column.name)') must go from row 0 or 1 to row \(lastRow - 1) or \(lastRow)")
                }
            } else if index == columns.count - 1 {
                if column.rows.lowerBound > 1 || column.rows.upperBound != lastRow - 1 {
                    problem("the last column ('\(column.name)') must go from row 0 or 1 to row \(lastRow - 1), leaving the bottom right corner for the thumb cluster")
                }
            } else if column.rows != 0...lastRow {
                problem("\(label) must have rows 0...\(lastRow) like the other inner columns")
            }

            if case .level(let target, _) = column.height {
                if target == column.name {
                    problem("\(label) can't be level with itself")
                } else if columnIndex(named: target) == nil {
                    problem("\(label) is level with '\(target)', which isn't one of the columns")
                }
            }
        }

        if problems.isEmpty, placementOrder() == nil {
            problem("the column heights depend on each other in a circle")
        }
        return problems
    }

    func columnIndex(named name: String) -> Int? {
        columns.firstIndex { $0.name == name }
    }

    var anchorIndex: Int? {
        columnIndex(named: anchorColumn)
    }

    private func index(ofColumn name: String) -> Int {
        guard let index = columnIndex(named: name) else {
            let names = columns.map { "'\($0.name)'" }.joined(separator: ", ")
            preconditionFailure("the bowl has no column named '\(name)', only \(names)")
        }
        return index
    }

    /// The column indices in an order where every column comes after the columns it depends on: its
    /// neighbor toward the anchor and the column it's level with. Nil when they depend on each other
    /// in a circle.
    func placementOrder() -> [Int]? {
        guard let anchor = anchorIndex else {
            return nil
        }
        let dependencies: [[Int]] = columns.indices.map { index in
            var result: [Int] = []
            if index != anchor {
                result.append(index < anchor ? index + 1 : index - 1)
            }
            if case .level(let target, _) = columns[index].height, let targetIndex = columnIndex(named: target) {
                result.append(targetIndex)
            }
            return result
        }

        enum State {
            case unvisited
            case visiting
            case placed
        }
        var states = [State](repeating: .unvisited, count: columns.count)
        var order: [Int] = []
        func visit(_ index: Int) -> Bool {
            switch states[index] {
            case .placed:
                return true
            case .visiting:
                return false
            case .unvisited:
                states[index] = .visiting
                for dependency in dependencies[index] where !visit(dependency) {
                    return false
                }
                states[index] = .placed
                order.append(index)
                return true
            }
        }
        for index in columns.indices where !visit(index) {
            return nil
        }
        return order
    }
}

/// A column of keys in the bowl.
public struct BowlColumn: Sendable, Equatable {
    public var name: String
    /// The rows with a key. Rows count from the top (furthest from you), starting at 0.
    public var rows: ClosedRange<Int>
    /// Where the home row key goes, relative to the home row key of the neighbor toward the anchor
    /// column (for the anchor column, relative to the keyboard origin). Positions are measured at the
    /// key cap tip, 10 mm above the switch top.
    public var position: Placement
    /// How `position.z` is chosen.
    public var height: ColumnHeight
    /// The radius the rows curve around, in millimeters. Larger is flatter.
    public var radius: Double
    /// A different radius for some rows; the row's key curves around it from its neighbor toward the
    /// home row.
    public var rowRadius: [Int: Double]

    public init(
        _ name: String,
        rows: ClosedRange<Int> = 0...4,
        position: Placement,
        height: ColumnHeight = .fromPosition,
        radius: Double,
        rowRadius: [Int: Double] = [:]
    ) {
        self.name = name
        self.rows = rows
        self.position = position
        self.height = height
        self.radius = radius
        self.rowRadius = rowRadius
    }

    public func radius(forRow row: Int) -> Double {
        rowRadius[row] ?? radius
    }
}

/// How high a bowl column's home row key sits.
public enum ColumnHeight: Sendable, Equatable {
    /// At `position.z`.
    case fromPosition
    /// After placing the home row key at `position`, moves it straight up or down until its switch top
    /// is as high above the ground as the one in the column named `with`, plus `raisedBy` millimeters.
    /// Seen from above, the key stays put. The columns placed relative to this one move with it.
    case level(with: String, raisedBy: Double = 0)
}
