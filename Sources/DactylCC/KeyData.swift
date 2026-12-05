import KeyGeometry
import ScadKit

/// Key positions and the layout/grouping of the keys (the C++ `KeyData`).
///
/// All bowl keys are positioned relative to the home row key `key_2_3`; the thumb keys are positioned
/// later by the thumb cluster step of the generator.
public final class KeyData {
    public enum RotationDirection: Sendable {
        case up
        case down
    }

    /// The direct distance between switch tops in the bowl.
    public static let bowlKeySpacing: Double = 18

    // Column radii.
    /// Pinky.
    public static let column0Radius: Double = 70
    public static let column1Radius: Double = 70
    /// Ring finger.
    public static let column2Radius: Double = 65
    /// Middle finger.
    public static let column3Radius: Double = 55
    /// Index finger.
    public static let column4Radius: Double = 70
    public static let column5Radius: Double = 65

    /// The key origin before any bowl offsets, kept so other keys (the thumb cluster) can use it.
    public let originForBowl: TransformList

    public let key_0_0 = Key()
    public let key_0_1 = Key()
    public let key_0_2 = Key()
    public let key_0_3 = Key()
    public let key_0_4 = Key()
    public let key_0_5 = Key()

    public let key_1_0 = Key()
    public let key_1_1 = Key()
    public let key_1_2 = Key()
    public let key_1_3 = Key()
    public let key_1_4 = Key()
    public let key_1_5 = Key()

    public let key_2_0 = Key()
    public let key_2_1 = Key()
    public let key_2_2 = Key()
    public let key_2_3 = Key()
    public let key_2_4 = Key()
    public let key_2_5 = Key()

    public let key_3_0 = Key()
    public let key_3_1 = Key()
    public let key_3_2 = Key()
    public let key_3_3 = Key()
    public let key_3_4 = Key()
    public let key_3_5 = Key()

    public let key_4_0 = Key()
    public let key_4_1 = Key()
    public let key_4_2 = Key()
    public let key_4_3 = Key()
    public let key_4_4 = Key()

    public let key_thumb_0_0 = Key()
    public let key_thumb_0_1 = Key()
    public let key_thumb_0_2 = Key()
    public let key_thumb_0_3 = Key()
    public let key_thumb_0_4 = Key()
    public let key_thumb_0_5 = Key()

    /// The bowl. The bottom right slot is empty; that is where the thumb cluster goes.
    public let grid: KeyGrid

    /// The key every other bowl key is relative to.
    public var originKey: Key {
        key_2_3
    }

    public var thumbKeys: [Key] {
        [key_thumb_0_1, key_thumb_0_0, key_thumb_0_5, key_thumb_0_4, key_thumb_0_3, key_thumb_0_2]
    }

    public var bowlKeys: [Key] {
        grid.keys
    }

    public var allKeys: [Key] {
        thumbKeys + grid.keys
    }

    /// - Parameter log: receives the text the C++ constructor prints (only when a column angle has
    ///   to be searched for because its radius has no precomputed value).
    public init(keyOrigin: TransformList, log: (String) -> Void = { _ in }) {
        originForBowl = keyOrigin
        grid = KeyGrid([
            [key_0_0, key_0_1, key_0_2, key_0_3, key_0_4, key_0_5],
            [key_1_0, key_1_1, key_1_2, key_1_3, key_1_4, key_1_5],
            [key_2_0, key_2_1, key_2_2, key_2_3, key_2_4, key_2_5],
            [key_3_0, key_3_1, key_3_2, key_3_3, key_3_4, key_3_5],
            [key_4_0, key_4_1, key_4_2, key_4_3, key_4_4, nil],
        ])

        // If the opposite offset isn't applied to the anchor, the key gets cut off by the thumb
        // cluster negative cut out.
        let offsetAnchorRight1Z: Double = 5  // Index finger.
        // Lowering this means lifting the whole keyboard with the initial anchor transform.
        let offsetAnchorZ = -1 * offsetAnchorRight1Z
        let offsetAnchorLeft1Z: Double = 0  // Ring finger.
        let offsetAnchorLeft2Z: Double = 10  // Pinky.

        // Tilts the whole bowl. The thumb keys only follow the rotation of the origin.
        let anchorRotateY: Double = -15

        let anchorLeft3 = (x: -20.887, y: 0.0, z: 0.0)
        let anchorLeft2 = (x: -20.887, y: -6.170, z: 5.358 + offsetAnchorLeft2Z)
        let anchorLeft1 = (x: -19.571, y: -0.090, z: 5.430 + offsetAnchorLeft1Z)
        // The root key; all other keys are relative to this one.
        let anchor = (x: 26.40, y: 50.32, z: 17.87 + offsetAnchorZ)
        let anchorRight1 = (x: 19.938, y: -0.950, z: 5.249 + offsetAnchorRight1Z)
        let anchorRight2 = (x: 20.0, y: -1.310, z: 3.305)

        // Main bowl keys. Everything is relative to the home row (row 2); its center is column 3
        // (key_2_3, the letter D in qwerty).
        key_2_3.configure { k in
            k.name = "key_2_3"
            k.setParent(keyOrigin)
            k.setPosition(anchor.x, anchor.y, anchor.z)
            k.t.ry = anchorRotateY
        }

        key_2_4.configure { k in
            k.name = "key_2_4"
            k.setParent(key_2_3)
            k.setPosition(anchorRight1.x, anchorRight1.y, anchorRight1.z)
            k.t.ry = -5
        }

        key_2_5.configure { k in
            k.name = "key_2_5"
            k.setParent(key_2_4)
            k.setPosition(anchorRight2.x, anchorRight2.y, anchorRight2.z)
            k.t.ry = -4
        }

        key_2_2.configure { k in
            k.name = "key_2_2"
            k.setParent(key_2_3)
            k.setPosition(anchorLeft1.x, anchorLeft1.y, anchorLeft1.z)
            k.t.ry = 5
        }

        key_2_1.configure { k in
            k.name = "key_2_1"
            k.setParent(key_2_2)
            k.setPosition(anchorLeft2.x, anchorLeft2.y, anchorLeft2.z)
        }

        key_2_0.configure { k in
            k.name = "key_2_0"
            k.setParent(key_2_1)
            k.setPosition(anchorLeft3.x, anchorLeft3.y, anchorLeft3.z)
        }

        func rotated(_ key: Key, _ name: String, radius: Double, _ direction: RotationDirection, parent: Key) {
            key.localTransforms = KeyData.xAxisRotatedTransforms(radius: radius, direction, log: log)
            key.name = name
            key.setParent(parent)
        }

        // D column.
        rotated(key_1_3, "key_1_3", radius: Self.column3Radius, .up, parent: key_2_3)
        // Less angled than the rest of the column because of the larger radius.
        rotated(key_0_3, "key_0_3", radius: Self.column3Radius + 15, .up, parent: key_1_3)
        rotated(key_3_3, "key_3_3", radius: Self.column3Radius, .down, parent: key_2_3)
        rotated(key_4_3, "key_4_3", radius: Self.column3Radius, .down, parent: key_3_3)

        // S column.
        rotated(key_1_2, "key_1_2", radius: Self.column2Radius, .up, parent: key_2_2)
        rotated(key_0_2, "key_0_2", radius: Self.column2Radius, .up, parent: key_1_2)
        rotated(key_3_2, "key_3_2", radius: Self.column2Radius, .down, parent: key_2_2)
        rotated(key_4_2, "key_4_2", radius: Self.column2Radius, .down, parent: key_3_2)

        // F column.
        rotated(key_1_4, "key_1_4", radius: Self.column4Radius, .up, parent: key_2_4)
        rotated(key_0_4, "key_0_4", radius: Self.column4Radius, .up, parent: key_1_4)
        rotated(key_3_4, "key_3_4", radius: Self.column4Radius, .down, parent: key_2_4)
        rotated(key_4_4, "key_4_4", radius: Self.column4Radius, .down, parent: key_3_4)

        rotated(key_1_5, "key_1_5", radius: Self.column5Radius, .up, parent: key_2_5)
        rotated(key_0_5, "key_0_5", radius: Self.column5Radius, .up, parent: key_1_5)
        rotated(key_3_5, "key_3_5", radius: Self.column5Radius, .down, parent: key_2_5)

        // A column.
        rotated(key_1_1, "key_1_1", radius: Self.column1Radius, .up, parent: key_2_1)
        rotated(key_0_1, "key_0_1", radius: Self.column1Radius, .up, parent: key_1_1)
        rotated(key_3_1, "key_3_1", radius: Self.column1Radius, .down, parent: key_2_1)
        rotated(key_4_1, "key_4_1", radius: Self.column1Radius, .down, parent: key_3_1)

        // Caps column.
        rotated(key_1_0, "key_1_0", radius: Self.column0Radius, .up, parent: key_2_0)
        rotated(key_0_0, "key_0_0", radius: Self.column0Radius, .up, parent: key_1_0)
        rotated(key_3_0, "key_3_0", radius: Self.column0Radius, .down, parent: key_2_0)
        rotated(key_4_0, "key_4_0", radius: Self.column0Radius, .down, parent: key_3_0)

        // Keys are measured from the tip of the cap by default. Move the origin to the switch top.
        let switchTopZOffset: Double = 10
        for key in bowlKeys {
            key.addTransform()
            key.disableSwitchZOffset = true
            key.t.z -= switchTopZOffset
        }

        for key in thumbKeys {
            key.disableSwitchZOffset = true
        }
    }

    /// Local transforms that rotate a key about the x axis (around a circle of `radius` below the
    /// switch) until it has traveled `bowlKeySpacing` in a straight line (C++ `GetXAxisRotatedKey`).
    public static func xAxisRotatedTransforms(
        radius: Double,
        _ direction: RotationDirection,
        log: (String) -> Void = { _ in }
    ) -> TransformList {
        let distance = bowlKeySpacing
        let rotationDirection: Double = direction == .up ? 1 : -1
        var degrees: Double = 1

        // Precomputed values for known radii to speed up execution.
        if radius == 50 {
            degrees = 20.740
        }
        if radius == 55 {
            degrees = 18.840
        }
        if radius == 60 {
            degrees = 17.26
        }
        if radius == 65 {
            degrees = 15.920
        }
        if radius == 70 {
            degrees = 14.780
        }

        var isFirst = true
        while true {
            let transforms = TransformList()
                .translateZ(Float(-1 * radius))
                .rotateX(Float(rotationDirection * degrees))
                .translateZ(Float(radius))
            let point = transforms.apply(Vec3.zero)
            let currentDistance = GLM.length(point)
            if Double(currentDistance) > distance {
                if !isFirst {
                    log("Cumputed degrees \(CFormat.fixed(degrees)) for radius \(CFormat.fixed(radius))\n")
                }
                return transforms
            }
            degrees += 0.01
            isFirst = false
        }
    }
}
