import Foundation

protocol ReadingRepositoryProtocol {
    func fetchStories() throws -> [ReadingStory]
    func fetchSentences() throws -> [ReadingSentence]
    func fetchSavedVocabularyIDs() throws -> Set<String>
    func setStoryRead(_ isRead: Bool, storyID: String) throws
    func setSentenceRead(_ isRead: Bool, sentenceID: String) throws
    func setVocabularySaved(_ isSaved: Bool, wordID: String) throws
}

final class MockReadingRepository: ReadingRepositoryProtocol {
    private enum Keys {
        static let storyReadOverrides = "reading.mock.storyReadOverrides"
        static let sentenceReadOverrides = "reading.mock.sentenceReadOverrides"
        static let savedVocabularyIDs = "reading.mock.savedVocabularyIDs"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func fetchStories() throws -> [ReadingStory] {
        let overrides = defaults.dictionary(forKey: Keys.storyReadOverrides) as? [String: Bool] ?? [:]
        return Self.stories.map { $0.replacingReadStatus(overrides[$0.id] ?? $0.isRead) }
    }

    func fetchSentences() throws -> [ReadingSentence] {
        let overrides = defaults.dictionary(forKey: Keys.sentenceReadOverrides) as? [String: Bool] ?? [:]
        return Self.sentences.map { $0.replacingReadStatus(overrides[$0.id] ?? $0.isRead) }
    }

    func fetchSavedVocabularyIDs() throws -> Set<String> {
        Set(defaults.stringArray(forKey: Keys.savedVocabularyIDs) ?? ["paralysis"])
    }

    func setStoryRead(_ isRead: Bool, storyID: String) throws {
        var overrides = defaults.dictionary(forKey: Keys.storyReadOverrides) as? [String: Bool] ?? [:]
        overrides[storyID] = isRead
        defaults.set(overrides, forKey: Keys.storyReadOverrides)
    }

    func setSentenceRead(_ isRead: Bool, sentenceID: String) throws {
        var overrides = defaults.dictionary(forKey: Keys.sentenceReadOverrides) as? [String: Bool] ?? [:]
        overrides[sentenceID] = isRead
        defaults.set(overrides, forKey: Keys.sentenceReadOverrides)
    }

    func setVocabularySaved(_ isSaved: Bool, wordID: String) throws {
        var savedIDs = try fetchSavedVocabularyIDs()
        if isSaved {
            savedIDs.insert(wordID)
        } else {
            savedIDs.remove(wordID)
        }
        defaults.set(Array(savedIDs), forKey: Keys.savedVocabularyIDs)
    }

    private static let stories: [ReadingStory] = [
        ReadingStory(
            id: "internet-down",
            date: date(daysAgo: 0),
            title: "断网的下午",
            englishTitle: "THE DAY THE INTERNET WENT DOWN",
            recommendedHSKLevel: 6,
            durationMinutes: 2,
            newWordCount: 5,
            excerpt: "今天下午，我正准备在线提交一份紧急的工作报告，屏幕右下角的网络图标却突然变成了感叹号。我反复重启路由器，结果依然无济于事，打电话询问客服才得知整个区域的网络都瘫痪了。",
            body: "今天下午，我正准备在线提交一份紧急的工作报告，屏幕右下角的网络图标却突然变成了感叹号。我反复重启路由器，结果依然无济于事，打电话询问客服才得知整个区域的网络都瘫痪了。起初我感到无比焦虑，但既然什么事也做不了，我干脆放下手机，走出门去散步。街道两旁的咖啡馆里，大家不再低头刷手机，而是坐在一起面对面地聊天、喝茶。那一刻，我突然意识到，偶尔脱离网络的世界，反而能让人体会到久违的平静与真实。",
            words: words(["paralysis", "futile", "simply", "disconnect", "long-missed"]),
            isRead: true
        ),
        ReadingStory(
            id: "cheap-meal",
            date: date(daysAgo: 0, hour: 12),
            title: "最便宜的美味",
            englishTitle: "THE CHEAPEST DELICACY",
            recommendedHSKLevel: 5,
            durationMinutes: 2,
            newWordCount: 4,
            excerpt: "月末我的预算十分紧张，走进餐厅时，只能仔细寻找菜单上最便宜的菜。那是一碗价格低廉的青菜蛋花汤面，甚至连肉末都没有。",
            body: "月末我的预算十分紧张，走进餐厅时，只能仔细寻找菜单上最便宜的菜。那是一碗价格低廉的青菜蛋花汤面，甚至连肉末都没有。然而当热气腾腾的面端上桌时，淡淡的葱花香让我瞬间放松下来。喝下第一口汤，暖意立刻传遍全身。原来，真正能安慰人心的美味，并不一定昂贵。",
            words: words(["low-cost", "comfort", "expensive"]),
            isRead: true
        ),
        ReadingStory(
            id: "rainy-carpool",
            date: date(daysAgo: 1),
            title: "雨夜拼车",
            englishTitle: "SHARING A RIDE IN THE RAIN",
            recommendedHSKLevel: 5,
            durationMinutes: 2,
            newWordCount: 3,
            excerpt: "深夜的街头下起了大雨，我站在路边等了很久都没打到车。正当我感到绝望时，一位同样撑着伞的陌生人凑过来，询问是否可以一起拼车。",
            body: "深夜的街头下起了大雨，我站在路边等了很久都没打到车。正当我感到绝望时，一位同样撑着伞的陌生人凑过来，询问是否可以一起拼车。车程不算长，但我们在车里聊起各自在陌生城市打拼的经历。下车道别时，雨似乎也没那么冷了。",
            words: words(["stranger", "despair", "experience"]),
            isRead: true
        ),
        ReadingStory(
            id: "moving-sofa",
            date: date(daysAgo: 2),
            title: "搬沙发上楼",
            englishTitle: "CARRYING THE SOFA UPSTAIRS",
            recommendedHSKLevel: 5,
            durationMinutes: 2,
            newWordCount: 4,
            excerpt: "今天我和朋友一起把一张重达百斤的实木沙发搬进新家。这栋旧楼没有电梯，我们只能咬着牙走楼梯上去。楼道十分狭窄，转弯时差点卡住。",
            body: "今天我和朋友一起把一张重达百斤的实木沙发搬进新家。这栋旧楼没有电梯，我们只能咬着牙走楼梯上去。楼道十分狭窄，转弯时差点卡住。虽然累得满头大汗，但把沙发稳稳放在客厅那一刻，我们俩都忍不住笑出了声。",
            words: words(["narrow", "elevator", "steady"]),
            isRead: true
        ),
        ReadingStory(
            id: "lost-umbrella",
            date: date(daysAgo: 3),
            title: "丢失的雨伞",
            englishTitle: "THE LOST UMBRELLA",
            recommendedHSKLevel: 4,
            durationMinutes: 1,
            newWordCount: 2,
            excerpt: "昨晚离开地铁站时，我才发现把跟了我三年的黑伞落在了车厢里。外面下着小雨，我只好快步跑回家。",
            body: "昨晚离开地铁站时，我才发现把跟了我三年的黑伞落在了车厢里。外面下着小雨，我只好快步跑回家。虽然有点舍不得，但也许它正好帮到了一位忘记带伞的陌生人。",
            words: words(["subway", "reluctant"]),
            isRead: true
        )
    ]

    private static let sentences: [ReadingSentence] = [
        ReadingSentence(
            id: "annual-ceremony",
            date: date(daysAgo: 0, hour: 18),
            chinese: "按照公司的惯例，每年年底都会举行一次表彰大会，以肯定员工们的辛勤付出。",
            pinyin: "Ànzhào gōngsī de guànlì, měinián niándǐ dōuhuì jǔxíng yícì biǎozhāng dàhuì, yǐ kěndìng yuángōngmen de xīnqín fùchū.",
            translation: "According to company convention, an awards ceremony is held at the end of every year to acknowledge the hard work of the employees.",
            structurePattern: "按照……（惯例），……，以……（目的）",
            structureNote: "「以 + 动词」偏书面正式，表达「为了……」。",
            isRead: false
        ),
        ReadingSentence(
            id: "nagging-habit",
            date: date(daysAgo: 0, hour: 12),
            chinese: "虽然大家都对他那种整天唠叨个没完的脾气感到厌烦，但他自己却毫无察觉。",
            pinyin: "Suīrán dàjiā dōu duì tā nàzhǒng zhěngtiān lāodao gè méiwán de píqì gǎndào yànfán, dàn tā zìjǐ què háowú chájué.",
            translation: "Although everyone is annoyed by his habit of nagging endlessly all day, he himself is completely unaware of it.",
            structurePattern: "虽然……对……感到……，但……却……",
            structureNote: "「毫无 + 动词/名词」表示「一点也没有」，如毫无察觉、毫无办法。",
            isRead: false
        ),
        ReadingSentence(
            id: "contract-dispute",
            date: date(daysAgo: 1, hour: 18),
            chinese: "由于双方始终无法达成共识，这起合同纠纷最终只能通过法律程序解决。",
            pinyin: "Yóuyú shuāngfāng shǐzhōng wúfǎ dáchéng gòngshí, zhè qǐ hétong jiūfēn zuìzhōng zhǐnéng tōngguò fǎlǜ chéngxù jiějué.",
            translation: "Because the two sides were unable to reach a consensus, this contract dispute could ultimately only be resolved through legal proceedings.",
            structurePattern: "由于……，……最终只能通过……解决",
            structureNote: "量词「起」常用于案件、事故、纠纷，如「这起合同纠纷」。",
            isRead: false
        ),
        ReadingSentence(
            id: "top-priority",
            date: date(daysAgo: 1, hour: 12),
            chinese: "解决眼下的贫困问题已成为政府当前的当务之急。",
            pinyin: "Jiějué yǎnxià de pínkùn wèntí yǐ chéngwéi zhèngfǔ dāngqián de dāngwù zhī jí.",
            translation: "Solving the immediate problem of poverty has become the government's top priority.",
            structurePattern: "……已成为……的当务之急",
            structureNote: "成语「当务之急」指当前任务中最急切需要解决的事。",
            isRead: false
        )
    ]

    private static let vocabulary: [String: ReadingVocabularyWord] = [
        "paralysis": .init(id: "paralysis", simplified: "瘫痪", pinyin: "tān huàn", hskLevel: "6", englishMeaning: "to be paralyzed; to break down", chineseMeaning: "原指身体麻痹，引申为系统、交通或网络完全中断停摆。"),
        "futile": .init(id: "futile", simplified: "无济于事", pinyin: "wú jì yú shì", hskLevel: "6", englishMeaning: "to be of no help; futile", chineseMeaning: "对事情没有任何帮助或益处（书面语/正式口语）。"),
        "simply": .init(id: "simply", simplified: "干脆", pinyin: "gān cuì", hskLevel: "5", englishMeaning: "simply; just go ahead and", chineseMeaning: "索性；直接了当地做出决定。"),
        "disconnect": .init(id: "disconnect", simplified: "脱离", pinyin: "tuō lí", hskLevel: "6", englishMeaning: "to separate from; to break away", chineseMeaning: "离开某种环境、状态或联系。"),
        "long-missed": .init(id: "long-missed", simplified: "久违", pinyin: "jiǔ wéi", hskLevel: "7–9", englishMeaning: "long-awaited; not experienced for a long time", chineseMeaning: "好久没见面或好久没体验到。"),
        "low-cost": .init(id: "low-cost", simplified: "低廉", pinyin: "dī lián", hskLevel: "5", englishMeaning: "inexpensive; low-priced", chineseMeaning: "价格低；不贵。"),
        "comfort": .init(id: "comfort", simplified: "安慰", pinyin: "ān wèi", hskLevel: "5", englishMeaning: "to comfort; comfort", chineseMeaning: "使心情安定、得到宽慰。"),
        "expensive": .init(id: "expensive", simplified: "昂贵", pinyin: "áng guì", hskLevel: "5", englishMeaning: "expensive; costly", chineseMeaning: "价格很高。"),
        "stranger": .init(id: "stranger", simplified: "陌生人", pinyin: "mò shēng rén", hskLevel: "4", englishMeaning: "stranger", chineseMeaning: "不认识的人。"),
        "despair": .init(id: "despair", simplified: "绝望", pinyin: "jué wàng", hskLevel: "5", englishMeaning: "despair; to give up hope", chineseMeaning: "失去希望。"),
        "experience": .init(id: "experience", simplified: "经历", pinyin: "jīng lì", hskLevel: "5", englishMeaning: "experience; to go through", chineseMeaning: "亲身遇到或做过的事情。"),
        "narrow": .init(id: "narrow", simplified: "狭窄", pinyin: "xiá zhǎi", hskLevel: "5", englishMeaning: "narrow; cramped", chineseMeaning: "宽度小；不宽敞。"),
        "elevator": .init(id: "elevator", simplified: "电梯", pinyin: "diàn tī", hskLevel: "4", englishMeaning: "elevator; lift", chineseMeaning: "在楼层之间运送人的电动设备。"),
        "steady": .init(id: "steady", simplified: "稳稳", pinyin: "wěn wěn", hskLevel: "5", englishMeaning: "steadily; securely", chineseMeaning: "平稳而牢固地。"),
        "subway": .init(id: "subway", simplified: "地铁", pinyin: "dì tiě", hskLevel: "3", englishMeaning: "subway; metro", chineseMeaning: "在城市地下或高架运行的铁路交通。"),
        "reluctant": .init(id: "reluctant", simplified: "舍不得", pinyin: "shě bu dé", hskLevel: "4", englishMeaning: "to hate to part with; to be reluctant", chineseMeaning: "不愿意放弃或离开。")
    ]

    private static func words(_ ids: [String]) -> [ReadingVocabularyWord] {
        ids.compactMap { vocabulary[$0] }
    }

    private static func date(daysAgo: Int, hour: Int = 9) -> Date {
        let day = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        return Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
    }
}
