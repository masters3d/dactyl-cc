#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

// MARK: - Primitives (mirrors the free functions in scad.h)

public func cube(_ params: CubeParams) -> Shape {
    .primitive(.cube(params))
}

public func cube(_ x: Double, _ y: Double, _ z: Double, center: Bool = true) -> Shape {
    cube(CubeParams(x: x, y: y, z: z, center: center))
}

public func cube(_ size: Double, center: Bool = true) -> Shape {
    cube(size, size, size, center: center)
}

public func square(_ params: SquareParams) -> Shape {
    .primitive(.square(params))
}

public func square(_ x: Double, _ y: Double, center: Bool = true) -> Shape {
    square(SquareParams(x: x, y: y, center: center))
}

public func square(_ size: Double, center: Bool = true) -> Shape {
    square(size, size, center: center)
}

public func sphere(_ params: SphereParams) -> Shape {
    .primitive(.sphere(params))
}

public func sphere(_ radius: Double, fn: Double? = nil) -> Shape {
    sphere(SphereParams(r: radius, fn: fn))
}

public func circle(_ params: CircleParams) -> Shape {
    .primitive(.circle(params))
}

public func circle(_ radius: Double, fn: Double? = nil) -> Shape {
    circle(CircleParams(r: radius, fn: fn))
}

public func cylinder(_ params: CylinderParams) -> Shape {
    .primitive(.cylinder(params))
}

/// A centered cylinder with `r1 == r2 == radius`.
public func cylinder(_ height: Double, _ radius: Double, fn: Double? = nil) -> Shape {
    cylinder(CylinderParams(h: height, r1: radius, r2: radius, fn: fn))
}

public func polygon(_ points: [Point2d]) -> Shape {
    .primitive(.polygon(points))
}

public func regularPolygon(_ n: Int, _ radius: Double) -> Shape {
    var points: [Point2d] = []
    for i in 0..<max(n, 0) {
        let step = (2.0 * Double.pi) / Double(n)
        points.append(Point2d(radius * sin(step * Double(i)), radius * cos(step * Double(i))))
    }
    return polygon(points)
}

public func polyhedron(_ points: [Point3d], faces: [[Int]], convexity: Int = 1) -> Shape {
    .primitive(.polyhedron(points: points, faces: faces, convexity: convexity))
}

public func importFile(_ fileName: String, convexity: Int = -1) -> Shape {
    .primitive(.importFile(fileName, convexity: convexity))
}

public func literal(_ statement: String) -> Shape {
    .primitive(.literal(statement))
}

// MARK: - Combinators

public func hull(_ shapes: Shape...) -> Shape {
    hullAll(shapes)
}

public func hullAll(_ shapes: [Shape]) -> Shape {
    .operation(.hull, children: shapes)
}

public func union(_ shapes: Shape...) -> Shape {
    unionAll(shapes)
}

public func unionAll(_ shapes: [Shape]) -> Shape {
    .operation(.union, children: shapes)
}

public func difference(_ shapes: Shape...) -> Shape {
    differenceAll(shapes)
}

public func differenceAll(_ shapes: [Shape]) -> Shape {
    .operation(.difference, children: shapes)
}

public func intersection(_ shapes: Shape...) -> Shape {
    intersectionAll(shapes)
}

public func intersectionAll(_ shapes: [Shape]) -> Shape {
    .operation(.intersection, children: shapes)
}

public func minkowski(_ first: Shape, _ second: Shape) -> Shape {
    .operation(.minkowski, children: [first, second])
}

// MARK: - Modifiers (mirrors the scad::Shape member functions)

extension Shape {
    /// Wraps this shape in `operation`.
    public func applying(_ operation: Operation) -> Shape {
        .operation(operation, children: [self])
    }

    public func translate(_ x: Double, _ y: Double, _ z: Double) -> Shape {
        applying(.translate(x: x, y: y, z: z))
    }

    public func translateX(_ x: Double) -> Shape {
        translate(x, 0, 0)
    }

    public func translateY(_ y: Double) -> Shape {
        translate(0, y, 0)
    }

    public func translateZ(_ z: Double) -> Shape {
        translate(0, 0, z)
    }

    public func mirror(_ x: Double, _ y: Double, _ z: Double) -> Shape {
        applying(.mirror(x: x, y: y, z: z))
    }

    public func mirrorX() -> Shape {
        mirror(1, 0, 0)
    }

    public func mirrorY() -> Shape {
        mirror(0, 1, 0)
    }

    /// `rotate ([rx, ry, rz])`.
    public func rotate(_ rx: Double, _ ry: Double, _ rz: Double) -> Shape {
        applying(.rotate(x: rx, y: ry, z: rz))
    }

    /// `rotate (a = degrees, v = [x, y, z])`.
    public func rotate(degrees: Double, axis x: Double, _ y: Double, _ z: Double) -> Shape {
        applying(.rotateAroundAxis(degrees: degrees, x: x, y: y, z: z))
    }

    public func rotateX(_ degrees: Double) -> Shape {
        rotate(degrees: degrees, axis: 1, 0, 0)
    }

    public func rotateY(_ degrees: Double) -> Shape {
        rotate(degrees: degrees, axis: 0, 1, 0)
    }

    public func rotateZ(_ degrees: Double) -> Shape {
        rotate(degrees: degrees, axis: 0, 0, 1)
    }

    public func linearExtrude(_ params: LinearExtrudeParams) -> Shape {
        applying(.linearExtrude(params))
    }

    public func linearExtrude(height: Double) -> Shape {
        linearExtrude(LinearExtrudeParams(height: height))
    }

    public func color(r: Double, g: Double, b: Double, a: Double = 1) -> Shape {
        applying(.color(r: r, g: g, b: b, a: a))
    }

    public func color(_ name: String, alpha: Double = 1) -> Shape {
        applying(.namedColor(name, alpha: alpha))
    }

    public func alpha(_ a: Double) -> Shape {
        applying(.alpha(a))
    }

    public func scale(_ x: Double, _ y: Double, _ z: Double) -> Shape {
        applying(.scale(x: x, y: y, z: z))
    }

    public func scale(_ s: Double) -> Shape {
        scale(s, s, s)
    }

    public func offset(radius: Double, chamfer: Bool = false) -> Shape {
        applying(.offsetRadius(radius, chamfer: chamfer))
    }

    public func offset(delta: Double, chamfer: Bool = false) -> Shape {
        applying(.offsetDelta(delta, chamfer: chamfer))
    }

    public func projection(cut: Bool = false) -> Shape {
        applying(.projection(cut: cut))
    }

    public func comment(_ text: String) -> Shape {
        .comment(text, self)
    }

    /// `difference () { self; other }`
    public func subtract(_ other: Shape) -> Shape {
        difference(self, other)
    }

    /// `union () { self; other }`
    public func add(_ other: Shape) -> Shape {
        union(self, other)
    }

    public static func + (lhs: Shape, rhs: Shape) -> Shape {
        lhs.add(rhs)
    }

    public static func - (lhs: Shape, rhs: Shape) -> Shape {
        lhs.subtract(rhs)
    }

    public static func += (lhs: inout Shape, rhs: Shape) {
        lhs = lhs.add(rhs)
    }

    public static func -= (lhs: inout Shape, rhs: Shape) {
        lhs = lhs.subtract(rhs)
    }
}
