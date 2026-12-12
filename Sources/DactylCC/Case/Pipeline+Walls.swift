import KeyGeometry
import ScadKit

extension DactylPipeline {
    /// Hulls a wall segment between every pair of consecutive wall points (wrapping around).
    func connectCreateWalls(_ wallPoints: [WallPoint]) -> Shape {
        var shapes: [Shape] = []

        // Much faster and easier to visualize: only adds the posts where the walls connect.
        let isOnlyPostEnabled = false

        var wallSlices: [[Shape]] = []
        for point in wallPoints {
            let s1 = point.transforms.apply(postConnector())

            let distance = Float(4.8 + Double(point.extraDistance))
            let outward: TransformList
            switch point.outDirection {
            case .up:
                outward = TransformList().translate(0, distance, 0).rotateX(-20)
            case .down:
                outward = TransformList().translate(0, -1 * distance, 0).rotateX(20)
            case .left:
                outward = TransformList().translate(-1 * distance, 0, 0).rotateY(-20)
            case .right:
                outward = TransformList().translate(distance, 0, 0).rotateY(20)
            }
            let t = point.transforms.appendingFront(outward)

            // Make sure the section extruded to the bottom is thick enough. With certain angles the
            // projection is very small if just the post connector is used, so compute an explicit
            // shape.
            let postOffset = Vec3(0, 0, -4)
            let p = point.transforms.apply(postOffset)
            let p2 = t.apply(postOffset)

            var outVector = p2 - p
            outVector.z = 0
            let inVector = -1 * GLM.normalize(outVector)

            let width = Float(3.3 + Double(point.extraWidth))
            let s2 = hull(cube(0.1).translate(p2), cube(0.1).translate(p2 + width * inVector))

            wallSlices.append([
                hull(s1, s2),
                hull(s2, s2.projection().linearExtrude(height: 0.1).translateZ(0.05)),
            ])
        }

        for i in wallSlices.indices {
            let slice = wallSlices[i]
            let nextSlice = wallSlices[(i + 1) % wallSlices.count]
            for j in slice.indices {
                if isOnlyPostEnabled {
                    shapes.append(slice[j])
                } else {
                    shapes.append(hull(slice[j], nextSlice[j]))
                }
            }
        }
        return unionAll(shapes)
    }
}
