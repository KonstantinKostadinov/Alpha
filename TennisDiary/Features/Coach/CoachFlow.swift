import SwiftUI

@Observable
final class CoachCoordinator {
    enum Tab: Hashable { case calendar, players, profile }
    enum Route: Hashable { case training(CalendarEntry.ID), block(CalendarEntry.ID), player(Player), publicProfile }
    enum Sheet: Identifiable, Hashable {
        case training(player: Player?, entry: CalendarEntry?)
        case review(CalendarEntry)
        case block(CalendarEntry?)
        case invite, sports, editAccount, editPublicProfile, deleteAccount
        var id: Self { self }
    }

    var tab = Tab.calendar
    var calendarPath: [Route] = []
    var playersPath: [Route] = []
    var profilePath: [Route] = []
    var sheet: Sheet?

    // Shared by several screens, so they live as long as the signed-in coach.
    let calendar = CalendarViewModel()
    let profile: CoachAccountViewModel

    init(sports: [Sport], coach: Coach = SampleData.georgi) {
        profile = CoachAccountViewModel(sports: sports, coach: coach)
    }
}

struct CoachFlowView: View {
    @Bindable var coordinator: CoachCoordinator

    var body: some View {
        TabView(selection: $coordinator.tab) {
            Tab("Календар", systemImage: "calendar", value: .calendar) {
                stack($coordinator.calendarPath) { CalendarView(model: coordinator.calendar, coachSports: coordinator.profile.coach.sports) }
            }
            Tab("Играчи", systemImage: "person.2.fill", value: .players) {
                stack($coordinator.playersPath) { PlayersView() }
            }
            Tab("Профил", systemImage: "person.crop.circle.fill", value: .profile) {
                stack($coordinator.profilePath) { CoachAccountView(model: coordinator.profile) }
            }
        }
        .environment(coordinator)
        .sheet(item: $coordinator.sheet) { content(of: $0).environment(coordinator) }
    }

    @ViewBuilder private func content(of sheet: CoachCoordinator.Sheet) -> some View {
        let profile = coordinator.profile
        let calendar = coordinator.calendar
        switch sheet {
        case .training(let player, let entry):
            EditTrainingView(
                model: EditTrainingViewModel(coachSports: profile.coach.sports, player: player ?? SampleData.maria, entry: entry, day: calendar.selectedDay),
                save: calendar.save
            )
        case .review(let entry):
            if let training = entry.training {
                ReviewView(
                    model: ReviewViewModel(training: training, end: entry.end, nextTraining: calendar.nextTraining(with: training.player, after: entry.end))
                ) { calendar.save($0, for: entry.id) }
            }
        case .block(let entry):
            EditBlockView(model: EditBlockViewModel(entry: entry, day: calendar.selectedDay, booked: calendar.bookedTrainings), save: calendar.save)
        case .invite: InviteView()
        case .sports:
            SportsSheet(
                model: SportsViewModel(sports: profile.coach.sports, upcoming: calendar.upcomingTrainings),
                footer: "Играчите те намират в търсенето по тези спортове."
            ) { profile.coach.sports = $0 }
        case .editAccount:
            EditAccountView(role: .coach, name: profile.coach.name, email: profile.coach.email, phone: profile.coach.phone, photo: profile.photo) {
                profile.coach.name = $0
                profile.coach.phone = $1
                profile.photo = $3
            }
        case .editPublicProfile: EditPublicProfileView(coach: profile.coach) { profile.coach = $0 }
        case .deleteAccount: DeleteAccountView(model: DeleteAccountViewModel(role: .coach, email: profile.coach.email))
        }
    }

    private func stack(_ path: Binding<[CoachCoordinator.Route]>, @ViewBuilder root: () -> some View) -> some View {
        NavigationStack(path: path) {
            root().navigationDestination(for: CoachCoordinator.Route.self) { route in
                switch route {
                case .training(let id): CoachTrainingView(id: id)
                case .block(let id): CoachBlockView(id: id)
                case .player(let player): PlayerProgressView(player: player)
                case .publicProfile:
                    CoachProfileView(coach: coordinator.profile.coach, photo: coordinator.profile.photo, edit: { coordinator.sheet = .editPublicProfile })
                }
            }
        }
    }
}
