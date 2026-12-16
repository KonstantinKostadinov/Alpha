import SwiftUI

@Observable
final class SportsViewModel {
    private(set) var selection: Set<Sport>
    private(set) var showsLastSportError = false
    /// The sport waiting for "are you sure?".
    var pendingRemoval: Sport?
    /// Upcoming trainings per sport. Empty for players, who remove a sport without a question.
    private let upcoming: [Sport: Int]

    init(sports: [Sport], upcoming: [Sport: Int] = [:]) {
        selection = Set(sports)
        self.upcoming = upcoming
    }

    var sports: [Sport] { Sport.allCases.filter(selection.contains) }

    func removalMessage(for sport: Sport) -> String {
        let name = sport.name.lowercased()
        return String(localized: "Имаш \(upcoming[sport, default: 0]) предстоящи тренировки по \(name). Те остават, докато не ги отмениш. Няма да излизаш в търсенето за \(name).")
    }

    func toggle(_ sport: Sport) {
        showsLastSportError = false
        guard selection.contains(sport) else {
            selection.insert(sport)
            return
        }
        if selection.count == 1 {
            showsLastSportError = true
        } else if upcoming[sport, default: 0] > 0 {
            pendingRemoval = sport
        } else {
            selection.remove(sport)
        }
    }

    func confirmRemoval(of sport: Sport) {
        selection.remove(sport)
        pendingRemoval = nil
    }
}

struct SportsSheet: View {
    @State var model: SportsViewModel
    let footer: LocalizedStringKey
    let save: ([Sport]) -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(Sport.allCases) { row($0) }
                        .listRowBackground(Rectangle().fill(.fill.tertiary))
                } footer: {
                    VStack(alignment: .leading, spacing: 8) {
                        if model.showsLastSportError { ErrorLine(text: "Трябва да остане поне един спорт.") }
                        Text(footer).font(.footnote).foregroundStyle(Color.primary)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Спортове")
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(confirm: "Запази") { save(model.sports) }
        }
        .presentationDetents([.medium, .large])
    }

    /// The dialog belongs to its row, so it opens from the sport it asks about.
    private func row(_ sport: Sport) -> some View {
        let name = sport.name.lowercased()
        return SportRow(sport: sport, isSelected: model.selection.contains(sport)) { model.toggle(sport) }
            .alert(
                "Да махнем \(name)?",
                isPresented: Binding { model.pendingRemoval == sport } set: { if !$0 { model.pendingRemoval = nil } }
            ) {
                Button("Махни \(name)", role: .destructive) { model.confirmRemoval(of: sport) }
                Button("Отказ", role: .cancel) { }
            } message: {
                Text(model.removalMessage(for: sport))
            }
    }
}

#Preview("Треньор") {
    SportsSheet(model: .init(sports: [.tennis, .padel], upcoming: [.padel: 3]), footer: "Играчите те намират в търсенето по тези спортове.") { _ in }
}
