import SwiftUI

@main
struct TennisDiaryApp: App {
    @State private var app = AppCoordinator()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
        }
    }
}

struct RootView: View {
    @Environment(AppCoordinator.self) private var app

    var body: some View {
        switch app.flow {
        case .auth(let coordinator): AuthFlowView(coordinator: coordinator)
        case .player(let coordinator): PlayerFlowView(coordinator: coordinator)
        case .coach(let coordinator): CoachFlowView(coordinator: coordinator)
        }
    }
}
