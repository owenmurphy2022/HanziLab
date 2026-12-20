import Foundation
import SwiftUI

struct ReadingStoryDetailView: View {
    let initialStory: ReadingStory
    let viewModel: ReadingViewModel
    let onSpeak: (String) -> Void

    @Environment(AppPreferences.self) private var preferences
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @State private var selectedWordID: String?

    var body: some View {
        let story = currentStory

        ZStack {
            ColorTokens.bgCanvas.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: SpacingTokens.md) {
                        Text(verbatim: story.englishTitle)
                            .font(TypographyTokens.readingEnglishSubtitle)
                            .tracking(0.7)
                            .foregroundStyle(ColorTokens.textTertiary)

                        Text(verbatim: story.titleText(useTraditional: preferences.useTraditionalCharacters))
                            .font(TypographyTokens.sectionTitle)
                            .foregroundStyle(ColorTokens.textPrimary)

                        metadata

                        HStack(spacing: SpacingTokens.xs) {
                            Image(systemName: "textformat")
                                .foregroundStyle(ColorTokens.accentReading)
                            Text(L10n.Reading.tapCharacters)
                                .foregroundStyle(ColorTokens.textSecondary)
                            Image(systemName: "chevron.down")
                                .font(TypographyTokens.caption.weight(.bold))
                                .foregroundStyle(ColorTokens.textTertiary)
                        }
                        .font(TypographyTokens.caption)
                        .padding(.horizontal, SpacingTokens.md)
                        .padding(.vertical, SpacingTokens.xs)
                        .background(ColorTokens.surfaceCard, in: Capsule())
                        .overlay {
                            Capsule().stroke(ColorTokens.borderSubtle, lineWidth: 1)
                        }

                        Text(highlightedBody)
                            .font(preferences.chineseFont.font(size: TypographyTokens.readingBodySize, weight: .regular))
                            .foregroundStyle(ColorTokens.textPrimary)
                            .lineSpacing(SpacingTokens.sm)
                            .fixedSize(horizontal: false, vertical: true)
                            .environment(\.openURL, OpenURLAction { url in
                                guard url.scheme == "hanzilab-reading", url.host == "word" else {
                                    return .systemAction
                                }
                                let wordID = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                                selectWord(wordID)
                                return .handled
                            })

                        if let selectedWord = selectedWord {
                            vocabularyLookup(for: selectedWord)
                        }

                        Text(L10n.Reading.learningWords)
                            .font(TypographyTokens.caption.weight(.bold))
                            .tracking(0.7)
                            .foregroundStyle(ColorTokens.textTertiary)
                            .padding(.top, SpacingTokens.xs)

                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 88), alignment: .leading)],
                            alignment: .leading,
                            spacing: SpacingTokens.xs
                        ) {
                            ForEach(story.words) { word in
                                Button {
                                    selectWord(word.id)
                                } label: {
                                    Text(verbatim: word.text(useTraditional: preferences.useTraditionalCharacters))
                                        .font(preferences.chineseFont.font(size: TypographyTokens.readingWordSize, weight: .semibold))
                                        .foregroundStyle(selectedWordID == word.id ? ColorTokens.textOnAccent : ColorTokens.accentReading)
                                        .padding(.horizontal, SpacingTokens.sm)
                                        .frame(minHeight: 40)
                                        .background(
                                            selectedWordID == word.id ? ColorTokens.accentReading : ColorTokens.surfaceTabActive,
                                            in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                                        )
                                        .overlay {
                                            RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                                                .stroke(ColorTokens.accentReading.opacity(0.4), lineWidth: 1)
                                        }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frame(maxWidth: 560, alignment: .leading)
                    .padding(.horizontal, SpacingTokens.lg)
                    .padding(.top, SpacingTokens.md)
                    .padding(.bottom, SpacingTokens.xl)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ReadingReadButton(isRead: story.isRead) {
                viewModel.toggleRead(for: story)
            }
            .padding(.horizontal, SpacingTokens.lg)
            .padding(.top, SpacingTokens.sm)
            .padding(.bottom, SpacingTokens.md)
            .background(ColorTokens.bgCanvas)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }

    private var header: some View {
        ZStack {
            Text(L10n.Reading.story)
                .font(TypographyTokens.pageTitle)
                .foregroundStyle(ColorTokens.textPrimary)

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "arrow.left")
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textPrimary)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(L10n.Reading.back)

                Spacer()

                Button {
                    onSpeak(currentStory.bodyText(useTraditional: preferences.useTraditionalCharacters))
                } label: {
                    Image(systemName: "speaker.wave.2")
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textPrimary)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(L10n.Reading.readAloud)
            }
        }
        .padding(.horizontal, SpacingTokens.sm)
        .frame(height: 44)
    }

    private var metadata: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 88), alignment: .leading)],
            alignment: .leading,
            spacing: SpacingTokens.xs
        ) {
            metadataChip(color: ColorTokens.accentStreak) {
                HStack(spacing: SpacingTokens.xxs) {
                    Text(L10n.Reading.hsk)
                    Text(verbatim: "\(currentStory.recommendedHSKLevel)")
                    Text(L10n.Reading.recommended)
                }
            }

            metadataChip(color: ColorTokens.textSecondary) {
                HStack(spacing: SpacingTokens.xxs) {
                    Text(L10n.Reading.about)
                    Text(verbatim: "\(currentStory.durationMinutes)")
                    Text(L10n.Reading.minutes)
                }
            }

            metadataChip(color: ColorTokens.accentLearned) {
                HStack(spacing: SpacingTokens.xxs) {
                    Text(L10n.Reading.newWords)
                    Text(verbatim: "\(currentStory.newWordCount)")
                    Text(L10n.Reading.wordCountUnit)
                }
            }
        }
    }

    private func metadataChip<Content: View>(
        color: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .font(TypographyTokens.readingMeta)
            .foregroundStyle(color)
            .padding(.horizontal, SpacingTokens.sm)
            .padding(.vertical, SpacingTokens.xs)
            .background(ColorTokens.surfaceCard, in: Capsule())
            .overlay {
                Capsule().stroke(color.opacity(0.35), lineWidth: 1)
            }
    }

    private var highlightedBody: AttributedString {
        let body = currentStory.bodyText(useTraditional: preferences.useTraditionalCharacters)
        var attributed = AttributedString(body)

        for word in currentStory.words.sorted(by: { $0.simplified.count > $1.simplified.count }) {
            let term = word.text(useTraditional: preferences.useTraditionalCharacters)
            guard let link = URL(string: "hanzilab-reading://word/\(word.id)") else { continue }
            var searchRange = body.startIndex..<body.endIndex

            while let range = body.range(of: term, range: searchRange) {
                guard let attributedRange = Range(range, in: attributed) else { break }
                attributed[attributedRange].link = link
                attributed[attributedRange].underlineStyle = .single
                attributed[attributedRange].foregroundColor = ColorTokens.accentReading
                searchRange = range.upperBound..<body.endIndex
            }
        }

        return attributed
    }

    private var selectedWord: ReadingVocabularyWord? {
        currentStory.words.first { $0.id == selectedWordID }
    }

    private var currentStory: ReadingStory {
        viewModel.story(withID: initialStory.id) ?? initialStory
    }

    private func selectWord(_ id: String) {
        selectedWordID = selectedWordID == id ? nil : id
    }

    private func vocabularyLookup(for word: ReadingVocabularyWord) -> some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            HStack(spacing: SpacingTokens.xs) {
                Text(verbatim: word.text(useTraditional: preferences.useTraditionalCharacters))
                    .font(preferences.chineseFont.font(size: TypographyTokens.readingWordSize, weight: .bold))
                    .foregroundStyle(ColorTokens.textPrimary)

                Text(verbatim: word.pinyin)
                    .font(TypographyTokens.readingPinyin)
                    .foregroundStyle(ColorTokens.accentSaved)

                Spacer(minLength: 0)
            }

            HStack(spacing: SpacingTokens.xs) {
                Text(L10n.Reading.hsk)
                    .font(TypographyTokens.caption)
                    .foregroundStyle(ColorTokens.accentStreak)
                    .padding(.horizontal, SpacingTokens.xs)
                    .padding(.vertical, SpacingTokens.xxs)
                    .background(ColorTokens.surfaceInset, in: Capsule())

                Text(verbatim: word.hskLevel)
                    .font(TypographyTokens.caption)
                    .foregroundStyle(ColorTokens.accentStreak)

                Spacer(minLength: SpacingTokens.xs)

                Button {
                    viewModel.toggleVocabulary(word)
                } label: {
                    Label(
                        viewModel.isVocabularySaved(word) ? L10n.Reading.removeFromVocabulary : L10n.Reading.addToVocabulary,
                        systemImage: viewModel.isVocabularySaved(word) ? "checkmark" : "plus"
                    )
                    .font(TypographyTokens.caption.weight(.semibold))
                    .foregroundStyle(viewModel.isVocabularySaved(word) ? ColorTokens.accentLearned : ColorTokens.textOnAccent)
                    .padding(.horizontal, SpacingTokens.sm)
                    .padding(.vertical, SpacingTokens.xs)
                    .background(
                        viewModel.isVocabularySaved(word) ? ColorTokens.surfaceInset : ColorTokens.accentLearned,
                        in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                    )
                }
                .buttonStyle(.plain)
            }

            Text(verbatim: word.meaning(
                usesChinese: locale.identifier.hasPrefix("zh"),
                useTraditional: preferences.useTraditionalCharacters
            ))
            .font(TypographyTokens.body)
            .foregroundStyle(ColorTokens.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(SpacingTokens.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ColorTokens.surfaceCard, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
        .overlay {
            RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                .stroke(ColorTokens.accentReading, lineWidth: 1)
        }
    }
}
