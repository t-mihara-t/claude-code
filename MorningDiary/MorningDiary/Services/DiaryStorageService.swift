import Foundation

class DiaryStorageService: ObservableObject {
    static let shared = DiaryStorageService()

    @Published var entries: [DiaryEntry] = []

    private let storageKey = "diary_entries"

    private init() {
        loadEntries()
    }

    func saveEntry(_ entry: DiaryEntry) {
        entries.insert(entry, at: 0)
        persistEntries()
    }

    func updateEntry(_ entry: DiaryEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
            persistEntries()
        }
    }

    func deleteEntry(_ entry: DiaryEntry) {
        entries.removeAll { $0.id == entry.id }
        persistEntries()
    }

    func todayEntry() -> DiaryEntry? {
        let calendar = Calendar.current
        return entries.first { calendar.isDateInToday($0.date) }
    }

    func entriesForMonth(year: Int, month: Int) -> [DiaryEntry] {
        let calendar = Calendar.current
        return entries.filter { entry in
            let components = calendar.dateComponents([.year, .month], from: entry.date)
            return components.year == year && components.month == month
        }
    }

    private func persistEntries() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadEntries() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([DiaryEntry].self, from: data)
        else { return }
        entries = saved
    }
}
