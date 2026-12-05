import DactylCLI
import XCTest

final class SHA256Tests: XCTestCase {
    func testKnownDigests() {
        XCTAssertEqual(
            SHA256.hexDigest([]),
            "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
        )
        XCTAssertEqual(
            SHA256.hexDigest(Array("abc".utf8)),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        )
        // 56 bytes: the length no longer fits in the first block's padding.
        XCTAssertEqual(
            SHA256.hexDigest(Array("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq".utf8)),
            "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1"
        )
        XCTAssertEqual(
            SHA256.hexDigest([UInt8](repeating: UInt8(ascii: "a"), count: 1_000_000)),
            "cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0"
        )
    }

    func testIncrementalUpdatesMatchOneShot() {
        let bytes = (0..<5000).map { UInt8(truncatingIfNeeded: $0 &* 31 &+ $0 >> 7) }
        let expected = SHA256.hexDigest(bytes)
        for chunkSize in [1, 3, 63, 64, 65, 127, 1000] {
            var hasher = SHA256()
            var start = 0
            while start < bytes.count {
                let end = min(start + chunkSize, bytes.count)
                hasher.update(Array(bytes[start..<end]))
                start = end
            }
            XCTAssertEqual(hasher.hexDigest(), expected, "chunk size \(chunkSize)")
            // Finalizing doesn't consume the state.
            XCTAssertEqual(hasher.hexDigest(), expected, "chunk size \(chunkSize)")
        }

        var text = SHA256()
        text.update("ab")
        text.update("")
        text.update("c")
        XCTAssertEqual(text.hexDigest(), SHA256.hexDigest(Array("abc".utf8)))
    }
}
