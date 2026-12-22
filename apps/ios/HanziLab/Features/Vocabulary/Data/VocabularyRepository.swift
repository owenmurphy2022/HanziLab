import Foundation

protocol VocabularyRepositoryProtocol {
    func fetchReviewWords() -> [VocabularyWord]
    func fetchLearnedWords() -> [VocabularyWord]
}

struct MockVocabularyRepository: VocabularyRepositoryProtocol {
    func fetchReviewWords() -> [VocabularyWord] {
        [
            .init(id: "r1", simplifiedHanzi: "讳", pinyin: "huì", meaning: "conceal; shun; regard as taboo", bucket: .dueNow, intervalDays: 0, status: "Overdue 2d", ease: "Ease 2.1", repetitions: "×2", dueOrder: 1, tone: .overdue),
            .init(id: "r2", simplifiedHanzi: "司令", pinyin: "sī lìng", meaning: "commanding officer", bucket: .dueNow, intervalDays: 0, status: "Due today", ease: "Ease 2.3", repetitions: "×3", dueOrder: 2, tone: .overdue),
            .init(id: "r3", simplifiedHanzi: "帆", pinyin: "fān", meaning: "sail; boat", bucket: .dueNow, intervalDays: 0, status: "Due today", ease: "Ease 2.4", repetitions: "×2", dueOrder: 3, tone: .streak),
            .init(id: "r4", simplifiedHanzi: "风度", pinyin: "fēng dù", meaning: "elegance (for men), elegant demeanor, gracious bearing", bucket: .soon, intervalDays: 1, status: "In 18h", ease: "Ease 2.5", repetitions: "×4", dueOrder: 4, tone: .soon),
            .init(id: "r5", simplifiedHanzi: "发扬", pinyin: "fā yáng", meaning: "to develop, to make full use of", bucket: .soon, intervalDays: 2, status: "In 2d", ease: "Ease 2.5", repetitions: "×3", dueOrder: 5, tone: .soon),
            .init(id: "r6", simplifiedHanzi: "奔", pinyin: "bēn", meaning: "run fast, flee; rush about; run", bucket: .soon, intervalDays: 3, status: "In 3d", ease: "Ease 2.6", repetitions: "×4", dueOrder: 6, tone: .soon),
            .init(id: "r7", simplifiedHanzi: "炊", pinyin: "chuī", meaning: "cook; meal", bucket: .later, intervalDays: 5, status: "Next: 5d", ease: "Ease 2.6", repetitions: "×5", dueOrder: 7, tone: .later),
            .init(id: "r8", simplifiedHanzi: "物美价廉", pinyin: "wù měi jià lián", meaning: "good quality and cheap", bucket: .later, intervalDays: 6, status: "Next: 6d", ease: "Ease 2.7", repetitions: "×5", dueOrder: 8, tone: .later)
        ]
    }

    func fetchLearnedWords() -> [VocabularyWord] {
        [
            .init(id: "l1", simplifiedHanzi: "绅士", pinyin: "shēn shì", meaning: "gentleman", bucket: nil, intervalDays: 32, status: "Next: 32d", ease: "Ease 2.6", repetitions: "×7", dueOrder: 1, tone: .later),
            .init(id: "l2", simplifiedHanzi: "国务院", pinyin: "Guó Wù Yuàn", meaning: "State Council (PRC), State Department (US)", bucket: nil, intervalDays: 68, status: "Next: 68d", ease: "Ease 2.8", repetitions: "×9", dueOrder: 2, tone: .later),
            .init(id: "l3", simplifiedHanzi: "奔驰", pinyin: "bēn chí", meaning: "to run quickly, to speed, to gallop", bucket: nil, intervalDays: 14, status: "Next: 14d", ease: "Ease 2.5", repetitions: "×5", dueOrder: 3, tone: .later),
            .init(id: "l4", simplifiedHanzi: "丢人", pinyin: "diū rén", meaning: "to lose face", bucket: nil, intervalDays: 21, status: "Next: 21d", ease: "Ease 2.5", repetitions: "×6", dueOrder: 4, tone: .later),
            .init(id: "l5", simplifiedHanzi: "渴望", pinyin: "kě wàng", meaning: "to thirst for, to long for", bucket: nil, intervalDays: 45, status: "Next: 45d", ease: "Ease 2.7", repetitions: "×8", dueOrder: 5, tone: .later),
            .init(id: "l6", simplifiedHanzi: "测量", pinyin: "cè liáng", meaning: "survey, to measure, to gauge, to determine", bucket: nil, intervalDays: 92, status: "Next: 92d", ease: "Ease 2.9", repetitions: "×11", dueOrder: 6, tone: .later),
            .init(id: "l7", simplifiedHanzi: "格式", pinyin: "gé shì", meaning: "form, specification, format", bucket: nil, intervalDays: 36, status: "Next: 36d", ease: "Ease 2.6", repetitions: "×7", dueOrder: 7, tone: .later),
            .init(id: "l8", simplifiedHanzi: "悲哀", pinyin: "bēi āi", meaning: "grieved, sorrowful", bucket: nil, intervalDays: 18, status: "Next: 18d", ease: "Ease 2.4", repetitions: "×6", dueOrder: 8, tone: .later),
            .init(id: "l9", simplifiedHanzi: "弱点", pinyin: "ruò diǎn", meaning: "weak point, failing", bucket: nil, intervalDays: 62, status: "Next: 62d", ease: "Ease 2.8", repetitions: "×9", dueOrder: 9, tone: .later)
        ]
    }
}
