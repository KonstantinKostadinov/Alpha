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
    var cancelsTrainings = false
    var message = ""
    private let booked: [CalendarEntry]
    private let id: String
    private let calendar = Calendar.current

    /// - Parameter booked: future trainings, which the block may cover.
    init(entry: CalendarEntry? = nil, day: Date = SampleData.now, booked: [CalendarEntry] = []) {
        isNew = entry == nil
        self.booked = booked
        id = entry?.id ?? UUID().uuidString
        let calendar = Calendar.current
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
        start = entry?.start ?? noon
        end = entry?.end ?? noon.addingTimeInterval(60 * 60)
        isAllDay = entry?.isAllDay ?? false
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

    /// Booked trainings in the time of the block.
    var conflicts: [CalendarEntry] {
        guard isValid else { return [] }
        let block = entry
        return booked.filter { $0.start < block.end && $0.end > block.start }.sorted { $0.start < $1.start }
    }

    var cancelledIDs: [CalendarEntry.ID] { cancelsTrainings ? conflicts.map(\.id) : [] }
}

struct EditBlockView: View {
    @State var model: EditBlockViewModel
    /// The block and the trainings to cancel.
    let save: (CalendarEntry, [CalendarEntry.ID]) -> Void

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
                if !model.conflicts.isEmpty { conflicts }
            }
            .navigationTitle(model.isNew ? "Нов блок" : "Редакция на блок")
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(confirm: "Запази", isDisabled: !model.isValid, hasChanges: !model.message.isEmpty) { save(model.entry, model.cancelledIDs) }
        }
    }

    @ViewBuilder private var conflicts: some View {
        Section {
            ForEach(model.conflicts) { training in
                TwoLines(title: training.title, detail: training.timeText).accessibilityElement(children: .combine)
            }
            Toggle("Отмени тренировките", isOn: $model.cancelsTrainings.animation()).tint(.green)
        } header: { SectionHeader("Тренировки в това време") } footer: {
            SectionFooter(model.cancelsTrainings
                          ? "Играчите ще получат известие. Тренировките не се връщат, ако изтриеш блока."
                          : "Засега остават в календара.")
        }
        if model.cancelsTrainings {
            Section {
                // shortcut: the message is dropped, send it with the cancellation when the API exists
                TextField("Например: спешен ангажимент, ще ти предложа нов час", text: $model.message, axis: .vertical).lineLimit(3...)
            } header: { SectionHeader("Съобщение до играчите") } footer: { SectionFooter("По желание. Всеки играч го вижда в известието си.") }
        }
    }
}

#Preview { EditBlockView(model: .init(day: SampleData.date(10, 18), booked: SampleData.calendar.filter { $0.training != nil })) { _, _ in } }
