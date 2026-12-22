import SwiftUI

struct DailyPromptContent: Equatable {
    let simplified: String
    let traditional: String
    let pinyin: String
    let englishMeaning: String
    let simplifiedMeaning: String
    let traditionalMeaning: String

    func text(useTraditional: Bool) -> String {
        useTraditional ? traditional : simplified
    }

    func meaning(useTraditional: Bool, usesChinese: Bool) -> String {
        guard usesChinese else { return englishMeaning }
        return useTraditional ? traditionalMeaning : simplifiedMeaning
    }
}

struct DailyPrompt: Equatable {
    let content: DailyPromptContent
}

struct DailyPromptComment: Identifiable, Equatable {
    let id: String
    let author: String
    let content: DailyPromptContent
    let hoursAgo: Int
}

struct DailyPromptReaction: Identifiable, Equatable {
    let id: String
    let emoji: String
    let author: String
}

struct DailyPromptPost: Identifiable, Equatable {
    let id: String
    let author: String
    let content: DailyPromptContent
    let hoursAgo: Int
    var reactions: [DailyPromptReaction]
    var comments: [DailyPromptComment]

    var reactionCount: Int { reactions.count }
    var commentCount: Int { comments.count }
}

enum DailyPromptSheetTab: String, CaseIterable, Identifiable {
    case reactions
    case comments

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .reactions: return L10n.DailyPrompt.reactions
        case .comments: return L10n.DailyPrompt.comments
        }
    }
}

enum DailyPromptSheet: Identifiable {
    case answer
    case conversation(postID: String)

    var id: String {
        switch self {
        case .answer: return "answer"
        case let .conversation(postID): return "conversation-\(postID)"
        }
    }
}
