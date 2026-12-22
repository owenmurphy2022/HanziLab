import Observation

@Observable
final class ProfileDetailViewModel {
    private let repository: ProfileDetailRepositoryProtocol

    private(set) var profile: ProfileDetail
    private(set) var following: [ProfilePerson]
    private(set) var followers: [ProfilePerson]

    init(repository: ProfileDetailRepositoryProtocol = MockProfileDetailRepository()) {
        self.repository = repository
        self.profile = repository.fetchProfile()
        self.following = repository.fetchFollowing()
        self.followers = repository.fetchFollowers()
    }

    func people(for tab: ProfileSocialTab) -> [ProfilePerson] {
        switch tab {
        case .following: return following
        case .followers: return followers
        }
    }

    func toggleFollowing(for person: ProfilePerson) {
        let nextValue = !person.isFollowing
        repository.setFollowing(nextValue, for: person.id)
        update(person.id, in: &following, isFollowing: nextValue)
        update(person.id, in: &followers, isFollowing: nextValue)
    }

    private func update(_ personID: String, in people: inout [ProfilePerson], isFollowing: Bool) {
        guard let index = people.firstIndex(where: { $0.id == personID }) else { return }
        people[index].isFollowing = isFollowing
    }
}
