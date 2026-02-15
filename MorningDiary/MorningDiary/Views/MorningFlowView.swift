import SwiftUI

struct MorningFlowView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = MorningFlowViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack {
                // Progress indicator
                progressBar

                // Content
                switch viewModel.currentStep {
                case .moodCheck:
                    MoodCheckView(viewModel: viewModel)
                case .news:
                    NewsDisplayView(viewModel: viewModel)
                case .voiceDiary:
                    VoiceDiaryView(viewModel: viewModel)
                case .saving:
                    SavingView(viewModel: viewModel)
                case .complete:
                    CompletionView(viewModel: viewModel, onDismiss: {
                        appState.showMorningFlow = false
                        viewModel.reset()
                    })
                }
            }
            .navigationTitle("朝日記")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if viewModel.currentStep != .saving {
                        Button("閉じる") {
                            viewModel.stopRecording()
                            appState.showMorningFlow = false
                            viewModel.reset()
                        }
                    }
                }
            }
        }
    }

    private var progressBar: some View {
        HStack(spacing: 4) {
            ForEach(0..<4, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(index <= viewModel.currentStep.rawValue ? Color.orange : Color.gray.opacity(0.3))
                    .frame(height: 4)
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}
