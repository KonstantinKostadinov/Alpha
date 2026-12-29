import SwiftUI

/// Request to a coach, with a few words about why.
struct JoinRequestView: View {
    static let messageLimit = 300

    let coach: Coach
    let send: (String) -> Void
    @State private var message = ""

    var body: some View {
        NavigationStack {
            Form {
                Section { PersonRow(name: coach.name, sports: coach.sports, text: coach.clubOrCity) }
                Section {
                    TextField("Например: играя от година и искам да подобря сервиса си", text: $message, axis: .vertical).lineLimit(4...)
                } header: { SectionHeader("Съобщение до треньора") } footer: {
                    SectionFooter("По желание. Помага на треньора да реши дали да приеме заявката.")
                }
            }
            .navigationTitle("Заявка")
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(confirm: "Изпрати заявка", hasChanges: !message.isEmpty) { send(message.trimmingCharacters(in: .whitespacesAndNewlines)) }
            .onChange(of: message) { _, new in
                if new.count > Self.messageLimit { message = String(new.prefix(Self.messageLimit)) }
            }
        }
    }
}

#Preview { JoinRequestView(coach: SampleData.coachResults[0]) { _ in } }
