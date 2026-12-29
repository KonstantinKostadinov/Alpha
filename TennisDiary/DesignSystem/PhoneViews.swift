import SwiftUI

nonisolated enum PhoneRules {
    /// 7 to 15 digits, the international limit, with the usual separators. Only a player can leave it empty.
    static func isValid(_ phone: String, for role: Role) -> Bool {
        let phone = phone.trimmingCharacters(in: .whitespaces)
        if phone.isEmpty { return role == .player }
        return phone.wholeMatch(of: /\+?[0-9 ().\-]+/) != nil && (7...15).contains(phone.count(where: \.isNumber))
    }
}

/// Phone field that says who will see the number.
struct PhoneSection: View {
    @Binding var phone: String
    let role: Role

    var body: some View {
        Section {
            TextField(role == .coach ? "Телефонен номер" : "По желание", text: $phone)
                .textContentType(.telephoneNumber)
                .keyboardType(.phonePad)
                .accessibilityLabel("Телефон")
        } header: { SectionHeader("Телефон") } footer: {
            VStack(alignment: .leading, spacing: 6) {
                if !phone.isEmpty && !PhoneRules.isValid(phone, for: role) { ErrorLine(text: "Номерът трябва да е от 7 до 15 цифри.") }
                SectionFooter(role == .coach ? "Задължителен за треньори. Виждат го само твоите играчи." : "Виждат го само твоите треньори.")
            }
        }
    }
}

/// A number that calls on tap.
struct PhoneRow: View {
    let phone: String

    var body: some View {
        if let url = URL(string: "tel:" + phone.filter { $0.isNumber || $0 == "+" }) {
            Link(destination: url) {
                LabeledContent { Text(phone).foregroundStyle(.tint) } label: { Text("Телефон").foregroundStyle(Color.primary) }
            }
            .accessibilityHint("Обажда се")
        }
    }
}
