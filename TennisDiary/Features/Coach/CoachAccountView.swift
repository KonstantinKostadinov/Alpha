import SwiftUI

@Observable
final class CoachAccountViewModel {
    var coach: Coach
    var photo: Data?
    var isListed = true

    init(sports: [Sport], coach: Coach = SampleData.georgi) {
        var coach = coach
        coach.sports = sports
        self.coach = coach
    }
}

struct CoachAccountView: View {
    @Bindable var model: CoachAccountViewModel
    @Environment(CoachCoordinator.self) private var coordinator

    var body: some View {
        List {
            AccountSection(name: model.coach.name, detail: String(localized: "Треньор · \(model.coach.email)"), photo: model.photo) { coordinator.sheet = .editAccount }
            SportsSection(sports: model.coach.sports, footer: "Играчите те намират в търсенето по тези спортове.") { coordinator.sheet = .sports }
            Section {
                Toggle("Показвай ме в търсенето", isOn: $model.isListed).tint(.green)
                NavigationLink(value: CoachCoordinator.Route.publicProfile) {
                    LabeledContent("Публичен профил", value: String(localized: "Клуб, град, био"))
                }
            } header: { SectionHeader("Публичен профил") }
            SettingsSections { coordinator.sheet = .deleteAccount }
        }
        .navigationTitle("Профил")
    }
}

#Preview {
    NavigationStack { CoachAccountView(model: .init(sports: [.tennis, .padel])) }
        .environment(CoachCoordinator(sports: [.tennis, .padel])).environment(AppCoordinator())
}
