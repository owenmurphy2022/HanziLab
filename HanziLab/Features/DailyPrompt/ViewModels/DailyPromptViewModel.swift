import Foundation
import Observation
import SwiftUI

@Observable
final class DailyPromptViewModel {
    private let repository: DailyPromptRepositoryProtocol
    private(set) var prompt: DailyPrompt?
    private(set) var posts: [DailyPromptPost] = []
    private(set) var hasLoaded = false
    private(set) var promptRevealStep = 0
    private(set) var postRevealSteps: [String: Int] = [:]
    private(set) var commentRevealSteps: [String: Int] = [:]
    var alert: DailyPromptAlert?

    init(repository: DailyPromptRepositoryProtocol = MockDailyPromptRepository()) {
        self.repository = repository
    }

    func loadIfNeeded() {
        guard !hasLoaded else { return }
        do {
            prompt = try repository.fetchPrompt()
            posts = try repository.fetchPosts()
            hasLoaded = true
        } catch {
            alert = .error(error.localizedDescription)
        }
    }

    func post(withID id: String) -> DailyPromptPost? {
        posts.first { $0.id == id }
    }

    func revealPrompt() {
        promptRevealStep = (promptRevealStep + 1) % 3
    }

    func revealPost(withID id: String) {
        postRevealSteps[id] = ((postRevealSteps[id] ?? 0) + 1) % 3
    }

    func revealComment(withID id: String) {
        commentRevealSteps[id] = ((commentRevealSteps[id] ?? 0) + 1) % 3
    }

    @discardableResult
    func createPost(text: String) -> Bool {
        do {
            let post = try repository.createPost(text: text)
            posts.insert(post, at: 0)
            postRevealSteps[post.id] = 0
            return true
        } catch {
            alert = .error(error.localizedDescription)
            return false
        }
    }

    @discardableResult
    func createComment(text: String, for postID: String) -> Bool {
        do {
            let comment = try repository.createComment(text: text, for: postID)
            guard let index = posts.firstIndex(where: { $0.id == postID }) else {
                alert = .error(DailyPromptRepositoryError.postNotFound.localizedDescription)
                return false
            }
            posts[index].comments.append(comment)
            return true
        } catch {
            alert = .error(error.localizedDescription)
            return false
        }
    }

    func addReaction(_ emoji: String, to postID: String) {
        do {
            try repository.addReaction(emoji, to: postID)
            guard let updatedPost = try repository.fetchPosts().first(where: { $0.id == postID }),
                  let index = posts.firstIndex(where: { $0.id == postID }) else {
                alert = .error(DailyPromptRepositoryError.postNotFound.localizedDescription)
                return
            }
            posts[index] = updatedPost
        } catch {
            alert = .error(error.localizedDescription)
        }
    }

    func showHistoryNotice() {
        alert = .history
    }

    func showCommunityNotice() {
        alert = .community
    }

    func showMembersNotice() {
        alert = .members
    }

    func showMoreNotice() {
        alert = .more
    }
}

struct DailyPromptAlert: Identifiable {
    enum Kind {
        case history
        case community
        case members
        case more
        case error(String)
    }

    let id = UUID()
    let kind: Kind

    static var history: DailyPromptAlert { DailyPromptAlert(kind: .history) }
    static var community: DailyPromptAlert { DailyPromptAlert(kind: .community) }
    static var members: DailyPromptAlert { DailyPromptAlert(kind: .members) }
    static var more: DailyPromptAlert { DailyPromptAlert(kind: .more) }
    static func error(_ message: String) -> DailyPromptAlert { DailyPromptAlert(kind: .error(message)) }

    var titleKey: LocalizedStringKey {
        switch kind {
        case .history: return L10n.DailyPrompt.historyTitle
        case .community: return L10n.DailyPrompt.communityTitle
        case .members: return L10n.DailyPrompt.membersTitle
        case .more: return L10n.DailyPrompt.moreTitle
        case .error: return L10n.Learn.errorTitle
        }
    }

    var messageKey: LocalizedStringKey {
        switch kind {
        case .history: return L10n.DailyPrompt.historyMessage
        case .community: return L10n.DailyPrompt.communityMessage
        case .members: return L10n.DailyPrompt.membersMessage
        case .more: return L10n.DailyPrompt.moreMessage
        case .error: return ""
        }
    }

    var errorMessage: String? {
        guard case let .error(message) = kind else { return nil }
        return message
    }
}
