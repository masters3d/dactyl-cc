import KeyGeometry

/// The keys of a `KeyboardLayout` in place, with the walls around them: everything the generator
/// needs to build the case.
final class KeyboardModel {
    let layout: KeyboardLayout
    let grid: KeyGrid
    let bowlOutline: BowlOutline
    let thumbCluster: any ThumbClusterGeometry

    /// Places the keys of `layout`.
    ///
    /// - Parameter log: receives the text the C++ program prints while placing the bowl keys.
    convenience init(layout: KeyboardLayout, log: (String) -> Void) {
        self.init(layout: layout, grid: BowlBuilder.placeKeys(layout.bowl, origin: layout.originTransforms, log: log))
    }

    /// Pads the bowl keys in `grid`, placed by `BowlBuilder` for `layout`, and places the thumb keys.
    init(layout: KeyboardLayout, grid: KeyGrid) {
        self.layout = layout
        self.grid = grid
        // The walls and the thumb cluster use the corners of the keys, which include the padding.
        BowlBuilder.applyPadding(layout.bowl.padding, to: grid)
        bowlOutline = BowlOutline(grid: grid)
        thumbCluster = makeThumbClusterGeometry(
            layout.thumbCluster,
            origin: layout.originTransforms,
            grid: grid,
            bowlOutline: bowlOutline
        )
    }

    /// The thumb keys, then the bowl keys.
    var allKeys: [Key] {
        thumbCluster.keys + grid.keys
    }

    var outline: CaseOutline {
        CaseOutline(bowl: bowlOutline, thumb: thumbCluster.outline())
    }

    func geometryProblems() -> [String] {
        GeometryCheck.problems(self)
    }
}
