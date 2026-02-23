import Foundation

enum Mood: String, Codable, CaseIterable {
    case great
    case good
    case neutral
    case bad
    case terrible

    var emoji: String {
        switch self {
        case .great: return "😄"
        case .good: return "🙂"
        case .neutral: return "😐"
        case .bad: return "😞"
        case .terrible: return "😢"
        }
    }

    var label: String {
        switch self {
        case .great: return "最高"
        case .good: return "良い"
        case .neutral: return "普通"
        case .bad: return "悪い"
        case .terrible: return "最悪"
        }
    }

    var color: String {
        switch self {
        case .great: return "moodGreat"
        case .good: return "moodGood"
        case .neutral: return "moodNeutral"
        case .bad: return "moodBad"
        case .terrible: return "moodTerrible"
        }
    }
}
