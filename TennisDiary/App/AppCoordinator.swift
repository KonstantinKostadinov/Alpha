import Observation

@Observable
final class AppCoordinator {
    enum Flow {
        case auth(AuthCoordinator)
        case player(PlayerCoordinator)
        case coach(CoachCoordinator)
    }

    private(set) var flow: Flow = .auth(AuthCoordinator())
    var isAdFree = false
    var showsAccountDeleted = false

    /// A new child coordinator per sign-in, so nothing from the previous account survives.
    /// The rest of a new account comes from the dummy data.
    func signIn(as role: Role, sports: Set<Sport> = Set(Sport.allCases), new: NewAccount? = nil) {
        isAdFree = false
        let sports = Sport.allCases.filter(sports.contains)
        switch role {
        case .player:
            var player = SampleData.maria
            if let new { (player.name, player.email, player.city, player.phone) = (new.name ?? player.name, new.email ?? player.email, new.city, new.phone) }
            flow = .player(PlayerCoordinator(sports: sports, player: player))
        case .coach:
            var coach = SampleData.georgi
            if let new { (coach.name, coach.email, coach.city, coach.phone) = (new.name ?? coach.name, new.email ?? coach.email, new.city, new.phone) }
            flow = .coach(CoachCoordinator(sports: sports, coach: coach))
        }
    }

    func signOut() {
        flow = .auth(AuthCoordinator())
    }

    func accountDeleted() {
        signOut()
        showsAccountDeleted = true
    }
}
