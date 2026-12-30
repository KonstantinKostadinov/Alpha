import SwiftUI

@Observable
final class PlayerCoordinator {
    enum Tab: Hashable { case home, diary, advice, coaches, profile }
    enum Route: Hashable { case training(Training), coach(Coach), group, notifications }
    enum Sheet: Identifiable, Hashable {
        case joinCode, paywall, sports, editAccount, deleteAccount
        case trainingLog(Training)
        case joinRequest(Coach)
        /// nil for a new one.
        case soloSession(SoloSession?)
        var id: Self { self }
    }

    var tab = Tab.home
    var homePath: [Route] = []
    var diaryPath: [Route] = []
    var coachesPath: [Route] = []
    var profilePath: [Route] = []
    var sheet: Sheet?

    // Shared by several tabs, so they live as long as the signed-in player.
    let advice = AdviceViewModel()
    let notifications = NotificationsViewModel()
    let diary = DiaryViewModel()
    let profile: PlayerProfileViewModel

    init(sports: [Sport], player: Player = SampleData.maria) {
        profile = PlayerProfileViewModel(sports: sports, player: player)
    }

    func open(_ target: AppNotification.Target) {
        switch target {
        case .training(let training): homePath.append(.training(training))
        case .coach(let coach): homePath.append(.coach(coach))
        case .advice: tab = .advice
        }
    }
}

struct PlayerFlowView: View {
    @Bindable var coordinator: PlayerCoordinator

    var body: some View {
        TabView(selection: $coordinator.tab) {
            Tab("Начало", systemImage: "house.fill", value: .home) {
                stack($coordinator.homePath) { HomeView() }
            }
            Tab("Дневник", systemImage: "book.fill", value: .diary) {
                stack($coordinator.diaryPath) { DiaryView(model: coordinator.diary) }
            }
            Tab("Съвети", systemImage: "checklist", value: .advice) {
                NavigationStack { AdviceView(model: coordinator.advice) }
            }
            .badge(coordinator.advice.openCount)
            Tab("Треньори", systemImage: "person.2.fill", value: .coaches) {
                let player = coordinator.profile.player
                stack($coordinator.coachesPath) {
                    // A new city or sport in the profile starts the search again with it.
                    FindCoachesView(sports: player.sports, city: player.city).id([player.city] + player.sports.map(\.rawValue))
                }
            }
            Tab("Профил", systemImage: "person.crop.circle.fill", value: .profile) {
                stack($coordinator.profilePath) { PlayerProfileView(model: coordinator.profile) }
            }
        }
        .environment(coordinator)
        .sheet(item: $coordinator.sheet) { sheet in
            Group {
                switch sheet {
                case .soloSession(let session):
                    LogSessionView(model: LogSessionViewModel(sports: coordinator.profile.player.sports, session: session)) {
                        coordinator.diary.save($0)
                        // Shows where the new session went.
                        if session == nil { coordinator.tab = .diary }
                    } delete: {
                        if let session { coordinator.diary.delete(session.id) }
                    }
                case .joinCode: JoinCodeView()
                case .joinRequest(let coach):
                    // shortcut: the message is dropped, send it with POST /join-requests when the API exists
                    JoinRequestView(coach: coach) { _ in coordinator.profile.requestedCoachIDs.insert(coach.id) }
                case .paywall: PaywallView()
                case .sports:
                    SportsSheet(model: SportsViewModel(sports: coordinator.profile.player.sports), footer: "Историята ти остава, ако махнеш спорт.") {
                        coordinator.profile.player.sports = $0
                    }
                case .trainingLog(let training):
                    TrainingLogView(training: training, log: coordinator.diary.logs[training.id]) { coordinator.diary.logs[training.id] = $0 }
                case .editAccount:
                    let profile = coordinator.profile
                    EditAccountView(
                        role: .player, name: profile.player.name, email: profile.player.email, phone: profile.player.phone, city: profile.player.city,
                        photo: profile.photo
                    ) {
                        profile.player.name = $0
                        profile.player.phone = $1
                        profile.player.city = $2
                        profile.photo = $3
                    }
                case .deleteAccount: DeleteAccountView(model: DeleteAccountViewModel(role: .player, email: coordinator.profile.player.email))
                }
            }
            .environment(coordinator)
        }
    }

    private func stack(_ path: Binding<[PlayerCoordinator.Route]>, @ViewBuilder root: () -> some View) -> some View {
        NavigationStack(path: path) {
            root().navigationDestination(for: PlayerCoordinator.Route.self) { route in
                switch route {
                case .training(let training): TrainingDetailView(training: training)
                case .coach(let coach): coachProfile(coach)
                case .group: GroupView()
                case .notifications: NotificationsView(model: coordinator.notifications)
                }
            }
        }
    }

    private func coachProfile(_ coach: Coach) -> some View {
        let profile = coordinator.profile
        let isLinked = profile.coaches.contains { $0.id == coach.id }
        return CoachProfileView(
            coach: coach,
            isRequested: isLinked ? nil : Bindable(profile).requestedCoachIDs.contains(coach.id),
            request: { coordinator.sheet = .joinRequest(coach) },
            enterCode: { coordinator.sheet = .joinCode },
            showsPhone: isLinked
        )
    }
}

extension Binding<Set<String>> {
    func contains(_ element: String) -> Binding<Bool> {
        Binding<Bool> {
            wrappedValue.contains(element)
        } set: { isOn in
            if isOn { wrappedValue.insert(element) } else { wrappedValue.remove(element) }
        }
    }
}
