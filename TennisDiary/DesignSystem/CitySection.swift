import SwiftUI

/// City field with what it is for. Coaches must have one, players can leave it empty.
struct CitySection: View {
    @Binding var city: String
    let role: Role

    var body: some View {
        Section {
            TextField(role == .coach ? "Например: София" : "По желание", text: $city)
                .textContentType(.addressCity)
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .accessibilityLabel("Град")
        } header: { SectionHeader("Град") } footer: {
            SectionFooter(role == .coach ? "Играчите ще те намират в търсенето по него." : "По него ти показваме треньори наблизо.")
        }
    }
}
