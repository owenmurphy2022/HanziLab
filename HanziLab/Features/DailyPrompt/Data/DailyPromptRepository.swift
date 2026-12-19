import Foundation

protocol DailyPromptRepositoryProtocol {
    func fetchPrompt() throws -> DailyPrompt
    func fetchPosts() throws -> [DailyPromptPost]
    func createPost(text: String) throws -> DailyPromptPost
    func createComment(text: String, for postID: String) throws -> DailyPromptComment
    func addReaction(_ emoji: String, to postID: String) throws
}

final class MockDailyPromptRepository: DailyPromptRepositoryProtocol {
    private let currentUser = "owenmurphy2022"
    private var posts = MockDailyPromptRepository.makePosts()

    func fetchPrompt() throws -> DailyPrompt {
        DailyPrompt(
            content: DailyPromptContent(
                simplified: "你最近买了什么？花了多少钱？",
                traditional: "你最近買了什麼？花了多少錢？",
                pinyin: "nǐ zuì jìn mǎi le shén me? huā le duō shao qián?",
                englishMeaning: "What did you buy recently? How much did you spend?",
                simplifiedMeaning: "你最近买了什么？花了多少钱？",
                traditionalMeaning: "你最近買了什麼？花了多少錢？"
            )
        )
    }

    func fetchPosts() throws -> [DailyPromptPost] {
        posts
    }

    func createPost(text: String) throws -> DailyPromptPost {
        let post = DailyPromptPost(
            id: UUID().uuidString,
            author: currentUser,
            content: DailyPromptContent(
                simplified: text,
                traditional: text,
                pinyin: "—",
                englishMeaning: "Your response to today's prompt.",
                simplifiedMeaning: "你对今日提问的回答。",
                traditionalMeaning: "你對今日提問的回答。"
            ),
            hoursAgo: 0,
            reactions: [],
            comments: []
        )
        posts.insert(post, at: 0)
        return post
    }

    func createComment(text: String, for postID: String) throws -> DailyPromptComment {
        guard let index = posts.firstIndex(where: { $0.id == postID }) else {
            throw DailyPromptRepositoryError.postNotFound
        }

        let comment = DailyPromptComment(
            id: UUID().uuidString,
            author: currentUser,
            content: DailyPromptContent(
                simplified: text,
                traditional: text,
                pinyin: "—",
                englishMeaning: "A comment on this response.",
                simplifiedMeaning: "对这条回答的评论。",
                traditionalMeaning: "對這則回答的評論。"
            ),
            hoursAgo: 0
        )
        posts[index].comments.append(comment)
        return comment
    }

    func addReaction(_ emoji: String, to postID: String) throws {
        guard let index = posts.firstIndex(where: { $0.id == postID }) else {
            throw DailyPromptRepositoryError.postNotFound
        }
        posts[index].reactions.insert(
            DailyPromptReaction(id: UUID().uuidString, emoji: emoji, author: currentUser),
            at: 0
        )
    }

    private static func makePosts() -> [DailyPromptPost] {
        [
            DailyPromptPost(
                id: "matt",
                author: "matt",
                content: DailyPromptContent(
                    simplified: "我最近买了一杯咖啡，花了三十多块钱。",
                    traditional: "我最近買了一杯咖啡，花了三十多塊錢。",
                    pinyin: "wǒ zuì jìn mǎi le yī bēi kā fēi, huā le sān shí duō kuài qián.",
                    englishMeaning: "I bought a cup of coffee recently. It cost me over thirty dollars.",
                    simplifiedMeaning: "我最近买了一杯咖啡，花了三十多块钱。",
                    traditionalMeaning: "我最近買了一杯咖啡，花了三十多塊錢。"
                ),
                hoursAgo: 17,
                reactions: [DailyPromptReaction(id: "matt-heart", emoji: "😱", author: "sarah")],
                comments: [
                    DailyPromptComment(
                        id: "matt-comment",
                        author: "linwei",
                        content: DailyPromptContent(
                            simplified: "咖啡确实越来越贵了。",
                            traditional: "咖啡確實越來越貴了。",
                            pinyin: "kā fēi què shí yuè lái yuè guì le.",
                            englishMeaning: "Coffee really is getting more and more expensive.",
                            simplifiedMeaning: "咖啡确实越来越贵了。",
                            traditionalMeaning: "咖啡確實越來越貴了。"
                        ),
                        hoursAgo: 12
                    )
                ]
            ),
            DailyPromptPost(
                id: "owen",
                author: "owenmurphy2022",
                content: DailyPromptContent(
                    simplified: "我最近买了一顶帽子，两边可以盖住耳朵，戴着特别舒服、特别暖和。",
                    traditional: "我最近買了一頂帽子，兩邊可以蓋住耳朵，戴著特別舒服、特別暖和。",
                    pinyin: "wǒ zuì jìn mǎi le yī dǐng mào zi, liǎng biān kě yǐ gài zhù ěr duo, dài zhe tè bié shū fu, tè bié nuǎn huo.",
                    englishMeaning: "I recently bought a hat with ear flaps. It's really comfortable and warm.",
                    simplifiedMeaning: "我最近买了一顶带护耳的帽子，戴着特别舒服、特别暖和。",
                    traditionalMeaning: "我最近買了一頂帶護耳的帽子，戴著特別舒服、特別暖和。"
                ),
                hoursAgo: 22,
                reactions: [],
                comments: []
            )
        ]
    }
}

enum DailyPromptRepositoryError: LocalizedError {
    case postNotFound

    var errorDescription: String? {
        switch self {
        case .postNotFound:
            return String(localized: "dailyPrompt.error.postNotFound")
        }
    }
}
