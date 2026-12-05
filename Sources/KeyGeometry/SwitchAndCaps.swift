import ScadKit

/// The switch plate holder (C++ `MakeSwitch`). The top of the plate is at z = 0.
public func makeSwitch(addSideNub: Bool = true) -> Shape {
    typealias D = KeyDimensions
    var shapes: [Shape] = []
    let topWall = cube(D.switchWidth + D.wallWidth * 2, D.wallWidth, D.switchThickness)
        .translate(0, D.wallWidth / 2 + D.switchWidth / 2, D.switchThickness / 2)

    shapes.append(topWall)
    shapes.append(topWall.rotateZ(90))
    shapes.append(topWall.rotateZ(180))
    shapes.append(topWall.rotateZ(270))

    if addSideNub {
        let sideNub = hull(
            cube(D.wallWidth, 2.75, D.switchThickness)
                .translate(D.wallWidth / 2 + D.switchWidth / 2, 0, D.switchThickness / 2),
            cylinder(2.75, 1, fn: 30).rotateX(90).translate(D.switchWidth / 2, 0, 1)
        )
        shapes.append(sideNub)
        shapes.append(sideNub.rotateZ(180))
    }

    return unionAll(shapes).translateZ(D.switchThickness * -1)
}

public func makeDsaCap() -> Shape {
    typealias D = KeyDimensions
    return makeCap([
        CapSegment(height: D.dsaHeight / 2, width: D.dsaBottomSize),
        CapSegment(height: D.dsaHeight / 2, width: D.dsaHalfSize),
        CapSegment(height: 0, width: D.dsaTopSize),
    ])
}

public func makeSaCap() -> Shape {
    typealias D = KeyDimensions
    return makeCap([
        CapSegment(height: D.saHeight / 2, width: D.dsaBottomSize),
        CapSegment(height: D.saHeight / 2, width: D.saHalfSize),
        CapSegment(height: 0, width: D.dsaTopSize),
    ])
}

public func makeSaTallCap() -> Shape {
    typealias D = KeyDimensions
    return makeCap([
        CapSegment(height: D.saTallHeight / 2, width: D.dsaBottomSize),
        CapSegment(height: D.saTallHeight / 2, width: D.saHalfSize),
        CapSegment(height: 0, width: D.dsaTopSize),
    ])
}

public func makeSaEdgeCap(_ edgeType: SaEdgeType = .bottom) -> Shape {
    // Same offsets as the SA cap, the edge is only visual.
    makeEdgeCap(makeSaCap(), edgeHeight: KeyDimensions.saEdgeHeight - KeyDimensions.saHeight, edgeType)
}

public func makeSaTallEdgeCap(_ edgeType: SaEdgeType = .bottom) -> Shape {
    makeEdgeCap(
        makeSaTallCap(),
        edgeHeight: KeyDimensions.saTallEdgeHeight - KeyDimensions.saTallHeight,
        edgeType
    )
}

private struct CapSegment {
    var height: Double
    var width: Double
}

/// Segments from bottom to top.
private func makeCap(_ segments: [CapSegment]) -> Shape {
    var shapes: [Shape] = []
    var heightSoFar: Double = 0
    for i in 0..<(segments.count - 1) {
        let bottomWidth = segments[i].width
        let topWidth = segments[i + 1].width
        var params = LinearExtrudeParams()
        params.height = segments[i].height
        params.scale = topWidth / bottomWidth
        heightSoFar += params.height
        shapes.append(
            square(bottomWidth)
                .linearExtrude(params)
                .translateZ(-0.5 * params.height)
                .translateZ(heightSoFar)
        )
    }
    return unionAll(shapes).translateZ(-1 * heightSoFar)
}

private func makeEdgeCap(_ cap: Shape, edgeHeight: Double, _ edgeType: SaEdgeType) -> Shape {
    let bar = cube(KeyDimensions.dsaTopSize, 0.01, 0.01)
    let halfTop = KeyDimensions.dsaTopSize * 0.5
    let bottomEdge = union(
        hull(
            cap,
            bar.translateY(-1 * halfTop),
            bar.translateY(-1 * halfTop).translateZ(edgeHeight),
            bar.translateY(halfTop)
        )
    )
    return rotateCapEdge(bottomEdge, edgeType)
}

/// Expects the edge to be on the bottom.
private func rotateCapEdge(_ shape: Shape, _ edgeType: SaEdgeType) -> Shape {
    switch edgeType {
    case .left:
        return shape.rotateZ(-90)
    case .right:
        return shape.rotateZ(90)
    case .top:
        return shape.rotateZ(180)
    case .bottom:
        return shape
    }
}
