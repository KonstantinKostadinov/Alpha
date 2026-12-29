import SwiftUI

struct CoachProfileView: View {
    let coach: Coach
    /// nil when there is nothing to request: an own coach, or a coach looking at their own profile.
    var isRequested: Binding<Bool>?
    /// Opens the request with its message.
    var request: () -> Void = { }
    var enterCode: (() -> Void)?
    var photo: Data?
    /// Only for the coach's own players.
    var showsPhone = false
    /// Only on the coach's own profile.
    var edit: (() -> Void)?

    var body: some View {
        List {
            Section {
                VStack(spacing: 16) {
                    PersonHero(name: coach.name, photo: photo, sports: coach.sports, subtitle: coach.place)
                    if let isRequested { requestButton(isRequested) }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(.init())
            }
            if !coach.bio.isEmpty {
                Section { Text(coach.bio) } header: { SectionHeader("За мен") }
            }
            Section {
                if !coach.club.isEmpty { LabeledContent("Клуб", value: coach.club) }
                LabeledContent("Град", value: coach.city)
                if showsPhone && !coach.phone.isEmpty { PhoneRow(phone: coach.phone) }
            } header: { SectionHeader("Информация") }
            if !coach.specialties.isEmpty {
                Section { Text(coach.specialties) } header: { SectionHeader("Специализации") }
            }
            if isRequested != nil, let enterCode {
                Section { Button("Имам код от треньор", action: enterCode) }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                ShareLink("Сподели профила", item: "\(coach.name), \(coach.clubOrCity)")
                if let edit { Button("Редактирай", systemImage: "pencil", action: edit) }
            }
        }
    }

    @ViewBuilder private func requestButton(_ isRequested: Binding<Bool>) -> some View {
        if isRequested.wrappedValue {
            Button("Заявката е изпратена", systemImage: "clock") { }.secondaryAction().disabled(true)
            Button("Отмени заявката") { isRequested.wrappedValue = false }.buttonStyle(.borderless).frame(minHeight: 44)
        } else {
            Button("Изпрати заявка", action: request).primaryAction()
        }
    }
}

#Preview {
    @Previewable @State var requested = false
    NavigationStack { CoachProfileView(coach: SampleData.coachResults[0], isRequested: $requested, request: { requested = true }) }
}
