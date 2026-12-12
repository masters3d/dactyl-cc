import KeyGeometry

/// A position in millimeters and a rotation in degrees, relative to a parent.
///
/// The rotations are applied about z, then x, then y, followed by the translation (like `Transform`).
/// `x` points right, `y` away from the user and `z` up, before the parent's rotation.
public struct Placement: Sendable, Equatable {
    public var x: Double
    public var y: Double
    public var z: Double
    public var rotationX: Double
    public var rotationY: Double
    public var rotationZ: Double

    public init(
        x: Double = 0,
        y: Double = 0,
        z: Double = 0,
        rotationX: Double = 0,
        rotationY: Double = 0,
        rotationZ: Double = 0
    ) {
        self.x = x
        self.y = y
        self.z = z
        self.rotationX = rotationX
        self.rotationY = rotationY
        self.rotationZ = rotationZ
    }

    public var transform: Transform {
        Transform(x: x, y: y, z: z, rx: rotationX, ry: rotationY, rz: rotationZ)
    }
}

/// Extra plate around keys, in millimeters.
public struct Padding: Sendable, Equatable {
    public var top: Double
    public var bottom: Double
    public var left: Double
    public var right: Double

    public init(top: Double = 0, bottom: Double = 0, left: Double = 0, right: Double = 0) {
        self.top = top
        self.bottom = bottom
        self.left = left
        self.right = right
    }

    var problems: [String] {
        [("top", top), ("bottom", bottom), ("left", left), ("right", right)]
            .filter { !($0.1 >= 0) }
            .map { "the \($0.0) padding must not be negative" }
    }
}
