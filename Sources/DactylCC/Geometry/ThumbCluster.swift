import KeyGeometry
import ScadKit

/// The placed keys of a thumb cluster and the shapes and walls that join them to the bowl.
protocol ThumbClusterGeometry: AnyObject {
    /// In the order the generator builds and lists them.
    var keys: [Key] { get }
    /// Where the cut that clears the thumb plate goes (the top left corner of the first key).
    var clearanceOrigin: TransformList { get }
    /// The plate between the thumb keys.
    func plateConnectors() -> [Shape]
    /// The plate between the thumb cluster and the bowl.
    func bridge() -> [Shape]
    /// The triangles of `bridge()`, for checking the layout.
    func bridgeTriangles() -> [[TransformList]]
    func outline() -> ThumbOutline
}

/// The walls from where they leave the bowl to where they return to it.
struct ThumbOutline {
    /// Clockwise (seen from above). The case walls go from the bowl's exit point to the point with
    /// `entryID`, along the points up to the one with `exitID`, then back to the bowl.
    var wallPoints: [WallPoint]
    var entryID: String
    var exitID: String
    /// Where the bottom plate screws go, besides the entry point.
    var screws: [WallPoint]
}

/// Places the thumb keys of `layout` and works out how they join the bowl.
func makeThumbClusterGeometry(
    _ layout: ThumbClusterLayout,
    origin: TransformList,
    grid: KeyGrid,
    bowlOutline: BowlOutline
) -> any ThumbClusterGeometry {
    switch layout.keys {
    case .classic(let style):
        return ClassicThumbClusterGeometry(style, anchor: layout.anchor, origin: origin, grid: grid)
    case .columns(let columns, let padding):
        return ColumnThumbClusterGeometry(
            columns,
            padding: padding,
            anchor: layout.anchor,
            origin: origin,
            grid: grid,
            bowlOutline: bowlOutline
        )
    }
}

/// The triangles of a `triFan` call.
func fanTriangles(_ center: TransformList, _ points: [TransformList]) -> [[TransformList]] {
    zip(points, points.dropFirst()).map { [center, $0, $1] }
}

/// Triangles that fill the strip between two chains of corners running side by side, from their first
/// points to their last points. Each step adds the shorter of the two possible diagonals.
func zipperTriangles(_ first: [TransformList], _ second: [TransformList]) -> [[TransformList]] {
    let firstPoints = first.map { $0.apply(Vec3.zero) }
    let secondPoints = second.map { $0.apply(Vec3.zero) }
    var i = 0
    var j = 0
    var triangles: [[TransformList]] = []
    while i < first.count - 1 || j < second.count - 1 {
        let isAdvancingFirst: Bool
        if i == first.count - 1 {
            isAdvancingFirst = false
        } else if j == second.count - 1 {
            isAdvancingFirst = true
        } else {
            isAdvancingFirst = GLM.length(firstPoints[i + 1] - secondPoints[j])
                <= GLM.length(firstPoints[i] - secondPoints[j + 1])
        }
        if isAdvancingFirst {
            triangles.append([first[i], first[i + 1], second[j]])
            i += 1
        } else {
            triangles.append([first[i], second[j + 1], second[j]])
            j += 1
        }
    }
    return triangles
}

func triangleShapes(_ triangles: [[TransformList]]) -> Shape {
    unionAll(triangles.map { tri($0[0], $0[1], $0[2]) })
}
