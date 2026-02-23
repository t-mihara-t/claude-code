import SwiftUI

struct NewsDisplayView: View {
    @ObservedObject var viewModel: MorningFlowViewModel

    var body: some View {
        VStack(spacing: 16) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: "newspaper.fill")
                    .font(.title)
                    .foregroundStyle(.orange)
                Text("今朝のトップニュース")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("重要度・話題性の高い5つのニュース")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 16)

            if viewModel.isLoadingNews {
                Spacer()
                ProgressView("ニュースを取得中...")
                    .progressViewStyle(.circular)
                Spacer()
            } else if viewModel.newsArticles.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "newspaper")
                        .font(.system(size: 48))
                        .foregroundStyle(.gray)
                    Text("ニュースを取得できませんでした")
                        .foregroundStyle(.secondary)
                    Button("再試行") {
                        Task {
                            await viewModel.fetchNews()
                        }
                    }
                    .foregroundStyle(.orange)
                }
                Spacer()
            } else {
                // News list
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.newsArticles.enumerated()), id: \.element.id) { index, article in
                            NewsCardView(article: article, rank: index + 1)
                        }
                    }
                    .padding(.horizontal)
                }
            }

            // Next button
            Button {
                viewModel.proceedToVoiceDiary()
            } label: {
                Text("次へ：音声日記を録音する")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal)
            .padding(.bottom, 16)
        }
    }
}

struct NewsCardView: View {
    let article: NewsArticle
    let rank: Int

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Rank badge
            Text("\(rank)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(rankColor)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 6) {
                Text(article.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(3)

                if !article.description.isEmpty {
                    Text(article.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                HStack {
                    Text(article.source)
                        .font(.caption2)
                        .foregroundStyle(.orange)

                    Text(article.timeAgo)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var rankColor: Color {
        switch rank {
        case 1: return .red
        case 2: return .orange
        case 3: return .yellow
        default: return .gray
        }
    }
}
