import Foundation
import Observation

@Observable
final class ProfileDetailViewModel {
    private let repository: ProfileRepositoryProtocol

    let profile: ProfileSnapshot
    var selectedConnectionList: ProfileConnectionList = .following
    private(set) var following: [ProfileConnection]
    private(set) var followers: [ProfileConnection]

    init(repository: ProfileRepositoryProtocol = MockProfileRepository()) {
        self.repository = repository
        profile = repository.fetchProfile()
        following = repository.fetchConnections(in: .following)
        followers = repository.fetchConnections(in: .followers)
    }

    var displayedConnections: [ProfileConnection] {
        selectedConnectionList == .following ? following : followers
    }

    func selectConnections(_ list: ProfileConnectionList) {
        selectedConnectionList = list
        following = repository.fetchConnections(in: .following)
        followers = repository.fetchConnections(in: .followers)
    }

    func toggleFollowing(for connection: ProfileConnection) {
        _ = repository.toggleFollowing(for: connection.id)
        following = repository.fetchConnections(in: .following)
        followers = repository.fetchConnections(in: .followers)
    }
}
