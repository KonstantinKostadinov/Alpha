import SwiftUI

@Observable
final class PlayerProgressViewModel {
    enum Filter { case all, coached, solo }

    var filter = Filter.all
    var sportFilter: Sport?
    private let entries: [TimelineEntry]

    init(entries: [TimelineEntry] = SampleData.timeline) {
        self.entries = entries
    }

    var hasSeveralSports: Bool { Set(entries.compactMap(\.sport)).count > 1 }

    var days: [(day: Date, entries: [TimelineEntry])] {
        let visible = entries.filter { entry in
            let matchesKind = switch filter {
            case .all: true
            case .coached: entry.kind == .coached
            case .solo: entry.kind == .solo
            }
            return matchesKind && (sportFilter == nil || entry.sport == sportFilter)
        }
        return Dictionary(grouping: visible) { Calendar.current.startOfDay(for: $0.date) }
            .sorted { $0.key > $1.key }
            .map { (day: $0.key, entries: $0.value) }
    }
}

struct PlayerProgressView: View {
    let player: Player
    @State private var model = PlayerProgressViewModel()
    @Environment(CoachCoordinator.self) private var coordinator

    var body: some View {
        List {
            Section {
                VStack(spacing: 16) {
                    PersonHero(name: player.name, sports: player.sports, footnote: String(localized: "Треньори: ти и \(SampleData.elena.name)"))
                    StatsRow {
                        StatCard(value: 12.formatted(), title: "тренировки за 30 дни")
                        StatCard(value: player.openAdviceCount.formatted(), title: player.openAdviceCount == 1 ? "неизпълнен съвет" : "неизпълнени съвета")
                        StatCard(value: 4.formatted(), title: "самостоятелни", lines: 1)
                    }
                    Picker("Покажи", selection: $model.filter) {
                        Text("Всички").tag(PlayerProgressViewModel.Filter.all)
                        Text("С треньор").tag(PlayerProgressViewModel.Filter.coached)
                        Text("Сам").tag(PlayerProgressViewModel.Filter.solo)
                    }
                    .pickerStyle(.segmented)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(.init())
            }
            if !player.phone.isEmpty { Section { PhoneRow(phone: player.phone) } }
            if model.days.isEmpty {
                ContentUnavailableView("Няма записи", systemImage: "line.3.horizontal.decrease", description: Text("Смени филтъра, за да видиш останалите."))
            }
            ForEach(model.days, id: \.day) { day in
                Section { ForEach(day.entries) { row($0) } } header: {
                    SectionHeader(verbatim: day.day.longDay)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if model.hasSeveralSports { SportFilterMenu(selection: $model.sportFilter) }
                Button("Нова тренировка", systemImage: "plus") { coordinator.sheet = .training(player: player, entry: nil) }
            }
        }
    }

    private func row(_ entry: TimelineEntry) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Group {
                if entry.kind == .advice { Image(systemName: "checkmark.circle.fill") } else { (entry.sport ?? .tennis).icon }
            }
            .font(.title3)
            .foregroundStyle(entry.kind == .solo ? AnyShapeStyle(.clay) : AnyShapeStyle(.tint))
            .frame(minWidth: 24)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.title).font(.headline)
                SportTags(sports: entry.sport.map { [$0] } ?? [], text: entry.detail)
                Text(entry.text)
                if let footer = entry.footer { Text(footer).font(.footnote).foregroundStyle(.secondaryText) }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { PlayerProgressView(player: SampleData.maria) }.environment(CoachCoordinator(sports: [.tennis, .padel]))
}
