import KeyGeometry

/// The thumb keys: where they sit and how they're arranged.
///
/// ```swift
/// // Two columns of two keys, where the C++ manuform cluster sits.
/// let thumbCluster = ThumbClusterLayout(
///     anchor: ThumbClusterLayout.manuform.anchor,
///     keys: .columns([ThumbColumn(0, 19), ThumbColumn(0, 19)])
/// )
/// ```
public struct ThumbClusterLayout: Sendable, Equatable {
    /// Where the switch top of the first key goes, relative to the keyboard origin. The bowl's tilt
    /// doesn't apply. For `.columns` keys, the first key is the bottom key of the first column.
    public var anchor: Placement
    public var keys: ThumbKeys

    public init(anchor: Placement, keys: ThumbKeys) {
        self.anchor = anchor
        self.keys = keys
    }

    /// The C++ dactyl thumb cluster (`isDefaultDactlyThumbCluster = true`).
    public static let dactyl = ThumbClusterLayout(anchor: classicAnchor(rotationZ: -21), keys: .classic(.dactyl))

    /// The C++ thumb cluster closer to the dactyl manuform (`isDefaultDactlyThumbCluster = false`).
    public static let manuform = ThumbClusterLayout(anchor: classicAnchor(rotationZ: -33), keys: .classic(.manuform))

    /// Where the C++ code puts the first thumb key. It is 6 mm further from the bowl than in the
    /// original dactyl (along x and y because of the rotation), and z is 10 mm lower than 42.83
    /// because the key cap offset isn't added. The C++ variable names don't match the axes:
    /// `anchorThumbRotateX` is the z rotation, `anchorThumbRotateY` x and `anchorThumbRotateZ` y.
    public static func classicAnchor(rotationZ: Double) -> Placement {
        Placement(x: 60 + 6, y: -9.18 - 6, z: 32.83, rotationX: 12, rotationY: -4.5, rotationZ: rotationZ)
    }

    /// What keeps the generator from building a case with this thumb cluster; empty when nothing does.
    public var problems: [String] {
        guard case .columns(let columns, let padding) = keys else {
            return []
        }
        var problems: [String] = []
        func problem(_ text: String) {
            problems.append("thumb cluster: " + text)
        }

        // Keys closer than this would share switch plate.
        let keySize = 2 * KeyDimensions.switchHorizontalOffset
        if columns.isEmpty {
            problem("needs at least one column")
        }
        for (index, column) in columns.enumerated() {
            let label = "column \(index + 1)"
            if column.keys.isEmpty {
                problem("\(label) has no keys")
            }
            for (lower, upper) in zip(column.keys, column.keys.dropFirst()) where !(upper - lower >= keySize) {
                problem("\(label) has keys at \(format(lower)) and \(format(upper)); keys go bottom to top, at least \(format(keySize)) mm apart")
            }
            guard index > 0 else {
                continue
            }
            if !(column.spacing >= keySize) {
                problem("\(label) must be at least \(format(keySize)) mm from the column before it")
            }
            let previous = columns[index - 1]
            if let low = column.keys.first, let high = column.keys.last,
                let previousLow = previous.keys.first, let previousHigh = previous.keys.last,
                !(low - keySize < previousHigh && previousLow < high + keySize)
            {
                problem("\(label) has no keys beside the keys of column \(index), so the plate can't join them")
            }
        }
        for text in padding.problems {
            problem(text)
        }
        return problems
    }

    private func format(_ value: Double) -> String {
        value == value.rounded() && abs(value) < 1e9 ? String(Int(value)) : "\(value)"
    }
}

/// How the thumb keys are arranged.
public enum ThumbKeys: Sendable, Equatable {
    /// One of the C++ thumb clusters, with its hand made plate, walls and bridge to the bowl.
    case classic(ClassicThumbCluster)
    /// Columns of keys, left to right. The plate, the walls, the screws and the bridge to the bowl
    /// are worked out from where the keys are. `padding` is extra plate around the cluster.
    case columns([ThumbColumn], padding: Padding = Padding(top: 3, bottom: 3, left: 1, right: 3))
}

/// The thumb clusters of the C++ program.
public enum ClassicThumbCluster: String, Sendable, Equatable, CaseIterable {
    /// Two keys in a row, then a column of three keys and one more key above the second key.
    case dactyl
    /// Two keys in a row with a third key below and to the right, and a row of three keys above,
    /// each lower than the one to its left.
    case manuform
}

/// A column of thumb keys.
public struct ThumbColumn: Sendable, Equatable {
    /// The key centers along the column in millimeters, bottom to top. 0 is level with the anchor.
    /// Keys 19 mm apart touch; 28.5 mm leaves half a key of plate between them.
    public var keys: [Double]
    /// How far right of the column before it this column is, in millimeters. The first column is at
    /// the anchor and ignores it.
    public var spacing: Double

    public init(_ keys: Double..., spacing: Double = 19) {
        self.init(keys: keys, spacing: spacing)
    }

    public init(keys: [Double], spacing: Double = 19) {
        self.keys = keys
        self.spacing = spacing
    }
}
