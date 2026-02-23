import Foundation

struct DiaryEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    var mood: Mood
    var transcribedText: String
    var googleDocId: String?
    var googleDocUrl: String?
    var newsArticles: [NewsArticle]

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        mood: Mood = .neutral,
        transcribedText: String = "",
        googleDocId: String? = nil,
        googleDocUrl: String? = nil,
        newsArticles: [NewsArticle] = []
    ) {
        self.id = id
        self.date = date
        self.mood = mood
        self.transcribedText = transcribedText
        self.googleDocId = googleDocId
        self.googleDocUrl = googleDocUrl
        self.newsArticles = newsArticles
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy年M月d日(E)"
        return formatter.string(from: date)
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}
