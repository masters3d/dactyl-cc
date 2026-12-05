import ScadKit

/// A rotation followed by a translation (the C++ `scad::Transform`).
///
/// Rotations are in degrees and applied in z, x, y order, then the translation is added.
public struct Transform: Sendable, Equatable {
    public var x: Double
    public var y: Double
    public var z: Double

    public var rx: Double
    public var ry: Double
    public var rz: Double

    public init(x: Double = 0, y: Double = 0, z: Double = 0, rx: Double = 0, ry: Double = 0, rz: Double = 0) {
        self.x = x
        self.y = y
        self.z = z
        self.rx = rx
        self.ry = ry
        self.rz = rz
    }

    /// A translation (`Transform{x, y, z}` in C++).
    public init(_ x: Double, _ y: Double, _ z: Double) {
        self.init(x: x, y: y, z: z)
    }

    public init(_ translation: Vec3) {
        self.init(x: Double(translation.x), y: Double(translation.y), z: Double(translation.z))
    }

    public static func translation(_ x: Double, _ y: Double, _ z: Double) -> Transform {
        Transform(x: x, y: y, z: z)
    }

    public static func rotation(_ rx: Double, _ ry: Double, _ rz: Double) -> Transform {
        Transform(rx: rx, ry: ry, rz: rz)
    }

    public var translation: Vec3 {
        Vec3(Float(x), Float(y), Float(z))
    }

    /// Wraps `shape` in the OpenSCAD rotate/translate blocks; identity components are skipped.
    public func apply(_ shape: Shape) -> Shape {
        var result = shape
        if rz != 0 {
            result = result.rotateZ(rz)
        }
        if rx != 0 {
            result = result.rotateX(rx)
        }
        if ry != 0 {
            result = result.rotateY(ry)
        }
        if x != 0 || y != 0 || z != 0 {
            result = result.translate(x, y, z)
        }
        return result
    }

    /// Transforms a point with glm float math, exactly like `Transform::Apply(const glm::vec3&)`.
    public func apply(_ point: Vec3) -> Vec3 {
        var matrix = GLM.translate(.identity, translation)
        matrix = GLM.rotate(matrix, GLM.radians(Float(ry)), Vec3(0, 1, 0))
        matrix = GLM.rotate(matrix, GLM.radians(Float(rx)), Vec3(1, 0, 0))
        matrix = GLM.rotate(matrix, GLM.radians(Float(rz)), Vec3(0, 0, 1))
        let transformed = matrix * Vec4(point.x, point.y, point.z, 1)
        return Vec3(transformed.x, transformed.y, transformed.z)
    }

    /// The line printed by `Transform::description()`.
    public var descriptionLine: String {
        var line = "x:" + CFormat.fixed(x) + ", y:" + CFormat.fixed(y) + ", z:" + CFormat.fixed(z)
        line += ", rx:" + CFormat.fixed(rx) + ", ry:" + CFormat.fixed(ry) + ", rz:" + CFormat.fixed(rz)
        return line + " \n"
    }
}

/// An ordered list of transforms applied first to last (the C++ `scad::TransformList`).
///
/// If a shape has been placed by a list and you want to rotate it in place, the new transform must
/// be applied first, so use one of the "front" methods.
///
/// The chainable builders (`translate`, `rotateX`, ...) return a new list and take `Float`
/// arguments because the C++ methods take `float`: their arguments are rounded to single precision
/// before being stored, which affects the generated coordinates.
public struct TransformList: Sendable, Equatable {
    public var transforms: [Transform]

    public init(_ transforms: [Transform] = []) {
        self.transforms = transforms
    }

    public var isEmpty: Bool {
        transforms.isEmpty
    }

    /// The first transform. Writing to it on an empty list adds one (C++ `mutable_front()`).
    public var front: Transform {
        get { transforms.first ?? Transform() }
        set {
            if transforms.isEmpty {
                transforms.append(newValue)
            } else {
                transforms[0] = newValue
            }
        }
    }

    public func apply(_ shape: Shape) -> Shape {
        var result = shape
        for transform in transforms {
            result = transform.apply(result)
        }
        return result
    }

    public func apply(_ point: Vec3) -> Vec3 {
        var result = point
        for transform in transforms {
            result = transform.apply(result)
        }
        return result
    }

    // MARK: Mutating (C++ AddTransform, AddTransformFront, Append, AppendFront)

    public mutating func add(_ transform: Transform = Transform()) {
        transforms.append(transform)
    }

    public mutating func addFront(_ transform: Transform = Transform()) {
        transforms.insert(transform, at: 0)
    }

    public mutating func append(_ other: TransformList) {
        transforms.append(contentsOf: other.transforms)
    }

    public mutating func appendFront(_ other: TransformList) {
        transforms.insert(contentsOf: other.transforms, at: 0)
    }

    // MARK: Chainable builders

    public func adding(_ transform: Transform) -> TransformList {
        var copy = self
        copy.add(transform)
        return copy
    }

    public func addingFront(_ transform: Transform) -> TransformList {
        var copy = self
        copy.addFront(transform)
        return copy
    }

    public func appending(_ other: TransformList) -> TransformList {
        var copy = self
        copy.append(other)
        return copy
    }

    public func appendingFront(_ other: TransformList) -> TransformList {
        var copy = self
        copy.appendFront(other)
        return copy
    }

    public func translate(_ x: Float, _ y: Float, _ z: Float) -> TransformList {
        adding(Transform(Double(x), Double(y), Double(z)))
    }

    public func translate(_ v: Vec3) -> TransformList {
        translate(v.x, v.y, v.z)
    }

    public func translateX(_ x: Float) -> TransformList {
        translate(x, 0, 0)
    }

    public func translateY(_ y: Float) -> TransformList {
        translate(0, y, 0)
    }

    public func translateZ(_ z: Float) -> TransformList {
        translate(0, 0, z)
    }

    public func rotateX(_ degrees: Float) -> TransformList {
        adding(Transform(rx: Double(degrees)))
    }

    public func rotateY(_ degrees: Float) -> TransformList {
        adding(Transform(ry: Double(degrees)))
    }

    public func rotateZ(_ degrees: Float) -> TransformList {
        adding(Transform(rz: Double(degrees)))
    }

    public func rotateFront(_ rx: Float, _ ry: Float, _ rz: Float) -> TransformList {
        addingFront(.rotation(Double(rx), Double(ry), Double(rz)))
    }

    public func translateFront(_ x: Float, _ y: Float, _ z: Float) -> TransformList {
        addingFront(Transform(Double(x), Double(y), Double(z)))
    }

    /// The lines printed by `TransformList::description()`.
    public var descriptionLines: String {
        transforms.map(\.descriptionLine).joined()
    }
}
