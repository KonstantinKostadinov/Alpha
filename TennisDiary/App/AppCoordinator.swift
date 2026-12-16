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
    func signIn(as role: Role, sports: Set<Sport> = Set(Sport.allCases)) {
        isAdFree = false
        let sports = Sport.allCases.filter(sports.contains)
        flow = switch role {
        case .player: .player(PlayerCoordinator(sports: sports))
        case .coach: .coach(CoachCoordinator(sports: sports))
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
