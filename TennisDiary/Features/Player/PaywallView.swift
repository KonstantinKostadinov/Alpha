import SwiftUI

@Observable
final class PaywallViewModel {
    enum Plan: CaseIterable, Identifiable {
        case year, month, group
        var id: Self { self }
    }

    var plan = Plan.year
    private(set) var isPurchased = false

    /// Simulated. Real purchases come with StoreKit, after the MVP.
    func purchase() { isPurchased = true }
}

// shortcut: prices are fixed text from the design, read them from StoreKit before selling anything
private extension PaywallViewModel.Plan {
    var title: LocalizedStringKey {
        switch self { case .year: "Годишен"; case .month: "Месечен"; case .group: "Групов" }
    }
    var detail: LocalizedStringKey {
        switch self { case .year: "€1,00 на месец"; case .month: "Отказваш по всяко време"; case .group: "До 6 играчи с един абонамент" }
    }
    var price: LocalizedStringKey {
        switch self { case .year: "€11,99 / год."; case .month: "€1,99 / мес."; case .group: "[ЦЕНА]" }   // group price is not decided
    }
    var action: LocalizedStringKey {
        switch self { case .year: "Абонирай се за €11,99 на година"; case .month: "Абонирай се за €1,99 на месец"; case .group: "Създай група" }
    }
    var confirmation: LocalizedStringKey {
        switch self {
        case .year: "Годишен абонамент (тест) · подновява се на 9 дек 2027"
        case .month: "Месечен абонамент (тест) · подновява се на 9 яну 2027"
        case .group: "Групов абонамент (тест). Покани до 5 играчи от Профил → Моята група."
        }
    }
}

struct PaywallView: View {
    @State private var model = PaywallViewModel()
    @Environment(AppCoordinator.self) private var app
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // In the content, not in the bar: with large text it would push the close button into a menu.
                    Text("Тестов режим · симулирано плащане")
                        .font(.footnote)
                        .foregroundStyle(.secondaryText)
                        .multilineTextAlignment(.center)
                    Image(systemName: "tennisball.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.ball)
                        .background { Circle().fill(.tint).padding(2) }
                        .accessibilityHidden(true)
                    VStack(spacing: 6) {
                        Text("Тренирай без реклами").font(.title.bold()).accessibilityAddTraits(.isHeader)
                        Text("Всичко в приложението остава безплатно. Абонаментът само маха рекламите.").foregroundStyle(.secondaryText)
                    }
                    .multilineTextAlignment(.center)
                    VStack(alignment: .leading, spacing: 8) {
                        benefit("Без реклами навсякъде")
                        benefit("Важи на всички твои устройства")
                        benefit("Прекратяваш по всяко време")
                    }
                    if model.isPurchased { confirmation } else { plans }
                    footer
                }
                .padding(.horizontal, 16)
            }
            .background(Color(.systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button(role: .close) { dismiss() } }
            }
        }
    }

    private func benefit(_ text: LocalizedStringKey) -> some View {
        Label { Text(text) } icon: { Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(.tint) }
    }

    private var plans: some View {
        VStack(spacing: 10) {
            ForEach(PaywallViewModel.Plan.allCases) { planRow($0) }
            Button(model.plan.action) {
                model.purchase()
                app.isAdFree = true
            }
            .primaryAction()
            Text("Плащането е през Apple ID. Абонаментът се подновява автоматично, освен ако не го прекратиш поне 24 часа преди края на периода.")
                .font(.caption)
                .foregroundStyle(.secondaryText)
                .multilineTextAlignment(.center)
        }
    }

    private func planRow(_ plan: PaywallViewModel.Plan) -> some View {
        let isSelected = model.plan == plan
        return Button { model.plan = plan } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(plan.title).font(.headline)
                        if plan == .year {
                            Text("−50%")
                                .font(.caption.bold())
                                .foregroundStyle(.ballInk)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(.ball, in: .capsule)
                        }
                    }
                    Text(plan.detail).font(.subheadline).foregroundStyle(.secondaryText)
                }
                Spacer()
                Text(plan.price).font(.headline)
            }
            .multilineTextAlignment(.leading)
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 20))
            .overlay {
                if isSelected { RoundedRectangle(cornerRadius: 20).strokeBorder(.tint, lineWidth: 2) }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var confirmation: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill").font(.system(size: 48)).foregroundStyle(.green).accessibilityHidden(true)
            Text("Рекламите са махнати").font(.title2.bold())
            Text(model.plan.confirmation).foregroundStyle(.secondaryText).multilineTextAlignment(.center)
            Button("Готово") { dismiss() }.primaryAction()
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 24))
    }

    private var footer: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) { footerButtons }
            VStack(spacing: 12) { footerButtons }
        }
        .font(.footnote)
        .padding(.bottom, 8)
    }

    @ViewBuilder private var footerButtons: some View {
        Button("Възстанови покупките") {
            model.purchase()   // the mock always finds a purchase
            app.isAdFree = true
        }
        LegalButton("Условия", document: .terms)
        LegalButton("Поверителност", document: .privacy)
    }
}

#Preview { PaywallView().environment(AppCoordinator()) }
