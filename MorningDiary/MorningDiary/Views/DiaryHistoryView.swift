import SwiftUI

struct DiaryHistoryView: View {
    @StateObject private var storageService = DiaryStorageService.shared

    var body: some View {
        NavigationStack {
            Group {
                if storageService.entries.isEmpty {
                    emptyState
                } else {
                    diaryList
                }
            }
            .navigationTitle("日記一覧")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.closed")
                .font(.system(size: 48))
                .foregroundStyle(.gray)
            Text("まだ日記がありません")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("朝日記を始めると\nここに記録が表示されます")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var diaryList: some View {
        List {
            ForEach(groupedEntries, id: \.key) { month, entries in
                Section(header: Text(month)) {
                    ForEach(entries) { entry in
                        NavigationLink {
                            DiaryDetailView(entry: entry)
                        } label: {
                            DiaryEntryRow(entry: entry)
                        }
                    }
                    .onDelete { indexSet in
                        deleteEntries(entries: entries, at: indexSet)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var groupedEntries: [(key: String, value: [DiaryEntry])] {
        let grouped = Dictionary(grouping: storageService.entries) { entry -> String in
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "ja_JP")
            formatter.dateFormat = "yyyy年M月"
            return formatter.string(from: entry.date)
        }
        return grouped.sorted { $0.key > $1.key }
    }

    private func deleteEntries(entries: [DiaryEntry], at offsets: IndexSet) {
        for index in offsets {
            storageService.deleteEntry(entries[index])
        }
    }
}

struct DiaryDetailView: View {
    let entry: DiaryEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Date and mood
                HStack {
                    VStack(alignment: .leading) {
                        Text(entry.formattedDate)
                            .font(.title2)
                            .fontWeight(.bold)
                        Text(entry.formattedTime)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    VStack {
                        Text(entry.mood.emoji)
                            .font(.system(size: 40))
                        Text(entry.mood.label)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Divider()

                // Transcribed text
                VStack(alignment: .leading, spacing: 8) {
                    Label("日記", systemImage: "text.quote")
                        .font(.headline)
                    Text(entry.transcribedText)
                        .font(.body)
                        .lineSpacing(6)
                }

                // News articles
                if !entry.newsArticles.isEmpty {
                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Label("この日のニュース", systemImage: "newspaper")
                            .font(.headline)

                        ForEach(entry.newsArticles) { article in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(article.title)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                HStack {
                                    Text(article.source)
                                        .font(.caption)
                                        .foregroundStyle(.orange)
                                    Text(article.timeAgo)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                // Google Docs link
                if let url = entry.googleDocUrl {
                    Divider()
                    Link(destination: URL(string: url)!) {
                        HStack {
                            Image(systemName: "doc.text.fill")
                            Text("Google Docsで開く")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                        }
                        .foregroundStyle(.blue)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("日記詳細")
        .navigationBarTitleDisplayMode(.inline)
    }
}
