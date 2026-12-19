import Foundation
import SwiftUI

enum ReadingSection: String, CaseIterable, Identifiable, Equatable {
    case stories
    case sentences

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .stories: return L10n.Reading.stories
        case .sentences: return L10n.Reading.sentences
        }
    }
}

enum ReadingRoute: Hashable {
    case story(String)
}

struct ReadingVocabularyWord: Identifiable, Equatable {
    let id: String
    let simplified: String
    let pinyin: String
    let hskLevel: String
    let englishMeaning: String
    let chineseMeaning: String

    func text(useTraditional: Bool) -> String {
        readingChineseText(simplified, useTraditional: useTraditional)
    }

    func meaning(usesChinese: Bool, useTraditional: Bool) -> String {
        guard usesChinese else { return englishMeaning }
        return readingChineseText(chineseMeaning, useTraditional: useTraditional)
    }
}

struct ReadingStory: Identifiable, Equatable {
    let id: String
    let date: Date
    let title: String
    let englishTitle: String
    let recommendedHSKLevel: Int
    let durationMinutes: Int
    let newWordCount: Int
    let excerpt: String
    let body: String
    let words: [ReadingVocabularyWord]
    let isRead: Bool

    func titleText(useTraditional: Bool) -> String {
        readingChineseText(title, useTraditional: useTraditional)
    }

    func excerptText(useTraditional: Bool) -> String {
        readingChineseText(excerpt, useTraditional: useTraditional)
    }

    func bodyText(useTraditional: Bool) -> String {
        readingChineseText(body, useTraditional: useTraditional)
    }

    func replacingReadStatus(_ isRead: Bool) -> ReadingStory {
        ReadingStory(
            id: id,
            date: date,
            title: title,
            englishTitle: englishTitle,
            recommendedHSKLevel: recommendedHSKLevel,
            durationMinutes: durationMinutes,
            newWordCount: newWordCount,
            excerpt: excerpt,
            body: body,
            words: words,
            isRead: isRead
        )
    }
}

struct ReadingSentence: Identifiable, Equatable {
    let id: String
    let date: Date
    let chinese: String
    let pinyin: String
    let translation: String
    let structurePattern: String
    let structureNote: String
    let isRead: Bool

    func chineseText(useTraditional: Bool) -> String {
        readingChineseText(chinese, useTraditional: useTraditional)
    }

    func structurePatternText(useTraditional: Bool) -> String {
        readingChineseText(structurePattern, useTraditional: useTraditional)
    }

    func structureNoteText(useTraditional: Bool) -> String {
        readingChineseText(structureNote, useTraditional: useTraditional)
    }

    func replacingReadStatus(_ isRead: Bool) -> ReadingSentence {
        ReadingSentence(
            id: id,
            date: date,
            chinese: chinese,
            pinyin: pinyin,
            translation: translation,
            structurePattern: structurePattern,
            structureNote: structureNote,
            isRead: isRead
        )
    }
}

private func readingChineseText(_ text: String, useTraditional: Bool) -> String {
    guard useTraditional else { return text }
    return text.applyingTransform(StringTransform("Simplified-Traditional"), reverse: false) ?? text
}
