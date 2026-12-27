import Foundation
import Testing
@testable import ExyteChat

/// Раскладка ленты по дням за один проход обязана давать то же, что прежняя (фильтр по каждому дню).
struct MessageDaySectionsTests {
    private let users = ["me", "peer"].map {
        User(id: $0, name: $0, avatarURL: nil, avatarCachedImage: nil, isCurrentUser: $0 == "me")
    }

    private func messages(_ count: Int, step: TimeInterval) -> [Message] {
        let start = Date(timeIntervalSince1970: 1_772_000_000)
        return (0..<count).map { index in
            Message(
                id: "\(index)",
                user: users[(index / 3) % 2],
                createdAt: start.addingTimeInterval(TimeInterval(index) * step),
                text: "line \(index)"
            )
        }
    }

    /// Прежняя раскладка: дни по убыванию, внутри дня — порядок списка.
    private func expected(_ messages: [Message]) -> [[String]] {
        Set(messages.map { $0.createdAt.startOfDay() }).sorted().reversed().map { day in
            messages.filter { $0.createdAt.isSameDay(day) }.map(\.id)
        }
    }

    /// Шаг 7 часов на 300 сообщениях — почти три месяца, с переводом часов внутри.
    @Test(arguments: [60, 3_600, 25_200, 86_400, 200_000] as [TimeInterval])
    func sections_matchPerDayFilter(step: TimeInterval) {
        let list = messages(300, step: step)
        let days = list.groupedByDay()
        #expect(days.map { $0.messages.map(\.id) } == expected(list))
        #expect(days.map(\.date) == Set(list.map { $0.createdAt.startOfDay() }).sorted().reversed())
    }

    @Test func unsortedMessages_keepListOrderInsideDay() {
        var list = messages(60, step: 10_000)
        list.swapAt(3, 40)
        list.swapAt(10, 11)
        let days = list.groupedByDay()
        #expect(days.map { $0.messages.map(\.id) } == expected(list))
    }

    @Test func emptyList_hasNoSections() {
        #expect([Message]().groupedByDay().isEmpty)
    }

    @Test func uniqueIDs_detectDuplicates() {
        let list = messages(5, step: 60)
        #expect(list.hasUniqueIDs())
        #expect(!(list + [list[2]]).hasUniqueIDs())
    }
}
