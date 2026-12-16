import SwiftUI

@Observable
final class EditTrainingViewModel {
    enum SportChoice: Equatable { case hidden, segmented([Sport]), menu([Sport]) }

    let isNew: Bool
    let players: [Player]
    var player: Player { didSet { resetSport() } }
    var sport: Sport
    private(set) var wantsOtherSport = false
    var start: Date
    var minutes: Int
    var location: String
    var focus: String
    var drills: [Drill]
    var goal: String
    var notifiesPlayer = true
    private let coachSports: [Sport]
    private let original: CalendarEntry?

    init(
        coachSports: [Sport], player: Player, entry: CalendarEntry? = nil, day: Date = SampleData.date(10), players: [Player] = SampleData.players
    ) {
        let training = entry?.training
        self.coachSports = coachSports
        self.player = player
        self.players = players.contains(player) ? players : players + [player]
        original = entry
        isNew = entry == nil
        sport = training?.sport ?? coachSports.first ?? .tennis
        start = entry?.start ?? Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: day) ?? day
        minutes = entry.map { Int($0.end.timeIntervalSince($0.start) / 60) } ?? 90
        location = training?.location ?? SampleData.court
        focus = training?.focus ?? ""
        drills = training?.drills ?? []
        goal = training?.goal ?? ""
        if isNew { resetSport() } else { wantsOtherSport = !commonSports.contains(sport) }
    }

    /// Keeps what the form doesn't show: the review and the player's log.
    var entry: CalendarEntry {
        var training = original?.training ?? CoachedTraining(player: player, sport: sport)
        training.player = player
        training.sport = sport
        training.location = location
        training.focus = focus.trimmingCharacters(in: .whitespacesAndNewlines)
        training.drills = drills.filter { !$0.title.isEmpty }
        training.goal = goal
        return CalendarEntry(
            id: original?.id ?? UUID().uuidString, start: start, end: start.addingTimeInterval(Double(minutes) * 60), kind: .training(training)
        )
    }

    private var commonSports: [Sport] { coachSports.filter(player.sports.contains) }

    /// One common sport: no question. Two: segments. None, or "other sport": all sports of the coach.
    var sportChoice: SportChoice {
        if wantsOtherSport || commonSports.isEmpty { return .menu(coachSports) }
        switch commonSports.count {
        case 1: return .hidden
        case 2: return .segmented(commonSports)
        default: return .menu(commonSports)
        }
    }

    var canChooseOtherSport: Bool { !wantsOtherSport && !commonSports.isEmpty && coachSports.count > commonSports.count }
    var isSportMissingFromPlayer: Bool { !player.sports.contains(sport) }

    func chooseOtherSport() {
        wantsOtherSport = true
        sport = coachSports.first { !commonSports.contains($0) } ?? sport
    }

    /// The last sport with this player, if it is still common to both.
    private func resetSport() {
        wantsOtherSport = false
        let last = player.lastSport.flatMap { commonSports.contains($0) ? $0 : nil }
        sport = last ?? commonSports.first ?? coachSports.first ?? .tennis
    }
}

struct EditTrainingView: View {
    @State var model: EditTrainingViewModel
    let save: (CalendarEntry) -> Void

    private var title: LocalizedStringKey { model.isNew ? "Нова тренировка" : "Редакция" }

    var body: some View {
        NavigationStack {
            Form {
                details
                Section { TextField("Например: втори сервис с повече въртене", text: $model.focus, axis: .vertical) } header: { SectionHeader("Фокус") } footer: {
                    SectionFooter("Играчът вижда плана преди тренировката.")
                }
                drills
                Section { TextField("Например: 70% вкарани втори сервиси", text: $model.goal, axis: .vertical) } header: { SectionHeader("Цел") }
                Section { Toggle("Извести играча", isOn: $model.notifiesPlayer).tint(.green) } footer: {
                    if model.notifiesPlayer { SectionFooter("\(model.player.firstName) ще получи push известие с плана, щом запазиш.") }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(confirm: "Запази") { save(model.entry) }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 2) {
                        Text(title).font(.headline)
                        if case .segmented = model.sportChoice { } else { SportTag(sport: model.sport) }
                    }
                }
            }
        }
    }

    private var details: some View {
        Section {
            Picker("Играч", selection: $model.player) {
                ForEach(model.players) { Text($0.name).tag($0) }
            }
            switch model.sportChoice {
            case .hidden: EmptyView()
            case .segmented(let sports): SportField(sports: sports, selection: $model.sport)
            case .menu(let sports):
                Picker("Спорт", selection: $model.sport) {
                    ForEach(sports) { Text($0.name).tag($0) }
                }
            }
            ScheduleFields(start: $model.start, minutes: $model.minutes)
            LabeledContent("Място") {
                TextField("Място", text: $model.location).multilineTextAlignment(.trailing)
            }
        } footer: {
            if model.isSportMissingFromPlayer {
                let name = model.sport.name
                Label("\(model.player.firstName) не е отбелязал \(name.lowercased()) в профила си. Тренировката ще се види при него с етикет „\(name)“.", systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(Color.secondaryText)
            } else if model.canChooseOtherSport {
                Button("Друг спорт", action: model.chooseOtherSport).font(.footnote).frame(minHeight: 44)
            } else if case .segmented = model.sportChoice {
                SectionFooter("По подразбиране е последният спорт с \(model.player.firstName).")
            }
        }
    }

    private var drills: some View {
        Section {
            ForEach(Array($model.drills.enumerated()), id: \.element.id) { index, $drill in
                HStack(spacing: 12) {
                    Text("\(index + 1).").foregroundStyle(.secondaryText).monospacedDigit().frame(minWidth: 24, alignment: .leading)
                    VStack(alignment: .leading, spacing: 2) {
                        TextField("Упражнение", text: $drill.title)
                        TextField("Серии и повторения", text: $drill.detail).font(.subheadline).foregroundStyle(.secondaryText)
                    }
                    Image(systemName: "line.3.horizontal").foregroundStyle(.tertiary).accessibilityHidden(true)
                }
            }
            .onMove { model.drills.move(fromOffsets: $0, toOffset: $1) }
            .onDelete { model.drills.remove(atOffsets: $0) }
            Button("Добави упражнение", systemImage: "plus.circle.fill") { withAnimation { model.drills.append(Drill()) } }
        } header: { SectionHeader("Упражнения") }
    }
}

#Preview("Два общи спорта") { EditTrainingView(model: .init(coachSports: [.tennis, .padel], player: SampleData.maria)) { _ in } }
#Preview("Един общ спорт") { EditTrainingView(model: .init(coachSports: [.tennis, .padel], player: SampleData.ivan)) { _ in } }
