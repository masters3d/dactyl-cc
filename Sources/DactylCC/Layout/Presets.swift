/// A layout with a name, for the command line and as a starting point.
public struct LayoutPreset<Layout: Sendable>: Sendable {
    public var name: String
    public var summary: String
    public var layout: Layout

    public init(name: String, summary: String, layout: Layout) {
        self.name = name
        self.summary = summary
        self.layout = layout
    }
}

extension BowlLayout {
    /// The bowl of the C++ dactyl-cc (`src/key_data.cc`).
    public static let classic = BowlLayout(
        columns: [
            BowlColumn("outer pinky", position: Placement(x: -20.887), radius: 70),
            // Raised 10 mm (the C++ `offsetAnchorLeft2Z`).
            BowlColumn("pinky", position: Placement(x: -20.887, y: -6.170, z: 5.358 + 10), radius: 70),
            BowlColumn("ring", position: Placement(x: -19.571, y: -0.090, z: 5.430, rotationY: 5), radius: 65),
            // The anchor. 5 mm lower to make up for raising the index finger column; without it the
            // thumb cluster cut takes off part of the index finger key. Lowering the anchor lifts the
            // whole keyboard. rotationY tilts the whole bowl; the thumb cluster only follows the
            // origin. The top row curves less than the rest of the column because of its larger
            // radius.
            BowlColumn(
                "middle",
                position: Placement(x: 26.40, y: 50.32, z: 17.87 - 5, rotationY: -15),
                radius: 55,
                rowRadius: [0: 55 + 15]
            ),
            // Raised 5 mm (the C++ `offsetAnchorRight1Z`).
            BowlColumn("index", position: Placement(x: 19.938, y: -0.950, z: 5.249 + 5, rotationY: -5), radius: 70),
            BowlColumn(
                "inner index",
                rows: 0...3,
                position: Placement(x: 20.0, y: -1.310, z: 3.305, rotationY: -4),
                radius: 65
            ),
        ],
        anchorColumn: "middle"
    )

    public static let presets: [LayoutPreset<BowlLayout>] = [
        LayoutPreset(name: "classic", summary: "The C++ dactyl-cc bowl (default).", layout: .classic),
        LayoutPreset(
            name: "level-pinky",
            summary: "The classic bowl with both pinky columns lowered to the height of the ring finger column.",
            layout: {
                var bowl = BowlLayout.classic
                bowl[column: "pinky"].height = .level(with: "ring")
                // The bowl tilts down toward the outer pinky; level it too so its switches stay above
                // the bottom of the case.
                bowl[column: "outer pinky"].height = .level(with: "pinky")
                return bowl
            }()
        ),
    ]

    public static func preset(named name: String) -> BowlLayout? {
        presets.first { $0.name == name }?.layout
    }
}

extension ThumbClusterLayout {
    public static let presets: [LayoutPreset<ThumbClusterLayout>] = [
        LayoutPreset(name: "dactyl", summary: "The C++ dactyl thumb cluster, six keys (default).", layout: .dactyl),
        LayoutPreset(name: "manuform", summary: "The C++ manuform-style thumb cluster, six keys.", layout: .manuform),
        LayoutPreset(
            name: "three-keys",
            summary: "Three keys in a row, the last one half a key lower.",
            layout: ThumbClusterLayout(
                anchor: ThumbClusterLayout.dactyl.anchor,
                keys: .columns([ThumbColumn(0), ThumbColumn(0), ThumbColumn(-9.5)])
            )
        ),
        LayoutPreset(
            name: "four-keys",
            summary: "Two columns of two keys.",
            layout: ThumbClusterLayout(
                anchor: ThumbClusterLayout.manuform.anchor,
                keys: .columns([ThumbColumn(0, 19), ThumbColumn(0, 19)])
            )
        ),
        LayoutPreset(
            name: "five-keys",
            summary: "Two columns of two keys and one key half a key lower.",
            layout: ThumbClusterLayout(
                anchor: ThumbClusterLayout.manuform.anchor,
                keys: .columns([ThumbColumn(0, 19), ThumbColumn(0, 19), ThumbColumn(-9.5)])
            )
        ),
        LayoutPreset(
            name: "six-keys",
            summary: "The manuform keys, with the plate and walls worked out from the key positions.",
            layout: ThumbClusterLayout(
                anchor: ThumbClusterLayout.manuform.anchor,
                keys: .columns([ThumbColumn(0, 28.5), ThumbColumn(0, 19), ThumbColumn(-9.5, 9.5)])
            )
        ),
    ]

    public static func preset(named name: String) -> ThumbClusterLayout? {
        presets.first { $0.name == name }?.layout
    }
}
