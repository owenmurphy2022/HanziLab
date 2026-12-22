import SwiftUI

enum LearnCardKind: String, Identifiable, Equatable {
    case review
    case new

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .review: return L10n.Learn.review
        case .new: return L10n.Learn.new
        }
    }
}

struct LearnExample: Identifiable, Equatable {
    let id: String
    let simplifiedText: String
    let traditionalText: String
    let pinyin: String
    let translation: String

    func text(useTraditional: Bool) -> String {
        useTraditional ? traditionalText : simplifiedText
    }
}

struct LearnMeaning: Equatable {
    let english: String
    let simplifiedChinese: String
    let traditionalChinese: String

    func text(useTraditional: Bool, usesChinese: Bool) -> String {
        guard usesChinese else { return english }
        return useTraditional ? traditionalChinese : simplifiedChinese
    }
}

enum LearnPartOfSpeech: Equatable {
    case noun
    case verb
    case adjective
    case nounVerb

    var titleKey: LocalizedStringKey {
        switch self {
        case .noun: return L10n.Learn.partOfSpeechNoun
        case .verb: return L10n.Learn.partOfSpeechVerb
        case .adjective: return L10n.Learn.partOfSpeechAdjective
        case .nounVerb: return L10n.Learn.partOfSpeechNounVerb
        }
    }
}

struct LearnCard: Identifiable, Equatable {
    let id: String
    let kind: LearnCardKind
    let simplified: String
    let traditional: String
    let pinyin: String
    let meaning: LearnMeaning
    let partOfSpeech: LearnPartOfSpeech
    let example: LearnExample

    func text(useTraditional: Bool) -> String {
        useTraditional ? traditional : simplified
    }
}

enum LearnRating: String, CaseIterable, Identifiable, Hashable {
    case stillLearning
    case almostGotIt
    case learned
    case alreadyKnow

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .stillLearning: return L10n.Learn.stillLearning
        case .almostGotIt: return L10n.Learn.almostGotIt
        case .learned: return L10n.Learn.learned
        case .alreadyKnow: return L10n.Learn.alreadyKnow
        }
    }

    var subtitleKey: LocalizedStringKey {
        switch self {
        case .stillLearning: return L10n.Learn.stillLearningSubtitle
        case .almostGotIt: return L10n.Learn.almostGotItSubtitle
        case .learned: return L10n.Learn.learnedSubtitle
        case .alreadyKnow: return L10n.Learn.alreadyKnowSubtitle
        }
    }
}

struct LearnSessionSummary {
    let completedCount: Int
    let reviewCount: Int
    let newCount: Int
    let alreadyKnownCount: Int
}
