import SwiftUI

@main
struct MorningDiaryApp: App {
    @StateObject private var appState = AppState()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .onOpenURL { url in
                    GoogleAuthService.shared.handleRedirect(url: url)
                }
        }
    }
}
