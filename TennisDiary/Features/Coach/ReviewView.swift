import SwiftUI

@Observable
final class ReviewViewModel {
    let player: Player
    var note: String
    var advice: [AdviceDraft]
    var due: Date
    var notifiesPlayer = true
    private let original: CoachedTraining.Review?

    /// - Parameter nextTraining: the next one with this player. The advice is due then.
    init(training: CoachedTraining, end: Date, nextTraining: Date?) {
        player = training.player
        original = training.review
        note = training.review?.note ?? ""
        advice = training.review?.advice ?? []
        due = training.review?.due ?? nextTraining ?? end.addingTimeInterval(7 * 24 * 60 * 60)
    }

    var review: CoachedTraining.Review {
        let trimmed = advice.map { AdviceDraft(id: $0.id, text: $0.text.trimmingCharacters(in: .whitespacesAndNewlines)) }
        return .init(note: note.trimmingCharacters(in: .whitespacesAndNewlines), advice: trimmed.filter { !$0.text.isEmpty }, due: due)
    }

    var canSave: Bool { !review.note.isEmpty || !review.advice.isEmpty }
    var hasChanges: Bool { original.map { $0 != review } ?? canSave }

    func addAdvice() -> AdviceDraft.ID {
        let draft = AdviceDraft()
        advice.append(draft)
        return draft.id
    }
}

struct ReviewView: View {
    private enum Field: Hashable { case note, advice(AdviceDraft.ID) }

    @State var model: ReviewViewModel
    let save: (CoachedTraining.Review) -> Void
    @FocusState private var focus: Field?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Какво се получи и върху какво да работи", text: $model.note, axis: .vertical)
                        .lineLimit(4...)
                        .focused($focus, equals: .note)
                } header: { SectionHeader("Бележка") } footer: {
                    SectionFooter("Виждат я \(model.player.firstName) и другите треньори на този играч.")
                }
                Section {
                    ForEach($model.advice) { $draft in
                        HStack(spacing: 12) {
                            Image(systemName: "circle").font(.title2).foregroundStyle(.tertiary).accessibilityHidden(true)
                            TextField("Съвет", text: $draft.text, axis: .vertical).focused($focus, equals: .advice(draft.id))
                        }
                    }
                    .onDelete { model.advice.remove(atOffsets: $0) }
                    .onMove { model.advice.move(fromOffsets: $0, toOffset: $1) }
                    Button("Добави съвет", systemImage: "plus.circle.fill") {
                        let id = withAnimation { model.addAdvice() }
                        focus = .advice(id)
                    }
                    if !model.advice.isEmpty {
                        DatePicker("Срок", selection: $model.due, displayedComponents: .date)
                    }
                } header: { SectionHeader("Съвети за следващия път") } footer: {
                    SectionFooter("Играчът ги отмята, когато ги изпълни. Срокът е следващата ви тренировка, ако има насрочена.")
                }
                Section { Toggle("Извести играча", isOn: $model.notifiesPlayer).tint(.green) }
            }
            .navigationTitle("След тренировката")
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(confirm: "Запази", isDisabled: !model.canSave, hasChanges: model.hasChanges) { save(model.review) }
        }
        .onAppear { if model.note.isEmpty { focus = .note } }
    }
}

#Preview {
    ReviewView(model: .init(training: SampleData.calendar[1].training!, end: SampleData.calendar[1].end, nextTraining: nil)) { _ in }
}
