import Foundation

/// Последняя раскладка ленты по дням.
///
/// `ChatView` создаётся заново на каждый рендер родителя, в том числе когда
/// сообщения не менялись. Сравнивается не содержимое, а сам буфер массива:
/// `Message.==` не учитывает замыкания, и по равенству можно было бы отдать
/// ячейкам обработчики прошлого экрана.
final class MessagesSectionsMemo: @unchecked Sendable {
    static let shared = MessagesSectionsMemo()

    private struct Entry {
        /// Массив удерживается, поэтому его адрес не достанется другому.
        let messages: [Message]
        let chatType: ChatType
        let replyMode: ReplyMode
        let calendar: Calendar
        let sections: [MessagesSection]
    }

    private let lock = NSLock()
    private var last: Entry?

    func sections(
        for messages: [Message],
        chatType: ChatType,
        replyMode: ReplyMode,
        build: () -> [MessagesSection]
    ) -> [MessagesSection] {
        lock.lock()
        defer { lock.unlock() }
        let calendar = Calendar.current
        if let last, last.chatType == chatType, last.replyMode == replyMode,
           last.calendar == calendar, Self.isSameBuffer(last.messages, messages) {
            return last.sections
        }
        let sections = build()
        last = Entry(messages: messages, chatType: chatType, replyMode: replyMode, calendar: calendar, sections: sections)
        return sections
    }

    private static func isSameBuffer(_ lhs: [Message], _ rhs: [Message]) -> Bool {
        lhs.count == rhs.count && lhs.withUnsafeBufferPointer { left in
            rhs.withUnsafeBufferPointer { left.baseAddress == $0.baseAddress }
        }
    }
}
