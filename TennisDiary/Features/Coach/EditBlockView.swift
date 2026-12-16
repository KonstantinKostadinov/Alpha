import SwiftUI

@Observable
final class EditBlockViewModel {
    let isNew: Bool
    var kind: Block.Kind
    var note: String
    var isAllDay: Bool
    /// Moving the start keeps the length, as in the Calendar app.
    var start: Date { didSet { end = end.addingTimeInterval(start.timeIntervalSince(oldValue)) } }
    var end: Date
    private let id: String
    private let calendar = Calendar.current

    init(entry: CalendarEntry? = nil, day: Date = SampleData.now) {
        isNew = entry == nil
        id = entry?.id ?? UUID().uuidString
        let calendar = Calendar.current
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
        start = entry?.start ?? noon
        end = entry?.end ?? noon.addingTimeInterval(60 * 60)
        isAllDay = entry.map { calendar.startOfDay(for: $0.start) == $0.start && calendar.startOfDay(for: $0.end) == $0.end } ?? false
        if case .block(let block) = entry?.kind {
            kind = block.kind
            note = block.note
        } else {
            kind = .court
            note = ""
        }
        // An all-day block ends at the next midnight, but people expect to see its last day.
        if isAllDay { end = end.addingTimeInterval(-60) }
    }

    var isValid: Bool { isAllDay ? calendar.startOfDay(for: end) >= calendar.startOfDay(for: start) : end > start }

    var entry: CalendarEntry {
        let block = CalendarEntry.Kind.block(Block(kind: kind, note: note.trimmingCharacters(in: .whitespacesAndNewlines)))
        guard isAllDay else { return CalendarEntry(id: id, start: start, end: end, kind: block) }
        let lastDay = calendar.startOfDay(for: end)
        return CalendarEntry(
            id: id, start: calendar.startOfDay(for: start), end: calendar.date(byAdding: .day, value: 1, to: lastDay) ?? lastDay, kind: block
        )
    }
}

struct EditBlockView: View {
    @State var model: EditBlockViewModel
    let save: (CalendarEntry) -> Void
    let delete: () -> Void
    @State private var asksToDelete = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let components: DatePickerComponents = model.isAllDay ? .date : [.date, .hourAndMinute]
        NavigationStack {
            Form {
                Section {
                    Picker("Вид", selection: $model.kind) {
                        ForEach(Block.Kind.allCases) { Text($0.name).tag($0) }
                    }
                    TextField(model.kind == .court ? "Клуб и корт" : "Бележка", text: $model.note, axis: .vertical)
                } footer: { SectionFooter("Само ти виждаш блоковете си.") }
                Section {
                    Toggle("Цял ден", isOn: $model.isAllDay.animation()).tint(.green)
                    DatePicker(selection: $model.start, displayedComponents: components) { Text(.startTime) }
                    DatePicker("Край", selection: $model.end, in: model.start..., displayedComponents: components)
                } footer: {
                    if !model.isValid { ErrorLine(text: "Краят трябва да е след началото.") }
                }
                if !model.isNew {
                    Section {
                        Button { asksToDelete = true } label: { Text("Изтрий блока").foregroundStyle(.danger) }
                            .alert("Да изтрием блока?", isPresented: $asksToDelete) {
                                Button("Изтрий блока", role: .destructive) {
                                    delete()
                                    dismiss()
                                }
                                Button("Отказ", role: .cancel) { }
                            }
                    }
                }
            }
            .navigationTitle(model.isNew ? "Нов блок" : "Редакция на блок")
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(confirm: "Запази", isDisabled: !model.isValid) { save(model.entry) }
        }
    }
}

#Preview { EditBlockView(model: .init()) { _ in } delete: { } }
