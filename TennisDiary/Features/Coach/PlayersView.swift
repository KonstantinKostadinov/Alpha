import SwiftUI

@Observable
final class PlayersViewModel {
    var query = ""
    private(set) var requests: [JoinRequest]
    private var players: [Player]

    init(requests: [JoinRequest] = SampleData.joinRequests, players: [Player] = SampleData.players) {
        self.requests = requests
        self.players = players
    }

    var visiblePlayers: [Player] { players.filter { query.isEmpty || $0.name.localizedStandardContains(query) } }

    func accept(_ request: JoinRequest) {
        players.append(Player(id: request.id, name: request.name, sports: [.tennis]))
        decline(request)
    }

    func decline(_ request: JoinRequest) {
        requests.removeAll { $0.id == request.id }
    }
}

struct PlayersView: View {
    @State private var model = PlayersViewModel()
    @Environment(CoachCoordinator.self) private var coordinator

    var body: some View {
        List {
            if !model.requests.isEmpty && model.query.isEmpty {
                Section { ForEach(model.requests) { requestRow($0) } } header: { SectionHeader("Заявки") }
            }
            Section {
                if model.visiblePlayers.isEmpty { ContentUnavailableView.search(text: model.query) }
                ForEach(model.visiblePlayers) { player in
                    NavigationLink(value: CoachCoordinator.Route.player(player)) {
                        AdaptiveStack(spacing: 8) {
                            PersonRow(name: player.name, sports: player.sports, text: player.lastSession.map(sessionText))
                            Spacer(minLength: 0)
                            Text(adviceText(player.openAdviceCount)).foregroundStyle(.secondaryText).layoutPriority(1)
                        }
                    }
                }
            } header: { SectionHeader("Моите играчи") } footer: {
                SectionFooter("Броят е на неизпълнените съвети от всички треньори.")
            }
        }
        .navigationTitle("Играчи")
        .searchable(text: $model.query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Търси играч")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Покани играч", systemImage: "person.badge.plus") { coordinator.sheet = .invite }
            }
        }
    }

    private func requestRow(_ request: JoinRequest) -> some View {
        AdaptiveStack(alignment: .top) {
            Monogram(request.name)
            VStack(alignment: .leading, spacing: 8) {
                TwoLines(title: request.name, detail: request.sentText)
                if !request.message.isEmpty { Text(request.message) }
                AdaptiveStack(spacing: 8) {
                    Button("Приеми") { withAnimation { model.accept(request) } }.buttonStyle(ProminentStyle())
                    Button { withAnimation { model.decline(request) } } label: { Text("Откажи").foregroundStyle(Color.primary) }.buttonStyle(.bordered)
                }
                .font(.subheadline.weight(.semibold))
                .buttonBorderShape(.capsule)
            }
        }
    }

    private func adviceText(_ count: Int) -> String {
        count == 0 ? String(localized: "Изпълнени") : String(localized: "\(count) съвета")
    }

    /// With the weekday for the last two weeks, "28 ноем" for older sessions.
    private func sessionText(_ date: Date) -> String {
        Calendar.current.isDate(date, equalTo: SampleData.now, toGranularity: .month) ? date.shortDay : date.dayMonth
    }
}

struct InviteView: View {
    @State private var code = SampleData.inviteCode
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Text("Дай кода на играча или му изпрати линка. Връзката става активна, щом го въведе.").multilineTextAlignment(.center)
                    CodeTiles(code: code)
                    ShareLink("Сподели линк", item: String(localized: "Кодът ми в Тенис дневник: \(code)")).primaryAction()
                    CopyButton(code: code).secondaryAction()
                    // Letters and digits that are easy to confuse (0/O, 1/I) are left out.
                    Button("Нов код") { code = String((0..<6).map { _ in "ABCDEFGHJKLMNPQRSTUVWXYZ23456789".randomElement()! }) }
                        .frame(minHeight: 44)
                }
                .padding(.horizontal, 20)
            }
            .scrollBounceBehavior(.basedOnSize)
            .navigationTitle("Покани играч")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(role: .close) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview { NavigationStack { PlayersView() }.environment(CoachCoordinator(sports: [.tennis, .padel])) }
#Preview("Покана") { InviteView() }
