//
//  File.swift
//  
//
//  Created by Alisa Mylnikova on 25.12.2023.
//

import Foundation

extension Array where Element: Identifiable {
    func hasUniqueIDs() -> Bool {
        var ids = Set<Element.ID>(minimumCapacity: count)
        return allSatisfy { ids.insert($0.id).inserted }
    }
}

extension Array where Element == Message {
    /// Сообщения по дням, новые дни первыми, внутри дня — порядок списка.
    ///
    /// Один проход: раньше на каждый день фильтровалась вся переписка с календарными
    /// сравнениями, а раскладка пересчитывается на каждой перерисовке чата.
    func groupedByDay() -> [(date: Date, messages: [Message])] {
        var messagesByDay: [Date: [Message]] = [:]
        var day: Range<Date>?
        for message in self {
            let current: Range<Date>
            if let day, day.contains(message.createdAt) {
                current = day
            } else {
                current = message.createdAt.dayRange()
                day = current
            }
            messagesByDay[current.lowerBound, default: []].append(message)
        }
        return messagesByDay.sorted { $0.key > $1.key }.map { (date: $0.key, messages: $0.value) }
    }
}
