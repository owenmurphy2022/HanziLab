import Foundation
import Observation

@Observable
final class ReadingViewModel {
    private let repository: ReadingRepositoryProtocol

    private(set) var stories: [ReadingStory] = []
    private(set) var sentences: [ReadingSentence] = []
    private(set) var savedVocabularyIDs: Set<String> = []
    private(set) var hasLoaded = false
    private(set) var errorMessage: String?

    var selectedSection: ReadingSection = .stories
    private var sentenceRevealSteps: [String: Int] = [:]

    init(repository: ReadingRepositoryProtocol = MockReadingRepository()) {
        self.repository = repository
    }

    func loadContentIfNeeded() {
        guard !hasLoaded else { return }
        do {
            stories = try repository.fetchStories()
            sentences = try repository.fetchSentences()
            savedVocabularyIDs = try repository.fetchSavedVocabularyIDs()
            hasLoaded = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func story(withID id: String) -> ReadingStory? {
        stories.first { $0.id == id }
    }

    func revealStep(for sentenceID: String) -> Int {
        sentenceRevealSteps[sentenceID, default: 0]
    }

    func advanceSentence(_ sentence: ReadingSentence) {
        sentenceRevealSteps[sentence.id] = min(revealStep(for: sentence.id) + 1, 2)
    }

    func toggleRead(for story: ReadingStory) {
        updateStoryReadStatus(!story.isRead, story: story)
    }

    func toggleRead(for sentence: ReadingSentence) {
        do {
            try repository.setSentenceRead(!sentence.isRead, sentenceID: sentence.id)
            updateSentence(sentence.replacingReadStatus(!sentence.isRead))
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func isVocabularySaved(_ word: ReadingVocabularyWord) -> Bool {
        savedVocabularyIDs.contains(word.id)
    }

    func toggleVocabulary(_ word: ReadingVocabularyWord) {
        let isSaved = !isVocabularySaved(word)
        do {
            try repository.setVocabularySaved(isSaved, wordID: word.id)
            if isSaved {
                savedVocabularyIDs.insert(word.id)
            } else {
                savedVocabularyIDs.remove(word.id)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func dismissError() {
        errorMessage = nil
    }

    private func updateStoryReadStatus(_ isRead: Bool, story: ReadingStory) {
        do {
            try repository.setStoryRead(isRead, storyID: story.id)
            guard let index = stories.firstIndex(where: { $0.id == story.id }) else { return }
            stories[index] = story.replacingReadStatus(isRead)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func updateSentence(_ updatedSentence: ReadingSentence) {
        guard let index = sentences.firstIndex(where: { $0.id == updatedSentence.id }) else { return }
        sentences[index] = updatedSentence
    }
}
