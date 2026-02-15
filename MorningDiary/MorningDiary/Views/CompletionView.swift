import SwiftUI

struct CompletionView: View {
    @ObservedObject var viewModel: MorningFlowViewModel
    let onDismiss: () -> Void

    @State private var showCheckmark = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Success animation
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.1))
                    .frame(width: 120, height: 120)

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.green)
                    .scaleEffect(showCheckmark ? 1.0 : 0.5)
                    .opacity(showCheckmark ? 1.0 : 0)
            }
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                    showCheckmark = true
                }
            }

            VStack(spacing: 12) {
                Text("保存しました！")
                    .font(.title)
                    .fontWeight(.bold)

                Text("今日も素敵な一日になりますように")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            // Summary
            VStack(alignment: .leading, spacing: 16) {
                SummaryRow(icon: "face.smiling", label: "気分", value: "\(viewModel.selectedMood.emoji) \(viewModel.selectedMood.label)")
                SummaryRow(icon: "text.quote", label: "日記", value: "\(viewModel.transcribedText.count)文字")

                if let docUrl = viewModel.savedDocUrl {
                    Link(destination: URL(string: docUrl)!) {
                        HStack {
                            Image(systemName: "doc.text.fill")
                                .foregroundStyle(.blue)
                            Text("Google Docsで見る")
                                .foregroundStyle(.blue)
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal)

            // Error if any
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }

            Spacer()

            // Close button
            Button(action: onDismiss) {
                Text("閉じる")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
    }
}

struct SummaryRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.orange)
                .frame(width: 24)
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}
