#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif
import XCTest

/// Reads `Tests/KeyGeometryTests/Fixtures/<name>`, written by `scripts/fixtures.cc`.
func readFixture(_ name: String) throws -> [UInt8] {
    var directory = #filePath
    while let last = directory.last, last != "/" {
        directory.removeLast()
    }
    let path = directory + "Fixtures/" + name
    guard let file = fopen(path, "rb") else {
        throw FixtureError(message: "cannot open \(path)")
    }
    defer { fclose(file) }
    var bytes: [UInt8] = []
    var buffer = [UInt8](repeating: 0, count: 1 << 16)
    while true {
        let count = buffer.withUnsafeMutableBytes { fread($0.baseAddress, 1, $0.count, file) }
        if count == 0 {
            break
        }
        bytes.append(contentsOf: buffer[..<count])
    }
    if ferror(file) != 0 {
        throw FixtureError(message: "cannot read \(path)")
    }
    return bytes
}

struct FixtureError: Error, CustomStringConvertible {
    var message: String

    var description: String {
        message
    }
}

/// Fails with the first differing line, which is far more useful than a 100 KB string diff.
func assertMatchesFixture(_ actual: [UInt8], _ name: String, file: StaticString = #filePath, line: UInt = #line) {
    let expected: [UInt8]
    do {
        expected = try readFixture(name)
    } catch {
        XCTFail("\(error)", file: file, line: line)
        return
    }
    guard actual != expected else {
        return
    }
    let newline = UInt8(ascii: "\n")
    let expectedLines = expected.split(separator: newline, omittingEmptySubsequences: false)
    let actualLines = actual.split(separator: newline, omittingEmptySubsequences: false)
    var index = 0
    while index < expectedLines.count, index < actualLines.count, expectedLines[index] == actualLines[index] {
        index += 1
    }
    func text(_ lines: [ArraySlice<UInt8>]) -> String {
        index < lines.count ? String(decoding: lines[index], as: UTF8.self) : "<end of file>"
    }
    XCTFail(
        """
        \(name) differs from the C++ output at line \(index + 1)
          expected: \(text(expectedLines))
          actual:   \(text(actualLines))
        """,
        file: file,
        line: line
    )
}
