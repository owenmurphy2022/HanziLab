import Observation
import Foundation
import SwiftUI

@Observable
final class LearnViewModel {
    private struct Snapshot {
        let queue: [LearnCard]
        let completedCardIDs: Set<String>
        let outcomes: [String: LearnRating]
        let repeatCounts: [String: [LearnRating: Int]]
        let revealStep: Int
        let clozeAnswerRevealed: Bool
    }

    private struct LastAction {
        let card: LearnCard
        let rating: LearnRating
        let snapshot: Snapshot
    }

    private let repository: LearnRepositoryProtocol
    private var allCards: [LearnCard] = []
    private var queue: [LearnCard] = []
    private var completedCardIDs: Set<String> = []
    private var outcomes: [String: LearnRating] = [:]
    private var repeatCounts: [String: [LearnRating: Int]] = [:]
    private var lastAction: LastAction?
    private(set) var hasLoaded = false

    var revealStep = 0
    var isClozeEnabled = false
    var isPreviewVisible = true
    var isSlowAudioEnabled = false
    var clozeAnswerRevealed = false
    var favoriteCardIDs: Set<String> = []
    var alert: LearnAlert?

    init(repository: LearnRepositoryProtocol = MockLearnRepository()) {
        self.repository = repository
    }

    var currentCard: LearnCard? { queue.first }
    var previewCards: [LearnCard] { Array(queue.prefix(5)) }
    var isComplete: Bool { hasLoaded && queue.isEmpty }
    var totalCount: Int { allCards.count }
    var completedCount: Int { completedCardIDs.count }
    var reviewCount: Int { allCards.filter { $0.kind == .review }.count }
    var newCount: Int { allCards.filter { $0.kind == .new }.count }
    var completedReviewCount: Int {
        completedCardIDs.filter { id in allCards.first { $0.id == id }?.kind == .review }.count
    }
    var completedNewCount: Int {
        completedCardIDs.filter { id in allCards.first { $0.id == id }?.kind == .new }.count
    }
    var canUndo: Bool { lastAction != nil }
    var undoMessageKey: LocalizedStringKey {
        lastAction?.rating == .alreadyKnow ? L10n.Learn.undoKnownMessage : L10n.Learn.undoRatingMessage
    }

    var summary: LearnSessionSummary {
        LearnSessionSummary(
            completedCount: completedCount,
            reviewCount: completedReviewCount,
            newCount: completedNewCount,
            alreadyKnownCount: outcomes.values.filter { $0 == .alreadyKnow }.count
        )
    }

    func loadSessionIfNeeded() {
        guard !hasLoaded else { return }
        startNewSession()
    }

    func startNewSession() {
        do {
            allCards = try repository.fetchCards()
            queue = allCards
            completedCardIDs = []
            outcomes = [:]
            repeatCounts = [:]
            lastAction = nil
            revealStep = 0
            clozeAnswerRevealed = false
            hasLoaded = true
        } catch {
            alert = .error(error.localizedDescription)
        }
    }

    func reveal(_ step: Int) {
        revealStep = min(max(step, 0), 2)
        clozeAnswerRevealed = false
    }

    func toggleClozeAnswer() {
        clozeAnswerRevealed.toggle()
    }

    func toggleFavorite(for card: LearnCard) {
        if favoriteCardIDs.contains(card.id) {
            favoriteCardIDs.remove(card.id)
        } else {
            favoriteCardIDs.insert(card.id)
        }
    }

    func rateCurrentCard(_ rating: LearnRating) {
        guard let card = currentCard else { return }
        let snapshot = Snapshot(
            queue: queue,
            completedCardIDs: completedCardIDs,
            outcomes: outcomes,
            repeatCounts: repeatCounts,
            revealStep: revealStep,
            clozeAnswerRevealed: clozeAnswerRevealed
        )

        do {
            try repository.recordRating(rating, for: card)
        } catch {
            alert = .error(error.localizedDescription)
            return
        }

        lastAction = LastAction(card: card, rating: rating, snapshot: snapshot)
        queue.removeFirst()

        let previousRepeats = repeatCounts[card.id, default: [:]][rating, default: 0]
        if (rating == .stillLearning || rating == .almostGotIt) && previousRepeats == 0 {
            var cardRepeatCounts = repeatCounts[card.id, default: [:]]
            cardRepeatCounts[rating, default: 0] += 1
            repeatCounts[card.id] = cardRepeatCounts
            if rating == .almostGotIt, !queue.isEmpty {
                queue.insert(card, at: min(1, queue.count))
            } else {
                queue.append(card)
            }
        } else {
            completedCardIDs.insert(card.id)
            outcomes[card.id] = rating
        }

        revealStep = 0
        clozeAnswerRevealed = false
    }

    func undoLastAction() {
        guard let action = lastAction else { return }
        do {
            try repository.undoRating(action.rating, for: action.card)
        } catch {
            alert = .error(error.localizedDescription)
            return
        }

        queue = action.snapshot.queue
        completedCardIDs = action.snapshot.completedCardIDs
        outcomes = action.snapshot.outcomes
        repeatCounts = action.snapshot.repeatCounts
        revealStep = action.snapshot.revealStep
        clozeAnswerRevealed = action.snapshot.clozeAnswerRevealed
        lastAction = nil
    }

    func showForYouPlaceholder() {
        alert = .forYou
    }

    func showReportPlaceholder() {
        alert = .report
    }
}

struct LearnAlert: Identifiable {
    enum Kind {
        case forYou
        case report
        case error(String)
    }

    let id = UUID()
    let kind: Kind

    static var forYou: LearnAlert { LearnAlert(kind: .forYou) }
    static var report: LearnAlert { LearnAlert(kind: .report) }
    static func error(_ message: String) -> LearnAlert { LearnAlert(kind: .error(message)) }

    var titleKey: LocalizedStringKey {
        switch kind {
        case .forYou: return L10n.Learn.forYou
        case .report: return L10n.Learn.reportTitle
        case .error: return L10n.Learn.errorTitle
        }
    }

    var messageKey: LocalizedStringKey {
        switch kind {
        case .forYou: return L10n.Learn.forYouPlaceholder
        case .report: return L10n.Learn.reportPlaceholder
        case .error: return ""
        }
    }

    var errorMessage: String? {
        guard case let .error(message) = kind else { return nil }
        return message
    }
}
