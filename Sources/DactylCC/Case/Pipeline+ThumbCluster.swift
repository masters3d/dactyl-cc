import KeyGeometry
import ScadKit

extension DactylPipeline {
    /// The thumb keys, the plate between them and the plate that joins them to the bowl.
    func connectThumbCluster(_ thumbCluster: any ThumbClusterGeometry) -> Shape {
        var shapes = thumbCluster.plateConnectors()
        for key in thumbCluster.keys {
            shapes.append(key.switchShape())
            if options.addCaps {
                shapes.append(key.capShape().color("red"))
            }
        }
        writeIntermediate(unionAll(shapes), ArtifactName.thumbClusterOnlyKeys)

        shapes += thumbCluster.bridge()
        writeIntermediate(unionAll(shapes), ArtifactName.thumbClusterTopConnectors)

        return unionAll(shapes)
    }
}
