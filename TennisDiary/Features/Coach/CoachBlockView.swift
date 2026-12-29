import SwiftUI

/// The coach's own time, opened from the calendar like a training.
struct CoachBlockView: View {
    let id: CalendarEntry.ID
    @State private var asksToDelete = false
    @Environment(CoachCoordinator.self) private var coordinator
    @Environment(\.dismiss) private var dismiss

    private var model: CalendarViewModel { coordinator.calendar }

    var body: some View {
        Group {
            if let entry = model.entry(id), case .block(let block) = entry.kind {
                content(entry, block)
            } else {
                ContentUnavailableView("Блокът е изтрит", systemImage: "calendar")
            }
        }
        .navigationTitle("Блок")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ entry: CalendarEntry, _ block: Block) -> some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text(block.kind.name).font(.title.bold()).accessibilityAddTraits(.isHeader)
                    Text(entry.timeText).foregroundStyle(.secondaryText)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(.init(top: 12, leading: 4, bottom: 16, trailing: 4))   // the row clips at its rounded corners
            }
            if !block.note.isEmpty {
                Section { Text(block.note) } header: { SectionHeader("Бележка") }
            }
            Section {
                Button { asksToDelete = true } label: { Text("Изтрий блока").foregroundStyle(.danger) }
                    .alert("Да изтрием блока?", isPresented: $asksToDelete) {
                        Button("Изтрий блока", role: .destructive) {
                            dismiss()
                            model.delete(id)
                        }
                        Button("Отказ", role: .cancel) { }
                    }
            } footer: { SectionFooter("Само ти виждаш блоковете си.") }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Редактирай блока", systemImage: "pencil") { coordinator.sheet = .block(entry) }
            }
        }
    }
}

#Preview { NavigationStack { CoachBlockView(id: "court") }.environment(CoachCoordinator(sports: [.tennis, .padel])) }
