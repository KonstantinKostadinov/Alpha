import Foundation

nonisolated struct Drill: Identifiable, Hashable, Sendable {
    var id = UUID()
    var title = ""
    var detail = ""
}

nonisolated struct PlayerLog: Hashable, Sendable {
    var rating: Int
    var text: String
    var isShared = true
}

nonisolated struct Training: Identifiable, Hashable, Sendable {
    struct CoachNote: Hashable, Sendable {
        let text: String
        let date: Date
    }

    let id: String
    let title: String
    var focus = ""
    let sport: Sport
    let coach: Coach
    let start: Date
    var minutes = 90
    var location = ""
    var drills: [Drill] = []
    var goal: String?
    var isDone = false
    var note: CoachNote?
    var log: PlayerLog?

    var end: Date { start.addingTimeInterval(Double(minutes) * 60) }
}

nonisolated struct AdviceItem: Identifiable, Hashable, Sendable {
    let id: Int
    let text: String
    let coachName: String
    let due: Date
    var trainingID: String?
    var isDone = false

    /// How close the deadline is, by calendar days.
    enum Urgency: Sendable { case later, soon, urgent }

    static func urgency(due: Date, now: Date) -> Urgency {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: due)).day ?? 0
        return days <= 1 ? .urgent : days == 2 ? .soon : .later
    }
}

/// One event in a player's history, as the coach sees it.
nonisolated struct TimelineEntry: Identifiable, Hashable, Sendable {
    enum Kind: Hashable, Sendable { case coached, solo, advice }

    let id: Int
    let kind: Kind
    let date: Date
    let title: String
    var sport: Sport?
    let detail: String
    let text: String
    var footer: String?
}
