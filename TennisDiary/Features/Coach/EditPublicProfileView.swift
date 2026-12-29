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

    /// Spaces alone don't count as a club or a city.
    private var trimmed: Coach {
        var coach = coach
        coach.club = coach.club.trimmingCharacters(in: .whitespaces)
        coach.city = coach.city.trimmingCharacters(in: .whitespaces)
        return coach
    }

    private var isComplete: Bool { !trimmed.city.isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Клуб") { TextField("По желание", text: $coach.club).multilineTextAlignment(.trailing) }
                    LabeledContent("Град") { TextField("Град", text: $coach.city).multilineTextAlignment(.trailing).textContentType(.addressCity) }
                } header: { SectionHeader("Информация") } footer: {
                    SectionFooter(isComplete ? "Играчите те търсят по име, клуб и град." : "Попълни град, за да те намират играчите.")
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
            .sheetToolbar(confirm: "Запази", isDisabled: !isComplete, hasChanges: coach != original) { save(trimmed) }
            .onChange(of: coach.bio) { _, new in
                if new.count > Self.bioLimit { coach.bio = String(new.prefix(Self.bioLimit)) }
            }
        }
    }
}

#Preview { EditPublicProfileView(coach: SampleData.georgi) { _ in } }
