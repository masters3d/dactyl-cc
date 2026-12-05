import ScadKit

/// The small post that is hulled between key corners to build the plate (C++ `GetPostConnector`).
public func postConnector() -> Shape {
    PostConnector.shape
}

private enum PostConnector {
    static let shape = cube(0.01, 0.01, 3.5).translateZ(3.5 / -2.0)
}

extension Shape {
    /// Translates by a glm vector (C++ `Shape::Translate(const Vec3&)`).
    public func translate(_ v: Vec3) -> Shape {
        translate(Double(v.x), Double(v.y), Double(v.z))
    }
}

/// Connects the bottom edge of `top` to the top edge of `bottom`.
public func connectVertical(_ top: Key, _ bottom: Key, connector: Shape = postConnector(), offset: Double = 0)
    -> Shape
{
    union(
        hull(
            top.bottomRight(offset: offset).apply(connector),
            top.bottomLeft(offset: offset).apply(connector),
            bottom.topLeft(offset: offset).apply(connector)
        ),
        hull(
            bottom.topLeft(offset: offset).apply(connector),
            bottom.topRight(offset: offset).apply(connector),
            top.bottomRight(offset: offset).apply(connector)
        )
    )
}

/// Connects the right edge of `left` to the left edge of `right`.
public func connectHorizontal(_ left: Key, _ right: Key, connector: Shape = postConnector(), offset: Double = 0)
    -> Shape
{
    union(
        hull(
            left.topRight(offset: offset).apply(connector),
            left.bottomRight(offset: offset).apply(connector),
            right.bottomLeft(offset: offset).apply(connector)
        ),
        hull(
            right.bottomLeft(offset: offset).apply(connector),
            right.topLeft(offset: offset).apply(connector),
            left.topRight(offset: offset).apply(connector)
        )
    )
}

/// Fills the gap where four keys meet.
public func connectDiagonal(
    topLeft: Key,
    topRight: Key,
    bottomRight: Key,
    bottomLeft: Key,
    connector: Shape = postConnector(),
    offset: Double = 0
) -> Shape {
    union(
        hull(
            topLeft.bottomRight(offset: offset).apply(connector),
            topRight.bottomLeft(offset: offset).apply(connector),
            bottomRight.topLeft(offset: offset).apply(connector)
        ),
        hull(
            bottomRight.topLeft(offset: offset).apply(connector),
            bottomLeft.topRight(offset: offset).apply(connector),
            topLeft.bottomRight(offset: offset).apply(connector)
        )
    )
}

public func tri(
    _ t1: TransformList,
    _ t2: TransformList,
    _ t3: TransformList,
    connector: Shape = postConnector()
) -> Shape {
    tri(t1.apply(connector), t2.apply(connector), t3.apply(connector))
}

public func tri(_ s1: Shape, _ s2: Shape, _ s3: Shape) -> Shape {
    hull(s1, s2, s3)
}

/// Two triangles covering a quad (a `triMesh` of four points).
public func triHull(
    _ t1: TransformList,
    _ t2: TransformList,
    _ t3: TransformList,
    _ t4: TransformList,
    connector: Shape = postConnector()
) -> Shape {
    triMesh([t1, t2, t3, t4], connector: connector)
}

public func triHull(_ s1: Shape, _ s2: Shape, _ s3: Shape, _ s4: Shape) -> Shape {
    triMesh([s1, s2, s3, s4])
}

/// Triangles between `center` and every consecutive pair of `transforms`.
public func triFan(_ center: TransformList, _ transforms: [TransformList], connector: Shape = postConnector())
    -> Shape
{
    triFan(center.apply(connector), transforms.map { $0.apply(connector) })
}

public func triFan(_ center: Shape, _ shapes: [Shape]) -> Shape {
    var result: [Shape] = []
    if shapes.count >= 2 {
        for i in 0..<(shapes.count - 1) {
            result.append(hull(center, shapes[i], shapes[i + 1]))
        }
    }
    return unionAll(result)
}

/// A triangle for every consecutive set of three transforms.
public func triMesh(_ transforms: [TransformList], connector: Shape = postConnector()) -> Shape {
    triMesh(transforms.map { $0.apply(connector) })
}

public func triMesh(_ shapes: [Shape]) -> Shape {
    var result: [Shape] = []
    if shapes.count >= 3 {
        for i in 0..<(shapes.count - 2) {
            result.append(hull(shapes[i], shapes[i + 1], shapes[i + 2]))
        }
    }
    return unionAll(result)
}
