//
//  VocabularyRepository.swift
//  HanziLab
//

import Foundation

protocol VocabularyRepositoryProtocol {
    func fetchReviewEntries() -> [VocabularyEntry]
    func fetchLearnedEntries() -> [VocabularyEntry]
}

struct MockVocabularyRepository: VocabularyRepositoryProtocol {
    func fetchReviewEntries() -> [VocabularyEntry] {
        let now = Date()
        return [
            VocabularyEntry(id: "review-1", simplified: "坚持", traditional: "堅持", pinyin: "jiān chí", english: "to persevere", stabilityDays: 3, dueDate: now.addingTimeInterval(-5400)),
            VocabularyEntry(id: "review-2", simplified: "提醒", traditional: "提醒", pinyin: "tí xīng", english: "to remind", stabilityDays: 8, dueDate: now.addingTimeInterval(-900)),
            VocabularyEntry(id: "review-3", simplified: "机会", traditional: "機會", pinyin: "jī huì", english: "opportunity", stabilityDays: 14, dueDate: now.addingTimeInterval(10800)),
            VocabularyEntry(id: "review-4", simplified: "值得", traditional: "值得", pinyin: "zhí dé", english: "worthwhile", stabilityDays: 21, dueDate: now.addingTimeInterval(72000)),
            VocabularyEntry(id: "review-5", simplified: "关系", traditional: "關係", pinyin: "guān xi", english: "relationship", stabilityDays: 45, dueDate: now.addingTimeInterval(172800)),
            VocabularyEntry(id: "review-6", simplified: "练习", traditional: "練習", pinyin: "liàn xí", english: "to practice", stabilityDays: 2, dueDate: now.addingTimeInterval(32400)),
        ]
    }

    func fetchLearnedEntries() -> [VocabularyEntry] {
        let now = Date()
        return [
            VocabularyEntry(id: "learned-1", simplified: "学习", traditional: "學習", pinyin: "xué xí", english: "to study", stabilityDays: 7, dueDate: now.addingTimeInterval(604800)),
            VocabularyEntry(id: "learned-2", simplified: "理解", traditional: "理解", pinyin: "lǐ jiě", english: "to understand", stabilityDays: 18, dueDate: now.addingTimeInterval(1209600)),
            VocabularyEntry(id: "learned-3", simplified: "环境", traditional: "環境", pinyin: "huán jìng", english: "environment", stabilityDays: 38, dueDate: now.addingTimeInterval(2419200)),
            VocabularyEntry(id: "learned-4", simplified: "经验", traditional: "經驗", pinyin: "jīng yàn", english: "experience", stabilityDays: 96, dueDate: now.addingTimeInterval(4838400)),
            VocabularyEntry(id: "learned-5", simplified: "习惯", traditional: "習慣", pinyin: "xí guàn", english: "habit", stabilityDays: 145, dueDate: now.addingTimeInterval(7257600)),
            VocabularyEntry(id: "learned-6", simplified: "表达", traditional: "表達", pinyin: "biǎo dá", english: "to express", stabilityDays: 64, dueDate: now.addingTimeInterval(3628800)),
        ]
    }
}
