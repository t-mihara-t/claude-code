import Foundation

struct NewsArticle: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let source: String
    let url: String
    let publishedAt: Date
    let imageUrl: String?
    let category: NewsCategory

    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        source: String,
        url: String,
        publishedAt: Date,
        imageUrl: String? = nil,
        category: NewsCategory = .general
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.source = source
        self.url = url
        self.publishedAt = publishedAt
        self.imageUrl = imageUrl
        self.category = category
    }

    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.unitsStyle = .short
        return formatter.localizedString(for: publishedAt, relativeTo: Date())
    }
}

enum NewsCategory: String, Codable {
    case general = "一般"
    case business = "ビジネス"
    case technology = "テクノロジー"
    case entertainment = "エンタメ"
    case sports = "スポーツ"
    case science = "科学"
    case health = "健康"
}
