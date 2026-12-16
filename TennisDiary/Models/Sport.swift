import Foundation

nonisolated enum Role: Sendable {
    case player, coach
}

nonisolated enum Sport: String, CaseIterable, Identifiable, Sendable {
    case tennis, padel

    var id: Self { self }

    var name: String {
        switch self {
        case .tennis: String(localized: "Тенис")
        case .padel: String(localized: "Падел")
        }
    }

    /// A sport tag is noise when the viewer plays only that one sport.
    func needsTag(for viewerSports: [Sport]) -> Bool {
        viewerSports.count > 1 || !viewerSports.contains(self)
    }
}

extension Sequence<Sport> {
    nonisolated var names: String { map(\.name).joined(separator: ", ") }
}
