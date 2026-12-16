import Foundation

/// A practice without a coach.
nonisolated struct SoloSession: Identifiable, Hashable, Sendable {
    var id = UUID().uuidString
    var sport: Sport
    var start: Date
    var minutes = 60
    var focus = ""
    /// 0 when not rated.
    var rating = 0
    var notes = ""
    var isShared = true
}

/// One row in the player's diary.
nonisolated enum DiaryEntry: Identifiable, Hashable, Sendable {
    case coached(Training), solo(SoloSession)

    var id: String {
        switch self { case .coached(let training): "coached-\(training.id)"; case .solo(let session): "solo-\(session.id)" }
    }

    var title: String {
        switch self { case .coached(let training): training.title; case .solo(let session): session.focus }
    }

    var sport: Sport {
        switch self { case .coached(let training): training.sport; case .solo(let session): session.sport }
    }

    var start: Date {
        switch self { case .coached(let training): training.start; case .solo(let session): session.start }
    }

    var minutes: Int {
        switch self { case .coached(let training): training.minutes; case .solo(let session): session.minutes }
    }
}
