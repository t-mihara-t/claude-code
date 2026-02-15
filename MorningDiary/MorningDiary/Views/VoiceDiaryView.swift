import SwiftUI

struct VoiceDiaryView: View {
    @ObservedObject var viewModel: MorningFlowViewModel

    @State private var pulseAnimation = false

    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Text("音声日記")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("今朝思ったことを自由に話してください")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 16)

            // Transcription area
            ScrollView {
                VStack(alignment: .leading) {
                    if viewModel.transcribedText.isEmpty && !viewModel.isRecording {
                        Text("録音ボタンを押して話し始めてください...")
                            .foregroundStyle(.secondary)
                            .italic()
                    } else if viewModel.transcribedText.isEmpty && viewModel.isRecording {
                        Text("聞いています...")
                            .foregroundStyle(.orange)
                            .italic()
                    } else {
                        Text(viewModel.transcribedText)
                            .font(.body)
                            .lineSpacing(6)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .frame(maxHeight: .infinity)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal)

            // Error message
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }

            // Recording button
            VStack(spacing: 12) {
                Button {
                    if viewModel.isRecording {
                        viewModel.stopRecording()
                    } else {
                        viewModel.startRecording()
                    }
                } label: {
                    ZStack {
                        // Pulse effect when recording
                        if viewModel.isRecording {
                            Circle()
                                .fill(Color.red.opacity(0.2))
                                .frame(width: 100, height: 100)
                                .scaleEffect(pulseAnimation ? 1.3 : 1.0)
                                .opacity(pulseAnimation ? 0 : 0.5)
                                .animation(
                                    .easeInOut(duration: 1.0).repeatForever(autoreverses: false),
                                    value: pulseAnimation
                                )
                        }

                        Circle()
                            .fill(viewModel.isRecording ? Color.red : Color.orange)
                            .frame(width: 80, height: 80)
                            .shadow(color: (viewModel.isRecording ? Color.red : Color.orange).opacity(0.4), radius: 8)

                        Image(systemName: viewModel.isRecording ? "stop.fill" : "mic.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                    }
                }
                .onChange(of: viewModel.isRecording) { _, isRecording in
                    pulseAnimation = isRecording
                }

                Text(viewModel.isRecording ? "タップして停止" : "タップして録音開始")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 8)

            // Save button (only visible when not recording and there's text)
            if !viewModel.isRecording && !viewModel.transcribedText.isEmpty {
                Button {
                    viewModel.proceedToSave()
                } label: {
                    Text("日記を保存する")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            Spacer(minLength: 16)
        }
        .animation(.easeInOut, value: viewModel.isRecording)
        .animation(.easeInOut, value: viewModel.transcribedText.isEmpty)
    }
}
