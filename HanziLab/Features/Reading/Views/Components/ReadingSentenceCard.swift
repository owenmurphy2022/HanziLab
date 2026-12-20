import SwiftUI

struct ReadingSentenceCard: View {
    let sentence: ReadingSentence
    let revealStep: Int
    let useTraditionalCharacters: Bool
    let chineseFont: ChineseFontStyle
    let onReveal: () -> Void
    let onSpeak: () -> Void
    let onToggleRead: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            HStack {
                ReadingDateBadge(date: sentence.date, isRead: sentence.isRead, includesTime: true)
                Spacer()
                Button(action: onSpeak) {
                    Image(systemName: "speaker.wave.2")
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(width: SpacingTokens.xl, height: SpacingTokens.xl)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.Reading.readAloud)
            }

            if revealStep < 2 {
                Button(action: onReveal) {
                    Text(verbatim: sentence.chineseText(useTraditional: useTraditionalCharacters))
                        .font(chineseFont.font(size: TypographyTokens.readingSentenceSize, weight: .regular))
                        .foregroundStyle(ColorTokens.textPrimary)
                        .lineSpacing(SpacingTokens.xxs)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(revealStep == 0 ? L10n.Reading.sentencePinyinPrompt : L10n.Reading.sentenceTranslationPrompt)
            } else {
                Text(verbatim: sentence.chineseText(useTraditional: useTraditionalCharacters))
                    .font(chineseFont.font(size: TypographyTokens.readingSentenceSize, weight: .regular))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .lineSpacing(SpacingTokens.xxs)
            }

            if revealStep >= 1 {
                Text(verbatim: sentence.pinyin)
                    .font(TypographyTokens.readingPinyin)
                    .foregroundStyle(ColorTokens.accentSaved)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
            }

            if revealStep >= 2 {
                Text(verbatim: sentence.translation)
                    .font(TypographyTokens.body)
                    .foregroundStyle(ColorTokens.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)

                structureBreakdown

                ReadingReadButton(isRead: sentence.isRead, action: onToggleRead)
                    .transition(.opacity)
            } else {
                Button(action: onReveal) {
                    Label(
                        revealStep == 0 ? L10n.Reading.sentencePinyinPrompt : L10n.Reading.sentenceTranslationPrompt,
                        systemImage: "hand.tap"
                    )
                    .font(TypographyTokens.caption)
                    .foregroundStyle(ColorTokens.textTertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.vertical, SpacingTokens.md)
        .background(ColorTokens.surfaceCard)
        .overlay {
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
    }

    private var structureBreakdown: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
            Text(L10n.Reading.structureTitle)
                .font(TypographyTokens.cardTitle)
                .foregroundStyle(ColorTokens.textPrimary)

            Text(verbatim: sentence.structurePatternText(useTraditional: useTraditionalCharacters))
                .font(TypographyTokens.readingStructure.weight(.semibold))
                .foregroundStyle(ColorTokens.accentReading)
                .fixedSize(horizontal: false, vertical: true)

            Text(verbatim: sentence.structureNoteText(useTraditional: useTraditionalCharacters))
                .font(TypographyTokens.readingStructure)
                .foregroundStyle(ColorTokens.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(SpacingTokens.sm)
        .background(ColorTokens.surfaceInset, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
    }
}
