//
//  Created by Alex.M on 04.07.2022.
//

import Foundation

extension Date {
    func startOfDay() -> Date {
        Calendar.current.startOfDay(for: self)
    }

    /// Сутки, в которые попадает дата (в день перевода часов — 23 или 25 часов).
    func dayRange(calendar: Calendar = .current) -> Range<Date> {
        let start = calendar.startOfDay(for: self)
        let next = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        return start..<calendar.startOfDay(for: next)
    }

    func isSameDay(_ date: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: date)
    }
}
