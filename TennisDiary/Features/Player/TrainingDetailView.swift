import SwiftUI

struct TrainingDetailView: View {
    let training: Training
    @State private var asksToDelete = false
    @Environment(PlayerCoordinator.self) private var coordinator

    private var needsTag: Bool { training.sport.needsTag(for: coordinator.profile.player.sports) }
    private var advice: [AdviceItem] { coordinator.advice.from(training) }
    private var log: PlayerLog? { coordinator.diary.logs[training.id] }

    var body: some View {
        List {
            TrainingSummary(
                title: training.title, status: training.isDone ? .done : .upcoming, sport: needsTag ? training.sport : nil,
                start: training.start, end: training.end, location: training.location
            )
            Section {
                NavigationLink(value: PlayerCoordinator.Route.coach(training.coach)) {
                    PersonRow(name: training.coach.name, text: String(localized: "Треньор по \(training.coach.sports.map { $0.name.lowercased() }.formatted(.list(type: .and)))"))
                }
            } header: { SectionHeader("Треньор") }
            Section {
                if training.drills.isEmpty { Text("Треньорът още не е добавил план.").foregroundStyle(.secondaryText) }
                PlanRows(focus: training.focus, drills: training.drills, goal: training.goal ?? "")
            } header: { SectionHeader("План") }
            AdSection(number: 1)
            if let note = training.note {
                Section { Text(note.text) } header: { SectionHeader("Бележки на треньора") } footer: {
                    SectionFooter("\(training.coach.name) · \(note.date.shortDay), \(note.date.time)")
                }
            }
            if training.isDone { myLog }
            if !advice.isEmpty {
                Section {
                    ForEach(advice) { item in
                        AdviceRow(item: item, detail: String(localized: "до \(item.due.shortDay)")) { coordinator.advice.toggle(item) }
                    }
                } header: { SectionHeader("Съвети от тренировката") }
                AdSection(number: 2)
            }
        }
        .navigationTitle("Тренировка")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                ShareLink(item: "\(training.title), \(training.start.longDay), \(training.start.timeRange(to: training.end))")
                if log != nil {
                    Menu("Още", systemImage: "ellipsis") {
                        Button("Редактирай записа", systemImage: "pencil") { coordinator.sheet = .trainingLog(training) }
                        Button("Изтрий записа", systemImage: "trash", role: .destructive) { asksToDelete = true }
                    }
                    .alert("Да изтрием записа ти?", isPresented: $asksToDelete) {
                        Button("Изтрий записа", role: .destructive) { withAnimation { coordinator.diary.logs[training.id] = nil } }
                        Button("Отказ", role: .cancel) { }
                    } message: {
                        Text("Треньорите ти вече няма да виждат оценката и текста.")
                    }
                }
            }
        }
    }

    private var myLog: some View {
        Section {
            if let log {
                LabeledContent("Оценка") { RatingStars(rating: .constant(log.rating), isEditable: false) }
                if !log.text.isEmpty { Text(log.text) }
                LabeledContent("Кой вижда", value: log.isShared ? String(localized: "Треньорите") : String(localized: "Само ти"))
            } else {
                Button("Добави запис", systemImage: "plus.circle.fill") { coordinator.sheet = .trainingLog(training) }
            }
        } header: { SectionHeader("Моят запис") } footer: {
            if log == nil { SectionFooter("Отбележи как мина, докато е прясно. Треньорът го вижда преди следващата тренировка.") }
        }
    }
}

/// The player's log after a training with a coach. Always shared, unlike a solo session.
struct TrainingLogView: View {
    let training: Training
    let save: (PlayerLog) -> Void
    @State private var log: PlayerLog
    private let original: PlayerLog

    init(training: Training, log: PlayerLog?, save: @escaping (PlayerLog) -> Void) {
        self.training = training
        self.save = save
        original = log ?? PlayerLog(rating: 0, text: "")
        _log = State(initialValue: original)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section { RatingStars(rating: $log.rating).frame(maxWidth: .infinity) } header: { SectionHeader("Как мина") } footer: {
                    if log.rating == 0 { SectionFooter("Избери от 1 до 5 звезди.") }
                }
                Section {
                    TextField("Какво се получи, какво не, как се чувстваш…", text: $log.text, axis: .vertical).lineLimit(4...)
                } header: { SectionHeader("Бележки") } footer: {
                    SectionFooter("Всички твои треньори ще виждат записа.")
                }
            }
            .navigationTitle(training.title)
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(confirm: "Запази", isDisabled: log.rating == 0, hasChanges: log != original) { save(log) }
        }
    }
}

#Preview {
    NavigationStack { TrainingDetailView(training: SampleData.lastTraining) }
        .environment(PlayerCoordinator(sports: [.tennis, .padel]))
        .environment(AppCoordinator())
}
#Preview("Запис") { TrainingLogView(training: SampleData.lastTraining, log: nil) { _ in } }
