#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Unbuffered writes to the standard streams through POSIX `write`.
public enum Console {
    public static func standardOutput(_ text: String) {
        writeAll(1, text)
    }

    public static func standardError(_ text: String) {
        writeAll(2, text)
    }

    private static func writeAll(_ descriptor: Int32, _ text: String) {
        var text = text
        text.withUTF8 { buffer in
            guard var address = buffer.baseAddress else {
                return
            }
            var remaining = buffer.count
            while remaining > 0 {
                let written = write(descriptor, address, remaining)
                if written < 0 {
                    if errno == EINTR {
                        continue
                    }
                    return
                }
                address += written
                remaining -= written
            }
        }
    }
}
