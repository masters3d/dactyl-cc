import ScadKit

/// A key switch placed in space (the C++ `scad::Key`).
///
/// Keys are reference types because layouts link them together through `KeyGrid` and parent keys,
/// just like the `Key*` pointers in the C++ code.
public final class Key {
    /// Used in debug output and wall point identifiers.
    public var name = ""

    public var parentIdentifier = ""
    public var parentTransforms = TransformList()
    public var localTransforms = TransformList()

    // Extra width around the switch; also moves the corner points (`topLeft()` etc.).
    public var extraWidthTop: Double = 0
    public var extraWidthBottom: Double = 0
    public var extraWidthLeft: Double = 0
    public var extraWidthRight: Double = 0

    /// Makes the switch taller (moves the corner connectors down and increases the wall height)
    /// while leaving the top plate of the switch in place.
    public var extraZ: Double = 0

    public var addSideNub = true
    public var disableSwitchZOffset = false

    public var type: KeyType = .dsa
    public var saEdgeType: SaEdgeType = .bottom

    public init() {}

    public init(x: Double, y: Double, z: Double) {
        t.x = x
        t.y = y
        t.z = z
    }

    /// Runs `body` on the key, for grouping configuration like the C++ `Configure` lambdas.
    public func configure(_ body: (Key) -> Void) {
        body(self)
    }

    /// The first local transform; writing creates it if needed (C++ `t()`).
    public var t: Transform {
        get { localTransforms.front }
        set { localTransforms.front = newValue }
    }

    public func setPosition(_ x: Double, _ y: Double, _ z: Double) {
        t.x = x
        t.y = y
        t.z = z
    }

    /// Positions this key relative to a snapshot of `key`'s current transforms.
    public func setParent(_ key: Key) {
        parentTransforms = key.transforms
        parentIdentifier = key.name
    }

    public func setParent(_ transforms: TransformList) {
        parentTransforms = transforms
    }

    /// Inserts an identity transform at the front of the local transforms; `t` then refers to it.
    public func addTransform() {
        localTransforms.addFront()
    }

    /// Local transforms followed by the parent transforms.
    public var transforms: TransformList {
        localTransforms.appending(parentTransforms)
    }

    /// `transforms` preceded by the switch z offset (top of the switch plate).
    public var switchTransforms: TransformList {
        var switchZOffset = type == .dsa ? KeyDimensions.dsaSwitchZOffset : KeyDimensions.saSwitchZOffset
        if disableSwitchZOffset {
            switchZOffset = 0
        }
        var result = TransformList()
        result.add(Transform(z: -1 * switchZOffset - extraZ))
        return result.appending(transforms)
    }

    /// The text printed by `Key::description()`.
    public var descriptionText: String {
        var text = "Start of Key: \(name)\nTransforms:\n" + localTransforms.descriptionLines
        if parentIdentifier != "" {
            text += "Parent: \(parentIdentifier)\n"
        } else {
            text += "Parent Transforms:\n" + parentTransforms.descriptionLines
        }
        return text + "End of Key: \(name)\n"
    }

    // MARK: - Shapes

    public func switchShape() -> Shape {
        var shapes: [Shape] = []
        if extraZ > 0 {
            var shape = union(makeSwitch(addSideNub: false), makeSwitch(addSideNub: addSideNub).translateZ(extraZ))
            if extraZ > 4 {
                shape += makeSwitch(addSideNub: false).translateZ(4)
            }
            shapes.append(switchTransforms.apply(shape))
        } else {
            shapes.append(switchTransforms.apply(makeSwitch(addSideNub: addSideNub)))
        }
        let post = postConnector()
        if extraWidthTop > 0 {
            shapes.append(hull(
                topRight().apply(post),
                topRightInternal().apply(post),
                topLeftInternal().apply(post),
                topLeft().apply(post)
            ))
        }
        if extraWidthBottom > 0 {
            shapes.append(hull(
                bottomLeft().apply(post),
                bottomLeftInternal().apply(post),
                bottomRightInternal().apply(post),
                bottomRight().apply(post)
            ))
        }
        if extraWidthLeft > 0 {
            shapes.append(hull(
                bottomLeft().apply(post),
                bottomLeftInternal().apply(post),
                topLeftInternal().apply(post),
                topLeft().apply(post)
            ))
        }
        if extraWidthRight > 0 {
            shapes.append(hull(
                bottomRight().apply(post),
                bottomRightInternal().apply(post),
                topRightInternal().apply(post),
                topRight().apply(post)
            ))
        }
        return unionAll(shapes)
    }

    public func inverseSwitchShape() -> Shape {
        let shape = switchShape()
        return hull(shape).subtract(shape)
    }

    /// Space to clear for the key cap's travel. A custom vertical length supports long keys.
    public func inverseCapShape(customVerticalLength: Double = -1) -> Shape {
        let width = KeyDimensions.dsaBottomSize + 0.1
        var height = width
        if customVerticalLength > 0 {
            height = customVerticalLength
        }
        var transforms = TransformList()
        transforms.add(Transform(z: extraZ))
        transforms.append(switchTransforms)
        return transforms.apply(cube(width, height, 30).translateZ(15))
    }

    public func capShape(fillInCapPath: Bool = false) -> Shape {
        var cap: Shape
        var capHeight: Double
        switch type {
        case .dsa:
            cap = makeDsaCap()
            capHeight = KeyDimensions.dsaHeight
        case .sa:
            cap = makeSaCap()
            capHeight = KeyDimensions.saHeight
        case .saEdge:
            cap = makeSaEdgeCap(saEdgeType)
            capHeight = KeyDimensions.saHeight
        case .saTallEdge:
            cap = makeSaTallEdgeCap(saEdgeType)
            capHeight = KeyDimensions.saTallHeight
        }
        if fillInCapPath {
            let bottom = cap.projection().linearExtrude(height: 6).translateZ(-3 - capHeight)
            cap = cap.add(bottom)
        }

        if disableSwitchZOffset {
            // Move the cap up since the transforms are measured at the switch top.
            let switchZOffset = type == .dsa ? KeyDimensions.dsaSwitchZOffset : KeyDimensions.saSwitchZOffset
            var transforms = TransformList()
            transforms.add(Transform(z: switchZOffset))
            return transforms.appending(self.transforms).apply(cap)
        }
        return transforms.apply(cap)
    }

    // MARK: - Corners

    // The outermost corners of the switch, including the extra widths. A positive offset moves the
    // point further out on both axes; e.g. -1 lines a centered 2x2 post up with the outer edge.

    public func topRight(offset: Double = 0) -> TransformList {
        corner(Transform(extraWidthRight + offset, extraWidthTop + offset, 0), topRightInternal())
    }

    public func topLeft(offset: Double = 0) -> TransformList {
        corner(Transform(-1 * (extraWidthLeft + offset), extraWidthTop + offset, 0), topLeftInternal())
    }

    public func bottomRight(offset: Double = 0) -> TransformList {
        corner(Transform(extraWidthRight + offset, -1 * (extraWidthBottom + offset), 0), bottomRightInternal())
    }

    public func bottomLeft(offset: Double = 0) -> TransformList {
        corner(
            Transform(-1 * (extraWidthLeft + offset), -1 * (extraWidthBottom + offset), 0),
            bottomLeftInternal()
        )
    }

    /// Same as `switchTransforms`, named for finding the middle point.
    public func middle() -> TransformList {
        switchTransforms
    }

    public func middleBottom() -> TransformList {
        corner(Transform(0, -1 * extraWidthBottom, 0), middleBottomInternal())
    }

    public func middleTop() -> TransformList {
        corner(Transform(0, extraWidthTop, 0), middleTopInternal())
    }

    public func middleLeft() -> TransformList {
        corner(Transform(-1 * extraWidthLeft, 0, 0), middleLeftInternal())
    }

    public func middleRight() -> TransformList {
        corner(Transform(extraWidthRight, 0, 0), middleRightInternal())
    }

    /// Corners clockwise starting at the top left.
    public func corners(offset: Double = 0) -> [TransformList] {
        [topLeft(offset: offset), topRight(offset: offset), bottomRight(offset: offset), bottomLeft(offset: offset)]
    }

    // The inner corners of the switch plate.

    private func topRightInternal() -> TransformList {
        let o = KeyDimensions.switchHorizontalOffset
        return corner(Transform(o, o, 0), switchTransforms)
    }

    private func topLeftInternal() -> TransformList {
        let o = KeyDimensions.switchHorizontalOffset
        return corner(Transform(-1 * o, o, 0), switchTransforms)
    }

    private func bottomRightInternal() -> TransformList {
        let o = KeyDimensions.switchHorizontalOffset
        return corner(Transform(o, -1 * o, 0), switchTransforms)
    }

    private func bottomLeftInternal() -> TransformList {
        let o = KeyDimensions.switchHorizontalOffset
        return corner(Transform(-1 * o, -1 * o, 0), switchTransforms)
    }

    private func middleBottomInternal() -> TransformList {
        corner(Transform(0, -1 * KeyDimensions.switchHorizontalOffset, 0), switchTransforms)
    }

    private func middleTopInternal() -> TransformList {
        corner(Transform(0, KeyDimensions.switchHorizontalOffset, 0), switchTransforms)
    }

    private func middleLeftInternal() -> TransformList {
        corner(Transform(-1 * KeyDimensions.switchHorizontalOffset, 0, 0), switchTransforms)
    }

    private func middleRightInternal() -> TransformList {
        corner(Transform(KeyDimensions.switchHorizontalOffset, 0, 0), switchTransforms)
    }

    private func corner(_ offset: Transform, _ base: TransformList) -> TransformList {
        TransformList([offset]).appending(base)
    }
}
