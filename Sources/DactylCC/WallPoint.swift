import KeyGeometry

/// A point on the outline of the case where a wall segment is extruded down to the ground.
public struct WallPoint {
    public enum Direction: Sendable, Equatable {
        case up
        case down
        case left
        case right
    }

    public var transforms: TransformList
    public var outDirection: Direction
    // Single precision like the C++ struct; widened with double arithmetic when the wall is built.
    public var extraDistance: Float
    public var extraWidth: Float
    /// Used to splice the bowl and thumb cluster walls together.
    public var uniqueID: String

    public init(
        _ transforms: TransformList,
        _ outDirection: Direction,
        extraDistance: Float = 0,
        extraWidth: Float = 0,
        uniqueID: String = ""
    ) {
        self.transforms = transforms
        self.outDirection = outDirection
        self.extraDistance = extraDistance
        self.extraWidth = extraWidth
        self.uniqueID = uniqueID
    }
}
