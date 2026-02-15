import Foundation
import Combine

@MainActor
class MorningFlowViewModel: ObservableObject {
    enum FlowStep: Int, CaseIterable {
        case moodCheck = 0
        case news = 1
        case voiceDiary = 2
        case saving = 3
        case complete = 4
    }

    @Published var currentStep: FlowStep = .moodCheck
    @Published var selectedMood: Mood = .neutral
    @Published var transcribedText: String = ""
    @Published var newsArticles: [NewsArticle] = []
    @Published var isLoadingNews = false
    @Published var isSaving = false
    @Published var savedDocUrl: String?
    @Published var errorMessage: String?

    private let speechService = SpeechRecognitionService.shared
    private let newsService = NewsService.shared
    private let docsService = GoogleDocsService.shared
    private let storageService = DiaryStorageService.shared

    private var cancellables = Set<AnyCancellable>()

    init() {
        // Sync transcribed text from speech service
        speechService.$transcribedText
            .receive(on: DispatchQueue.main)
            .assign(to: &$transcribedText)
    }

    // MARK: - Flow Navigation

    func proceedToNews() {
        currentStep = .news
        Task {
            await fetchNews()
        }
    }

    func proceedToVoiceDiary() {
        currentStep = .voiceDiary
    }

    func proceedToSave() {
        currentStep = .saving
        Task {
            await saveDiary()
        }
    }

    // MARK: - News

    func fetchNews() async {
        isLoadingNews = true
        await newsService.fetchTopNews()
        newsArticles = newsService.topNews
        isLoadingNews = false
    }

    // MARK: - Voice Recording

    func startRecording() {
        speechService.requestAuthorization()
        do {
            speechService.resetTranscription()
            try speechService.startRecording()
        } catch {
            errorMessage = "録音を開始できませんでした: \(error.localizedDescription)"
        }
    }

    func stopRecording() {
        speechService.stopRecording()
        transcribedText = speechService.transcribedText
    }

    var isRecording: Bool {
        speechService.isRecording
    }

    // MARK: - Save Diary

    func saveDiary() async {
        isSaving = true
        errorMessage = nil

        let entry = DiaryEntry(
            mood: selectedMood,
            transcribedText: transcribedText,
            newsArticles: newsArticles
        )

        // Save locally first
        storageService.saveEntry(entry)

        // Then save to Google Docs if authenticated
        if GoogleAuthService.shared.isAuthenticated {
            do {
                let (docId, docUrl) = try await docsService.saveDiaryEntry(entry)
                var updatedEntry = entry
                updatedEntry.googleDocId = docId
                updatedEntry.googleDocUrl = docUrl
                storageService.updateEntry(updatedEntry)
                savedDocUrl = docUrl
            } catch {
                errorMessage = "Google Docsへの保存に失敗しました: \(error.localizedDescription)"
            }
        }

        isSaving = false
        currentStep = .complete
    }

    // MARK: - Reset

    func reset() {
        currentStep = .moodCheck
        selectedMood = .neutral
        transcribedText = ""
        newsArticles = []
        savedDocUrl = nil
        errorMessage = nil
        speechService.resetTranscription()
    }
}
