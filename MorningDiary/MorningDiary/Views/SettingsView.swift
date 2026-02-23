import SwiftUI
import AuthenticationServices

struct SettingsView: View {
    @StateObject private var authService = GoogleAuthService.shared
    @State private var showWebAuth = false

    var body: some View {
        NavigationStack {
            List {
                // Google Account Section
                Section {
                    if authService.isAuthenticated {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            VStack(alignment: .leading) {
                                Text("Googleアカウント連携済み")
                                    .font(.subheadline)
                                Text("日記はGoogle Docsに自動保存されます")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Button(role: .destructive) {
                            authService.signOut()
                        } label: {
                            Label("ログアウト", systemImage: "rectangle.portrait.and.arrow.right")
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Google Docsに日記を保存するには\nGoogleアカウントでログインしてください")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Button {
                                showWebAuth = true
                            } label: {
                                HStack {
                                    Image(systemName: "globe")
                                    Text("Googleアカウントでログイン")
                                }
                            }
                        }
                    }
                } header: {
                    Text("Google連携")
                }

                // App Settings
                Section {
                    NavigationLink {
                        Text("言語設定 (今後実装予定)")
                    } label: {
                        Label("音声認識言語", systemImage: "waveform")
                        Spacer()
                        Text("日本語")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("音声認識")
                }

                // About
                Section {
                    HStack {
                        Text("バージョン")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("アプリ情報")
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("設定")
            .sheet(isPresented: $showWebAuth) {
                GoogleAuthWebView()
            }
        }
    }
}

// MARK: - Google Auth Web View

struct GoogleAuthWebView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack {
                if let url = GoogleAuthService.shared.getAuthorizationURL() {
                    WebAuthView(url: url) { callbackURL in
                        GoogleAuthService.shared.handleRedirect(url: callbackURL)
                        dismiss()
                    }
                } else {
                    Text("認証URLの生成に失敗しました")
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("Googleログイン")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Web Auth View (using ASWebAuthenticationSession)

struct WebAuthView: UIViewControllerRepresentable {
    let url: URL
    let onCallback: (URL) -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        let vc = UIViewController()
        DispatchQueue.main.async {
            let session = ASWebAuthenticationSession(
                url: url,
                callbackURLScheme: "com.yourapp.morningdiary"
            ) { callbackURL, error in
                if let callbackURL = callbackURL {
                    onCallback(callbackURL)
                }
            }
            session.presentationContextProvider = context.coordinator
            session.prefersEphemeralWebBrowserSession = false
            session.start()
        }
        return vc
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator: NSObject, ASWebAuthenticationPresentationContextProviding {
        func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
            guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let window = scene.windows.first
            else {
                return ASPresentationAnchor()
            }
            return window
        }
    }
}
