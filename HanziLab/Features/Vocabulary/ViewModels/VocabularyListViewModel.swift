//
//  VocabularyListViewModel.swift
//  HanziLab
//

import Foundation
import Observation

@Observable
final class VocabularyListViewModel {
    enum Mode {
        case review
        case learned
    }

    struct UndoItem: Equatable {
        let entry: VocabularyEntry
        let index: Int
    }

    let mode: Mode
    private let repository: VocabularyRepositoryProtocol
    private(set) var entries: [VocabularyEntry]
    var searchText = ""
    var sort: VocabularySort = .dueSoon
    var showPinyin = true
    var showEnglish = true
    var reviewGroup: ReviewDueGroup = .dueNow
    var learnedFilter: LearnedFilter = .all
    var undoItem: UndoItem?

    init(mode: Mode, repository: VocabularyRepositoryProtocol = MockVocabularyRepository()) {
        self.mode = mode
        self.repository = repository
        self.entries = mode == .review ? repository.fetchReviewEntries() : repository.fetchLearnedEntries()
    }

    var filteredEntries: [VocabularyEntry] {
        var result = entries.filter { entry in
            guard !searchText.isEmpty else { return true }
            let needle = searchText.lowercased()
            return entry.simplified.lowercased().contains(needle)
                || entry.traditional.lowercased().contains(needle)
                || entry.pinyin.lowercased().contains(needle)
                || entry.english.lowercased().contains(needle)
        }

        if mode == .review {
            result = result.filter { reviewGroup.matches($0) }
        } else {
            result = result.filter { learnedFilter.matches($0) }
        }

        switch sort {
        case .dueSoon:
            result.sort { $0.dueDate < $1.dueDate }
        case .stability:
            result.sort { $0.stabilityDays > $1.stabilityDays }
        case .name:
            result.sort { $0.simplified < $1.simplified }
        }
        return result
    }

    func remove(_ entry: VocabularyEntry) {
        guard let index = entries.firstIndex(of: entry) else { return }
        entries.remove(at: index)
        undoItem = UndoItem(entry: entry, index: index)
    }

    func undoRemove() {
        guard let undoItem else { return }
        let insertionIndex = min(undoItem.index, entries.count)
        entries.insert(undoItem.entry, at: insertionIndex)
        self.undoItem = nil
    }

    func dismissUndo() {
        undoItem = nil
    }
}

private extension ReviewDueGroup {
    func matches(_ entry: VocabularyEntry) -> Bool {
        let hours = entry.dueDate.timeIntervalSinceNow / 3600
        switch self {
        case .dueNow: return hours <= 0
        case .soon: return hours > 0 && hours <= 24
        case .later: return hours > 24
        }
    }
}
