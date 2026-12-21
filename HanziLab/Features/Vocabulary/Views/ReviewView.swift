import SwiftUI

struct ReviewView: View {
    let repository: VocabularyRepositoryProtocol

    init(repository: VocabularyRepositoryProtocol = MockVocabularyRepository()) {
        self.repository = repository
    }

    var body: some View {
        VocabularyListView(screen: .review, repository: repository)
    }
}
