import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var currentScreen: AppScreen = .home
    @Published var showMorningFlow: Bool = false
    @Published var isGoogleAuthenticated: Bool = false

    private var cancellables = Set<AnyCancellable>()

    init() {
        // Listen for morning alarm notification
        NotificationCenter.default.publisher(for: .morningAlarmTriggered)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.showMorningFlow = true
                self?.currentScreen = .morningFlow
            }
            .store(in: &cancellables)

        // Check Google auth status
        isGoogleAuthenticated = GoogleAuthService.shared.isAuthenticated
    }
}

enum AppScreen {
    case home
    case morningFlow
    case diary
    case settings
}
