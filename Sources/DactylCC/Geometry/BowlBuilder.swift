import KeyGeometry
import ScadKit

/// Places the bowl keys of a `BowlLayout` (the C++ `KeyData` constructor).
enum BowlBuilder {
    enum RotationDirection {
        case up
        case down
    }

    /// Key positions are measured at the key cap tip; the key origin is this far down, at the
    /// switch top.
    static let switchTopOffset: Double = 10

    /// The bowl keys in a grid with a row for every row index and a column for every layout column.
    /// Slots outside a column's rows are empty. Keys are named `key_<row>_<column>`.
    ///
    /// - Parameter log: receives the text the C++ constructor prints (only when a column angle has to
    ///   be searched for because its radius has no precomputed value).
    static func placeKeys(_ layout: BowlLayout, origin: TransformList, log: (String) -> Void) -> KeyGrid {
        guard let order = layout.placementOrder(), let anchor = layout.anchorIndex else {
            preconditionFailure("the bowl layout has problems: \(layout.problems)")
        }
        let grid = KeyGrid((0..<layout.rowCount).map { row in
            layout.columns.indices.map { column in
                guard layout.columns[column].rows.contains(row) else {
                    return nil
                }
                let key = Key()
                key.name = "key_\(row)_\(column)"
                return key
            }
        })
        func key(_ row: Int, _ column: Int) -> Key {
            guard let key = grid.key(row: row, column: column) else {
                preconditionFailure("no bowl key in row \(row), column \(column)")
            }
            return key
        }

        let homeRow = layout.homeRow
        for column in order {
            let columnLayout = layout.columns[column]

            let homeKey = key(homeRow, column)
            homeKey.localTransforms = TransformList([columnLayout.position.transform])
            if column == anchor {
                homeKey.setParent(origin)
            } else {
                homeKey.setParent(key(homeRow, column < anchor ? column + 1 : column - 1))
            }
            if case .level(let target, let raise) = columnLayout.height,
                let targetColumn = layout.columnIndex(named: target)
            {
                level(homeKey, with: key(homeRow, targetColumn), raisedBy: raise)
            }

            // Every key curves away from its neighbor toward the home row.
            for row in stride(from: homeRow - 1, through: columnLayout.rows.lowerBound, by: -1) {
                let rowKey = key(row, column)
                rowKey.localTransforms = xAxisRotatedTransforms(
                    radius: columnLayout.radius(forRow: row),
                    .up,
                    distance: layout.keySpacing,
                    log: log
                )
                rowKey.setParent(key(row + 1, column))
            }
            for row in stride(from: homeRow + 1, through: columnLayout.rows.upperBound, by: 1) {
                let rowKey = key(row, column)
                rowKey.localTransforms = xAxisRotatedTransforms(
                    radius: columnLayout.radius(forRow: row),
                    .down,
                    distance: layout.keySpacing,
                    log: log
                )
                rowKey.setParent(key(row - 1, column))
            }
        }

        // Keys are measured from the tip of the cap. Move the origin to the switch top.
        for key in grid.keys {
            key.addTransform()
            key.disableSwitchZOffset = true
            key.t.z -= switchTopOffset
        }
        return grid
    }

    /// Adds the extra plate around the bowl. The key left of the empty bottom right corner gets none
    /// at the bottom; the thumb cluster connects there.
    static func applyPadding(_ padding: Padding, to grid: KeyGrid) {
        for key in grid.column(0) {
            key?.extraWidthLeft = padding.left
        }
        for key in grid.column(grid.numColumns - 1) {
            key?.extraWidthRight = padding.right
        }
        for key in grid.row(0) {
            key?.extraWidthTop = padding.top
        }
        for key in grid.row(grid.numRows - 1) {
            key?.extraWidthBottom = padding.bottom
        }
        grid.keyLeft(grid.cornerBottomRight)?.extraWidthBottom = 0
    }

    /// Moves `key` (a home row key that's placed but has no switch top offset yet) straight up or
    /// down so its switch top is `raise` mm above the switch top of `target`. Seen from above, the key
    /// stays where it is.
    private static func level(_ key: Key, with target: Key, raisedBy raise: Double) {
        func switchTopZ(_ key: Key) -> Double {
            Double(TransformList([Transform(z: -switchTopOffset)]).appending(key.transforms).apply(Vec3.zero).z)
        }
        // How far the key moves up for each millimeter it moves along the parent's axes. The parent
        // only rotates and moves the key, so moving it straight up by 1 mm takes these amounts.
        let parent = key.parentTransforms
        let parentOrigin = parent.apply(Vec3.zero)
        let up = [Vec3(1, 0, 0), Vec3(0, 1, 0), Vec3(0, 0, 1)].map { Double((parent.apply($0) - parentOrigin).z) }

        let goal = switchTopZ(target) + raise
        // One step is enough but for rounding; the second makes up for most of it.
        for _ in 0..<2 {
            let change = goal - switchTopZ(key)
            key.t.x += change * up[0]
            key.t.y += change * up[1]
            key.t.z += change * up[2]
        }
    }

    /// Local transforms that rotate a key about the x axis, around a circle of `radius` below the key
    /// cap tip, until it has moved `distance` in a straight line (C++ `GetXAxisRotatedKey`).
    static func xAxisRotatedTransforms(
        radius: Double,
        _ direction: RotationDirection,
        distance: Double,
        log: (String) -> Void
    ) -> TransformList {
        let rotationDirection: Double = direction == .up ? 1 : -1
        var degrees: Double = 1

        // Precomputed values for known radii to speed up execution.
        if distance == 18 {
            if radius == 50 {
                degrees = 20.740
            }
            if radius == 55 {
                degrees = 18.840
            }
            if radius == 60 {
                degrees = 17.26
            }
            if radius == 65 {
                degrees = 15.920
            }
            if radius == 70 {
                degrees = 14.780
            }
        }

        var isFirst = true
        while true {
            let transforms = TransformList()
                .translateZ(Float(-1 * radius))
                .rotateX(Float(rotationDirection * degrees))
                .translateZ(Float(radius))
            let point = transforms.apply(Vec3.zero)
            let currentDistance = GLM.length(point)
            if Double(currentDistance) > distance {
                if !isFirst {
                    log("Cumputed degrees \(CFormat.fixed(degrees)) for radius \(CFormat.fixed(radius))\n")
                }
                return transforms
            }
            degrees += 0.01
            isFirst = false
            precondition(degrees < 180, "a radius of \(radius) mm can't space keys \(distance) mm apart")
        }
    }
}
