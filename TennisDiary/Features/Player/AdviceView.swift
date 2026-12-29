import SwiftUI

@Observable
final class AdviceViewModel {
    private(set) var items: [AdviceItem]
    /// nil shows the advice from every coach.
    var coachFilter: String?

    init(items: [AdviceItem] = SampleData.advice) {
        self.items = items
    }

    var openCount: Int { items.count { !$0.isDone } }
    var coachNames: [String] { Set(items.map(\.coachName)).sorted() }
    var open: [AdviceItem] { visible.filter { !$0.isDone } }
    var done: [AdviceItem] { visible.filter(\.isDone) }

    /// Open advice by deadline, the closest first.
    var openByDay: [(day: Date, items: [AdviceItem])] {
        Dictionary(grouping: open) { Calendar.current.startOfDay(for: $0.due) }
            .sorted { $0.key < $1.key }
            .map { (day: $0.key, items: $0.value) }
    }

    private var visible: [AdviceItem] { items.filter { coachFilter == nil || $0.coachName == coachFilter } }

    func due(on day: Date) -> [AdviceItem] { items.filter { Calendar.current.isDate($0.due, inSameDayAs: day) } }
    func from(_ training: Training) -> [AdviceItem] { items.filter { $0.trainingID == training.id } }

    func toggle(_ item: AdviceItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].isDone.toggle()
    }
}

struct AdviceView: View {
    @Bindable var model: AdviceViewModel
    var now = SampleData.now

    var body: some View {
        List {
            let days = model.openByDay
            if days.isEmpty {
                Section {
                    ContentUnavailableView("Всичко е изпълнено", systemImage: "checkmark.circle", description: Text("Новите съвети ще се появят тук след следващата тренировка."))
                }
            }
            ForEach(days, id: \.day) { day in
                Section {
                    ForEach(day.items) { item in AdviceRow(item: item, detail: item.coachName) { model.toggle(item) } }
                } header: {
                    DueHeader(due: day.day, now: now)
                } footer: {
                    if day.day == days.last?.day { SectionFooter("Треньорите виждат кое си отметнал.") }
                }
            }
            AdSection(number: 1)
            if !model.done.isEmpty {
                Section {
                    ForEach(model.done) { item in
                        AdviceRow(item: item, detail: String(localized: "\(item.coachName) · до \(item.due.relativeDay(to: now))")) { model.toggle(item) }
                    }
                } header: { SectionHeader("Изпълнени") }
                AdSection(number: 2)
            }
        }
        .animation(.default, value: model.items)
        .navigationTitle("Съвети")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Филтър по треньор", systemImage: "line.3.horizontal.decrease") {
                    Picker("Треньор", selection: $model.coachFilter) {
                        Text("Всички треньори").tag(String?.none)
                        ForEach(model.coachNames, id: \.self) { Text($0).tag(String?.some($0)) }
                    }
                }
            }
        }
    }
}

/// The deadline of a group of advice: red until tomorrow, yellow for two days, plain after that.
private struct DueHeader: View {
    let due: Date
    let now: Date

    private var title: String {
        due < Calendar.current.startOfDay(for: now)
            ? String(localized: "Просрочени · \(due.shortDay)") : String(localized: "До \(due.relativeDay(to: now))")
    }

    var body: some View {
        switch AdviceItem.urgency(due: due, now: now) {
        case .urgent: pill(.onAccent, background: .danger)
        case .soon: pill(.ballInk, background: .ball)
        case .later: SectionHeader(verbatim: title)
        }
    }

    private func pill(_ color: Color, background: Color) -> some View {
        Text(title)
            .font(.footnote.weight(.semibold))
            .textCase(nil)
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(background, in: .capsule)
    }
}

#Preview { NavigationStack { AdviceView(model: .init()) }.environment(AppCoordinator()) }
