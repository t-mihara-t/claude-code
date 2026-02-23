import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Image(systemName: "sunrise.fill")
                    Text("ホーム")
                }

            DiaryHistoryView()
                .tabItem {
                    Image(systemName: "book.fill")
                    Text("日記")
                }

            AlarmSettingsView()
                .tabItem {
                    Image(systemName: "alarm.fill")
                    Text("アラーム")
                }

            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("設定")
                }
        }
        .tint(.orange)
        .fullScreenCover(isPresented: $appState.showMorningFlow) {
            MorningFlowView()
                .environmentObject(appState)
        }
    }
}
