#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// A `glm::vec3` (single precision).
public struct Vec3: Sendable, Equatable {
    public var x: Float
    public var y: Float
    public var z: Float

    public init(_ x: Float, _ y: Float, _ z: Float) {
        self.x = x
        self.y = y
        self.z = z
    }

    /// The C++ `scad::kOrigin`.
    public static let zero = Vec3(0, 0, 0)

    public static func + (lhs: Vec3, rhs: Vec3) -> Vec3 {
        Vec3(lhs.x + rhs.x, lhs.y + rhs.y, lhs.z + rhs.z)
    }

    public static func - (lhs: Vec3, rhs: Vec3) -> Vec3 {
        Vec3(lhs.x - rhs.x, lhs.y - rhs.y, lhs.z - rhs.z)
    }

    public static func * (scalar: Float, vector: Vec3) -> Vec3 {
        Vec3(scalar * vector.x, scalar * vector.y, scalar * vector.z)
    }

    public static func * (vector: Vec3, scalar: Float) -> Vec3 {
        Vec3(vector.x * scalar, vector.y * scalar, vector.z * scalar)
    }
}

/// A `glm::vec4` (single precision).
public struct Vec4: Sendable, Equatable {
    public var x: Float
    public var y: Float
    public var z: Float
    public var w: Float

    public init(_ x: Float, _ y: Float, _ z: Float, _ w: Float) {
        self.x = x
        self.y = y
        self.z = z
        self.w = w
    }

    public static func + (lhs: Vec4, rhs: Vec4) -> Vec4 {
        Vec4(lhs.x + rhs.x, lhs.y + rhs.y, lhs.z + rhs.z, lhs.w + rhs.w)
    }

    public static func * (vector: Vec4, scalar: Float) -> Vec4 {
        Vec4(vector.x * scalar, vector.y * scalar, vector.z * scalar, vector.w * scalar)
    }
}

/// A column-major `glm::mat4` (single precision).
public struct Mat4: Sendable, Equatable {
    public var c0: Vec4
    public var c1: Vec4
    public var c2: Vec4
    public var c3: Vec4

    public init(_ c0: Vec4, _ c1: Vec4, _ c2: Vec4, _ c3: Vec4) {
        self.c0 = c0
        self.c1 = c1
        self.c2 = c2
        self.c3 = c3
    }

    public static let identity = Mat4(
        Vec4(1, 0, 0, 0),
        Vec4(0, 1, 0, 0),
        Vec4(0, 0, 1, 0),
        Vec4(0, 0, 0, 1)
    )

    public static func * (m: Mat4, v: Vec4) -> Vec4 {
        let add0 = m.c0 * v.x + m.c1 * v.y
        let add1 = m.c2 * v.z + m.c3 * v.w
        return add0 + add1
    }
}

/// The subset of glm 0.9.9 used by the generator, reproduced operation by operation so that every
/// intermediate float rounds exactly like the C++ build (no fused multiply-add, same association).
public enum GLM {
    /// `static_cast<float>(0.01745329251994329576923690768489)`.
    public static let degreesToRadians = Float(bitPattern: 0x3C8E_FA35)

    public static func radians(_ degrees: Float) -> Float {
        degrees * degreesToRadians
    }

    // Opaque to the optimizer so results always come from the platform libm, like the C++ build.
    @inline(never)
    public static func cos(_ x: Float) -> Float {
        cosf(x)
    }

    @inline(never)
    public static func sin(_ x: Float) -> Float {
        sinf(x)
    }

    public static func dot(_ a: Vec3, _ b: Vec3) -> Float {
        let x = a.x * b.x
        let y = a.y * b.y
        let z = a.z * b.z
        return (x + y) + z
    }

    public static func length(_ v: Vec3) -> Float {
        dot(v, v).squareRoot()
    }

    public static func inverseSqrt(_ x: Float) -> Float {
        1 / x.squareRoot()
    }

    public static func normalize(_ v: Vec3) -> Vec3 {
        v * inverseSqrt(dot(v, v))
    }

    /// `glm::translate(m, v)`.
    public static func translate(_ m: Mat4, _ v: Vec3) -> Mat4 {
        var result = m
        let sum = m.c0 * v.x + m.c1 * v.y
        result.c3 = (sum + m.c2 * v.z) + m.c3
        return result
    }

    /// `glm::rotate(m, angle, axis)` with the angle in radians.
    public static func rotate(_ m: Mat4, _ angle: Float, _ v: Vec3) -> Mat4 {
        let c = cos(angle)
        let s = sin(angle)
        let axis = normalize(v)
        let temp = (1 - c) * axis

        let r00 = c + temp.x * axis.x
        let r01 = temp.x * axis.y + s * axis.z
        let r02 = temp.x * axis.z - s * axis.y

        let r10 = temp.y * axis.x - s * axis.z
        let r11 = c + temp.y * axis.y
        let r12 = temp.y * axis.z + s * axis.x

        let r20 = temp.z * axis.x + s * axis.y
        let r21 = temp.z * axis.y - s * axis.x
        let r22 = c + temp.z * axis.z

        let column0 = (m.c0 * r00 + m.c1 * r01) + m.c2 * r02
        let column1 = (m.c0 * r10 + m.c1 * r11) + m.c2 * r12
        let column2 = (m.c0 * r20 + m.c1 * r21) + m.c2 * r22
        return Mat4(column0, column1, column2, m.c3)
    }
}
