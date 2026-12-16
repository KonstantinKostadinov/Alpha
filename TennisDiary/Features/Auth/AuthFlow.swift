import SwiftUI

@Observable
final class AuthCoordinator {
    enum Route: Hashable { case email(EmailAuthViewModel.Mode), reset(ResetPasswordView.Step) }

    var path: [Route] = []
    var role = Role.player
    var showsSportSheet = false
    /// One model for the three reset steps, so going back keeps what was typed.
    private(set) var reset = ResetPasswordViewModel()

    func startReset(email: String) {
        reset = ResetPasswordViewModel(email: email)
        path.append(.reset(.email))
    }
}

struct AuthFlowView: View {
    @Bindable var coordinator: AuthCoordinator
    @Environment(AppCoordinator.self) private var app

    var body: some View {
        @Bindable var app = app
        NavigationStack(path: $coordinator.path) {
            WelcomeView()
                .navigationDestination(for: AuthCoordinator.Route.self) { route in
                    switch route {
                    case .email(let mode): EmailAuthView(model: EmailAuthViewModel(mode: mode, role: coordinator.role))
                    case .reset(let step): ResetPasswordView(step: step, model: coordinator.reset)
                    }
                }
        }
        .environment(coordinator)
        .sheet(isPresented: $coordinator.showsSportSheet) {
            SignupSportView(role: coordinator.role)
        }
        .alert("Акаунтът ти е изтрит.", isPresented: $app.showsAccountDeleted) { }
    }
}
