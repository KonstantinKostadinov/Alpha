import Foundation

/// Bulgarian uses fixed patterns from the design, because the system style writes "18:00 ч." and "7.12".
/// Every other language follows the system, including the 12 or 24-hour clock.
extension Date {
    /// "18:00" or "6:00 PM"
    nonisolated var time: String {
        text(.dateTime.hour().minute(), bulgarian: "\(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits)")
    }

    /// "7 дек"
    nonisolated var dayMonth: String {
        text(.dateTime.day().month(.abbreviated), bulgarian: "\(day: .defaultDigits) \(month: .abbreviated)")
    }

    /// "пн, 7 дек"
    nonisolated var shortDay: String {
        text(
            .dateTime.weekday(.abbreviated).day().month(.abbreviated),
            bulgarian: "\(weekday: .abbreviated), \(day: .defaultDigits) \(month: .abbreviated)"
        )
    }

    /// "Четвъртък, 10 декември"
    nonisolated var longDay: String {
        text(.dateTime.weekday(.wide).day().month(.wide), bulgarian: "\(weekday: .wide), \(day: .defaultDigits) \(month: .wide)").capitalizedFirst
    }

    /// "Декември 2026"
    nonisolated var monthYear: String {
        text(.dateTime.month(.wide).year(), bulgarian: "\(standaloneMonth: .wide) \(year: .defaultDigits)").capitalizedFirst
    }

    /// "пн"
    nonisolated var weekday: String { formatted(.dateTime.weekday(.abbreviated)) }

    nonisolated func timeRange(to end: Date) -> String { "\(time)–\(end.time)" }

    /// "утре" or "пт, 11 дек"
    nonisolated func relativeDay(to now: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDate(self, inSameDayAs: now) { return String(localized: "днес") }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: now), calendar.isDate(self, inSameDayAs: tomorrow) {
            return String(localized: "утре")
        }
        return shortDay
    }

    private nonisolated func text(_ style: Date.FormatStyle, bulgarian: Date.FormatString) -> String {
        guard Locale.current.language.languageCode == .bulgarian else { return formatted(style) }
        return formatted(Date.VerbatimFormatStyle(format: bulgarian, locale: .current, timeZone: .current, calendar: .current))
    }
}

extension String {
    nonisolated var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}
