import SwiftUI

@Observable
final class ResetPasswordViewModel {
    var email: String
    var code = "" { didSet { if code != oldValue { isCodeWrong = false } } }
    var newPassword = ""
    var confirmation = ""
    private(set) var isCodeWrong = false
    private(set) var secondsToResend = 0
    /// Changes with every sent code and restarts the countdown.
    private(set) var sentCount = 0

    init(email: String = "") {
        self.email = email
    }

    var emailHint: String? { email.isValidEmail ? nil : String(localized: "Въведи имейл.") }
    var passwordHint: String? { PasswordRules.hint(newPassword, confirmation: confirmation) }
    var passwordsDiffer: Bool { !confirmation.isEmpty && newPassword != confirmation }

    func sendCode() {
        code = ""
        sentCount += 1
        secondsToResend = 30
    }

    func countDown() async {
        while secondsToResend > 0 {
            do { try await Task.sleep(for: .seconds(1)) } catch { return }
            secondsToResend -= 1
        }
    }

    /// Dummy: every code is right except `SampleData.wrongResetCode`.
    func checkCode() -> Bool {
        isCodeWrong = code == SampleData.wrongResetCode
        return !isCodeWrong && code.count == 6
    }
}

struct ResetPasswordView: View {
    enum Step { case email, code, password }
    private enum Field { case password, confirmation }

    let step: Step
    @Bindable var model: ResetPasswordViewModel
    @FocusState private var focus: Field?
    @Environment(AuthCoordinator.self) private var coordinator
    @Environment(AppCoordinator.self) private var app

    var body: some View {
        Form {
            switch step {
            case .email: email
            case .code: code
            case .password: password
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
        .scrollDismissesKeyboard(.interactively)
    }

    private var title: LocalizedStringKey {
        switch step {
        case .email: "Забравена парола"
        case .code: "Провери пощата си"
        case .password: "Нова парола"
        }
    }

    @ViewBuilder private var email: some View {
        Section {
            EmailField(text: $model.email, contentType: .username).submitLabel(.send).onSubmit(send)
        } header: {
            StepText("Ще ти изпратим код, с който да избереш нова парола.")
        }
        SubmitSection(title: "Изпрати код", hint: model.emailHint, action: send)
    }

    @ViewBuilder private var code: some View {
        Section {
            CodeField(code: $model.code, digitsOnly: true)
                .listRowBackground(Color.clear)
                .listRowInsets(.init())
        } header: {
            // Doesn't say whether the account exists, so nobody can test other people's emails.
            StepText("Ако има акаунт с \(model.email), ще получиш 6-цифрен код.")
        } footer: {
            if model.isCodeWrong { ErrorLine(text: "Грешен код. Провери го или поискай нов.") }
        }
        .onChange(of: model.code) { _, new in if new.count == 6 { check() } }

        SubmitSection(title: "Продължи", hint: model.code.count < 6 ? String(localized: "Въведи кода от имейла.") : nil, action: check)

        Section {
            Button(model.secondsToResend > 0 ? "Изпрати отново след \(model.secondsToResend) сек" : "Изпрати отново") { model.sendCode() }
                .monospacedDigit()
                .disabled(model.secondsToResend > 0)
                .frame(maxWidth: .infinity)
        } footer: {
            SectionFooter("Няма имейл? Провери папката за спам.")
        }
        .task(id: model.sentCount) { await model.countDown() }
    }

    @ViewBuilder private var password: some View {
        Section {
            PasswordField("Нова парола", text: $model.newPassword, contentType: .newPassword)
                .focused($focus, equals: .password)
                .submitLabel(.next)
                .onSubmit { focus = .confirmation }
            PasswordField("Потвърди паролата", text: $model.confirmation, contentType: .newPassword)
                .focused($focus, equals: .confirmation)
                .submitLabel(.done)
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                if model.passwordsDiffer { ErrorLine(text: "Паролите не съвпадат.") }
                SectionFooter("Поне 8 символа. Ще те изведем от другите устройства.")
            }
        }
        .onAppear { focus = .password }
        SubmitSection(title: "Запази и влез", hint: model.passwordHint) { app.signIn(as: coordinator.role) }
    }

    private func send() {
        guard model.emailHint == nil else { return }
        model.sendCode()
        coordinator.path.append(.reset(.code))
    }

    private func check() {
        if model.checkCode() { coordinator.path.append(.reset(.password)) }
    }
}

/// The one sentence that explains a step, above its field.
private struct StepText: View {
    let text: LocalizedStringKey
    init(_ text: LocalizedStringKey) { self.text = text }

    var body: some View {
        Text(text)
            .font(.body)
            .textCase(nil)
            .foregroundStyle(Color.secondaryText)
            .padding(.bottom, 8)
    }
}

#Preview("Имейл") {
    NavigationStack { ResetPasswordView(step: .email, model: .init(email: "maria@example.com")) }
        .environment(AuthCoordinator()).environment(AppCoordinator())
}
#Preview("Код") {
    NavigationStack { ResetPasswordView(step: .code, model: .init(email: "maria@example.com")) }
        .environment(AuthCoordinator()).environment(AppCoordinator())
}
