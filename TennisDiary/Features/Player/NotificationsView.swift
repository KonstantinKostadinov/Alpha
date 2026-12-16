import SwiftUI

@Observable
final class NotificationsViewModel {
    private(set) var items: [AppNotification]

    init(items: [AppNotification] = SampleData.notifications) {
        self.items = items.sorted { $0.date > $1.date }
    }

    var unread: [AppNotification] { items.filter { !$0.isRead } }
    var read: [AppNotification] { items.filter(\.isRead) }

    func markRead(_ item: AppNotification) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].isRead = true
    }

    func markAllRead() {
        for index in items.indices { items[index].isRead = true }
    }

    func delete(_ item: AppNotification) {
        items.removeAll { $0.id == item.id }
    }
}

struct NotificationsView: View {
    let model: NotificationsViewModel
    var now = SampleData.now
    @Environment(PlayerCoordinator.self) private var coordinator

    var body: some View {
        List {
            if !model.unread.isEmpty {
                Section { rows(model.unread) } header: { SectionHeader("Нови") }
            }
            if !model.read.isEmpty {
                Section { rows(model.read) } header: { SectionHeader("По-рано") }
            }
        }
        .overlay {
            if model.items.isEmpty {
                ContentUnavailableView("Няма известия", systemImage: "bell", description: Text("Тук ще виждаш нови тренировки, планове и съвети от треньорите си."))
            }
        }
        .navigationTitle("Известия")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if !model.unread.isEmpty {
                    Button("Отбележи всички като прочетени", systemImage: "checklist.checked") { withAnimation { model.markAllRead() } }
                }
            }
        }
    }

    private func rows(_ items: [AppNotification]) -> some View {
        ForEach(items) { item in
            Button {
                model.markRead(item)
                coordinator.open(item.target)
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: symbol(item.target))
                        .foregroundStyle(.tint)
                        .frame(minWidth: 24)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title).fontWeight(item.isRead ? .regular : .semibold)
                        Text(item.text).font(.subheadline).foregroundStyle(.secondaryText)
                        Text(dateText(item.date)).font(.footnote).foregroundStyle(.secondaryText)
                    }
                    Spacer(minLength: 0)
                    if !item.isRead { Circle().fill(.tint).frame(width: 10, height: 10).padding(.top, 6).accessibilityHidden(true) }
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityValue(item.isRead ? "" : "Непрочетено")
            .swipeActions { Button("Изтрий", systemImage: "trash", role: .destructive) { model.delete(item) } }
        }
    }

    private func symbol(_ target: AppNotification.Target) -> String {
        switch target {
        case .training: "calendar"
        case .advice: "checklist"
        case .coach: "person.2.fill"
        }
    }

    private func dateText(_ date: Date) -> String {
        Calendar.current.isDate(date, inSameDayAs: now) ? date.time : "\(date.shortDay), \(date.time)"
    }
}
