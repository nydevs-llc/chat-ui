import XCTest
@testable import ExyteChat

final class MessagesSectionsMemoTests: XCTestCase {
    private func message(_ id: String, text: String = "Hi") -> Message {
        Message(
            id: id,
            user: User(id: "1", name: "A", avatarURL: nil, avatarCachedImage: nil, isCurrentUser: false),
            createdAt: Date(timeIntervalSince1970: 1_700_000_000),
            text: text
        )
    }

    func testSameArrayIsBuiltOnce() {
        let memo = MessagesSectionsMemo()
        let messages = [message("1"), message("2")]
        var builds = 0
        for _ in 0..<3 {
            _ = memo.sections(for: messages, chatType: .conversation, replyMode: .quote) { builds += 1; return [] }
        }
        XCTAssertEqual(builds, 1)
    }

    func testEqualButDifferentArrayIsRebuilt() {
        let memo = MessagesSectionsMemo()
        var builds = 0
        for _ in 0..<2 {
            _ = memo.sections(for: [message("1")], chatType: .conversation, replyMode: .quote) { builds += 1; return [] }
        }
        XCTAssertEqual(builds, 2)
    }

    func testMutatedArrayIsRebuilt() {
        let memo = MessagesSectionsMemo()
        var messages = [message("1")]
        var builds = 0
        _ = memo.sections(for: messages, chatType: .conversation, replyMode: .quote) { builds += 1; return [] }
        messages[0].text = "Edited"
        _ = memo.sections(for: messages, chatType: .conversation, replyMode: .quote) { builds += 1; return [] }
        XCTAssertEqual(builds, 2)
    }
}
