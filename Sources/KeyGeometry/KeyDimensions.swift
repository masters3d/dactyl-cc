/// Switch and key cap dimensions in mm (the constants at the top of the C++ `key.h`).
public enum KeyDimensions {
    public static let switchWidth: Double = 14.4
    public static let switchThickness: Double = 4
    public static let wallWidth: Double = 2

    public static let dsaHeight: Double = 8
    public static let saHeight: Double = 12.5
    /// Height of the taller side of an SA edge key. The short side has `saHeight`.
    public static let saEdgeHeight: Double = 13.7
    public static let dsaTopSize: Double = 13.2
    public static let dsaBottomSize: Double = 18.4
    /// The size half way up the key, used to generate the cap shape.
    public static let dsaHalfSize: Double = 16.2
    public static let saHalfSize: Double = 17.2

    public static let saTallHeight: Double = 14
    public static let saTallEdgeHeight: Double = 16.5

    public static let switchHorizontalOffset: Double = switchWidth / 2 + wallWidth

    /// Distance between the top of the switch plate and the tip of the switch stem.
    public static let switchTipOffset: Double = 10

    public static let dsaSwitchZOffset: Double = dsaHeight + 6.4
    public static let saSwitchZOffset: Double = saHeight + 6.4
}

public enum CornerLocation: Sendable, Equatable {
    case topLeft
    case topRight
    case bottomRight
    case bottomLeft
}

public enum KeyType: Sendable, Equatable {
    case dsa
    /// Row 3.
    case sa
    /// Row 2.
    case saEdge
    /// Row 1.
    case saTallEdge
}

/// Which side of an SA edge key cap gets the raised edge.
public enum SaEdgeType: Sendable, Equatable {
    case left
    case right
    case top
    case bottom
}
