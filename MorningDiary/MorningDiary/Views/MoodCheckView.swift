import SwiftUI

struct MoodCheckView: View {
    @ObservedObject var viewModel: MorningFlowViewModel

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Header
            VStack(spacing: 12) {
                Text("おはようございます")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("今朝の気分はどうですか？")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            // Mood selection
            HStack(spacing: 16) {
                ForEach(Mood.allCases, id: \.self) { mood in
                    MoodButton(
                        mood: mood,
                        isSelected: viewModel.selectedMood == mood,
                        action: {
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.selectedMood = mood
                            }
                        }
                    )
                }
            }
            .padding(.horizontal)

            // Selected mood label
            Text(viewModel.selectedMood.label)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.orange)

            Spacer()

            // Next button
            Button {
                viewModel.proceedToNews()
            } label: {
                Text("次へ：ニュースを見る")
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

struct MoodButton: View {
    let mood: Mood
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(mood.emoji)
                    .font(.system(size: isSelected ? 48 : 36))

                Text(mood.label)
                    .font(.caption)
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .background(isSelected ? Color.orange.opacity(0.15) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.orange : Color.clear, lineWidth: 2)
            )
        }
        .scaleEffect(isSelected ? 1.1 : 1.0)
    }
}
