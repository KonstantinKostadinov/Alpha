import Foundation

/// One row in the coach's day: a training or the coach's own block.
nonisolated struct CalendarEntry: Identifiable, Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        case training(CoachedTraining)
        case block(Block)
    }

    var id = UUID().uuidString
    var start: Date
    var end: Date
    var kind: Kind

    var title: String {
        switch kind {
        case .training(let training): training.player.name
        case .block(let block): block.kind.name
        }
    }

    var training: CoachedTraining? {
        if case .training(let training) = kind { training } else { nil }
    }

    var player: Player? { training?.player }
    var sport: Sport? { training?.sport }

    /// From midnight to midnight, one or more days.
    var isAllDay: Bool { [start, end].allSatisfy { Calendar.current.startOfDay(for: $0) == $0 } }

    /// "Четвъртък, 10 декември · 12:30–14:00", "Чт, 24 дек – сб, 26 дек" or "Пн, 7 дек, 18:00 – вт, 8 дек, 09:00"
    var timeText: String {
        // An all-day entry ends at the next midnight, but people expect to see its last day.
        let last = isAllDay ? end.addingTimeInterval(-60) : end
        if Calendar.current.isDate(start, inSameDayAs: last) {
            return "\(start.longDay) · \(isAllDay ? String(localized: "Цял ден") : start.timeRange(to: end))"
        }
        let text = isAllDay ? "\(start.shortDay) – \(last.shortDay)" : "\(start.shortDay), \(start.time) – \(end.shortDay), \(end.time)"
        return text.capitalizedFirst
    }
}

nonisolated struct CoachedTraining: Hashable, Sendable {
    /// What the coach writes after the training.
    struct Review: Hashable, Sendable {
        var note: String
        var advice: [AdviceDraft]
        var due: Date
    }

    var player: Player
    var sport: Sport
    var location = SampleData.court
    var focus = ""
    var drills: [Drill] = []
    var goal = ""
    var review: Review?
    var log: PlayerLog?

    var hasPlan: Bool { !focus.isEmpty || !drills.isEmpty }
}

nonisolated struct AdviceDraft: Identifiable, Hashable, Sendable {
    var id = UUID()
    var text = ""
}

nonisolated struct Block: Hashable, Sendable {
    enum Kind: CaseIterable, Identifiable, Sendable {
        case court, timeOff, other

        var id: Self { self }

        var name: String {
            switch self {
            case .court: String(localized: "Резервация на корт")
            case .timeOff: String(localized: "Почивка")
            case .other: String(localized: "Друго")
            }
        }
    }

    var kind = Kind.court
    var note = ""
}
