import SwiftUI

struct EmailAuthView: View {
    private enum Field { case name, email, password, confirmation }

    @State var model: EmailAuthViewModel
    @FocusState private var focus: Field?
    @Environment(AppCoordinator.self) private var app
    @Environment(AuthCoordinator.self) private var coordinator

    var body: some View {
        Form {
            Picker("Вход или регистрация", selection: $model.mode) {
                Text("Вход").tag(EmailAuthViewModel.Mode.login)
                Text("Регистрация").tag(EmailAuthViewModel.Mode.register)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .listRowBackground(Color.clear)
            .listRowInsets(.init())

            switch model.mode {
            case .login: login
            case .register: register
            }
        }
        .navigationTitle(model.mode == .login ? "Вход" : "Регистрация")
        .navigationBarTitleDisplayMode(.large)
        .scrollDismissesKeyboard(.interactively)
    }

    @ViewBuilder private var login: some View {
        Section {
            emailField(contentType: .username)
            PasswordField("Парола", text: $model.password, contentType: .password)
                .focused($focus, equals: .password)
                .submitLabel(.go)
                .onSubmit(submit)
        } footer: {
            Button("Забравена парола?") { coordinator.startReset(email: model.email) }.font(.subheadline).frame(minHeight: 44)
        }
        SubmitSection(title: "Вход", hint: model.hint, action: submit)
    }

    @ViewBuilder private var register: some View {
        Section {
            HStack(spacing: 12) {
                Image(systemName: "person").foregroundStyle(.secondaryText).frame(minWidth: 24).accessibilityHidden(true)
                TextField("Име и фамилия", text: $model.name)
                    .textContentType(.name)
                    .textInputAutocapitalization(.words)
                    .focused($focus, equals: .name)
                    .submitLabel(.next)
                    .onSubmit { focus = .email }
            }
            emailField(contentType: .emailAddress)
            PasswordField("Парола", text: $model.newPassword, contentType: .newPassword)
                .focused($focus, equals: .password)
                .submitLabel(.next)
                .onSubmit { focus = .confirmation }
            PasswordField("Потвърди паролата", text: $model.confirmation, contentType: .newPassword)
                .focused($focus, equals: .confirmation)
                .submitLabel(.done)
        } header: {
            SectionHeader("Акаунт")
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                if model.passwordsDiffer { ErrorLine(text: "Паролите не съвпадат.") }
                SectionFooter("Поне 8 символа. iOS ще предложи силна парола и ще я запази в Пароли.")
            }
        }

        CitySection(city: $model.city, role: model.role)
        if model.role == .coach { PhoneSection(phone: $model.phone, role: .coach) }

        Section {
            SportPicker(selection: model.sports, toggle: model.toggle)
        } header: {
            SectionHeader(model.role == .player ? "Какво играеш?" : "Какво тренираш?")
        } footer: {
            SectionFooter(model.role == .player
                          ? "Можеш да избереш повече от един спорт и да ги промениш по-късно от профила."
                          : "Играчите ще те намират в търсенето по тези спортове.")
        }

        SubmitSection(title: "Създай акаунт", hint: model.hint, action: submit)

        Section {
            LegalText().listRowBackground(Color.clear)
        }
    }

    private func emailField(contentType: UITextContentType) -> some View {
        EmailField(text: $model.email, contentType: contentType)
            .focused($focus, equals: .email)
            .submitLabel(.next)
            .onSubmit { focus = .password }
    }

    private func submit() {
        guard model.hint == nil else { return }
        if model.mode == .login {
            app.signIn(as: model.role)
        } else {
            app.signIn(as: model.role, sports: model.sports, new: model.newAccount)
        }
    }
}

/// The main button of a form, with the reason why it is still disabled.
struct SubmitSection: View {
    let title: LocalizedStringKey
    let hint: String?
    let action: () -> Void

    var body: some View {
        Section {
            Button(title, action: action)
                .primaryAction()
                .disabled(hint != nil)
                .listRowBackground(Color.clear)
                .listRowInsets(.init())
        } footer: {
            if let hint { Text(hint).foregroundStyle(Color.secondaryText).frame(maxWidth: .infinity) }
        }
    }
}

struct EmailField: View {
    @Binding var text: String
    let contentType: UITextContentType

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "envelope").foregroundStyle(.secondaryText).frame(minWidth: 24).accessibilityHidden(true)
            TextField("Имейл", text: $text)
                .textContentType(contentType)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
    }
}

struct PasswordField: View {
    let title: LocalizedStringKey
    @Binding var text: String
    let contentType: UITextContentType
    @State private var isVisible = false
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ title: LocalizedStringKey, text: Binding<String>, contentType: UITextContentType) {
        self.title = title
        _text = text
        self.contentType = contentType
    }

    var body: some View {
        HStack(spacing: 12) {
            if !typeSize.isAccessibilitySize { Image(systemName: "lock.fill").foregroundStyle(.secondaryText).frame(minWidth: 24).accessibilityHidden(true) }
            Group {
                if isVisible {
                    TextField(title, text: $text).textInputAutocapitalization(.never).autocorrectionDisabled()
                } else {
                    SecureField(title, text: $text)
                }
            }
            .textContentType(contentType)
            .keyboardType(.asciiCapable)   // a shown password must not switch to Cyrillic
            .multilineTextAlignment(.leading)
            Button(isVisible ? "Скрий паролата" : "Покажи паролата", systemImage: isVisible ? "eye.slash" : "eye") {
                isVisible.toggle()
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .tint(.secondaryText)
            .frame(minWidth: 44)
        }
    }
}

#Preview("Вход") {
    NavigationStack { EmailAuthView(model: .init(mode: .login, role: .player)) }.environment(AppCoordinator()).environment(AuthCoordinator())
}
#Preview("Регистрация, треньор") {
    NavigationStack { EmailAuthView(model: .init(mode: .register, role: .coach)) }.environment(AppCoordinator()).environment(AuthCoordinator())
}
