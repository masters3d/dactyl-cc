import KeyGeometry
import ScadKit
import XCTest

/// Builds the same shapes as `scripts/fixtures.cc` and compares them with that program's output in
/// `Fixtures/`. The two files mirror each other line by line, so keep them in sync.
final class CppFixtureTests: XCTestCase {
    func testCaps() {
        var shapes: [Shape] = []
        let key = makeKey("caps")
        shapes.append(key.capShape().comment("dsa"))
        shapes.append(key.capShape(fillInCapPath: true).comment("dsa fill_in_cap_path"))

        key.type = .sa
        shapes.append(key.capShape().comment("sa"))

        let edges: [(SaEdgeType, String)] = [(.left, "left"), (.right, "right"), (.top, "top"), (.bottom, "bottom")]
        for (edge, edgeName) in edges {
            key.saEdgeType = edge
            key.type = .saEdge
            shapes.append(key.capShape().comment("sa edge \(edgeName)"))
            key.type = .saTallEdge
            shapes.append(key.capShape().comment("sa tall edge \(edgeName)"))
        }

        key.disableSwitchZOffset = true
        key.type = .sa
        shapes.append(key.capShape(fillInCapPath: true).comment("sa fill_in_cap_path disable_switch_z_offset"))
        key.type = .dsa
        shapes.append(key.capShape().comment("dsa disable_switch_z_offset"))

        assertMatchesFixture(unionAll(shapes).scadBytes(), "caps.scad")
    }

    func testSwitches() {
        var shapes: [Shape] = []
        let key = makeKey("switches")
        shapes.append(key.switchShape().comment("switch"))
        shapes.append(key.inverseSwitchShape().comment("inverse switch"))
        shapes.append(key.inverseCapShape().comment("inverse cap"))
        shapes.append(key.inverseCapShape(customVerticalLength: 40).comment("inverse cap custom_vertical_length 40"))

        key.addSideNub = false
        shapes.append(key.switchShape().comment("no side nub"))

        key.extraWidthTop = 1
        key.extraWidthBottom = 2
        key.extraWidthLeft = 3
        key.extraWidthRight = 4.5
        shapes.append(key.switchShape().comment("extra widths"))

        key.extraZ = 2
        shapes.append(key.switchShape().comment("extra_z 2"))
        key.extraZ = 6
        shapes.append(key.switchShape().comment("extra_z 6"))
        shapes.append(key.inverseCapShape().comment("inverse cap extra_z 6"))

        key.type = .sa
        shapes.append(key.switchShape().comment("sa switch"))
        key.disableSwitchZOffset = true
        shapes.append(key.switchShape().comment("disable_switch_z_offset"))

        assertMatchesFixture(unionAll(shapes).scadBytes(), "switches.scad")
    }

    func testConnectors() {
        let keys = ConnectorKeys()
        let topLeft = keys.topLeft
        let topRight = keys.topRight
        let bottomLeft = keys.bottomLeft
        let bottomRight = keys.bottomRight

        let ball = sphere(1, fn: 12)
        var shapes: [Shape] = []
        shapes.append(connectHorizontal(topLeft, topRight).comment("horizontal"))
        shapes.append(
            connectHorizontal(bottomLeft, bottomRight, connector: ball, offset: 0.75).comment("horizontal offset")
        )
        shapes.append(connectVertical(topLeft, bottomLeft).comment("vertical"))
        shapes.append(
            connectVertical(topRight, bottomRight, connector: postConnector(), offset: -1).comment("vertical offset")
        )
        shapes.append(
            connectDiagonal(topLeft: topLeft, topRight: topRight, bottomRight: bottomRight, bottomLeft: bottomLeft)
                .comment("diagonal")
        )
        shapes.append(
            connectDiagonal(
                topLeft: topLeft,
                topRight: topRight,
                bottomRight: bottomRight,
                bottomLeft: bottomLeft,
                connector: cube(1.5),
                offset: 2
            ).comment("diagonal offset")
        )

        shapes.append(tri(topLeft.topLeft(), topRight.topRight(offset: 1), bottomRight.middle()).comment("tri"))
        shapes.append(tri(ball, ball.translateX(5), ball.translateY(5)).comment("tri shapes"))
        shapes.append(
            triHull(
                topLeft.middleTop(),
                topRight.middleRight(),
                bottomRight.middleBottom(),
                bottomLeft.middleLeft(),
                connector: ball
            ).comment("tri hull")
        )
        shapes.append(triFan(bottomRight.bottomRight(offset: -1), bottomRight.corners(offset: 0.5)).comment("tri fan"))
        shapes.append(triFan(ball, [ball.translateZ(3)]).comment("tri fan with one shape"))
        shapes.append(triMesh(topLeft.corners(offset: 1.25), connector: ball).comment("tri mesh"))
        shapes.append(triMesh([ball, ball.translateZ(3)]).comment("tri mesh with two shapes"))

        assertMatchesFixture(unionAll(shapes).scadBytes(), "connectors.scad")
    }

    /// Points transformed with the glm float math must match bit for bit.
    func testPoints() {
        let keys = ConnectorKeys()
        let offsetPoint = Vec3(1.5, -2.25, 3.75)
        var text = ""
        for key in [keys.topLeft, keys.topRight, keys.bottomLeft, keys.bottomRight] {
            let transforms: [(String, TransformList)] = [
                ("transforms", key.transforms),
                ("switch", key.switchTransforms),
                ("top_left", key.topLeft(offset: 0.5)),
                ("top_right", key.topRight(offset: -1)),
                ("bottom_right", key.bottomRight()),
                ("bottom_left", key.bottomLeft(offset: 2)),
                ("middle_top", key.middleTop()),
            ]
            for (label, transformList) in transforms {
                text += "\(key.name) \(label) origin:" + pointText(transformList.apply(Vec3.zero))
                text += "\(key.name) \(label) offset:" + pointText(transformList.apply(offsetPoint))
            }
        }
        assertMatchesFixture(Array(text.utf8), "points.txt")
    }

    func testDescriptions() {
        let keys = ConnectorKeys()
        let empty = Key()
        empty.name = "empty"
        let text = keys.topLeft.descriptionText + keys.bottomRight.descriptionText + empty.descriptionText
        assertMatchesFixture(Array(text.utf8), "descriptions.txt")
    }

}

// MARK: - Helpers mirroring scripts/fixtures.cc

/// A key away from the origin with two local transforms and a parent, so every transform shows up.
private func makeKey(_ name: String) -> Key {
    let key = Key()
    key.name = name
    key.setParent(TransformList().translate(1.5, -2.25, 4).rotateZ(12.5))
    key.setPosition(12.5, -7.25, 30)
    key.t.rx = 10
    key.t.ry = -5
    key.t.rz = 15
    key.addTransform()
    key.t.y = 3.125
    key.t.rx = -8
    return key
}

private struct ConnectorKeys {
    let topLeft = makeKey("top_left")
    let topRight = makeKey("top_right")
    let bottomLeft = makeKey("bottom_left")
    let bottomRight = makeKey("bottom_right")

    init() {
        topRight.setParent(topLeft)
        topRight.setPosition(19, 0, 2)
        bottomLeft.setParent(topLeft)
        bottomLeft.setPosition(0, -19, -1)
        bottomLeft.t.rx = 15
        bottomRight.setParent(bottomLeft)
        bottomRight.setPosition(19, 0.5, 0)
        bottomRight.extraWidthLeft = 2
        bottomRight.extraWidthTop = 1.5
    }
}

/// `" %.6f [%08x]"` for each coordinate, like `WritePoint` in fixtures.cc.
private func pointText(_ point: Vec3) -> String {
    var text = ""
    for value in [point.x, point.y, point.z] {
        let hex = String(value.bitPattern, radix: 16)
        text += " " + CFormat.fixed(Double(value), precision: 6)
        text += " [" + String(repeating: "0", count: 8 - hex.count) + hex + "]"
    }
    return text + "\n"
}
