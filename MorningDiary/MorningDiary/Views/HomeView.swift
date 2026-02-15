import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var alarmService = AlarmService.shared
    @StateObject private var storageService = DiaryStorageService.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Greeting card
                    greetingCard

                    // Quick start button
                    quickStartButton

                    // Next alarm info
                    if let nextAlarm = alarmService.nextAlarmTime {
                        nextAlarmCard(time: nextAlarm)
                    }

                    // Today's entry
                    if let todayEntry = storageService.todayEntry() {
                        todayEntryCard(entry: todayEntry)
                    }

                    // Recent entries
                    recentEntriesSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("朝日記")
        }
    }

    // MARK: - Greeting Card

    private var greetingCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(greetingText)
                .font(.title2)
                .fontWeight(.bold)

            Text(todayDateString)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Quick Start Button

    private var quickStartButton: some View {
        Button {
            appState.showMorningFlow = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "mic.fill")
                    .font(.title2)
                VStack(alignment: .leading) {
                    Text("朝日記を始める")
                        .font(.headline)
                    Text("気分チェック → ニュース → 音声日記")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Image(systemName: "chevron.right")
            }
            .foregroundStyle(.white)
            .padding()
            .background(
                LinearGradient(
                    colors: [.orange, .pink],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    // MARK: - Next Alarm Card

    private func nextAlarmCard(time: String) -> some View {
        HStack {
            Image(systemName: "alarm.fill")
                .foregroundStyle(.orange)
            Text("次のアラーム")
                .foregroundStyle(.secondary)
            Spacer()
            Text(time)
                .fontWeight(.semibold)
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Today's Entry

    private func todayEntryCard(entry: DiaryEntry) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("今日の日記")
                    .font(.headline)
                Spacer()
                Text(entry.mood.emoji)
                    .font(.title)
            }

            Text(entry.transcribedText)
                .font(.body)
                .lineLimit(3)
                .foregroundStyle(.secondary)

            if let url = entry.googleDocUrl {
                Link(destination: URL(string: url)!) {
                    HStack {
                        Image(systemName: "doc.text.fill")
                        Text("Google Docsで開く")
                    }
                    .font(.caption)
                    .foregroundStyle(.blue)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Recent Entries

    private var recentEntriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("最近の日記")
                .font(.headline)

            if storageService.entries.isEmpty {
                Text("まだ日記がありません。\n朝日記を始めてみましょう！")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
            } else {
                ForEach(storageService.entries.prefix(5)) { entry in
                    DiaryEntryRow(entry: entry)
                }
            }
        }
    }

    // MARK: - Helpers

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "おはようございます"
        case 12..<17: return "こんにちは"
        default: return "こんばんは"
        }
    }

    private var todayDateString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy年M月d日(E)"
        return formatter.string(from: Date())
    }
}

// MARK: - Diary Entry Row

struct DiaryEntryRow: View {
    let entry: DiaryEntry

    var body: some View {
        HStack(spacing: 12) {
            Text(entry.mood.emoji)
                .font(.title2)

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.formattedDate)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(entry.transcribedText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            Text(entry.formattedTime)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }
}
