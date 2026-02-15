import Foundation
import AuthenticationServices

class GoogleAuthService: ObservableObject {
    static let shared = GoogleAuthService()

    // MARK: - Configuration
    // Replace these with your actual Google API credentials
    private let clientId = "YOUR_GOOGLE_CLIENT_ID"
    private let redirectUri = "com.yourapp.morningdiary:/oauth2redirect"
    private let scopes = "https://www.googleapis.com/auth/documents https://www.googleapis.com/auth/drive.file"

    @Published var isAuthenticated = false
    @Published var errorMessage: String?

    private var accessToken: String? {
        get { KeychainHelper.load(key: "google_access_token") }
        set {
            if let value = newValue {
                KeychainHelper.save(key: "google_access_token", value: value)
            } else {
                KeychainHelper.delete(key: "google_access_token")
            }
        }
    }

    private var refreshToken: String? {
        get { KeychainHelper.load(key: "google_refresh_token") }
        set {
            if let value = newValue {
                KeychainHelper.save(key: "google_refresh_token", value: value)
            } else {
                KeychainHelper.delete(key: "google_refresh_token")
            }
        }
    }

    private var tokenExpiry: Date? {
        get {
            guard let string = KeychainHelper.load(key: "google_token_expiry") else { return nil }
            return ISO8601DateFormatter().date(from: string)
        }
        set {
            if let value = newValue {
                KeychainHelper.save(key: "google_token_expiry", value: ISO8601DateFormatter().string(from: value))
            } else {
                KeychainHelper.delete(key: "google_token_expiry")
            }
        }
    }

    private init() {
        isAuthenticated = accessToken != nil
    }

    // MARK: - OAuth Flow

    func getAuthorizationURL() -> URL? {
        var components = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: clientId),
            URLQueryItem(name: "redirect_uri", value: redirectUri),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: scopes),
            URLQueryItem(name: "access_type", value: "offline"),
            URLQueryItem(name: "prompt", value: "consent"),
        ]
        return components?.url
    }

    func handleRedirect(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let code = components.queryItems?.first(where: { $0.name == "code" })?.value
        else {
            errorMessage = "認証コードの取得に失敗しました"
            return
        }
        exchangeCodeForTokens(code: code)
    }

    private func exchangeCodeForTokens(code: String) {
        let url = URL(string: "https://oauth2.googleapis.com/token")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body = [
            "code=\(code)",
            "client_id=\(clientId)",
            "redirect_uri=\(redirectUri)",
            "grant_type=authorization_code",
        ].joined(separator: "&")
        request.httpBody = body.data(using: .utf8)

        URLSession.shared.dataTask(with: request) { [weak self] data, _, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = "トークン取得エラー: \(error.localizedDescription)"
                    return
                }

                guard let data = data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
                else {
                    self?.errorMessage = "レスポンスの解析に失敗しました"
                    return
                }

                self?.accessToken = json["access_token"] as? String
                self?.refreshToken = json["refresh_token"] as? String

                if let expiresIn = json["expires_in"] as? TimeInterval {
                    self?.tokenExpiry = Date().addingTimeInterval(expiresIn)
                }

                self?.isAuthenticated = true
            }
        }.resume()
    }

    func getValidAccessToken() async throws -> String {
        if let token = accessToken, let expiry = tokenExpiry, expiry > Date() {
            return token
        }

        // Refresh the token
        guard let refreshToken = refreshToken else {
            throw GoogleAuthError.notAuthenticated
        }

        return try await refreshAccessToken(refreshToken: refreshToken)
    }

    private func refreshAccessToken(refreshToken: String) async throws -> String {
        let url = URL(string: "https://oauth2.googleapis.com/token")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body = [
            "refresh_token=\(refreshToken)",
            "client_id=\(clientId)",
            "grant_type=refresh_token",
        ].joined(separator: "&")
        request.httpBody = body.data(using: .utf8)

        let (data, _) = try await URLSession.shared.data(for: request)

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let newToken = json["access_token"] as? String
        else {
            throw GoogleAuthError.tokenRefreshFailed
        }

        await MainActor.run {
            self.accessToken = newToken
            if let expiresIn = json["expires_in"] as? TimeInterval {
                self.tokenExpiry = Date().addingTimeInterval(expiresIn)
            }
        }

        return newToken
    }

    func signOut() {
        accessToken = nil
        refreshToken = nil
        tokenExpiry = nil
        isAuthenticated = false
    }
}

enum GoogleAuthError: LocalizedError {
    case notAuthenticated
    case tokenRefreshFailed

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "Googleアカウントにログインしてください"
        case .tokenRefreshFailed:
            return "トークンの更新に失敗しました。再ログインしてください"
        }
    }
}

// MARK: - Keychain Helper

struct KeychainHelper {
    static func save(key: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
        ]
        SecItemDelete(query as CFDictionary)

        let attributes: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
        ]
        SecItemAdd(attributes as CFDictionary, nil)
    }

    static func load(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]

        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)

        guard let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
        ]
        SecItemDelete(query as CFDictionary)
    }
}
