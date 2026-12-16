import SwiftUI

enum LegalDocument: Identifiable {
    case terms, privacy

    var id: Self { self }

    var title: LocalizedStringKey { self == .terms ? "Условия за ползване" : "Поверителност" }

    /// Headings only. The text itself has to come from a lawyer.
    var headings: [LocalizedStringKey] {
        switch self {
        case .terms: ["Какво предлага приложението", "Твоят акаунт", "Абонамент и плащане", "Прекратяване", "Контакти"]
        case .privacy: ["Какви данни събираме", "Кой ги вижда", "Колко време ги пазим", "Твоите права", "Изтриване на акаунта", "Контакти"]
        }
    }
}

struct LegalView: View {
    let document: LegalDocument
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(Array(document.headings.enumerated()), id: \.offset) { _, heading in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(heading).fontWeight(.semibold).accessibilityAddTraits(.isHeader)
                            Text("[ТЕКСТЪТ ПРЕДСТОИ]")
                        }
                    }
                }
                .font(.body)   // the sheet inherits the small font of the button that opens it
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
            .navigationTitle(document.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(role: .close) { dismiss() } }
            }
        }
    }
}

struct LegalButton: View {
    let title: LocalizedStringKey
    let document: LegalDocument
    @State private var isShown = false

    init(_ title: LocalizedStringKey, document: LegalDocument) {
        self.title = title
        self.document = document
    }

    var body: some View {
        Button(title) { isShown = true }
            .sheet(isPresented: $isShown) { LegalView(document: document) }
    }
}

#Preview { LegalView(document: .privacy) }
