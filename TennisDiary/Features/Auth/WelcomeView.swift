import SwiftUI

struct WelcomeView: View {
    @Environment(AuthCoordinator.self) private var coordinator
    @Environment(\.openURL) private var openURL

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 32) {
                    header
                    rolePicker
                    Spacer(minLength: 0)
                    actions
                        .opacity(coordinator.showsSportSheet ? 0 : 1)   // the black button would show through the glass sheet
                        .animation(.default, value: coordinator.showsSportSheet)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
                .frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Color(.systemGroupedBackground))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { openURL(Platform.settingsURL) } label: {
                    HStack(spacing: 6) { Image(systemName: "globe"); Text("БГ") }   // a Label would lose its text in the bar
                }
                .accessibilityLabel("Език: български")
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            AppLogo().padding(.bottom, 16)
            Text("Тенис дневник").font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
            Text("Планът от треньора, съветите и твоят напредък — на едно място.").foregroundStyle(.secondaryText)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 16)
    }

    private var rolePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader("Аз съм").padding(.horizontal, 16)
            VStack(spacing: 0) {
                row(.player, title: "Играч", detail: "Записвам как минава")
                Divider().padding(.leading, 16)
                row(.coach, title: "Треньор", detail: "Планирам и давам съвети")
            }
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 24))
        }
    }

    private func row(_ role: Role, title: LocalizedStringKey, detail: LocalizedStringKey) -> some View {
        Button { coordinator.role = role } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                    Text(detail).font(.subheadline).foregroundStyle(.secondaryText)
                }
                Spacer()
                if coordinator.role == role {
                    Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(.tint)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(coordinator.role == role ? .isSelected : [])
    }

    private var actions: some View {
        VStack(spacing: 10) {
            // shortcut: plain button that looks like Apple's, replace with SignInWithAppleButton when real sign-in lands
            Button { coordinator.showsSportSheet = true } label: {
                Label("Продължи с Apple", systemImage: "apple.logo").labelIconToTitleSpacing(6)
            }
            .primaryAction()
            .tint(.primary)

            Button { coordinator.showsSportSheet = true } label: {
                Text("Продължи с Google").foregroundStyle(Color.primary)
            }
            .secondaryAction()

            Button("Регистрация с имейл") { coordinator.path = [.email(.register)] }
                .frame(minHeight: 44)

            Button { coordinator.path = [.email(.login)] } label: {
                Text("Вече имаш акаунт? \(Text("Вход").foregroundStyle(.tint))")
                    .font(.subheadline)
                    .foregroundStyle(.secondaryText)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)

            LegalText()
        }
    }
}

struct LegalText: View {
    var body: some View {
        VStack(spacing: 2) {
            Text("Продължавайки, приемаш:").foregroundStyle(.secondaryText)
            HStack(spacing: 16) {
                LegalButton("Условията", document: .terms)
                LegalButton("Политиката за поверителност", document: .privacy)
            }
        }
        .font(.caption)
        .frame(maxWidth: .infinity)
    }
}

/// Asked after Apple or Google sign-in, which don't tell us the sport.
struct SignupSportView: View {
    let role: Role
    @State private var sports: Set<Sport> = []
    @Environment(AppCoordinator.self) private var app
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    SportPicker(selection: sports) { sports.formSymmetricDifference([$0]) }
                        .listRowBackground(Rectangle().fill(.fill.tertiary))
                } header: {
                    VStack(spacing: 8) {
                        Text(role == .player ? "Какво играеш?" : "Какво тренираш?")
                            .font(.title2.bold())
                            .foregroundStyle(Color.primary)
                        Text(role == .player
                             ? "Можеш да избереш повече от един спорт и да ги промениш по-късно от профила."
                             : "Играчите ще те намират в търсенето по тези спортове.")
                            .font(.subheadline)
                            .foregroundStyle(Color.primary)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 8)
                }
                Section {
                    Button("Напред") {
                        dismiss()
                        app.signIn(as: role, sports: sports)
                    }
                    .primaryAction()
                    .disabled(sports.isEmpty)
                    .listRowBackground(Color.clear)
                    .listRowInsets(.init())
                } footer: {
                    if sports.isEmpty {
                        Text("Избери поне един спорт.").foregroundStyle(Color.primary).frame(maxWidth: .infinity)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(role: .close) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview { WelcomeView().environment(AuthCoordinator()).environment(AppCoordinator()) }
