import Foundation

protocol ProfileDetailRepositoryProtocol {
    func fetchProfile() -> ProfileDetail
    func fetchFollowing() -> [ProfilePerson]
    func fetchFollowers() -> [ProfilePerson]
    func setFollowing(_ isFollowing: Bool, for personID: String)
}

final class MockProfileDetailRepository: ProfileDetailRepositoryProtocol {
    private let profile = ProfileDetail(
        displayName: "owenmurphy2022",
        handle: "@owenmurphy2022",
        currentLevel: "HSK 2",
        estimatedKnownWords: 340,
        wordsToNextLevel: 160,
        growthStatus: L10n.ProfileDetail.growing,
        trend: [0.08, 0.15, 0.27, 0.38, 0.48, 0.59, 0.68, 0.78],
        levels: [
            ProfileLevelProgress(level: "HSK 1", learned: 150, total: 150),
            ProfileLevelProgress(level: "HSK 2", learned: 120, total: 150),
            ProfileLevelProgress(level: "HSK 3", learned: 70, total: 300),
            ProfileLevelProgress(level: "HSK 4", learned: 0, total: 600),
            ProfileLevelProgress(level: "HSK 5", learned: 0, total: 1_300),
            ProfileLevelProgress(level: "HSK 6", learned: 0, total: 2_500),
            ProfileLevelProgress(level: "HSK 7–9", learned: 0, total: 5_600)
        ],
        joinDate: L10n.ProfileDetail.joinDate,
        currentStreak: 2,
        learnedCharacters: 67,
        followingCount: 12,
        followersCount: 28
    )

    private var following = [
        ProfilePerson(id: "linxiaoyu", name: "林晓雨", handle: "@linxiaoyu", level: "HSK 4", accent: .learned, isFollowing: true),
        ProfilePerson(id: "marcus_zh", name: "Marcus Chen", handle: "@marcus_zh", level: "HSK 3", accent: .review, isFollowing: true),
        ProfilePerson(id: "sarahlearns", name: "Sarah Kim", handle: "@sarahlearns", level: "HSK 2", accent: .preferences, isFollowing: true),
        ProfilePerson(id: "zhouming_dev", name: "周明", handle: "@zhouming_dev", level: "HSK 5", accent: .saved, isFollowing: true)
    ]

    private var followers = [
        ProfilePerson(id: "alexwu", name: "Alex Wu", handle: "@alexwu", level: "HSK 2", accent: .streak, isFollowing: false),
        ProfilePerson(id: "linxiaoyu", name: "林晓雨", handle: "@linxiaoyu", level: "HSK 4", accent: .learned, isFollowing: true),
        ProfilePerson(id: "elena_hanzi", name: "Elena R.", handle: "@elena_hanzi", level: "HSK 1", accent: .saved, isFollowing: false),
        ProfilePerson(id: "dpark", name: "David Park", handle: "@dpark", level: "HSK 3", accent: .review, isFollowing: true)
    ]

    func fetchProfile() -> ProfileDetail { profile }
    func fetchFollowing() -> [ProfilePerson] { following }
    func fetchFollowers() -> [ProfilePerson] { followers }

    func setFollowing(_ isFollowing: Bool, for personID: String) {
        update(personID, in: &following, isFollowing: isFollowing)
        update(personID, in: &followers, isFollowing: isFollowing)
    }

    private func update(_ personID: String, in people: inout [ProfilePerson], isFollowing: Bool) {
        guard let index = people.firstIndex(where: { $0.id == personID }) else { return }
        people[index].isFollowing = isFollowing
    }
}
