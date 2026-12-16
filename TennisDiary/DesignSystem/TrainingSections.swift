import SwiftUI

/// Top and plan of a training, the same for the player and the coach.
struct TrainingSummary: View {
    enum Status {
        case upcoming, waitingForReview, done
    }

    let title: String
    let status: Status
    /// nil when the tag would be noise, see `Sport.needsTag`.
    let sport: Sport?
    let start: Date
    let end: Date
    let location: String

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 6) {
                AdaptiveStack(spacing: 10) {
                    switch status {
                    case .upcoming: EmptyView()
                    case .waitingForReview: statusLabel("Чака бележка", systemImage: "square.and.pencil", color: .clay)
                    case .done: statusLabel("Проведена", systemImage: "checkmark.circle.fill", color: .green)
                    }
                    if let sport { SportTag(sport: sport) }
                }
                Text(title).font(.title.bold()).accessibilityAddTraits(.isHeader)
                Text("\(start.longDay) · \(start.timeRange(to: end))\n\(location)").foregroundStyle(.secondaryText)
            }
            .listRowBackground(Color.clear)
            .listRowInsets(.init(top: 12, leading: 4, bottom: 16, trailing: 4))   // the row clips at its rounded corners
        }
    }

    private func statusLabel(_ title: LocalizedStringKey, systemImage: String, color: Color) -> some View {
        Label { Text(title) } icon: { Image(systemName: systemImage).foregroundStyle(color) }
            .labelIconToTitleSpacing(6)
            .font(.subheadline)
            .foregroundStyle(.secondaryText)
    }
}

struct PlanRows: View {
    let focus: String
    let drills: [Drill]
    let goal: String

    var body: some View {
        if !focus.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                Text("Фокус").font(.subheadline).foregroundStyle(.secondaryText)
                Text(focus)
            }
            .accessibilityElement(children: .combine)
        }
        ForEach(Array(drills.enumerated()), id: \.element.id) { index, drill in
            HStack(spacing: 12) {
                Text("\(index + 1).").foregroundStyle(.secondaryText).monospacedDigit().frame(minWidth: 24, alignment: .leading)
                TwoLines(title: drill.title, detail: drill.detail)
            }
            .accessibilityElement(children: .combine)
        }
        if !goal.isEmpty {
            HStack(spacing: 12) {
                Image(systemName: "flag.fill").foregroundStyle(.tint).frame(minWidth: 24, alignment: .leading)
                TwoLines(title: goal, detail: String(localized: "Цел"))
            }
            .accessibilityElement(children: .combine)
        }
    }
}
