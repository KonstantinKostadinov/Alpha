import SwiftUI

struct EditPublicProfileView: View {
    static let bioLimit = 300

    let save: (Coach) -> Void
    @State private var coach: Coach
    private let original: Coach

    init(coach: Coach, save: @escaping (Coach) -> Void) {
        self.save = save
        original = coach
        _coach = State(initialValue: coach)
    }

    private var isComplete: Bool { !coach.club.isEmpty && !coach.city.isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Клуб") { TextField("Клуб", text: $coach.club).multilineTextAlignment(.trailing) }
                    LabeledContent("Град") { TextField("Град", text: $coach.city).multilineTextAlignment(.trailing).textContentType(.addressCity) }
                } header: { SectionHeader("Информация") } footer: {
                    SectionFooter(isComplete ? "Играчите те търсят по име, клуб и град." : "Попълни клуб и град, за да те намират играчите.")
                }
                Section { TextField("Например: сервис, двойки, начинаещи", text: $coach.specialties, axis: .vertical) } header: { SectionHeader("Специализации") }
                Section {
                    TextField("Как тренираш и с кого работиш", text: $coach.bio, axis: .vertical).lineLimit(4...)
                } header: { SectionHeader("За мен") } footer: {
                    Text("\(coach.bio.count) от \(Self.bioLimit)").font(.footnote).monospacedDigit().foregroundStyle(Color.secondaryText)
                }
            }
            .navigationTitle("Публичен профил")
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(confirm: "Запази", isDisabled: !isComplete, hasChanges: coach != original) { save(coach) }
            .onChange(of: coach.bio) { _, new in
                if new.count > Self.bioLimit { coach.bio = String(new.prefix(Self.bioLimit)) }
            }
        }
    }
}

#Preview { EditPublicProfileView(coach: SampleData.georgi) { _ in } }
