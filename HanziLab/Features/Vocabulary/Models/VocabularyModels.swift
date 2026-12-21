import Foundation
import SwiftUI

enum DueBucket: String, CaseIterable, Identifiable {
    case dueNow
    case soon
    case later

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .dueNow: return L10n.Vocabulary.dueNow
        case .soon: return L10n.Vocabulary.soon
        case .later: return L10n.Vocabulary.later
        }
    }

    var countLabelKey: LocalizedStringKey {
        switch self {
        case .dueNow: return L10n.Vocabulary.countDueNow
        case .soon: return L10n.Vocabulary.countDueSoon
        case .later: return L10n.Vocabulary.countLater
        }
    }

    var accentColor: Color {
        switch self {
        case .dueNow: return ColorTokens.accentSaved
        case .soon: return ColorTokens.accentReview
        case .later: return ColorTokens.accentLearned
        }
    }
}

enum LearnedStabilityFilter: String, CaseIterable, Identifiable {
    case all
    case sevenDays
    case thirtyDays
    case mastered

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .all: return L10n.Vocabulary.all
        case .sevenDays: return L10n.Vocabulary.sevenDays
        case .thirtyDays: return L10n.Vocabulary.thirtyDays
        case .mastered: return L10n.Vocabulary.mastered
        }
    }
}

enum VocabularySort: String, CaseIterable, Identifiable {
    case due
    case alphabetical

    var id: String { rawValue }
}

enum VocabularyStatusTone: Equatable {
    case overdue
    case streak
    case soon
    case later

    var foregroundColor: Color {
        switch self {
        case .overdue: return ColorTokens.accentSaved
        case .streak: return ColorTokens.accentStreak
        case .soon: return ColorTokens.accentReview
        case .later: return ColorTokens.accentLearned
        }
    }

    var backgroundColor: Color {
        switch self {
        case .overdue, .streak: return foregroundColor.opacity(0.15)
        case .soon: return ColorTokens.accentReview.opacity(0.18)
        case .later: return ColorTokens.accentLearned.opacity(0.15)
        }
    }
}

struct VocabularyWord: Identifiable, Equatable {
    let id: String
    let simplifiedHanzi: String
    let pinyin: String
    let meaning: String
    let bucket: DueBucket?
    let intervalDays: Int
    let status: String
    let ease: String
    let repetitions: String
    let dueOrder: Int
    let tone: VocabularyStatusTone

    func hanzi(useTraditional: Bool) -> String {
        guard useTraditional else { return simplifiedHanzi }
        return simplifiedHanzi.applyingTransform(StringTransform("Simplified-Traditional"), reverse: false) ?? simplifiedHanzi
    }
}
