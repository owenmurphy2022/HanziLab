import AVFoundation
import SwiftUI

struct LearnFlashcardView: View {
    let card: LearnCard
    let chineseFont: ChineseFontStyle
    let useTraditionalCharacters: Bool
    let isClozeEnabled: Bool
    let isFavorite: Bool
    let revealStep: Int
    let isClozeAnswerRevealed: Bool
    let isSlowAudioEnabled: Bool
    let onReveal: (Int) -> Void
    let onToggleClozeAnswer: () -> Void
    let onToggleFavorite: () -> Void
    let onReport: () -> Void
    let onToggleSlowAudio: () -> Void
    let onSpeak: (Bool) -> Void
    let onSwipeRating: (LearnRating) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(spacing: SpacingTokens.md) {
            HStack {
                Text(card.kind.titleKey)
                    .font(TypographyTokens.caption)
                    .foregroundStyle(card.kind == .review ? ColorTokens.accentReview : ColorTokens.accentLearned)
                    .padding(.horizontal, SpacingTokens.sm)
                    .padding(.vertical, SpacingTokens.xxs)
                    .background(ColorTokens.surfaceInset, in: Capsule())

                Spacer()

                Button(action: onToggleFavorite) {
                    Image(systemName: isFavorite ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(isFavorite ? ColorTokens.accentSaved : ColorTokens.textSecondary)
                }
                .accessibilityLabel(L10n.Learn.favorite)
                .buttonStyle(.plain)

                Button(action: onReport) {
                    Image(systemName: "flag")
                        .foregroundStyle(ColorTokens.textSecondary)
                }
                .accessibilityLabel(L10n.Learn.report)
                .buttonStyle(.plain)
            }

            HStack(spacing: SpacingTokens.xs) {
                ForEach(0..<3) { step in
                    Button {
                        onReveal(step)
                    } label: {
                        Capsule()
                            .fill(revealStep >= step ? ColorTokens.accentSaved : ColorTokens.borderSubtle)
                            .frame(width: revealStep == step ? SpacingTokens.md : SpacingTokens.xs, height: SpacingTokens.xxs)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(L10n.Learn.reveal))
                    .accessibilityValue(Text("\(step + 1)"))
                }
            }

            VStack(spacing: SpacingTokens.sm) {
                Text(card.text(useTraditional: useTraditionalCharacters))
                    .font(chineseFont.font(size: TypographyTokens.learnHanziDisplaySize, weight: .medium))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)

                if revealStep >= 1 {
                    Text(card.pinyin)
                        .font(TypographyTokens.learnPinyin)
                        .foregroundStyle(ColorTokens.accentSaved)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                if revealStep >= 2 {
                    Text(card.partOfSpeech.titleKey)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .padding(.horizontal, SpacingTokens.sm)
                        .padding(.vertical, SpacingTokens.xxs)
                        .background(ColorTokens.surfaceInset, in: Capsule())

                    Text(card.meaning.text(
                        useTraditional: useTraditionalCharacters,
                        usesChinese: locale.identifier.hasPrefix("zh")
                    ))
                    .font(TypographyTokens.body)
                    .foregroundStyle(ColorTokens.textSecondary)
                    .multilineTextAlignment(.center)

                    exampleSection
                        .padding(SpacingTokens.sm)
                        .frame(maxWidth: .infinity)
                        .background(ColorTokens.surfaceInset, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
                } else {
                    Button {
                        onReveal(revealStep + 1)
                    } label: {
                        Label(L10n.Learn.reveal, systemImage: "hand.tap")
                            .font(TypographyTokens.caption)
                            .foregroundStyle(ColorTokens.textTertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: SpacingTokens.sm) {
                Button {
                    onSpeak(isSlowAudioEnabled)
                } label: {
                    Label(card.pinyin, systemImage: "speaker.wave.2")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                }
                .buttonStyle(.plain)

                Button(action: onToggleSlowAudio) {
                    Text(L10n.Learn.slowAudioRate)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(isSlowAudioEnabled ? ColorTokens.accentPreferences : ColorTokens.textTertiary)
                        .padding(.horizontal, SpacingTokens.xs)
                        .padding(.vertical, SpacingTokens.xxs)
                        .background(isSlowAudioEnabled ? ColorTokens.surfaceElevated : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.Learn.slowAudio)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.surfaceCard, in: RoundedRectangle(cornerRadius: RadiusTokens.card))
        .overlay {
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: SpacingTokens.md)
                .onEnded { value in
                    if value.translation.width <= -SpacingTokens.xxl * 2 {
                        onSwipeRating(.stillLearning)
                    } else if value.translation.width >= SpacingTokens.xxl * 2 {
                        onSwipeRating(.learned)
                    } else if value.translation.height <= -SpacingTokens.xxl * 2 {
                        onSwipeRating(.almostGotIt)
                    }
                }
        )
    }

    private var exampleSection: some View {
        VStack(spacing: SpacingTokens.xs) {
            Text(L10n.Learn.example)
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textTertiary)

            Text(exampleText)
                .font(chineseFont.font(size: TypographyTokens.learnExampleSize, weight: .regular))
                .foregroundStyle(ColorTokens.textPrimary)
                .multilineTextAlignment(.center)

            if showsClozeAnswerButton {
                Button(action: onToggleClozeAnswer) {
                    Label(L10n.Learn.showAnswer, systemImage: "eye")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.accentReview)
                }
                .buttonStyle(.plain)
            }

            Text(card.example.pinyin)
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.accentSaved)
                .multilineTextAlignment(.center)

            Text(card.example.translation)
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    private var showsClozeAnswerButton: Bool {
        isClozeEnabled && card.kind == .review && !isClozeAnswerRevealed
    }

    private var exampleText: String {
        let text = card.example.text(useTraditional: useTraditionalCharacters)
        guard showsClozeAnswerButton else { return text }
        return text.replacingOccurrences(
            of: card.text(useTraditional: useTraditionalCharacters),
            with: "＿＿"
        )
    }
}
