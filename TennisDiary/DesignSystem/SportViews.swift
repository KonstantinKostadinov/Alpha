import SwiftUI

extension Sport {
    var icon: Image {
        switch self {
        case .tennis: Image(systemName: "tennisball.fill")
        case .padel: Image("padel")
        }
    }
}

struct SportTag: View {
    let sport: Sport

    var body: some View {
        // Not a Label: LabeledContent and List restyle labels and would split the tag in two.
        HStack(spacing: 4) {
            sport.icon.accessibilityHidden(true)
            Text(sport.name)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.secondaryText)
        .lineLimit(1)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(.fill.tertiary, in: .capsule)
    }
}

/// Sport tags followed by a text, on one line if they fit and on two if they don't.
struct SportTags: View {
    let sports: [Sport]
    var text: String?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) { content }
            VStack(alignment: .leading, spacing: 4) { content }
        }
    }

    @ViewBuilder private var content: some View {
        if !sports.isEmpty {
            AdaptiveStack(spacing: 6) {
                ForEach(sports) { SportTag(sport: $0) }
            }
        }
        if let text {
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Rows with a checkmark instead of chips, so the list can grow with new sports.
struct SportPicker: View {
    let selection: Set<Sport>
    let toggle: (Sport) -> Void

    var body: some View {
        ForEach(Sport.allCases) { sport in
            SportRow(sport: sport, isSelected: selection.contains(sport)) { toggle(sport) }
        }
    }
}

struct SportRow: View {
    let sport: Sport
    let isSelected: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack {
                Label { Text(sport.name).foregroundStyle(Color.primary) } icon: { sport.icon.foregroundStyle(.tint) }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(.tint)
                }
            }
            .contentShape(.rect)
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    List {
        SportTags(sports: [.tennis, .padel], text: "пн, 7 дек")
        SportPicker(selection: [.padel]) { _ in }
    }
}
