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
