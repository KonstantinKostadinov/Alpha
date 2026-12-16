import SwiftUI

struct CoachTrainingView: View {
    let id: CalendarEntry.ID
    @State private var asksToCancel = false
    @Environment(CoachCoordinator.self) private var coordinator
    @Environment(\.dismiss) private var dismiss

    private var model: CalendarViewModel { coordinator.calendar }

    var body: some View {
        Group {
            if let entry = model.entry(id), let training = entry.training {
                content(entry, training)
            } else {
                ContentUnavailableView("Тренировката е отменена", systemImage: "calendar")
            }
        }
        .navigationTitle("Тренировка")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ entry: CalendarEntry, _ training: CoachedTraining) -> some View {
        let isUpcoming = entry.end > model.now
        return List {
            TrainingSummary(
                title: training.focus.isEmpty ? String(localized: "Без план") : training.focus,
                status: isUpcoming ? .upcoming : training.review == nil ? .waitingForReview : .done,
                sport: training.sport.needsTag(for: coordinator.profile.coach.sports) ? training.sport : nil,
                start: entry.start, end: entry.end, location: training.location
            )
            if !isUpcoming && training.review == nil {
                Section {
                    Button("Напиши бележка и съвети") { coordinator.sheet = .review(entry) }
                        .primaryAction()
                        .listRowBackground(Color.clear)
                        .listRowInsets(.init())
                }
            }
            Section {
                NavigationLink(value: CoachCoordinator.Route.player(training.player)) {
                    PersonRow(name: training.player.name, sports: training.player.sports)
                }
            } header: { SectionHeader("Играч") }
            if let review = training.review { reviewSections(review) }
            if let log = training.log {
                Section {
                    LabeledContent("Оценка") { RatingStars(rating: .constant(log.rating), isEditable: false) }
                    if !log.text.isEmpty { Text(log.text) }
                } header: { SectionHeader("Запис на играча") }
            }
            Section {
                PlanRows(focus: training.focus, drills: training.drills, goal: training.goal)
                if !training.hasPlan {
                    if isUpcoming {
                        Button("Добави план", systemImage: "plus.circle.fill") { coordinator.sheet = .training(player: training.player, entry: entry) }
                    } else {
                        Text("Тренировката беше без план.").foregroundStyle(.secondaryText)
                    }
                }
            } header: { SectionHeader("План") }
            if isUpcoming { cancelSection(entry, training) }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if isUpcoming {
                    Button("Редактирай тренировката", systemImage: "pencil") { coordinator.sheet = .training(player: training.player, entry: entry) }
                } else if training.review != nil {
                    Button("Редактирай бележката", systemImage: "pencil") { coordinator.sheet = .review(entry) }
                }
            }
        }
    }

    @ViewBuilder private func reviewSections(_ review: CoachedTraining.Review) -> some View {
        if !review.note.isEmpty {
            Section { Text(review.note) } header: { SectionHeader("Твоята бележка") }
        }
        if !review.advice.isEmpty {
            Section { ForEach(review.advice) { Text($0.text) } } header: { SectionHeader("Съвети") } footer: {
                SectionFooter("Срок: \(review.due.shortDay)")
            }
        }
    }

    private func cancelSection(_ entry: CalendarEntry, _ training: CoachedTraining) -> some View {
        Section {
            Button { asksToCancel = true } label: { Text("Отмени тренировката").foregroundStyle(.danger) }
                .alert("Да отменим тренировката?", isPresented: $asksToCancel) {
                    Button("Отмени тренировката", role: .destructive) {
                        dismiss()
                        model.delete(entry.id)
                    }
                    Button("Не я отменяй", role: .cancel) { }
                } message: {
                    Text("\(training.player.firstName) ще получи известие, че тренировката на \(entry.start.shortDay) няма да се проведе.")
                }
        }
    }
}

#Preview("Чака бележка") {
    NavigationStack { CoachTrainingView(id: "wed") }.environment(CoachCoordinator(sports: [.tennis, .padel]))
}
#Preview("Проведена") {
    NavigationStack { CoachTrainingView(id: "mon") }.environment(CoachCoordinator(sports: [.tennis, .padel]))
}
