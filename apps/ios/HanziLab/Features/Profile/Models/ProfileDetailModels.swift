import SwiftUI

struct ProfileDetail {
    let displayName: String
    let handle: String
    let currentLevel: String
    let estimatedKnownWords: Int
    let wordsToNextLevel: Int
    let growthStatus: LocalizedStringKey
    let trend: [Double]
    let levels: [ProfileLevelProgress]
    let joinDate: LocalizedStringKey
    let currentStreak: Int
    let learnedCharacters: Int
    let followingCount: Int
    let followersCount: Int
}

struct ProfileLevelProgress: Identifiable {
    let level: String
    let learned: Int
    let total: Int

    var id: String { level }
    var progress: Double {
        total == 0 ? 0 : Double(learned) / Double(total)
    }
}

enum ProfileSocialTab: String, CaseIterable, Identifiable {
    case following
    case followers

    var id: String { rawValue }
    var titleKey: LocalizedStringKey {
        switch self {
        case .following: return L10n.ProfileDetail.following
        case .followers: return L10n.ProfileDetail.followers
        }
    }
}

struct ProfilePerson: Identifiable {
    let id: String
    let name: String
    let handle: String
    let level: String
    let accent: ProfilePersonAccent
    var isFollowing: Bool
}

enum ProfilePersonAccent: Equatable {
    case streak
    case review
    case learned
    case preferences
    case saved
}
