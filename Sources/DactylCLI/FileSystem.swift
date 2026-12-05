#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

public struct FileSystemError: Error, Equatable, CustomStringConvertible {
    public var description: String

    public init(_ description: String) {
        self.description = description
    }

    static func lastError(_ action: String, _ path: String) -> FileSystemError {
        let code = errno  // Before building the message, which can change errno.
        return FileSystemError("\(action) \(path): \(String(cString: strerror(code)))")
    }
}

/// Minimal file access with the C standard library, so the tool doesn't depend on Foundation.
public enum FileSystem {
    public static func joinPath(_ directory: String, _ name: String) -> String {
        if directory.isEmpty {
            return name
        }
        return directory.hasSuffix("/") ? directory + name : directory + "/" + name
    }

    public static func readFile(_ path: String) throws -> [UInt8] {
        guard let file = fopen(path, "rb") else {
            throw FileSystemError.lastError("cannot open", path)
        }
        defer { fclose(file) }
        var bytes: [UInt8] = []
        var chunk = [UInt8](repeating: 0, count: 1 << 16)
        while true {
            let count = chunk.withUnsafeMutableBytes { fread($0.baseAddress, 1, $0.count, file) }
            bytes.append(contentsOf: chunk[0..<count])
            if count < chunk.count {
                if ferror(file) != 0 {
                    throw FileSystemError.lastError("cannot read", path)
                }
                return bytes
            }
        }
    }

    public static func writeFile(_ bytes: [UInt8], to path: String) throws {
        guard let file = fopen(path, "wb") else {
            throw FileSystemError.lastError("cannot create", path)
        }
        let written = bytes.withUnsafeBytes { fwrite($0.baseAddress, 1, $0.count, file) }
        let writeFailed = written != bytes.count
        if fclose(file) != 0 || writeFailed {
            throw FileSystemError.lastError("cannot write", path)
        }
    }

    public static func isDirectory(_ path: String) -> Bool {
        fileType(path) == 0o040000  // S_IFDIR
    }

    public static func isFile(_ path: String) -> Bool {
        fileType(path) == 0o100000  // S_IFREG
    }

    private static func fileType(_ path: String) -> UInt32? {
        var info = stat()
        guard stat(path, &info) == 0 else {
            return nil
        }
        return UInt32(info.st_mode) & 0o170000  // S_IFMT
    }

    /// Creates `path` and any missing parents, like `mkdir -p`.
    public static func createDirectories(_ path: String) throws {
        if path.isEmpty || isDirectory(path) {
            return
        }
        var prefix = path.hasPrefix("/") ? "/" : ""
        for component in path.split(separator: "/") {
            prefix += component
            if !isDirectory(prefix), mkdir(prefix, 0o755) != 0, errno != EEXIST {
                throw FileSystemError.lastError("cannot create directory", prefix)
            }
            prefix += "/"
        }
        if !isDirectory(path) {
            throw FileSystemError("cannot create directory \(path): not a directory")
        }
    }
}
