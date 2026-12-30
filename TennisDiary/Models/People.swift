import Foundation

nonisolated struct Coach: Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    var email = ""
    /// Required for coaches. Only their own players see it.
    var phone = ""
    var sports: [Sport]
    /// Empty for a coach without a club.
    var club = ""
    var city = SampleData.city
    var bio = ""
    var specialties = ""

    /// "ТК Академик · София", or only the city.
    var place: String { club.isEmpty ? city : "\(club) · \(city)" }
    /// Where there is room for one of the two.
    var clubOrCity: String { club.isEmpty ? city : club }
}

nonisolated struct Player: Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    var email = ""
    /// Empty when not given. Only the player's own coaches see it.
    var phone = ""
    /// Empty when not given. Preselected when looking for a coach.
    var city = ""
    var sports: [Sport]
    var lastSession: Date?
    var openAdviceCount = 0
    /// The sport of the last session with the signed-in coach.
    var lastSport: Sport?

    var firstName: String { name.components(separatedBy: " ").first ?? name }
}

/// What a person types at sign-up.
nonisolated struct NewAccount: Hashable, Sendable {
    /// nil after Apple or Google sign-in, which already know the name and the email.
    var name: String?
    var email: String?
    var city: String
    var phone: String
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
