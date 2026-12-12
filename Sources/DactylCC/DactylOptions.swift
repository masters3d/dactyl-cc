/// Build switches, mirroring the `constexpr` flags at the top of the C++ `dactyl.cc`, and the layout
/// of the keys.
public struct DactylOptions: Sendable, Equatable {
    /// Only write `validate_00_test_keys.scad` with a few keys (C++ `kWriteTestKeys`).
    public var writeTestKeys: Bool
    /// Add the key caps to the output for testing (C++ `kAddCaps`).
    public var addCaps: Bool
    /// Where the keys go. With the classic bowl and the `.dactyl` or `.manuform` thumb cluster, the
    /// generator writes the same files as the C++ program.
    public var layout: KeyboardLayout
    /// Write the `validate_*` files for every step of the way (C++ `kCreateIntermediateArtifacts`).
    public var createIntermediateArtifacts: Bool

    public init(
        writeTestKeys: Bool = false,
        addCaps: Bool = false,
        bowl: BowlLayout = .classic,
        thumbCluster: ThumbClusterLayout = .dactyl,
        createIntermediateArtifacts: Bool = true
    ) {
        self.init(
            layout: KeyboardLayout(bowl: bowl, thumbCluster: thumbCluster),
            writeTestKeys: writeTestKeys,
            addCaps: addCaps,
            createIntermediateArtifacts: createIntermediateArtifacts
        )
    }

    public init(
        layout: KeyboardLayout,
        writeTestKeys: Bool = false,
        addCaps: Bool = false,
        createIntermediateArtifacts: Bool = true
    ) {
        self.writeTestKeys = writeTestKeys
        self.addCaps = addCaps
        self.layout = layout
        self.createIntermediateArtifacts = createIntermediateArtifacts
    }

    public var bowl: BowlLayout {
        get { layout.bowl }
        set { layout.bowl = newValue }
    }

    /// The thumb cluster: `.dactyl` (the C++ `isDefaultDactlyThumbCluster = true`), `.manuform`, or
    /// one of `ThumbClusterLayout.presets`.
    public var thumbCluster: ThumbClusterLayout {
        get { layout.thumbCluster }
        set { layout.thumbCluster = newValue }
    }
}
