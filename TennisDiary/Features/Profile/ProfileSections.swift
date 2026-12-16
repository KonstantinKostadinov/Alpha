import SwiftUI

/// Sections shared by the player's and the coach's profile.
struct AccountSection: View {
    let name: String
    let detail: String
    let photo: Data?
    let edit: () -> Void

    var body: some View {
        Section {
            Button(action: edit) {
                ChevronRow {
                    AdaptiveStack(spacing: 14) {
                        Avatar(name: name, photo: photo)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(name).font(.title2.weight(.semibold))
                            Text(detail).font(.subheadline).foregroundStyle(.secondaryText)
                        }
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }
}

struct SportsSection: View {
    let sports: [Sport]
    let footer: LocalizedStringKey
    let edit: () -> Void

    var body: some View {
        Section {
            Button(action: edit) {
                ChevronRow {
                    HStack(spacing: 8) {
                        ForEach(sports) { $0.icon.foregroundStyle(.tint) }
                        Text(sports.names).padding(.leading, 4)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Спортове")
            .accessibilityValue(sports.names)
        } header: { SectionHeader("Спортове") } footer: { SectionFooter(footer) }
    }
}

struct SettingsSections: View {
    let delete: () -> Void
    @State private var asksToSignOut = false
    @Environment(AppCoordinator.self) private var app
    @Environment(\.openURL) private var openURL

    var body: some View {
        Section {
            Button { openURL(Platform.settingsURL) } label: {
                SettingsRow(title: "Език", systemImage: "globe", color: .gray, value: "Български")
            }
            .buttonStyle(.plain)
            Button { openURL(Platform.notificationSettingsURL) } label: {
                SettingsRow(title: "Известия", systemImage: "bell", color: .gray, value: "Включени")
            }
            .buttonStyle(.plain)
            Button { asksToSignOut = true } label: { Text("Изход").foregroundStyle(.danger) }
                .alert("Да излезеш от акаунта?", isPresented: $asksToSignOut) {
                    Button("Отказ", role: .cancel) { }
                    Button("Изход", role: .destructive) { app.signOut() }
                } message: {
                    Text("Ще трябва да влезеш отново, за да виждаш тренировките си.")
                }
        } header: { SectionHeader("Настройки") } footer: {
            SectionFooter("Езикът и известията се сменят от Настройки → Приложения → Тенис дневник.")
        }
        Section { Button(action: delete) { Text("Изтрий акаунта").foregroundStyle(.danger) } }
    }
}

struct SettingsRow: View {
    let title: LocalizedStringKey
    let systemImage: String
    var color: Color = .accentColor
    var value: LocalizedStringKey = ""

    var body: some View {
        ChevronRow {
            LabeledContent {
                Text(value)
            } label: {
                Label { Text(title) } icon: { SymbolTile(systemImage: systemImage, color: color) }
            }
        }
    }
}

/// A row that opens something without pushing, with the same chevron as NavigationLink.
struct ChevronRow<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        HStack(spacing: 8) {
            content
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .contentShape(.rect)
    }
}
