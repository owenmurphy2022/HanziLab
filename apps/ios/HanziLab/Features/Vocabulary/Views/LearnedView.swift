import SwiftUI

struct LearnedView: View {
    let repository: VocabularyRepositoryProtocol

    init(repository: VocabularyRepositoryProtocol = MockVocabularyRepository()) {
        self.repository = repository
    }

    var body: some View {
        VocabularyListView(screen: .learned, repository: repository)
    }
}
