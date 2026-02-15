import SwiftUI

struct SavingView: View {
    @ObservedObject var viewModel: MorningFlowViewModel

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ProgressView()
                .scaleEffect(1.5)
                .progressViewStyle(.circular)

            Text("日記を保存中...")
                .font(.title3)
                .fontWeight(.medium)

            VStack(spacing: 8) {
                Text("ローカルに保存")
                    .foregroundStyle(.secondary)
                if GoogleAuthService.shared.isAuthenticated {
                    Text("Google Docsにアップロード中")
                        .foregroundStyle(.secondary)
                }
            }
            .font(.subheadline)

            Spacer()
        }
    }
}
