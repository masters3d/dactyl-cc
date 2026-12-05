/// Generates the dactyl keyboard case, a port of the C++ `dactyl.cc` program.
///
/// ```swift
/// let output = DactylGenerator().generate()
/// for artifact in output.artifacts {
///     let source = artifact.shape.scadString()  // contents of artifact.fileName
/// }
/// ```
public struct DactylGenerator: Sendable {
    public var options: DactylOptions

    public init(options: DactylOptions = DactylOptions()) {
        self.options = options
    }

    /// Runs the generator, streaming results as they are produced. The layout must have no
    /// `problems`; `geometryProblems()` are only reported, since the files are still worth a look.
    ///
    /// - Parameters:
    ///   - log: receives the text the C++ program prints to stdout, in order.
    ///   - emit: receives each artifact when the C++ program would write its file.
    public func run(log: (String) -> Void, emit: (Artifact) -> Void) {
        let problems = options.layout.problems
        precondition(problems.isEmpty, "the layout has problems:\n" + problems.joined(separator: "\n"))
        withoutActuallyEscaping(log) { log in
            withoutActuallyEscaping(emit) { emit in
                DactylPipeline(options: options, log: log, emit: emit).run()
            }
        }
    }

    /// Runs the generator and collects all the artifacts and the log.
    public func generate() -> DactylOutput {
        var artifacts: [Artifact] = []
        var log = ""
        run(log: { log += $0 }, emit: { artifacts.append($0) })
        return DactylOutput(artifacts: artifacts, log: log)
    }
}
