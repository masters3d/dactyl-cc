import ScadKit

/// A generated model, written to `<name>.scad`.
public struct Artifact: Sendable {
    public let name: String
    public let shape: Shape

    public init(name: String, shape: Shape) {
        self.name = name
        self.shape = shape
    }

    public var fileName: String {
        name + ".scad"
    }
}

/// Everything a generator run produces: the artifacts in write order and the text the C++ program
/// prints to stdout.
public struct DactylOutput: Sendable {
    public var artifacts: [Artifact]
    public var log: String

    public init(artifacts: [Artifact], log: String) {
        self.artifacts = artifacts
        self.log = log
    }

    public func artifact(named name: String) -> Artifact? {
        artifacts.first { $0.name == name }
    }
}

/// Names of the generated files (without the `.scad` extension), as written by the C++ code.
public enum ArtifactName {
    public static let testKeys = "validate_00_test_keys"

    public static let bowlKeysOnly = "validate_01_BowlKeysOnly"
    public static let bowlKeysAndGrid = "validate_02_BowlKeysAndGrid"
    public static let bowlAndPadding = "validate_03_BowlAndPadding"
    public static let thumbClusterOnlyKeys = "validate_thumbcluster_01_only_keys"
    public static let thumbClusterTopConnectors = "validate_thumbcluster_02_top_connectors"
    public static let thumbCluster = "validate_04_thumbcluster"
    public static let thumbPreview = "validate_05_substrack_thumb_preview"
    public static let bowlAndWalls = "validate_06_BowlAndWalls"
    public static let keebAndPlateScrews = "validate_07_KeebAndPlateScrews"

    public static let productLeft = "product_left"
    public static let productRight = "product_right"
    public static let productLeftBottom = "product_left_bottom"
    public static let productRightBottom = "product_right_bottom"

    /// The intermediate `validate_*` files in the order they are written.
    public static let intermediates = [
        bowlKeysOnly,
        bowlKeysAndGrid,
        bowlAndPadding,
        thumbClusterOnlyKeys,
        thumbClusterTopConnectors,
        thumbCluster,
        thumbPreview,
        bowlAndWalls,
        keebAndPlateScrews,
    ]

    public static let products = [productLeft, productRight, productLeftBottom, productRightBottom]

    /// The artifacts a run with `options` writes, in order.
    public static func all(for options: DactylOptions) -> [String] {
        if options.writeTestKeys {
            return [testKeys]
        }
        return (options.createIntermediateArtifacts ? intermediates : []) + products
    }
}
