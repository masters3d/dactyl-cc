/// An immutable OpenSCAD shape tree.
///
/// Shapes are cheap to copy and share structure, exactly like the reference-counted closures of
/// the C++ `scad::Shape`. Build them with the free functions (`cube`, `hull`, `union`, ...) and the
/// modifier methods (`translate`, `rotateX`, `color`, ...), then render with `scadString()` or
/// `ScadWriter`.
public indirect enum Shape: Sendable, Equatable {
    /// Renders nothing (the C++ default-constructed `Shape`).
    case empty
    /// A leaf statement such as `cube (...);`.
    case primitive(Primitive)
    /// A block statement such as `translate (...) { children }`.
    case operation(Operation, children: [Shape])
    /// A `/* comment */` line followed by the shape at the same indentation.
    case comment(String, Shape)
}

extension Shape {
    /// Leaf statements.
    public enum Primitive: Sendable, Equatable {
        case cube(CubeParams)
        case square(SquareParams)
        case sphere(SphereParams)
        case circle(CircleParams)
        case cylinder(CylinderParams)
        case polygon([Point2d])
        case polyhedron(points: [Point3d], faces: [[Int]], convexity: Int)
        /// `import (file = ...)`. The convexity is only written when it is positive.
        case importFile(String, convexity: Int)
        /// Written verbatim (without a trailing `;`).
        case literal(String)
    }

    /// Block statements that wrap child shapes.
    public enum Operation: Sendable, Equatable {
        case translate(x: Double, y: Double, z: Double)
        case mirror(x: Double, y: Double, z: Double)
        case rotate(x: Double, y: Double, z: Double)
        case rotateAroundAxis(degrees: Double, x: Double, y: Double, z: Double)
        case linearExtrude(LinearExtrudeParams)
        case color(r: Double, g: Double, b: Double, a: Double)
        case namedColor(String, alpha: Double)
        case alpha(Double)
        case scale(x: Double, y: Double, z: Double)
        case offsetRadius(Double, chamfer: Bool)
        case offsetDelta(Double, chamfer: Bool)
        case projection(cut: Bool)
        case hull
        case union
        case difference
        case intersection
        case minkowski
        /// Header written verbatim, e.g. `"render ()"`.
        case literal(String)
    }
}

public struct CubeParams: Sendable, Equatable {
    public var x: Double
    public var y: Double
    public var z: Double
    public var center: Bool

    public init(x: Double = 1, y: Double = 1, z: Double = 1, center: Bool = true) {
        self.x = x
        self.y = y
        self.z = z
        self.center = center
    }
}

public struct SquareParams: Sendable, Equatable {
    public var x: Double
    public var y: Double
    public var center: Bool

    public init(x: Double = 1, y: Double = 1, center: Bool = true) {
        self.x = x
        self.y = y
        self.center = center
    }
}

public struct SphereParams: Sendable, Equatable {
    public var r: Double
    public var fn: Double?
    public var fa: Double?
    public var fs: Double?

    public init(r: Double = 1, fn: Double? = nil, fa: Double? = nil, fs: Double? = nil) {
        self.r = r
        self.fn = fn
        self.fa = fa
        self.fs = fs
    }
}

public struct CircleParams: Sendable, Equatable {
    public var r: Double
    public var fn: Double?
    public var fa: Double?
    public var fs: Double?

    public init(r: Double = 1, fn: Double? = nil, fa: Double? = nil, fs: Double? = nil) {
        self.r = r
        self.fn = fn
        self.fa = fa
        self.fs = fs
    }
}

public struct CylinderParams: Sendable, Equatable {
    public var h: Double
    public var r1: Double
    public var r2: Double
    public var fn: Double?
    public var center: Bool

    public init(h: Double = 1, r1: Double = 1, r2: Double = 1, fn: Double? = nil, center: Bool = true) {
        self.h = h
        self.r1 = r1
        self.r2 = r2
        self.fn = fn
        self.center = center
    }
}

public struct LinearExtrudeParams: Sendable, Equatable {
    public var height: Double
    public var twist: Double
    public var convexity: Double
    public var slices: Int
    public var scale: Double
    public var center: Bool

    public init(
        height: Double = 0,
        twist: Double = 0,
        convexity: Double = 10,
        slices: Int = 20,
        scale: Double = 1,
        center: Bool = true
    ) {
        self.height = height
        self.twist = twist
        self.convexity = convexity
        self.slices = slices
        self.scale = scale
        self.center = center
    }
}

public struct Point2d: Sendable, Equatable {
    public var x: Double
    public var y: Double

    public init(_ x: Double = 0, _ y: Double = 0) {
        self.x = x
        self.y = y
    }
}

public struct Point3d: Sendable, Equatable {
    public var x: Double
    public var y: Double
    public var z: Double

    public init(_ x: Double = 0, _ y: Double = 0, _ z: Double = 0) {
        self.x = x
        self.y = y
        self.z = z
    }
}
