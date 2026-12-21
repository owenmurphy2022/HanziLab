import SwiftUI

struct VocabularyListView: View {
    let screen: VocabularyScreen
    let repository: VocabularyRepositoryProtocol

    @Environment(AppPreferences.self) private var preferences
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: VocabularyViewModel

    init(screen: VocabularyScreen, repository: VocabularyRepositoryProtocol = MockVocabularyRepository()) {
        self.screen = screen
        self.repository = repository
        _viewModel = State(initialValue: VocabularyViewModel(screen: screen, repository: repository))
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ColorTokens.bgCanvas.ignoresSafeArea()

            VStack(spacing: 0) {
                VocabularyTopHeader(
                    title: screen == .review ? L10n.Vocabulary.reviewTitle : L10n.Vocabulary.learnedTitle,
                    sort: viewModel.sort,
                    isReview: screen == .review,
                    action: { dismiss() },
                    toggleSort: {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            viewModel.toggleSort()
                        }
                    }
                )
                .padding(.horizontal, 16)

                VocabularySearchBar(query: Binding(
                    get: { viewModel.query },
                    set: { viewModel.query = $0 }
                ))
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 10)

                HStack(alignment: .center) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(viewModel.filteredWords.count)")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(ColorTokens.textPrimary)

                        Text(countLabel)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(ColorTokens.textSecondary)
                    }

                    Spacer()

                    VocabularyDisplayToggles(
                        showPinyin: Binding(
                            get: { viewModel.showPinyin },
                            set: { viewModel.showPinyin = $0 }
                        ),
                        showEnglish: Binding(
                            get: { viewModel.showEnglish },
                            set: { viewModel.showEnglish = $0 }
                        )
                    )
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)

                if screen == .review {
                    ReviewDueTabs(viewModel: viewModel, counts: viewModel.bucketCounts)
                        .padding(.horizontal, 16)
                } else {
                    LearnedFilterChips(viewModel: viewModel)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(ColorTokens.borderSubtle)
                                .frame(height: 1)
                        }
                }

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        if viewModel.filteredWords.isEmpty {
                            emptyState
                        } else {
                            ForEach(viewModel.filteredWords) { word in
                                VocabularyWordCard(
                                    word: word,
                                    chineseFont: preferences.chineseFont,
                                    useTraditionalCharacters: preferences.useTraditionalCharacters,
                                    showPinyin: viewModel.showPinyin,
                                    showEnglish: viewModel.showEnglish,
                                    remove: {
                                        withAnimation(.easeInOut(duration: 0.24)) {
                                            viewModel.remove(word)
                                        }
                                    }
                                )
                                .transition(.opacity.combined(with: .move(edge: .leading)))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 96)
                }
            }

            if viewModel.showUndoToast, let word = viewModel.removedWord {
                VocabularyUndoToast(word: word) {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        viewModel.undoRemoval()
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task(id: viewModel.showUndoToast) {
            guard viewModel.showUndoToast else { return }
            try? await Task.sleep(nanoseconds: 4_200_000_000)
            if viewModel.showUndoToast {
                withAnimation(.easeInOut(duration: 0.18)) {
                    viewModel.clearRemovalState()
                }
            }
        }
    }

    private var countLabel: LocalizedStringKey {
        if screen == .review {
            return viewModel.selectedBucket.countLabelKey
        }
        return L10n.Vocabulary.countLearned
    }

    private var emptyState: some View {
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                    .fill(ColorTokens.surfaceCard)
                    .overlay(RoundedRectangle(cornerRadius: RadiusTokens.iconBadge).stroke(ColorTokens.borderSubtle, lineWidth: 1))
                    .frame(width: 48, height: 48)

                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(ColorTokens.textTertiary)
            }
            .padding(.bottom, 8)

            Text(viewModel.query.isEmpty ? L10n.Vocabulary.allClearTitle : L10n.Vocabulary.noMatchesTitle)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(ColorTokens.textPrimary)

            Text(viewModel.query.isEmpty ? L10n.Vocabulary.allClearSubtitle : L10n.Vocabulary.noMatchesSubtitle)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(ColorTokens.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }
}
