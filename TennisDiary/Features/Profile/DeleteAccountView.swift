import SwiftUI

@Observable
final class DeleteAccountViewModel {
    enum Step { case confirm, password, deleting, done }

    let role: Role
    let email: String
    private(set) var step = Step.confirm
    private(set) var isPasswordWrong = false
    var password = "" { didSet { isPasswordWrong = false } }
    private let delay: Duration

    init(role: Role, email: String, delay: Duration = .seconds(2)) {
        self.role = role
        self.email = email
        self.delay = delay
    }

    func confirm() { step = .password }

    /// Dummy: waits a moment and accepts only `SampleData.password`.
    func delete() async {
        guard password == SampleData.password else {
            isPasswordWrong = true
            return
        }
        step = .deleting
        try? await Task.sleep(for: delay)
        step = .done
    }
}

struct DeleteAccountView: View {
    @State var model: DeleteAccountViewModel
    @Environment(AppCoordinator.self) private var app
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if model.step == .confirm { confirmation } else { password }
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
            }
            .scrollBounceBehavior(.basedOnSize)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }.disabled(model.step == .deleting)
                }
            }
        }
        .presentationDetents([model.role == .coach ? .fraction(0.65) : .medium, .large])
        .interactiveDismissDisabled(model.step == .deleting)
        .onChange(of: model.step) { _, step in
            guard step == .done else { return }
            dismiss()
            app.accountDeleted()
        }
    }

    @ViewBuilder private var confirmation: some View {
        Image(systemName: "trash").font(.largeTitle).foregroundStyle(.danger).accessibilityHidden(true)
        Text("Изтриване на акаунта").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        switch model.role {
        case .player:
            Text("Ще изтрием профила ти, тренировките, записите и съветите ти, и връзките ти с треньори. Това не може да се отмени.")
        case .coach:
            Text("Ще изтрием профила ти, календара ти и връзките ти с играчи. Това не може да се отмени.")
            // Open product decision, shown as in the design until it is made.
            Text("[РЕШЕНИЕ ПРЕДСТОИ] Какво става с бележките и съветите ти в историята на играчите.")
                .font(.subheadline)
                .padding(12)
                .background(.fill.tertiary, in: .rect(cornerRadius: 12))
        }
        Button("Изтрий завинаги", action: model.confirm).primaryAction().tint(.danger)
        Button { dismiss() } label: { Text("Отказ").foregroundStyle(Color.primary) }.secondaryAction()
        Text("След това ще потвърдиш с паролата си, а ако влизаш с Apple или Google — през тях.").font(.footnote)
    }

    @ViewBuilder private var password: some View {
        let isDeleting = model.step != .password
        Text("Потвърди с паролата си").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        Text("Въведи паролата за \(model.email).").font(.subheadline)
        VStack(alignment: .leading, spacing: 6) {
            PasswordField("Парола", text: $model.password, contentType: .password)
                .padding(.horizontal, 16)
                .frame(minHeight: 50)
                .background(.fill.tertiary, in: .capsule)
                .overlay { if model.isPasswordWrong { Capsule().strokeBorder(.danger, lineWidth: 1.5) } }
                .disabled(isDeleting)
            if model.isPasswordWrong { ErrorLine(text: "Грешна парола. Опитай пак.").padding(.leading, 16) }
        }
        if isDeleting {
            HStack(spacing: 8) {
                ProgressView()
                Text("Изтриваме акаунта…").fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(.fill.tertiary, in: .capsule)
            .accessibilityElement(children: .combine)
        } else {
            Button("Изтрий завинаги") { Task { await model.delete() } }
                .primaryAction()
                .tint(.danger)
                .disabled(model.password.isEmpty)
        }
        Text(isDeleting
             ? "Не затваряй приложението. Отнема няколко секунди."
             : "Ако влизаш с Apple или Google, вместо парола ще се отвори техният прозорец за потвърждение.")
            .font(.footnote)
    }
}

#Preview("Играч") { DeleteAccountView(model: .init(role: .player, email: "maria@example.com")).environment(AppCoordinator()) }
#Preview("Треньор") { DeleteAccountView(model: .init(role: .coach, email: "georgi@example.com")).environment(AppCoordinator()) }
