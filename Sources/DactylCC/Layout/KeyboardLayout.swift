import KeyGeometry

/// Everything that decides where the keys go: the bowl, the thumb cluster, and where the keyboard
/// sits.
///
/// ```swift
/// var layout = KeyboardLayout.classic
/// layout.bowl[column: "pinky"].height = .level(with: "ring")
/// layout.thumbCluster = ThumbClusterLayout.preset(named: "five-keys")!
/// print(layout.geometryProblems())  // [] when the case can be built
/// let output = DactylGenerator(options: DactylOptions(layout: layout)).generate()
/// ```
public struct KeyboardLayout: Sendable, Equatable {
    /// The bowl's anchor column and the thumb cluster are placed relative to this.
    public var origin: Placement
    public var bowl: BowlLayout
    public var thumbCluster: ThumbClusterLayout

    public init(
        origin: Placement = KeyboardLayout.classicOrigin,
        bowl: BowlLayout = .classic,
        thumbCluster: ThumbClusterLayout = .dactyl
    ) {
        self.origin = origin
        self.bowl = bowl
        self.thumbCluster = thumbCluster
    }

    /// The C++ dactyl-cc keyboard. The generator writes the same files as the C++ program for it, and
    /// for it with the `.manuform` thumb cluster.
    public static let classic = KeyboardLayout()

    /// The C++ origin. The starting height depends on the bowl's tilt (the anchor column's
    /// `rotationY`); the C++ code raises it 3 mm for -15 degrees.
    public static let classicOrigin = Placement(x: -20, y: -40, z: 3 + 3)

    /// What keeps the generator from building this layout; empty when nothing does.
    public var problems: [String] {
        bowl.problems + thumbCluster.problems
    }

    /// `problems`, or when there are none, problems with the case the generator would build: walls
    /// that cross, keys outside the walls, thumb keys on top of bowl keys, a bridge between the bowl
    /// and the thumb cluster that runs over keys, a thumb clearance cut that takes too much off a bowl
    /// key, and switches that reach below the bottom of the case.
    public func geometryProblems() -> [String] {
        let problems = problems
        guard problems.isEmpty else {
            return problems
        }
        return KeyboardModel(layout: self, log: { _ in }).geometryProblems()
    }

    var originTransforms: TransformList {
        TransformList([origin.transform])
    }
}
