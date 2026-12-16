import SwiftUI

@Observable
final class DiaryViewModel {
    enum Filter { case all, coached, solo }

    struct Stats: Equatable {
        var count = 0
        var minutes = 0
        /// nil when nothing is rated.
        var averageRating: Double?
    }

    var filter = Filter.all
    var sportFilter: Sport?
    /// The player's logs by training id.
    var logs: [Training.ID: PlayerLog]
    private(set) var solo: [SoloSession]
    private let trainings: [Training]
    private let now: Date

    init(trainings: [Training] = SampleData.pastTrainings, solo: [SoloSession] = SampleData.soloSessions, now: Date = SampleData.now) {
        self.trainings = trainings
        self.solo = solo
        self.now = now
        logs = trainings.reduce(into: [:]) { $0[$1.id] = $1.log }
    }

    var isEmpty: Bool { trainings.isEmpty && solo.isEmpty }
    var hasSeveralSports: Bool { Set(trainings.map(\.sport) + solo.map(\.sport)).count > 1 }

    func rating(of entry: DiaryEntry) -> Int {
        switch entry {
        case .coached(let training): logs[training.id]?.rating ?? 0
        case .solo(let session): session.rating
        }
    }

    /// Newest first.
    private var visible: [DiaryEntry] {
        let coached = filter == .solo ? [] : trainings.map(DiaryEntry.coached)
        let own = filter == .coached ? [] : solo.map(DiaryEntry.solo)
        return (coached + own)
            .filter { sportFilter == nil || $0.sport == sportFilter }
            .sorted { $0.start > $1.start }
    }

    var months: [(month: Date, entries: [DiaryEntry])] {
        let calendar = Calendar.current
        return Dictionary(grouping: visible) { calendar.dateInterval(of: .month, for: $0.start)?.start ?? $0.start }
            .sorted { $0.key > $1.key }
            .map { (month: $0.key, entries: $0.value) }
    }

    /// The last 30 days of what the filters show.
    var stats: Stats {
        let from = Calendar.current.date(byAdding: .day, value: -30, to: now) ?? now
        let recent = visible.filter { $0.start >= from }
        let ratings = recent.map(rating).filter { $0 > 0 }
        return Stats(
            count: recent.count,
            minutes: recent.map(\.minutes).reduce(0, +),
            averageRating: ratings.isEmpty ? nil : Double(ratings.reduce(0, +)) / Double(ratings.count)
        )
    }

    /// Adds a new session or replaces the one with the same id.
    func save(_ session: SoloSession) {
        if let index = solo.firstIndex(where: { $0.id == session.id }) { solo[index] = session } else { solo.append(session) }
    }

    func delete(_ id: SoloSession.ID) {
        solo.removeAll { $0.id == id }
    }
}

struct DiaryView: View {
    @Bindable var model: DiaryViewModel
    @Environment(PlayerCoordinator.self) private var coordinator

    private var sports: [Sport] { coordinator.profile.player.sports }

    var body: some View {
        List {
            if !model.isEmpty {
                summary
                if model.months.isEmpty {
                    ContentUnavailableView("Няма записи", systemImage: "line.3.horizontal.decrease", description: Text("Смени филтъра, за да видиш останалите."))
                }
                ForEach(model.months, id: \.month) { month in
                    Section { ForEach(month.entries) { row($0) } } header: { SectionHeader(verbatim: month.month.monthYear) }
                }
            }
        }
        .overlay { if model.isEmpty { empty } }
        .animation(.default, value: model.filter)
        .navigationTitle("Дневник")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if model.hasSeveralSports { SportFilterMenu(selection: $model.sportFilter) }
                Button("Нова самостоятелна тренировка", systemImage: "plus") { coordinator.sheet = .soloSession(nil) }
            }
        }
    }

    private var summary: some View {
        Section {
            VStack(spacing: 16) {
                let stats = model.stats
                StatsRow {
                    StatCard(value: stats.count.formatted(), title: stats.count == 1 ? "тренировка" : "тренировки", lines: 1)
                    StatCard(value: (Double(stats.minutes) / 60).formatted(.number.precision(.fractionLength(0...1))), title: "часа", lines: 1)
                    StatCard(value: stats.averageRating?.formatted(.number.precision(.fractionLength(1))) ?? "–", title: "средна оценка", lines: 1)
                }
                Picker("Покажи", selection: $model.filter) {
                    Text("Всички").tag(DiaryViewModel.Filter.all)
                    Text("С треньор").tag(DiaryViewModel.Filter.coached)
                    Text("Сам").tag(DiaryViewModel.Filter.solo)
                }
                .pickerStyle(.segmented)
            }
            .listRowBackground(Color.clear)
            .listRowInsets(.init())
        } header: { SectionHeader("Последните 30 дни") }
    }

    private var empty: some View {
        ContentUnavailableView {
            Label("Дневникът ти е празен", systemImage: "book.closed")
        } description: {
            Text("Тук ще са всичките ти тренировки, с треньор и самостоятелни.")
        } actions: {
            Button("Запиши тренировка") { coordinator.sheet = .soloSession(nil) }.buttonStyle(ProminentStyle()).buttonBorderShape(.capsule)
        }
    }

    @ViewBuilder private func row(_ entry: DiaryEntry) -> some View {
        switch entry {
        case .coached(let training):
            NavigationLink(value: PlayerCoordinator.Route.training(training)) {
                content(entry, detail: String(localized: "\(training.coach.name) · \(training.minutes) мин"), needsLog: model.logs[training.id] == nil)
            }
        case .solo(let session):
            Button { coordinator.sheet = .soloSession(session) } label: {
                ChevronRow {
                    content(
                        entry,
                        detail: session.isShared
                            ? String(localized: "Самостоятелна · \(session.minutes) мин")
                            : String(localized: "Самостоятелна · \(session.minutes) мин · лична")
                    )
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func content(_ entry: DiaryEntry, detail: String, needsLog: Bool = false) -> some View {
        AdaptiveStack(spacing: 16) {
            DayBadge(date: entry.start)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.title)
                SportTags(sports: entry.sport.needsTag(for: sports) ? [entry.sport] : [], text: detail)
                let rating = model.rating(of: entry)
                if rating > 0 {
                    RatingStars(rating: .constant(rating), isEditable: false).font(.footnote)
                } else if needsLog {
                    Label("Добави запис", systemImage: "plus.circle.fill").labelIconToTitleSpacing(4).font(.footnote).foregroundStyle(.tint)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    let coordinator = PlayerCoordinator(sports: [.tennis, .padel])
    NavigationStack { DiaryView(model: coordinator.diary) }.environment(coordinator).environment(AppCoordinator())
}
#Preview("Празен") {
    NavigationStack { DiaryView(model: .init(trainings: [], solo: [])) }
        .environment(PlayerCoordinator(sports: [.tennis])).environment(AppCoordinator())
}
