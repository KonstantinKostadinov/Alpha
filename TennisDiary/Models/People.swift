import Foundation

nonisolated struct Coach: Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    var email = ""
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
}

nonisolated struct GroupMember: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let detail: String
    var isOwner = false
}
