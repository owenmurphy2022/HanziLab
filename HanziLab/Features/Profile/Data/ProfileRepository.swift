import Foundation

protocol ProfileRepositoryProtocol {
    func fetchProfile() -> ProfileSnapshot
    func fetchConnections(in list: ProfileConnectionList) -> [ProfileConnection]
    func toggleFollowing(for userID: String) -> Bool
}

struct ProfileSnapshot {
    let displayName: String
    let handle: String
    let currentHSKLevel: Int
    let followingCount: Int
    let followerCount: Int
    let estimatedKnownWords: Int
    let nextHSKTarget: Int
    let joinDate: Date
    let currentStreak: Int
    let learnedCharacters: Int
    let trend: [ProfileTrendPoint]
    let levels: [ProfileLevelProgress]
}

struct ProfileTrendPoint: Identifiable {
    let id: Int
    let value: Double
}

struct ProfileLevelProgress: Identifiable {
    let level: String
    let learned: Int
    let total: Int
    let colorIndex: Int

    var id: String { level }
    var progress: Double { total == 0 ? 0 : Double(learned) / Double(total) }
}

enum ProfileConnectionList: Hashable {
    case following
    case followers
}

struct ProfileConnection: Identifiable {
    let id: String
    let displayName: String
    let handle: String
    let hskLevel: Int
    let colorIndex: Int
    var isFollowing: Bool
}

final class MockProfileRepository: ProfileRepositoryProtocol {
    private var connections = [
        ProfileConnection(id: "linxiaoyu", displayName: "林晓雨", handle: "@linxiaoyu", hskLevel: 4, colorIndex: 0, isFollowing: true),
        ProfileConnection(id: "marcus-chen", displayName: "Marcus Chen", handle: "@marcus_zh", hskLevel: 3, colorIndex: 1, isFollowing: true),
        ProfileConnection(id: "sarah-kim", displayName: "Sarah Kim", handle: "@sarahlearns", hskLevel: 2, colorIndex: 2, isFollowing: true),
        ProfileConnection(id: "zhouming", displayName: "周明", handle: "@zhouming_dev", hskLevel: 5, colorIndex: 3, isFollowing: true),
        ProfileConnection(id: "alex-wu", displayName: "Alex Wu", handle: "@alexwu", hskLevel: 2, colorIndex: 4, isFollowing: false),
        ProfileConnection(id: "elena-r", displayName: "Elena R.", handle: "@elena_hanzi", hskLevel: 1, colorIndex: 5, isFollowing: false),
        ProfileConnection(id: "david-park", displayName: "David Park", handle: "@dpark", hskLevel: 3, colorIndex: 1, isFollowing: true)
    ]

    func fetchProfile() -> ProfileSnapshot {
        let calendar = Calendar(identifier: .gregorian)
        let joinDate = calendar.date(from: DateComponents(year: 2026, month: 8, day: 1)) ?? .now
        return ProfileSnapshot(
            displayName: "owenmurphy2022",
            handle: "@owenmurphy2022",
            currentHSKLevel: 2,
            followingCount: 12,
            followerCount: 28,
            estimatedKnownWords: 340,
            nextHSKTarget: 500,
            joinDate: joinDate,
            currentStreak: 2,
            learnedCharacters: 67,
            trend: [
                ProfileTrendPoint(id: 0, value: 18),
                ProfileTrendPoint(id: 1, value: 23),
                ProfileTrendPoint(id: 2, value: 31),
                ProfileTrendPoint(id: 3, value: 42),
                ProfileTrendPoint(id: 4, value: 49),
                ProfileTrendPoint(id: 5, value: 58),
                ProfileTrendPoint(id: 6, value: 66),
                ProfileTrendPoint(id: 7, value: 80)
            ],
            levels: [
                ProfileLevelProgress(level: "HSK 1", learned: 150, total: 150, colorIndex: 0),
                ProfileLevelProgress(level: "HSK 2", learned: 120, total: 150, colorIndex: 0),
                ProfileLevelProgress(level: "HSK 3", learned: 70, total: 300, colorIndex: 1),
                ProfileLevelProgress(level: "HSK 4", learned: 0, total: 600, colorIndex: 2),
                ProfileLevelProgress(level: "HSK 5", learned: 0, total: 1_300, colorIndex: 3),
                ProfileLevelProgress(level: "HSK 6", learned: 0, total: 2_500, colorIndex: 4),
                ProfileLevelProgress(level: "HSK 7–9", learned: 0, total: 5_600, colorIndex: 5)
            ]
        )
    }

    func fetchConnections(in list: ProfileConnectionList) -> [ProfileConnection] {
        switch list {
        case .following:
            return connections.filter(\.isFollowing)
        case .followers:
            return connections
        }
    }

    func toggleFollowing(for userID: String) -> Bool {
        guard let index = connections.firstIndex(where: { $0.id == userID }) else { return false }
        connections[index].isFollowing.toggle()
        return connections[index].isFollowing
    }
}
