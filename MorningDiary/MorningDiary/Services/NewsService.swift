import Foundation

class NewsService: ObservableObject {
    static let shared = NewsService()

    // MARK: - Configuration
    // Replace with your actual News API key (https://newsapi.org/)
    private let apiKey = "YOUR_NEWS_API_KEY"
    private let baseUrl = "https://newsapi.org/v2"

    @Published var topNews: [NewsArticle] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private init() {}

    /// Fetches top 5 news articles sorted by importance and trending
    func fetchTopNews() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        do {
            let articles = try await fetchFromAPI()
            await MainActor.run {
                self.topNews = Array(articles.prefix(5))
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "ニュースの取得に失敗しました: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }

    private func fetchFromAPI() async throws -> [NewsArticle] {
        // Fetch top headlines for Japan
        guard var components = URLComponents(string: "\(baseUrl)/top-headlines") else {
            throw NewsError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(name: "country", value: "jp"),
            URLQueryItem(name: "pageSize", value: "10"),
            URLQueryItem(name: "apiKey", value: apiKey),
        ]

        guard let url = components.url else {
            throw NewsError.invalidURL
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 10

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw NewsError.apiError
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let apiResponse = try decoder.decode(NewsAPIResponse.self, from: data)

        return apiResponse.articles.map { article in
            NewsArticle(
                title: article.title ?? "タイトルなし",
                description: article.description ?? "",
                source: article.source.name ?? "不明",
                url: article.url ?? "",
                publishedAt: article.publishedAt ?? Date(),
                imageUrl: article.urlToImage,
                category: .general
            )
        }
    }
}

// MARK: - News API Response Models

private struct NewsAPIResponse: Codable {
    let status: String
    let totalResults: Int?
    let articles: [APIArticle]
}

private struct APIArticle: Codable {
    let source: APISource
    let author: String?
    let title: String?
    let description: String?
    let url: String?
    let urlToImage: String?
    let publishedAt: Date?
    let content: String?
}

private struct APISource: Codable {
    let id: String?
    let name: String?
}

enum NewsError: LocalizedError {
    case invalidURL
    case apiError
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URLが無効です"
        case .apiError:
            return "ニュースAPIのエラーが発生しました"
        case .decodingError:
            return "ニュースデータの解析に失敗しました"
        }
    }
}
