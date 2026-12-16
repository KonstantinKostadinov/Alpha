import SwiftUI

@Observable
final class PlayerProfileViewModel {
    var player: Player
    var photo: Data?
    private(set) var coaches: [Coach]
    var requestedCoachIDs: Set<String> = []

    init(sports: [Sport], player: Player = SampleData.maria, coaches: [Coach] = SampleData.myCoaches) {
        var player = player
        player.sports = sports
        self.player = player
        self.coaches = coaches
    }

    func leave(_ coach: Coach) {
        coaches.removeAll { $0.id == coach.id }
    }
}

struct PlayerProfileView: View {
    let model: PlayerProfileViewModel
    @State private var coachToLeave: Coach?
    @State private var asksToLeave = false
    @Environment(AppCoordinator.self) private var app
    @Environment(PlayerCoordinator.self) private var coordinator

    var body: some View {
        List {
            AccountSection(name: model.player.name, detail: String(localized: "Играч · \(model.player.email)"), photo: model.photo) { coordinator.sheet = .editAccount }
            SportsSection(sports: model.player.sports, footer: "Историята ти остава, ако махнеш спорт.") { coordinator.sheet = .sports }
            if model.coaches.isEmpty { noCoaches } else { coaches }
            Section {
                Button { coordinator.sheet = .paywall } label: {
                    SettingsRow(title: "Без реклами", systemImage: "sparkles", value: app.isAdFree ? "Активен" : "Безплатен")
                }
                .buttonStyle(.plain)
                NavigationLink(value: PlayerCoordinator.Route.group) {
                    Label { Text("Моята група") } icon: { SymbolTile(systemImage: "person.2.fill") }
                }
            } header: { SectionHeader("Абонамент") }
            SettingsSections { coordinator.sheet = .deleteAccount }
        }
        .navigationTitle("Профил")
        .alert("Да напуснеш \(coachToLeave?.name ?? "")?", isPresented: $asksToLeave, presenting: coachToLeave) { coach in
            Button("Отказ", role: .cancel) { }
            Button("Напусни", role: .destructive) { withAnimation { model.leave(coach) } }
        } message: { _ in
            Text("Треньорът вече няма да вижда историята ти. Другите ти треньори запазват достъпа си.")
        }
    }

    private var coaches: some View {
        Section {
            ForEach(model.coaches) { coach in
                NavigationLink(value: PlayerCoordinator.Route.coach(coach)) {
                    PersonRow(name: coach.name, sports: coach.sports)
                }
                .swipeActions {
                    // No destructive role: it would remove the row before the alert is answered.
                    Button("Напусни") {
                        coachToLeave = coach
                        asksToLeave = true
                    }
                    .tint(.red)
                }
            }
            Button("Намери треньор") { coordinator.tab = .coaches }
        } header: { SectionHeader("Моите треньори") } footer: {
            SectionFooter("Плъзни наляво върху треньор, за да го напуснеш.")
        }
    }

    private var noCoaches: some View {
        Section {
            ContentUnavailableView("Още нямаш треньор", systemImage: "person.2", description: Text("Намери треньор или въведи кода, който ти е дал."))
            Button("Намери треньор") { coordinator.tab = .coaches }.frame(maxWidth: .infinity)
            Button("Имам код от треньор") { coordinator.sheet = .joinCode }.frame(maxWidth: .infinity)
        } header: { SectionHeader("Моите треньори") }
    }
}

#Preview("С треньори") {
    NavigationStack { PlayerProfileView(model: .init(sports: [.tennis, .padel])) }
        .environment(PlayerCoordinator(sports: [.tennis, .padel])).environment(AppCoordinator())
}
#Preview("Един спорт, без треньори") {
    NavigationStack { PlayerProfileView(model: .init(sports: [.tennis], coaches: [])) }
        .environment(PlayerCoordinator(sports: [.tennis])).environment(AppCoordinator())
}
