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
            Section {
                if model.open.isEmpty {
                    ContentUnavailableView("Всичко е изпълнено", systemImage: "checkmark.circle", description: Text("Новите съвети ще се появят тук след следващата тренировка."))
                }
                rows(model.open)
            } header: {
                SectionHeader("Неизпълнени")
            } footer: {
                SectionFooter("Треньорите виждат кое си отметнал.")
            }
            AdSection(number: 1)
            if !model.done.isEmpty {
                Section { rows(model.done) } header: { SectionHeader("Изпълнени") }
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

    private func rows(_ items: [AdviceItem]) -> some View {
        ForEach(items) { item in
            AdviceRow(item: item, detail: String(localized: "\(item.coachName) · до \(item.due.relativeDay(to: now))")) { model.toggle(item) }
        }
    }
}
