import SwiftUI

@Observable
final class FindCoachesViewModel {
    enum Token: Hashable, Identifiable {
        case city(String), sport(Sport)
        var id: Self { self }
    }

    var query = ""
    var tokens: [Token]
    let available: [Token]
    private let coaches: [Coach]

    init(sports: [Sport], city: String, coaches: [Coach] = SampleData.coachResults) {
        let cities: [Token] = city.isEmpty ? [] : [.city(city)]
        tokens = cities + sports.map(Token.sport)
        available = cities + Sport.allCases.map(Token.sport)
        self.coaches = coaches
    }

    var results: [Coach] {
        let cities = tokens.compactMap { if case .city(let city) = $0 { city } else { nil } }
        let sports = tokens.compactMap { if case .sport(let sport) = $0 { sport } else { nil } }
        return coaches.filter { coach in
            (cities.isEmpty || cities.contains { $0.localizedCaseInsensitiveCompare(coach.city) == .orderedSame })
                && (sports.isEmpty || sports.contains(where: coach.sports.contains))
                && (query.isEmpty || coach.name.localizedStandardContains(query) || coach.club.localizedStandardContains(query))
        }
    }

    func toggle(_ token: Token) {
        if let index = tokens.firstIndex(of: token) { tokens.remove(at: index) } else { tokens.append(token) }
    }
}

struct FindCoachesView: View {
    @State private var model: FindCoachesViewModel
    @Environment(PlayerCoordinator.self) private var coordinator

    init(sports: [Sport], city: String) {
        _model = State(initialValue: FindCoachesViewModel(sports: sports, city: city))
    }

    var body: some View {
        List {
            if !coordinator.profile.coaches.isEmpty {
                Section { rows(coordinator.profile.coaches, showsClub: false) } header: { SectionHeader("Моите треньори") }
                AdSection(number: 1)
            }
            Section {
                if model.results.isEmpty {
                    ContentUnavailableView("Няма такива треньори", systemImage: "magnifyingglass", description: Text("Махни филтър или провери името."))
                }
                rows(model.results, showsClub: true)
            } header: {
                SectionHeader("Резултати")
            } footer: {
                SectionFooter("Спортовете ти са избрани по подразбиране — махни някой от полето за търсене. Показват се само треньори с публичен профил.")
            }
            AdSection(number: 2)
        }
        .navigationTitle("Треньори")
        .searchable(text: $model.query, tokens: $model.tokens, placement: .navigationBarDrawer(displayMode: .always), prompt: "Име или клуб") { token in
            switch token {
            case .city(let city): Label(city, systemImage: "mappin.and.ellipse")
            case .sport(let sport): Label { Text(sport.name) } icon: { sport.icon }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Филтри", systemImage: "line.3.horizontal.decrease") {
                    ForEach(model.available) { token in
                        Toggle(title(token), isOn: Binding { model.tokens.contains(token) } set: { _ in model.toggle(token) })
                    }
                }
            }
            ToolbarSpacer(.fixed, placement: .topBarTrailing)
            ToolbarItem(placement: .topBarTrailing) {
                Button("Имам код") { coordinator.sheet = .joinCode }
            }
        }
    }

    private func title(_ token: FindCoachesViewModel.Token) -> String {
        switch token {
        case .city(let city): city
        case .sport(let sport): sport.name
        }
    }

    private func rows(_ coaches: [Coach], showsClub: Bool) -> some View {
        ForEach(coaches) { coach in
            NavigationLink(value: PlayerCoordinator.Route.coach(coach)) {
                PersonRow(name: coach.name, sports: coach.sports, text: showsClub ? coach.clubOrCity : nil)
            }
        }
    }
}
