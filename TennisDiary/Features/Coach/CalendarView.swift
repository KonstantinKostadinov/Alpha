import SwiftUI

@Observable
final class CalendarViewModel {
    enum Mode { case week, month }

    var mode = Mode.week
    var selectedDay: Date
    var sportFilter: Sport?
    var playerFilter: Player?
    let now: Date
    private(set) var entries: [CalendarEntry]

    init(entries: [CalendarEntry] = SampleData.calendar, now: Date = SampleData.now, selectedDay: Date = SampleData.date(10)) {
        self.entries = entries
        self.now = now
        self.selectedDay = selectedDay
    }

    var week: [Date] {
        let calendar = Calendar.current
        guard let start = calendar.dateInterval(of: .weekOfYear, for: selectedDay)?.start else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var players: [Player] { Set(entries.compactMap(\.player)).sorted { $0.name < $1.name } }

    /// Blocks have no sport or player, so any filter hides them. A block can span several days.
    func entries(on day: Date) -> [CalendarEntry] {
        guard let interval = Calendar.current.dateInterval(of: .day, for: day) else { return [] }
        return entries
            .filter { $0.start < interval.end && $0.end > interval.start }
            .filter { sportFilter == nil || $0.sport == sportFilter }
            .filter { playerFilter == nil || $0.player == playerFilter }
            .sorted { $0.start < $1.start }
    }

    func entry(_ id: CalendarEntry.ID) -> CalendarEntry? { entries.first { $0.id == id } }

    func needsReview(_ entry: CalendarEntry) -> Bool {
        entry.end <= now && entry.training != nil && entry.training?.review == nil
    }

    var upcomingTrainings: [Sport: Int] {
        entries.filter { $0.start > now }.compactMap(\.sport).reduce(into: [:]) { $0[$1, default: 0] += 1 }
    }

    func nextTraining(with player: Player, after date: Date) -> Date? {
        entries.filter { $0.player?.id == player.id && $0.start > date }.map(\.start).min()
    }

    /// Adds a new entry or replaces the one with the same id.
    func save(_ entry: CalendarEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) { entries[index] = entry } else { entries.append(entry) }
        selectedDay = entry.start
    }

    func save(_ review: CoachedTraining.Review, for id: CalendarEntry.ID) {
        guard let index = entries.firstIndex(where: { $0.id == id }), var training = entries[index].training else { return }
        training.review = review
        entries[index].kind = .training(training)
    }

    func delete(_ id: CalendarEntry.ID) {
        entries.removeAll { $0.id == id }
    }
}

struct CalendarView: View {
    @Bindable var model: CalendarViewModel
    let coachSports: [Sport]
    @Environment(CoachCoordinator.self) private var coordinator

    var body: some View {
        let entries = model.entries(on: model.selectedDay)
        List {
            Section {
                Picker("Изглед", selection: $model.mode) {
                    Text("Седмица").tag(CalendarViewModel.Mode.week)
                    Text("Месец").tag(CalendarViewModel.Mode.month)
                }
                .pickerStyle(.segmented)
                switch model.mode {
                case .week: WeekStrip(model: model)
                case .month:
                    DatePicker("Ден", selection: $model.selectedDay, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                }
            }
            .listRowBackground(Color.clear)
            .listRowInsets(.init(top: 0, leading: 0, bottom: 8, trailing: 0))
            .listRowSeparator(.hidden)

            Section {
                if entries.isEmpty {
                    ContentUnavailableView("Свободен ден", systemImage: "calendar", description: Text("Няма тренировки и блокове за този ден."))
                }
                ForEach(entries) { entry in
                    let row = CalendarRow(entry: entry, day: model.selectedDay, needsReview: model.needsReview(entry), coachSports: coachSports)
                    if entry.training == nil {
                        Button { coordinator.sheet = .block(entry) } label: { row.contentShape(.rect) }.buttonStyle(.plain)
                    } else {
                        NavigationLink(value: CoachCoordinator.Route.training(entry.id)) { row }
                    }
                }
            } header: {
                SectionHeader(verbatim: model.selectedDay.longDay)
            } footer: {
                SectionFooter("Жълто — чака план или бележка. Сиво — твоите блокове, виждаш ги само ти.")
            }
        }
        .navigationTitle("Календар")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if coachSports.count > 1 { SportFilterMenu(selection: $model.sportFilter) }
                Menu("Филтър по играч", systemImage: "line.3.horizontal.decrease") {
                    Picker("Играч", selection: $model.playerFilter) {
                        Text("Всички играчи").tag(Player?.none)
                        ForEach(model.players) { Text($0.name).tag(Player?.some($0)) }
                    }
                }
                Menu("Добави", systemImage: "plus") {
                    Button("Тренировка", systemImage: "tennisball") { coordinator.sheet = .training(player: nil, entry: nil) }
                    Button("Блок", systemImage: "calendar.badge.clock") { coordinator.sheet = .block(nil) }
                }
            }
        }
    }
}

struct SportFilterMenu: View {
    @Binding var selection: Sport?

    var body: some View {
        Menu("Филтър по спорт", systemImage: selection == nil ? "tennisball" : "tennisball.fill") {
            Picker("Спорт", selection: $selection) {
                Text("Всички спортове").tag(Sport?.none)
                ForEach(Sport.allCases) { Text($0.name).tag(Sport?.some($0)) }
            }
        }
    }
}

private struct WeekStrip: View {
    let model: CalendarViewModel

    var body: some View {
        HStack(spacing: 0) {
            ForEach(model.week, id: \.self) { day in
                let isSelected = Calendar.current.isDate(day, inSameDayAs: model.selectedDay)
                let isToday = Calendar.current.isDate(day, inSameDayAs: model.now)
                let hasEntries = !model.entries(on: day).isEmpty
                Button { model.selectedDay = day } label: {
                    VStack(spacing: 4) {
                        Text(day, format: .dateTime.weekday(.narrow)).font(.caption).textCase(.uppercase).foregroundStyle(.secondaryText)
                        Text(day, format: .dateTime.day())
                            .font(.title3.weight(isSelected || isToday ? .semibold : .regular))
                            .foregroundStyle(isSelected ? AnyShapeStyle(.onAccent) : isToday ? AnyShapeStyle(.tint) : AnyShapeStyle(.primary))
                            .minimumScaleFactor(0.5)
                            .frame(width: 40, height: 40)
                            .background { if isSelected { Circle().fill(.tint) } }
                        Circle().fill(.tertiary).frame(width: 5, height: 5).opacity(hasEntries ? 1 : 0)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)   // seven columns can't grow further
                .accessibilityLabel(day.longDay)
                .accessibilityValue(hasEntries ? "Има записи" : "Свободен")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

private struct CalendarRow: View {
    let entry: CalendarEntry
    let day: Date
    let needsReview: Bool
    let coachSports: [Sport]
    @Environment(\.dynamicTypeSize) private var typeSize

    /// The part of the entry that falls on this day.
    private var times: some View {
        let interval = Calendar.current.dateInterval(of: .day, for: day) ?? DateInterval(start: entry.start, end: entry.end)
        let start = max(entry.start, interval.start)
        let end = min(entry.end, interval.end)
        let widest = Calendar.current.date(bySettingHour: 12, minute: 30, second: 0, of: day) ?? day
        return ZStack(alignment: .trailing) {
            // Keeps the bars in one line: "12:30 PM" is wider than "7:00 AM".
            Text(widest.time).hidden().accessibilityHidden(true)
            VStack(alignment: .trailing, spacing: 2) {
                if start == interval.start && end == interval.end {
                    Text("Цял ден")
                } else {
                    Text(start.time)
                    Text(end.time).foregroundStyle(.secondaryText)
                }
            }
        }
        .font(.subheadline.monospacedDigit())
    }

    private var barStyle: AnyShapeStyle {
        switch entry.kind {
        case .block: AnyShapeStyle(.tertiary)
        case .training(let training): needsReview || !training.hasPlan ? AnyShapeStyle(.ball) : AnyShapeStyle(.tint)
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            if !typeSize.isAccessibilitySize { times }
            Capsule().fill(barStyle).frame(width: 4)
            VStack(alignment: .leading, spacing: 4) {
                if typeSize.isAccessibilitySize { times }
                Text(entry.title).font(.headline)
                switch entry.kind {
                case .block(let block): SportTags(sports: [], text: block.note.isEmpty ? String(localized: "Блок") : block.note)
                case .training(let training):
                    SportTags(
                        sports: training.sport.needsTag(for: coachSports) ? [training.sport] : [],
                        text: needsReview ? String(localized: "Чака бележка") : training.focus.isEmpty ? String(localized: "Без план") : training.focus
                    )
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { CalendarView(model: .init(), coachSports: [.tennis, .padel]) }.environment(CoachCoordinator(sports: [.tennis, .padel]))
}
