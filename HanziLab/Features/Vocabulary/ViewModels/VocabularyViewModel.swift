import Observation
import Foundation

enum VocabularyScreen {
    case review
    case learned
}

@Observable
final class VocabularyViewModel {
    private let repository: VocabularyRepositoryProtocol
    let screen: VocabularyScreen

    private(set) var reviewWords: [VocabularyWord]
    private(set) var learnedWords: [VocabularyWord]

    var selectedBucket: DueBucket = .dueNow
    var stabilityFilter: LearnedStabilityFilter = .all
    var sort: VocabularySort = .due
    var query: String = ""
    var showPinyin: Bool = true
    var showEnglish: Bool = true
    var removedWord: VocabularyWord?
    var removedIndex: Int?
    var removedFromReview: Bool?
    var showUndoToast: Bool = false

    init(screen: VocabularyScreen, repository: VocabularyRepositoryProtocol = MockVocabularyRepository()) {
        self.screen = screen
        self.repository = repository
        self.reviewWords = repository.fetchReviewWords()
        self.learnedWords = repository.fetchLearnedWords()
    }

    var bucketCounts: [DueBucket: Int] {
        Dictionary(
            uniqueKeysWithValues: DueBucket.allCases.map { bucket in
                (bucket, reviewWords.filter { $0.bucket == bucket }.count)
            }
        )
    }

    var filteredWords: [VocabularyWord] {
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let source: [VocabularyWord]
        switch screen {
        case .review:
            source = reviewWords.filter { $0.bucket == selectedBucket }
        case .learned:
            source = learnedWords.filter { word in
                switch stabilityFilter {
                case .all: return true
                case .sevenDays: return word.intervalDays >= 7 && word.intervalDays < 30
                case .thirtyDays: return word.intervalDays >= 30 && word.intervalDays < 60
                case .mastered: return word.intervalDays >= 60
                }
            }
        }

        let searched = source.filter { word in
            guard !normalizedQuery.isEmpty else { return true }
            return word.simplifiedHanzi.lowercased().contains(normalizedQuery)
                || word.pinyin.lowercased().contains(normalizedQuery)
                || word.meaning.lowercased().contains(normalizedQuery)
        }

        switch (screen, sort) {
        case (.review, .due):
            return searched.sorted { $0.dueOrder < $1.dueOrder }
        case (.learned, .due):
            return searched.sorted { $0.intervalDays > $1.intervalDays }
        case (_, .alphabetical):
            return searched.sorted { $0.pinyin.localizedCaseInsensitiveCompare($1.pinyin) == .orderedAscending }
        }
    }

    func remove(_ word: VocabularyWord) {
        switch screen {
        case .review:
            if let index = reviewWords.firstIndex(of: word) {
                removedIndex = index
                removedFromReview = true
                removedWord = word
                reviewWords.remove(at: index)
            }
        case .learned:
            if let index = learnedWords.firstIndex(of: word) {
                removedIndex = index
                removedFromReview = false
                removedWord = word
                learnedWords.remove(at: index)
            }
        }
        showUndoToast = removedWord != nil
    }

    func undoRemoval() {
        guard let word = removedWord, let index = removedIndex, let fromReview = removedFromReview else { return }
        if fromReview {
            let insertionIndex = min(index, reviewWords.count)
            reviewWords.insert(word, at: insertionIndex)
        } else {
            let insertionIndex = min(index, learnedWords.count)
            learnedWords.insert(word, at: insertionIndex)
        }
        clearRemovalState()
    }

    func clearRemovalState() {
        removedWord = nil
        removedIndex = nil
        removedFromReview = nil
        showUndoToast = false
    }

    func toggleSort() {
        sort = sort == .due ? .alphabetical : .due
    }
}
