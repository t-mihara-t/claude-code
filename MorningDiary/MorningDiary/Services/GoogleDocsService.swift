import Foundation

class GoogleDocsService: ObservableObject {
    static let shared = GoogleDocsService()

    private let baseUrl = "https://docs.googleapis.com/v1/documents"
    private let driveBaseUrl = "https://www.googleapis.com/drive/v3/files"

    private init() {}

    // MARK: - Create or update diary document

    /// Creates a new Google Doc for the diary entry or appends to today's document
    func saveDiaryEntry(_ entry: DiaryEntry) async throws -> (docId: String, docUrl: String) {
        let token = try await GoogleAuthService.shared.getValidAccessToken()

        // Check if a document for today already exists
        if let existingDocId = try await findTodayDocument(token: token) {
            try await appendToDocument(docId: existingDocId, entry: entry, token: token)
            let url = "https://docs.google.com/document/d/\(existingDocId)/edit"
            return (existingDocId, url)
        }

        // Create new document
        let docId = try await createDocument(entry: entry, token: token)
        let url = "https://docs.google.com/document/d/\(docId)/edit"
        return (docId, url)
    }

    // MARK: - Find today's document

    private func findTodayDocument(token: String) async throws -> String? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy年M月d日"
        let todayString = formatter.string(from: Date())

        let query = "name contains '朝日記 - \(todayString)' and mimeType = 'application/vnd.google-apps.document' and trashed = false"
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            return nil
        }

        let url = URL(string: "\(driveBaseUrl)?q=\(encodedQuery)&fields=files(id,name)")!
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, _) = try await URLSession.shared.data(for: request)
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let files = json["files"] as? [[String: Any]],
              let firstFile = files.first,
              let docId = firstFile["id"] as? String
        else {
            return nil
        }

        return docId
    }

    // MARK: - Create new document

    private func createDocument(entry: DiaryEntry, token: String) async throws -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy年M月d日(E)"
        let title = "朝日記 - \(formatter.string(from: entry.date))"

        // Create the document
        let createUrl = URL(string: baseUrl)!
        var createRequest = URLRequest(url: createUrl)
        createRequest.httpMethod = "POST"
        createRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        createRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let createBody: [String: Any] = ["title": title]
        createRequest.httpBody = try JSONSerialization.data(withJSONObject: createBody)

        let (createData, _) = try await URLSession.shared.data(for: createRequest)
        guard let createJson = try? JSONSerialization.jsonObject(with: createData) as? [String: Any],
              let docId = createJson["documentId"] as? String
        else {
            throw GoogleDocsError.documentCreationFailed
        }

        // Add content
        try await insertContent(docId: docId, entry: entry, token: token, isNewDoc: true)

        return docId
    }

    // MARK: - Append to existing document

    private func appendToDocument(docId: String, entry: DiaryEntry, token: String) async throws {
        try await insertContent(docId: docId, entry: entry, token: token, isNewDoc: false)
    }

    // MARK: - Insert content

    private func insertContent(docId: String, entry: DiaryEntry, token: String, isNewDoc: Bool) async throws {
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        let timeString = timeFormatter.string(from: entry.date)

        var content = ""

        if !isNewDoc {
            content += "\n\n---\n\n"
        }

        content += "【\(timeString)】気分: \(entry.mood.emoji) \(entry.mood.label)\n\n"
        content += entry.transcribedText
        content += "\n\n"

        // Add news section
        if !entry.newsArticles.isEmpty {
            content += "--- 今朝のニュース ---\n"
            for (index, article) in entry.newsArticles.enumerated() {
                content += "\(index + 1). \(article.title)\n"
                content += "   \(article.source) | \(article.timeAgo)\n"
            }
        }

        let batchUpdateUrl = URL(string: "\(baseUrl)/\(docId):batchUpdate")!
        var request = URLRequest(url: batchUpdateUrl)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let insertRequest: [String: Any] = [
            "insertText": [
                "location": ["index": 1],
                "text": content,
            ]
        ]

        let body: [String: Any] = ["requests": [insertRequest]]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (_, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw GoogleDocsError.contentInsertFailed
        }
    }
}

enum GoogleDocsError: LocalizedError {
    case documentCreationFailed
    case contentInsertFailed

    var errorDescription: String? {
        switch self {
        case .documentCreationFailed:
            return "Googleドキュメントの作成に失敗しました"
        case .contentInsertFailed:
            return "ドキュメントへの書き込みに失敗しました"
        }
    }
}
