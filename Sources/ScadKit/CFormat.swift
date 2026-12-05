#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// C `printf`-compatible number formatting.
///
/// The C++ generator prints every coordinate with `fprintf("%.3f")`. To produce byte-identical
/// files, `%.3f` is implemented with exact integer arithmetic (correctly rounded, ties-to-even,
/// which is what glibc and Apple's libc do), and every other case is delegated to the platform's
/// `vsnprintf`.
public enum CFormat {
    /// Equivalent to `printf("%.<precision>f", value)`.
    public static func fixed(_ value: Double, precision: Int = 3) -> String {
        var bytes: [UInt8] = []
        appendFixed(value, precision: precision, to: &bytes)
        return String(decoding: bytes, as: UTF8.self)
    }

    /// Formats with the C library's `vsnprintf` only. This is the reference `fixed` is tested against.
    public static func libcFixed(_ value: Double, precision: Int = 3) -> String {
        var bytes: [UInt8] = []
        appendLibcFixed(value, precision: precision, to: &bytes)
        return String(decoding: bytes, as: UTF8.self)
    }

    /// Equivalent to `printf("%d", value)`.
    public static func decimal(_ value: Int) -> String {
        var bytes: [UInt8] = []
        appendDecimal(value, to: &bytes)
        return String(decoding: bytes, as: UTF8.self)
    }

    static func appendFixed(_ value: Double, precision: Int, to bytes: inout [UInt8]) {
        if precision == 3, appendFixed3(value, to: &bytes) {
            return
        }
        appendLibcFixed(value, precision: precision, to: &bytes)
    }

    static func appendDecimal(_ value: Int, to bytes: inout [UInt8]) {
        if value < 0 {
            bytes.append(UInt8(ascii: "-"))
        }
        appendUnsigned(value.magnitude, to: &bytes)
    }

    /// Exact `%.3f` for |value| < 2^50. Returns false (writing nothing) for anything else.
    private static func appendFixed3(_ value: Double, to bytes: inout [UInt8]) -> Bool {
        let magnitude = value.magnitude
        guard magnitude < 0x1p50 else {
            return false  // Also rejects infinity and NaN.
        }
        // magnitude * 1000 rounded to the nearest integer, ties to even. Anything below 2^-11 is
        // below 0.0005 and rounds to zero.
        var thousandths: UInt64 = 0
        if magnitude >= 0x1p-11 {
            // magnitude == significand * 2^-shift with 3 <= shift <= 63.
            let significand: UInt64 = (1 << 52) | magnitude.significandBitPattern
            let shift = UInt64(52 - Int(magnitude.exponent))
            let scaled = significand * 1000  // < 2^63
            let quotient = scaled >> shift
            let remainder = scaled & ((1 << shift) - 1)
            let half: UInt64 = 1 << (shift - 1)
            thousandths = quotient
            if remainder > half || (remainder == half && quotient & 1 == 1) {
                thousandths += 1
            }
        }
        if value.sign == .minus {
            bytes.append(UInt8(ascii: "-"))  // printf keeps the sign of -0.0 and of tiny negatives.
        }
        appendUnsigned(UInt(thousandths / 1000), to: &bytes)
        let fraction = thousandths % 1000
        bytes.append(UInt8(ascii: "."))
        bytes.append(UInt8(ascii: "0") + UInt8(fraction / 100))
        bytes.append(UInt8(ascii: "0") + UInt8(fraction / 10 % 10))
        bytes.append(UInt8(ascii: "0") + UInt8(fraction % 10))
        return true
    }

    private static func appendUnsigned(_ value: UInt, to bytes: inout [UInt8]) {
        var digitCount = 1
        var probe = value
        while probe >= 10 {
            probe /= 10
            digitCount += 1
        }
        let start = bytes.count
        bytes.append(contentsOf: repeatElement(UInt8(ascii: "0"), count: digitCount))
        var remaining = value
        var index = start + digitCount - 1
        while remaining > 0 {
            bytes[index] = UInt8(ascii: "0") + UInt8(remaining % 10)
            remaining /= 10
            index -= 1
        }
    }

    private static func appendLibcFixed(_ value: Double, precision: Int, to bytes: inout [UInt8]) {
        let arguments: [CVarArg] = [Int32(clamping: precision), value]
        var capacity = 128
        while true {
            let length: Int = withUnsafeTemporaryAllocation(of: CChar.self, capacity: capacity) { buffer in
                let written = withVaList(arguments) { vsnprintf(buffer.baseAddress, capacity, "%.*f", $0) }
                let length = Int(written)
                if length >= 0 && length < capacity {
                    bytes.append(contentsOf: UnsafeRawBufferPointer(buffer).prefix(length))
                }
                return length
            }
            if length < capacity {
                return  // Done, or a formatting error (negative length) which writes nothing.
            }
            capacity = length + 1
        }
    }
}
