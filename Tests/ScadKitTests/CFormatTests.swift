import ScadKit
import XCTest

/// `CFormat.fixed` formats `%.3f` with integer arithmetic; `libcFixed` asks the C library.
final class CFormatTests: XCTestCase {
    func testFixedMatchesLibcForEdgeCases() {
        let values: [Double] = [
            0, -0.0, 1, -1, 0.5, 0.0625, 0.1875, -0.0625, 0.3125, 2.5625,  // Exact ties round to even.
            0.0005, 0.0015, 0.00049, -0.00049, 0x1p-11, -0x1p-11, 2.675, -0.9995, 1e-7, -1e-7,
            123456789.123456, 1e9, 0x1p50 - 0.125, 0x1p50, 0x1p53 + 2, 1e300, -1e300,
            .leastNonzeroMagnitude, .greatestFiniteMagnitude, .infinity, -.infinity, .nan,
        ]
        for precision in [0, 1, 3, 6] {
            for value in values {
                XCTAssertEqual(
                    CFormat.fixed(value, precision: precision),
                    CFormat.libcFixed(value, precision: precision),
                    "value \(value) precision \(precision)"
                )
            }
        }
        XCTAssertEqual(CFormat.fixed(-0.0), "-0.000")
        XCTAssertEqual(CFormat.fixed(0.0625), "0.062")
        XCTAssertEqual(CFormat.fixed(0.1875), "0.188")
    }

    func testFixedMatchesLibcForRandomValues() {
        var random = SplitMix64(seed: 0x5eed)
        var mismatches: [String] = []
        for _ in 0..<50_000 {
            // Random bit patterns cover every exponent; scaled integers and sixteenths hit the ties.
            let candidates = [
                Double(bitPattern: random.next()),
                Double(Int64(bitPattern: random.next()) % 10_000_000) / 1000,
                Double(Int64(bitPattern: random.next()) % 100_000) / 16,
                Double(Int64(bitPattern: random.next()) >> 11) * 0x1p-30,
            ]
            for value in candidates {
                let expected = CFormat.libcFixed(value)
                let actual = CFormat.fixed(value)
                if actual != expected, mismatches.count < 10 {
                    mismatches.append("\(value): \(actual) instead of \(expected)")
                }
            }
        }
        XCTAssertEqual(mismatches, [])
    }

    func testDecimal() {
        XCTAssertEqual(CFormat.decimal(0), "0")
        XCTAssertEqual(CFormat.decimal(20), "20")
        XCTAssertEqual(CFormat.decimal(-1), "-1")
        XCTAssertEqual(CFormat.decimal(Int.max), "\(Int.max)")
        XCTAssertEqual(CFormat.decimal(Int.min), "\(Int.min)")
    }
}

/// A small deterministic random number generator, so failures reproduce.
private struct SplitMix64 {
    var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9e37_79b9_7f4a_7c15
        var z = state
        z = (z ^ (z >> 30)) &* 0xbf58_476d_1ce4_e5b9
        z = (z ^ (z >> 27)) &* 0x94d0_49bb_1331_11eb
        return z ^ (z >> 31)
    }
}
