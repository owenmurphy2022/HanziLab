//
//  VocabularyModels.swift
//  HanziLab
//

import Foundation
import SwiftUI

struct VocabularyEntry: Identifiable, Equatable {
    let id: String
    let simplified: String
    let traditional: String
    let pinyin: String
    let english: String
    let stabilityDays: Int
    let dueDate: Date

    func text(useTraditional: Bool) -> String {
        useTraditional ? traditional : simplified
    }
}

enum ReviewDueGroup: String, CaseIterable, Identifiable {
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
}

enum LearnedFilter: String, CaseIterable, Identifiable {
    case all
    case sevenDays
    case thirtyDays
    case mastered

    var id: String { rawValue }
    var titleKey: LocalizedStringKey {
        switch self {
        case .all: return L10n.Vocabulary.all
        case .sevenDays: return L10n.Vocabulary.stabilitySeven
        case .thirtyDays: return L10n.Vocabulary.stabilityThirty
        case .mastered: return L10n.Vocabulary.mastered
        }
    }

    func matches(_ entry: VocabularyEntry) -> Bool {
        switch self {
        case .all: return true
        case .sevenDays: return entry.stabilityDays >= 7
        case .thirtyDays: return entry.stabilityDays >= 30
        case .mastered: return entry.stabilityDays >= 90
        }
    }
}

enum VocabularySort: String, CaseIterable, Identifiable {
    case dueSoon
    case stability
    case name

    var id: String { rawValue }
    var titleKey: LocalizedStringKey {
        switch self {
        case .dueSoon: return L10n.Vocabulary.sortDueSoon
        case .stability: return L10n.Vocabulary.sortStability
        case .name: return L10n.Vocabulary.sortName
        }
    }
}

