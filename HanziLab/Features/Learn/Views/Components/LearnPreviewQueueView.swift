import SwiftUI

struct LearnPreviewQueueView: View {
    let cards: [LearnCard]
    let chineseFont: ChineseFontStyle
    let useTraditionalCharacters: Bool

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: SpacingTokens.md) {
                ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                    VStack(spacing: SpacingTokens.xxs) {
                        Text(card.text(useTraditional: useTraditionalCharacters))
                            .font(chineseFont.font(size: TypographyTokens.learnPreviewSize, weight: index == 0 ? .semibold : .regular))
                            .foregroundStyle(index == 0 ? ColorTokens.textPrimary : ColorTokens.textTertiary)
                        Circle()
                            .fill(card.kind == .review ? ColorTokens.accentReview : ColorTokens.accentLearned)
                            .frame(width: SpacingTokens.xxs, height: SpacingTokens.xxs)
                            .opacity(index == 0 ? 1 : 0.6)
                    }
                    .frame(minWidth: SpacingTokens.xxl)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(card.text(useTraditional: useTraditionalCharacters))
                    .accessibilityValue(Text(card.kind.titleKey))
                }
            }
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .padding(.vertical, SpacingTokens.xxs)
    }
}
