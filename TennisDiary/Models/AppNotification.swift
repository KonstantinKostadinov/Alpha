import Foundation

nonisolated struct AppNotification: Identifiable, Hashable, Sendable {
    /// Where a tap leads.
    enum Target: Hashable, Sendable {
        case training(Training), advice, coach(Coach)
    }

    let id: Int
    let title: String
    let text: String
    let date: Date
    let target: Target
    var isRead = false
}
