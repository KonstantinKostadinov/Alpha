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

    /// Follows the filters, like the list under the calendar.
    func hasTrainings(on day: Date) -> Bool { entries(on: day).contains { $0.training != nil } }

    /// The whole day is taken by one block. Filters don't change that.
    func isBlocked(_ day: Date) -> Bool {
        guard let interval = Calendar.current.dateInterval(of: .day, for: day) else { return false }
        return entries.contains { $0.training == nil && $0.start <= interval.start && $0.end >= interval.end }
    }

    /// The days of a month, with nil for the empty places before the first one.
    func monthDays(of date: Date) -> [Date?] {
        let calendar = Calendar.current
        guard let month = calendar.dateInterval(of: .month, for: date), let count = calendar.range(of: .day, in: .month, for: date)?.count else { return [] }
        let empty = (calendar.component(.weekday, from: month.start) - calendar.firstWeekday + 7) % 7
        return Array(repeating: nil, count: empty) + (0..<count).map { calendar.date(byAdding: .day, value: $0, to: month.start) }
    }

    /// Trainings that have not started, which a new block can cancel.
    var bookedTrainings: [CalendarEntry] { entries.filter { $0.training != nil && $0.start > now } }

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

    /// Saves a block and cancels the trainings it covers.
    func save(_ block: CalendarEntry, cancelling ids: [CalendarEntry.ID]) {
        entries.removeAll { ids.contains($0.id) }
        save(block)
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
                case .month: MonthGrid(model: model)
                }
            }
            .listRowBackground(Color.clear)
            .listRowInsets(.init(top: 0, leading: 0, bottom: 8, trailing: 0))
            .listRowSeparator(.hidden)

            Section {
                if entries.isEmpty && model.isBlocked(model.selectedDay) {
                    ContentUnavailableView("Блокиран ден", systemImage: "calendar.badge.clock", description: Text("Филтърът скрива блоковете ти."))
                } else if entries.isEmpty {
                    ContentUnavailableView("Свободен ден", systemImage: "calendar", description: Text("Няма тренировки и блокове за този ден."))
                }
                ForEach(entries) { entry in
                    let row = CalendarRow(entry: entry, day: model.selectedDay, needsReview: model.needsReview(entry), coachSports: coachSports)
                    if entry.training == nil {
                        NavigationLink(value: CoachCoordinator.Route.block(entry.id)) { row }
                            .swipeActions(allowsFullSwipe: false) {
                                Button("Изтрий", systemImage: "trash", role: .destructive) { withAnimation { model.delete(entry.id) } }
                            }
                    } else {
                        NavigationLink(value: CoachCoordinator.Route.training(entry.id)) { row }
                    }
                }
            } header: {
                SectionHeader(verbatim: model.selectedDay.longDay)
            } footer: {
                SectionFooter("Жълто — чака план или бележка. Сиво — твоите блокове, виждаш ги само ти. Червена дата — целият ден е блокиран.")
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
                VStack(spacing: 4) {
                    WeekdayLetter(day: day)
                    DayCell(model: model, day: day)
                }
            }
        }
    }
}

/// The system month pickers can't colour a date, so this one is ours.
private struct MonthGrid: View {
    let model: CalendarViewModel
    @State private var month: Date

    init(model: CalendarViewModel) {
        self.model = model
        _month = State(initialValue: model.selectedDay)
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                Text(month.monthYear).font(.headline).lineLimit(1).minimumScaleFactor(0.5).accessibilityAddTraits(.isHeader)
                Spacer()
                arrow("Предишен месец", systemImage: "chevron.left", months: -1)
                arrow("Следващ месец", systemImage: "chevron.right", months: 1)
            }
            .padding(.leading, 12)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 10) {
                ForEach(model.week, id: \.self) { WeekdayLetter(day: $0) }
                ForEach(Array(model.monthDays(of: month).enumerated()), id: \.offset) { _, day in
                    if let day { DayCell(model: model, day: day) } else { Color.clear }
                }
            }
        }
        // A saved training or block can be in another month.
        .onChange(of: model.selectedDay) { _, day in month = day }
    }

    private func arrow(_ title: LocalizedStringKey, systemImage: String, months: Int) -> some View {
        Button(title, systemImage: systemImage) { month = Calendar.current.date(byAdding: .month, value: months, to: month) ?? month }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .fontWeight(.semibold)
            .frame(width: 44, height: 44)
    }
}

private struct WeekdayLetter: View {
    let day: Date

    var body: some View {
        Text(day, format: .dateTime.weekday(.narrow))
            .font(.caption)
            .textCase(.uppercase)
            .foregroundStyle(.secondaryText)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityHidden(true)
    }
}

/// One day in the week and the month: a dot when there is a training, red when the whole day is blocked.
private struct DayCell: View {
    let model: CalendarViewModel
    let day: Date
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiatesWithoutColor

    var body: some View {
        let isSelected = Calendar.current.isDate(day, inSameDayAs: model.selectedDay)
        let isToday = Calendar.current.isDate(day, inSameDayAs: model.now)
        let isBlocked = model.isBlocked(day)
        let hasTrainings = model.hasTrainings(on: day)
        let color = isBlocked ? AnyShapeStyle(.danger) : AnyShapeStyle(.tint)
        Button { model.selectedDay = day } label: {
            VStack(spacing: 2) {
                Text(day, format: .dateTime.day())
                    .font(.title3.weight(isSelected || isToday ? .semibold : .regular))
                    .strikethrough(isBlocked && differentiatesWithoutColor)
                    .foregroundStyle(isSelected ? AnyShapeStyle(.onAccent) : isToday || isBlocked ? color : AnyShapeStyle(.primary))
                    .minimumScaleFactor(0.5)
                    .frame(width: 40, height: 40)
                    .background { if isSelected { Circle().fill(color) } }
                Circle().fill(.tint).frame(width: 6, height: 6).opacity(hasTrainings ? 1 : 0)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)   // seven columns can't grow further
        .accessibilityLabel(day.longDay)
        .accessibilityValue(value(isBlocked: isBlocked, hasTrainings: hasTrainings))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func value(isBlocked: Bool, hasTrainings: Bool) -> Text {
        switch (isBlocked, hasTrainings) {
        case (true, true): Text("Блокиран ден, има тренировки")
        case (true, false): Text("Блокиран ден")
        case (false, true): Text("Има тренировки")
        case (false, false): Text("Няма тренировки")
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
