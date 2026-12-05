import KeyGeometry

/// Looks for layouts that would build a broken case.
///
/// Most checks look at the case from above: the walls must not cross, every switch must be inside the
/// walls, thumb keys must not sit on bowl keys, and the plate between the bowl and the thumb cluster
/// must not run over keys. The others check heights: the cut that clears the thumb plate must not
/// take more than a sliver off bowl keys, and the switches must fit above the bottom of the case.
enum GeometryCheck {
    /// How far an MX switch reaches below the top of its plate, with its pins.
    static let switchDepth: Double = 8.3
    /// How far past the inner edge of the walls a switch may reach. The walls are over 3 mm thick.
    static let wallTolerance: Double = 0.5
    /// How much the cut that clears the thumb plate may take off the top of a bowl key's plate, which is
    /// 4 mm thick. The C++ layouts take 0.5 mm off a corner of key_4_4.
    static let clearanceTolerance: Double = 1

    static func problems(_ model: KeyboardModel) -> [String] {
        let thumbCluster = model.thumbCluster
        let bowlKeys = model.grid.keys
        return bridgeProblems(
            outline: model.outline,
            keys: bowlKeys + thumbCluster.keys,
            bridgeTriangles: thumbCluster.bridgeTriangles()
        )
            + overlapProblems(thumbKeys: thumbCluster.keys, bowlKeys: bowlKeys)
            + clearanceProblems(thumbCluster.clearanceOrigin, bowlKeys: bowlKeys)
            + switchDepthProblems(model.allKeys)
    }

    /// The problems that depend on how the thumb cluster joins the bowl: walls that cross, switches
    /// outside the walls, and a plate between the bowl and the thumb cluster that runs over keys.
    static func bridgeProblems(outline: CaseOutline, keys: [Key], bridgeTriangles: [[TransformList]]) -> [String] {
        let polygon = outlinePolygon(outline.wallPoints)
        var problems: [String] = []

        var crossings: [PlanPoint] = []
        for i in polygon.indices {
            // Neighboring walls share a corner; the last wall joins the first.
            for j in stride(from: i + 2, to: polygon.count, by: 1) where !(i == 0 && j == polygon.count - 1) {
                if let crossing = crossing(
                    polygon[i], polygon[(i + 1) % polygon.count],
                    polygon[j], polygon[(j + 1) % polygon.count]
                ) {
                    crossings.append(crossing)
                }
            }
        }
        if let first = crossings.first {
            let count = crossings.count == 1 ? "" : " (and in \(crossings.count - 1) more places)"
            problems.append("the walls cross each other near \(describe(first))\(count)")
        }

        for key in keys {
            let outside = switchCorners(key).map { corner in
                contains(polygon, corner) ? 0 : distance(corner, toBoundaryOf: polygon)
            }.max() ?? 0
            if outside > wallTolerance {
                problems.append("\(key.name) reaches \(format(outside)) mm outside the walls")
            }
        }

        // Inset, since the bridge joins keys at their corners.
        let footprints = keys.map { (key: $0, corners: switchCorners($0, inset: 0.5)) }
        var keysUnderBridge: [String] = []
        for triangle in bridgeTriangles {
            let points = triangle.map { planPoint($0.apply(Vec3.zero)) }
            for footprint in footprints where !keysUnderBridge.contains(footprint.key.name) {
                if convexPolygonsOverlap(points, footprint.corners) {
                    keysUnderBridge.append(footprint.key.name)
                }
            }
        }
        for name in keysUnderBridge {
            problems.append("the plate between the bowl and the thumb cluster runs over \(name)")
        }
        return problems
    }

    /// Thumb keys on top of (or under) bowl keys, seen from above.
    static func overlapProblems(thumbKeys: [Key], bowlKeys: [Key]) -> [String] {
        var problems: [String] = []
        let bowlFootprints = bowlKeys.map { (key: $0, corners: switchCorners($0)) }
        for thumbKey in thumbKeys {
            let corners = switchCorners(thumbKey)
            for bowlFootprint in bowlFootprints where convexPolygonsOverlap(corners, bowlFootprint.corners) {
                problems.append("\(thumbKey.name) overlaps \(bowlFootprint.key.name) seen from above")
            }
        }
        return problems
    }

    /// Bowl keys that reach into the space the generator clears above the thumb plate.
    static func clearanceProblems(_ clearanceOrigin: TransformList, bowlKeys: [Key]) -> [String] {
        let halfWidth = DactylPipeline.thumbClearanceWidth / 2
        let height = DactylPipeline.thumbClearanceHeight
        let origin = clearanceOrigin.apply(Vec3.zero)
        let axes = [Vec3(1, 0, 0), Vec3(0, 1, 0), Vec3(0, 0, 1)].map { clearanceOrigin.apply($0) - origin }
        func local(_ point: Vec3) -> [Double] {
            axes.map { Double(GLM.dot(point - origin, $0)) }
        }

        var problems: [String] = []
        for key in bowlKeys {
            // How much of the plate the cut takes at its corners, with and without padding.
            let thickness = Float(KeyDimensions.switchThickness)
            let depth = (key.corners() + switchCornerTransforms(key)).map { corner -> Double in
                let top = local(corner.apply(Vec3.zero))
                let bottom = local(corner.apply(Vec3(0, 0, -thickness)))
                guard abs(top[0]) < halfWidth && abs(top[1]) < halfWidth else {
                    return 0
                }
                return min(max(top[2], bottom[2]), height) - max(min(top[2], bottom[2]), 0)
            }.max() ?? 0
            if depth > clearanceTolerance {
                problems.append("the cut that clears the thumb plate takes \(format(depth)) mm off \(key.name)")
            }
        }
        return problems
    }

    /// Keys too close to the ground for their switches.
    static func switchDepthProblems(_ keys: [Key]) -> [String] {
        keys.compactMap { key in
            let bottom = Double(key.switchTransforms.apply(Vec3(0, 0, Float(-switchDepth))).z)
            guard bottom < 0 else {
                return nil
            }
            return "the switch in \(key.name) reaches \(format(-bottom)) mm below the bottom of the case"
        }
    }

    // MARK: - Seen from above

    private typealias PlanPoint = SIMD2<Double>

    private static func planPoint(_ point: Vec3) -> PlanPoint {
        PlanPoint(Double(point.x), Double(point.y))
    }

    /// The wall points, without repeats of the same point.
    private static func outlinePolygon(_ wallPoints: [WallPoint]) -> [PlanPoint] {
        var polygon: [PlanPoint] = []
        for wallPoint in wallPoints {
            let point = planPoint(wallPoint.transforms.apply(Vec3.zero))
            if let last = polygon.last, length(point - last) < 0.01 {
                continue
            }
            polygon.append(point)
        }
        while polygon.count > 1, let first = polygon.first, let last = polygon.last, length(first - last) < 0.01 {
            polygon.removeLast()
        }
        return polygon
    }

    private static func switchCornerTransforms(_ key: Key, inset: Double = 0) -> [TransformList] {
        let offset = KeyDimensions.switchHorizontalOffset - inset
        return [(-offset, offset), (offset, offset), (offset, -offset), (-offset, -offset)].map { x, y in
            TransformList([Transform(x, y, 0)]).appending(key.switchTransforms)
        }
    }

    /// The top of the switch plate without padding, clockwise from the top left.
    private static func switchCorners(_ key: Key, inset: Double = 0) -> [PlanPoint] {
        switchCornerTransforms(key, inset: inset).map { planPoint($0.apply(Vec3.zero)) }
    }

    private static func describe(_ point: PlanPoint) -> String {
        "x \(format(point.x)), y \(format(point.y))"
    }

    private static func format(_ value: Double) -> String {
        let rounded = (value * 10).rounded() / 10
        return "\(rounded == 0 ? 0 : rounded)"
    }

    private static func cross(_ a: PlanPoint, _ b: PlanPoint) -> Double {
        a.x * b.y - a.y * b.x
    }

    private static func dot(_ a: PlanPoint, _ b: PlanPoint) -> Double {
        a.x * b.x + a.y * b.y
    }

    private static func length(_ vector: PlanPoint) -> Double {
        dot(vector, vector).squareRoot()
    }

    private static func distance(_ point: PlanPoint, toSegment a: PlanPoint, _ b: PlanPoint) -> Double {
        let segment = b - a
        let lengthSquared = dot(segment, segment)
        let t = lengthSquared > 0 ? min(max(dot(point - a, segment) / lengthSquared, 0), 1) : 0
        return length(point - (a + t * segment))
    }

    private static func distance(_ point: PlanPoint, toBoundaryOf polygon: [PlanPoint]) -> Double {
        polygon.indices.map { distance(point, toSegment: polygon[$0], polygon[($0 + 1) % polygon.count]) }.min() ?? 0
    }

    /// Even-odd rule.
    private static func contains(_ polygon: [PlanPoint], _ point: PlanPoint) -> Bool {
        var isInside = false
        var previous = polygon[polygon.count - 1]
        for current in polygon {
            if (current.y > point.y) != (previous.y > point.y) {
                let x = current.x + (point.y - current.y) / (previous.y - current.y) * (previous.x - current.x)
                if point.x < x {
                    isInside.toggle()
                }
            }
            previous = current
        }
        return isInside
    }

    /// Where segments ab and cd cross or touch, if they do.
    private static func crossing(_ a: PlanPoint, _ b: PlanPoint, _ c: PlanPoint, _ d: PlanPoint) -> PlanPoint? {
        let touching = 0.01
        let side1 = cross(b - a, c - a)
        let side2 = cross(b - a, d - a)
        let side3 = cross(d - c, a - c)
        let side4 = cross(d - c, b - c)
        if ((side1 > 0 && side2 < 0) || (side1 < 0 && side2 > 0))
            && ((side3 > 0 && side4 < 0) || (side3 < 0 && side4 > 0))
        {
            return a + side3 / (side3 - side4) * (b - a)
        }
        for (point, segment) in [(a, (c, d)), (b, (c, d)), (c, (a, b)), (d, (a, b))]
        where distance(point, toSegment: segment.0, segment.1) < touching {
            return point
        }
        return nil
    }

    /// Whether two convex polygons share more than an edge (separating axis theorem).
    private static func convexPolygonsOverlap(_ first: [PlanPoint], _ second: [PlanPoint]) -> Bool {
        let margin = 0.01
        for polygon in [first, second] {
            for index in polygon.indices {
                let edge = polygon[(index + 1) % polygon.count] - polygon[index]
                let edgeLength = length(edge)
                guard edgeLength > 1e-9 else {
                    continue
                }
                let axis = PlanPoint(-edge.y, edge.x) / edgeLength
                let firstProjections = first.map { dot($0, axis) }
                let secondProjections = second.map { dot($0, axis) }
                if firstProjections.max()! <= secondProjections.min()! + margin
                    || secondProjections.max()! <= firstProjections.min()! + margin
                {
                    return false
                }
            }
        }
        return true
    }
}
