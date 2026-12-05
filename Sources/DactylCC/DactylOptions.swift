/// Build switches, mirroring the `constexpr` flags at the top of the C++ `dactyl.cc`.
public struct DactylOptions: Sendable, Equatable {
    public enum ThumbCluster: String, Sendable, Equatable, CaseIterable {
        /// The original dactyl thumb cluster (`isDefaultDactlyThumbCluster = true`).
        case dactyl
        /// A layout closer to the dactyl manuform (`isDefaultDactlyThumbCluster = false`).
        case manuform
    }

    /// Only write `validate_00_test_keys.scad` with a few keys (C++ `kWriteTestKeys`).
    public var writeTestKeys: Bool
    /// Add the key caps to the output for testing (C++ `kAddCaps`).
    public var addCaps: Bool
    public var thumbCluster: ThumbCluster
    /// Write the `validate_*` files for every step of the way (C++ `kCreateIntermediateArtifacts`).
    public var createIntermediateArtifacts: Bool

    public init(
        writeTestKeys: Bool = false,
        addCaps: Bool = false,
        thumbCluster: ThumbCluster = .dactyl,
        createIntermediateArtifacts: Bool = true
    ) {
        self.writeTestKeys = writeTestKeys
        self.addCaps = addCaps
        self.thumbCluster = thumbCluster
        self.createIntermediateArtifacts = createIntermediateArtifacts
    }
}
