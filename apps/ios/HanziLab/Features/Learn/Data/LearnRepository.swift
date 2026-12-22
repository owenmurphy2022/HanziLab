import Foundation

protocol LearnRepositoryProtocol {
    func fetchCards() throws -> [LearnCard]
    func recordRating(_ rating: LearnRating, for card: LearnCard) throws
    func undoRating(_ rating: LearnRating, for card: LearnCard) throws
}

final class MockLearnRepository: LearnRepositoryProtocol {
    private static let knownCardIDsKey = "learn.mock.knownCardIDs"

    private static let cards: [LearnCard] = [
        LearnCard(
            id: "study",
            kind: .review,
            simplified: "学习",
            traditional: "學習",
            pinyin: "xué xí",
            meaning: LearnMeaning(
                english: "to study; to learn",
                simplifiedChinese: "学习；掌握知识",
                traditionalChinese: "學習；掌握知識"
            ),
            partOfSpeech: .verb,
            example: LearnExample(
                id: "study-example",
                simplifiedText: "我每天学习中文。",
                traditionalText: "我每天學習中文。",
                pinyin: "Wǒ měitiān xuéxí Zhōngwén.",
                translation: "I study Chinese every day."
            )
        ),
        LearnCard(
            id: "friend",
            kind: .review,
            simplified: "朋友",
            traditional: "朋友",
            pinyin: "péng you",
            meaning: LearnMeaning(
                english: "friend",
                simplifiedChinese: "朋友",
                traditionalChinese: "朋友"
            ),
            partOfSpeech: .noun,
            example: LearnExample(
                id: "friend-example",
                simplifiedText: "她是我的好朋友。",
                traditionalText: "她是我的好朋友。",
                pinyin: "Tā shì wǒ de hǎo péngyou.",
                translation: "She is a good friend of mine."
            )
        ),
        LearnCard(
            id: "quiet",
            kind: .new,
            simplified: "安静",
            traditional: "安靜",
            pinyin: "ān jìng",
            meaning: LearnMeaning(
                english: "quiet; peaceful",
                simplifiedChinese: "安静；宁静",
                traditionalChinese: "安靜；寧靜"
            ),
            partOfSpeech: .adjective,
            example: LearnExample(
                id: "quiet-example",
                simplifiedText: "图书馆里很安静。",
                traditionalText: "圖書館裡很安靜。",
                pinyin: "Túshūguǎn lǐ hěn ānjìng.",
                translation: "It is very quiet in the library."
            )
        ),
        LearnCard(
            id: "discover",
            kind: .new,
            simplified: "发现",
            traditional: "發現",
            pinyin: "fā xiàn",
            meaning: LearnMeaning(
                english: "to discover; to notice",
                simplifiedChinese: "发现；察觉",
                traditionalChinese: "發現；察覺"
            ),
            partOfSpeech: .verb,
            example: LearnExample(
                id: "discover-example",
                simplifiedText: "我发现了一家新咖啡馆。",
                traditionalText: "我發現了一家新咖啡館。",
                pinyin: "Wǒ fāxiàn le yì jiā xīn kāfēiguǎn.",
                translation: "I found a new café."
            )
        ),
        LearnCard(
            id: "habit",
            kind: .new,
            simplified: "习惯",
            traditional: "習慣",
            pinyin: "xí guàn",
            meaning: LearnMeaning(
                english: "habit; to be used to",
                simplifiedChinese: "习惯；适应",
                traditionalChinese: "習慣；適應"
            ),
            partOfSpeech: .nounVerb,
            example: LearnExample(
                id: "habit-example",
                simplifiedText: "早起是一个好习惯。",
                traditionalText: "早起是一個好習慣。",
                pinyin: "Zǎoqǐ shì yí ge hǎo xíguàn.",
                translation: "Getting up early is a good habit."
            )
        )
    ]

    private let defaults: UserDefaults
    private var knownCardIDs: Set<String>

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.knownCardIDs = Set(defaults.stringArray(forKey: Self.knownCardIDsKey) ?? [])
    }

    func fetchCards() throws -> [LearnCard] {
        Self.cards.filter { !knownCardIDs.contains($0.id) }
    }

    func recordRating(_ rating: LearnRating, for card: LearnCard) throws {
        if rating == .alreadyKnow {
            knownCardIDs.insert(card.id)
            persistKnownCardIDs()
        }
    }

    func undoRating(_ rating: LearnRating, for card: LearnCard) throws {
        if rating == .alreadyKnow {
            knownCardIDs.remove(card.id)
            persistKnownCardIDs()
        }
    }

    private func persistKnownCardIDs() {
        defaults.set(Array(knownCardIDs), forKey: Self.knownCardIDsKey)
    }
}
