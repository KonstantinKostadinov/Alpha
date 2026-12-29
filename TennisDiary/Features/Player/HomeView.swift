import SwiftUI

struct HomeView: View {
    var next = SampleData.nextTraining
    var upcoming = SampleData.upcoming
    var last = SampleData.lastTraining
    var now = SampleData.now
    @Environment(PlayerCoordinator.self) private var coordinator

    private var sports: [Sport] { coordinator.profile.player.sports }

    var body: some View {
        List {
            nextTraining
            AdSection(number: 1)
            advice
            upcomingTrainings
            latestNote
            AdSection(number: 2)
        }
        .navigationTitle("Начало")
        .navigationSubtitle(now.longDay)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Известия", systemImage: "bell") { coordinator.homePath.append(.notifications) }
                    .badge(coordinator.notifications.unread.count)
                Button("Нова самостоятелна тренировка", systemImage: "plus") { coordinator.sheet = .soloSession(nil) }
            }
        }
    }

    private var nextTraining: some View {
        Section("Следваща тренировка") {
            VStack(alignment: .leading, spacing: 8) {
                Label("\(next.start.relativeDay(to: now).capitalizedFirst) · \(next.start.timeRange(to: next.end))", systemImage: "calendar")
                    .labelIconToTitleSpacing(6)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.ballInk)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(.ball, in: .rect(cornerRadius: 18))
                Text(next.title).font(.title2.bold())
                SportTags(sports: next.sport.needsTag(for: sports) ? [next.sport] : [], text: "\(next.coach.name) · \(next.coach.clubOrCity)")
            }
            .padding(.vertical, 4)
            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
            .accessibilityElement(children: .combine)

            VStack(alignment: .leading, spacing: 16) {
                ForEach(Array(next.drills.enumerated()), id: \.element.id) { index, drill in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("\(index + 1).").foregroundStyle(.secondaryText).monospacedDigit()
                        Text(drill.title)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.vertical, 4)

            Button("Виж целия план") { coordinator.homePath.append(.training(next)) }
        }
        .headerProminence(.increased)
    }

    private var advice: some View {
        Section {
            ForEach(coordinator.advice.due(on: next.start)) { item in
                AdviceRow(item: item, detail: item.coachName) { coordinator.advice.toggle(item) }
            }
        } header: {
            HStack {
                Text("Съвети за утре")
                Spacer()
                Button("Всички") { coordinator.tab = .advice }.font(.body)
            }
        }
        .headerProminence(.increased)
    }

    private var upcomingTrainings: some View {
        Section("Предстоящи") {
            ForEach(upcoming) { training in
                NavigationLink(value: PlayerCoordinator.Route.training(training)) {
                    HStack(spacing: 16) {
                        DayBadge(date: training.start)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(training.title)
                            SportTags(
                                sports: training.sport.needsTag(for: sports) ? [training.sport] : [],
                                text: "\(training.start.time) · \(training.coach.name)"
                            )
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .headerProminence(.increased)
    }

    private var latestNote: some View {
        Section("Последни бележки") {
            Button { coordinator.homePath.append(.training(last)) } label: {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        Monogram(last.coach.name, size: 36)
                        VStack(alignment: .leading) {
                            Text(last.coach.name).font(.subheadline.weight(.semibold))
                            Text("\(last.start.shortDay.capitalizedFirst) · след тренировката").font(.footnote).foregroundStyle(.secondaryText)
                        }
                    }
                    Text(SampleData.latestNote)
                }
                .padding(.vertical, 4)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .headerProminence(.increased)
    }
}

#Preview {
    let coordinator = PlayerCoordinator(sports: [.tennis, .padel])
    NavigationStack { HomeView() }.environment(coordinator).environment(AppCoordinator())
}
