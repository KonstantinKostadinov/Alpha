import SwiftUI

@Observable
final class LogSessionViewModel {
    let isNew: Bool
    let sports: [Sport]
    var session: SoloSession
    private let original: SoloSession

    /// A new session starts an hour ago, because people log it right after.
    init(sports: [Sport], session: SoloSession? = nil, now: Date = SampleData.now) {
        isNew = session == nil
        let session = session ?? SoloSession(sport: sports.first ?? .tennis, start: now.addingTimeInterval(-60 * 60))
        // A session keeps its sport, even if the player has removed it since.
        self.sports = sports.contains(session.sport) ? sports : sports + [session.sport]
        self.session = session
        original = session
    }

    var canSave: Bool { !session.focus.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    var hasChanges: Bool { session != original }
}

struct LogSessionView: View {
    @State var model: LogSessionViewModel
    let save: (SoloSession) -> Void
    let delete: () -> Void
    @State private var asksToDelete = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                if model.sports.count > 1 {
                    Section { SportField(sports: model.sports, selection: $model.session.sport) }
                }
                Section {
                    ScheduleFields(start: $model.session.start, minutes: $model.session.minutes)
                    sharedRow
                } footer: {
                    SectionFooter(model.session.isShared ? "Всички твои треньори ще виждат записа в хронологията ти." : "Само ти виждаш този запис.")
                }
                Section {
                    TextField("Например: сервис и подхвърляне", text: $model.session.focus, axis: .vertical)
                } header: { SectionHeader("Върху какво работих") }
                Section { RatingStars(rating: $model.session.rating).frame(maxWidth: .infinity) } header: { SectionHeader("Как мина") }
                Section {
                    TextField("Какво се получи, какво не, как се чувстваш…", text: $model.session.notes, axis: .vertical).lineLimit(3...)
                } header: { SectionHeader("Бележки") }
                if !model.isNew {
                    Section {
                        Button { asksToDelete = true } label: { Text("Изтрий тренировката").foregroundStyle(.danger) }
                            .alert("Да изтрием тренировката?", isPresented: $asksToDelete) {
                                Button("Изтрий тренировката", role: .destructive) {
                                    delete()
                                    dismiss()
                                }
                                Button("Отказ", role: .cancel) { }
                            } message: {
                                if model.session.isShared { Text("Тя ще изчезне и от хронологията, която виждат треньорите ти.") }
                            }
                    }
                }
            }
            .navigationTitle("Самостоятелна")
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(confirm: "Запази", isDisabled: !model.canSave, hasChanges: model.hasChanges) { save(model.session) }
        }
    }

    private var sharedRow: some View {
        Button { model.session.isShared.toggle() } label: {
            HStack {
                Text("Споделена с треньорите")
                Spacer()
                Image(systemName: model.session.isShared ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(model.session.isShared ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(model.session.isShared ? .isSelected : [])
        .sensoryFeedback(.selection, trigger: model.session.isShared)
    }
}

// MARK: Shared with the coach's training editor

extension LocalizedStringResource {
    /// "Начало" is also the name of the first tab, which is a different word in other languages.
    static let startTime = LocalizedStringResource("start.time", defaultValue: "Начало")
}

struct SportField: View {
    let sports: [Sport]
    @Binding var selection: Sport

    var body: some View {
        LabeledContent("Спорт") {
            Picker("Спорт", selection: $selection) {
                ForEach(sports) { Text($0.name).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
        }
    }
}

struct ScheduleFields: View {
    @Binding var start: Date
    @Binding var minutes: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        DatePicker("Дата", selection: $start, displayedComponents: .date)
        DatePicker(selection: $start, displayedComponents: .hourAndMinute) { Text(.startTime) }
        Stepper(value: $minutes, in: 15...240, step: 15) {
            AdaptiveStack(spacing: 8) {
                Text("Продължителност").lineLimit(1).minimumScaleFactor(0.5)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                Text("\(minutes) мин").foregroundStyle(.secondaryText)
            }
        }
    }
}

#Preview { LogSessionView(model: .init(sports: [.tennis, .padel])) { _ in } delete: { } }
