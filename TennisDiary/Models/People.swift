import Foundation

nonisolated struct Coach: Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    var email = ""
    /// Required for coaches. Only their own players see it.
    var phone = ""
    var sports: [Sport]
    var club: String
    var city = SampleData.city
    var bio = ""
    var specialties = ""
}

nonisolated struct Player: Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    var email = ""
    /// Empty when not given. Only the player's own coaches see it.
    var phone = ""
    var sports: [Sport]
    var lastSession: Date?
    var openAdviceCount = 0
    /// The sport of the last session with the signed-in coach.
    var lastSport: Sport?

    var firstName: String { name.components(separatedBy: " ").first ?? name }
}

nonisolated struct JoinRequest: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let sentText: String
    var message = ""
}

nonisolated struct GroupMember: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let detail: String
    var isOwner = false
}
