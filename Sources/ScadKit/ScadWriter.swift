/// Renders shapes to OpenSCAD source, byte-for-byte identical to the C++ `scad::Shape::WriteToFile`.
///
/// Blocks are written as `header {` / children indented by two spaces / `}`, leaves as a single line,
/// and every number goes through the same printf conversions as the C++ code.
public struct ScadWriter {
    public static let indentWidth = 2

    public private(set) var bytes: [UInt8] = []

    public init(reservingCapacity capacity: Int = 0) {
        bytes.reserveCapacity(capacity)
    }

    public var string: String {
        String(decoding: bytes, as: UTF8.self)
    }

    public mutating func write(_ shape: Shape, indentLevel: Int = 0) {
        switch shape {
        case .empty:
            return
        case .primitive(let primitive):
            indent(indentLevel)
            write(primitive)
            text("\n")
        case .operation(let operation, let children):
            indent(indentLevel)
            writeHeader(operation)
            text(" {\n")
            for child in children {
                write(child, indentLevel: indentLevel + 1)
            }
            indent(indentLevel)
            text("}\n")
        case .comment(let comment, let shape):
            indent(indentLevel)
            text("/* ")
            text(comment)
            text(" */\n")
            write(shape, indentLevel: indentLevel)
        }
    }

    // MARK: - Statements

    private mutating func writeHeader(_ operation: Shape.Operation) {
        switch operation {
        case let .translate(x, y, z):
            text("translate (")
            vector(x, y, z)
            text(")")
        case let .mirror(x, y, z):
            text("mirror (")
            vector(x, y, z)
            text(")")
        case let .rotate(x, y, z):
            text("rotate (")
            vector(x, y, z)
            text(")")
        case let .rotateAroundAxis(degrees, x, y, z):
            text("rotate (a = ")
            fixed(degrees)
            text(", v = ")
            vector(x, y, z)
            text(")")
        case let .linearExtrude(params):
            text("linear_extrude (height = ")
            fixed(params.height)
            text(", center = ")
            bool(params.center)
            text(", convexity = ")
            fixed(params.convexity)
            text(", twist = ")
            fixed(params.twist)
            text(", slices = ")
            integer(params.slices)
            text(", scale = ")
            fixed(params.scale)
            text(")")
        case let .color(r, g, b, a):
            text("color (c = [")
            fixed(r)
            text(", ")
            fixed(g)
            text(", ")
            fixed(b)
            text(", ")
            fixed(a)
            text("])")
        case let .namedColor(name, alpha):
            text("color (\"")
            text(name)
            text("\", ")
            fixed(alpha, precision: 6)  // The C++ code uses "%f" here.
            text(")")
        case let .alpha(a):
            text("color (alpha = ")
            fixed(a)
            text(")")
        case let .scale(x, y, z):
            text("scale (")
            vector(x, y, z)
            text(")")
        case let .offsetRadius(r, chamfer):
            text("offset (r = ")
            fixed(r)
            text(", chamfer = ")
            bool(chamfer)
            text(")")
        case let .offsetDelta(delta, chamfer):
            text("offset (delta = ")
            fixed(delta)
            text(", chamfer = ")
            bool(chamfer)
            text(")")
        case let .projection(cut):
            text("projection (cut = ")
            bool(cut)
            text(")")
        case .hull:
            text("hull ()")
        case .union:
            text("union ()")
        case .difference:
            text("difference ()")
        case .intersection:
            text("intersection ()")
        case .minkowski:
            text("minkowski ()")
        case let .literal(header):
            text(header)
        }
    }

    private mutating func write(_ primitive: Shape.Primitive) {
        switch primitive {
        case let .cube(params):
            text("cube (size = [ ")
            fixed(params.x)
            text(", ")
            fixed(params.y)
            text(", ")
            fixed(params.z)
            text("], center = ")
            bool(params.center)
            text(");")
        case let .square(params):
            text("square (size = [")
            fixed(params.x)
            text(", ")
            fixed(params.y)
            text("], center = ")
            bool(params.center)
            text(");")
        case let .sphere(params):
            text("sphere (r = ")
            fixed(params.r)
            resolution(fs: params.fs, fn: params.fn, fa: params.fa)
            text(");")
        case let .circle(params):
            text("circle (r = ")
            fixed(params.r)
            resolution(fs: params.fs, fn: params.fn, fa: params.fa)
            text(");")
        case let .cylinder(params):
            text("cylinder(h = ")
            fixed(params.h)
            text(", r1 = ")
            fixed(params.r1)
            text(", r2 = ")
            fixed(params.r2)
            text(", center = ")
            bool(params.center)
            if let fn = params.fn {
                text(", $fn = ")
                fixed(fn)
            }
            text(");")
        case let .polygon(points):
            text("polygon (points = [")
            for (index, point) in points.enumerated() {
                if index != 0 {
                    text(",")
                }
                text("[")
                fixed(point.x)
                text(", ")
                fixed(point.y)
                text("]")
            }
            text("]);")
        case let .polyhedron(points, faces, convexity):
            text("polyhedron (points = [")
            for (index, point) in points.enumerated() {
                if index != 0 {
                    text(",")
                }
                text("[")
                fixed(point.x)
                text(", ")
                fixed(point.y)
                text(", ")
                fixed(point.z)
                text("]")
            }
            text("], faces = [")
            for (index, face) in faces.enumerated() {
                if index != 0 {
                    text(",")
                }
                text("[")
                for (vertexIndex, vertex) in face.enumerated() {
                    if vertexIndex != 0 {
                        text(",")
                    }
                    integer(vertex)
                }
                text("]")
            }
            text("], convexity = ")
            integer(convexity)
            text(");")
        case let .importFile(fileName, convexity):
            text("import (file = \"")
            text(fileName)
            if convexity > 0 {
                text("\", convexity = ")
                integer(convexity)
                text(");")
            } else {
                text("\");")
            }
        case let .literal(statement):
            text(statement)
        }
    }

    private mutating func resolution(fs: Double?, fn: Double?, fa: Double?) {
        if let fs {
            text(", $fs = ")
            fixed(fs)
        }
        if let fn {
            text(", $fn = ")
            fixed(fn)
        }
        if let fa {
            text(", $fa = ")
            fixed(fa)
        }
    }

    // MARK: - Tokens

    private mutating func indent(_ level: Int) {
        let count = level * Self.indentWidth
        if count > 0 {
            bytes.append(contentsOf: repeatElement(UInt8(ascii: " "), count: count))
        }
    }

    private mutating func text(_ string: String) {
        bytes.append(contentsOf: string.utf8)
    }

    private mutating func fixed(_ value: Double, precision: Int = 3) {
        CFormat.appendFixed(value, precision: precision, to: &bytes)
    }

    private mutating func integer(_ value: Int) {
        CFormat.appendDecimal(value, to: &bytes)
    }

    private mutating func bool(_ value: Bool) {
        text(value ? "true" : "false")
    }

    private mutating func vector(_ x: Double, _ y: Double, _ z: Double) {
        text("[")
        fixed(x)
        text(", ")
        fixed(y)
        text(", ")
        fixed(z)
        text("]")
    }
}

extension Shape {
    /// The OpenSCAD source for this shape as UTF-8 bytes (what the C++ code writes to a file).
    public func scadBytes() -> [UInt8] {
        var writer = ScadWriter()
        writer.write(self)
        return writer.bytes
    }

    /// The OpenSCAD source for this shape.
    public func scadString() -> String {
        var writer = ScadWriter()
        writer.write(self)
        return writer.string
    }
}
