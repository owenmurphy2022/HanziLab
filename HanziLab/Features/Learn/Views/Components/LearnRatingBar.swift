import SwiftUI

struct LearnRatingBar: View {
    let onRate: (LearnRating) -> Void

    var body: some View {
        VStack(spacing: SpacingTokens.xs) {
            HStack(spacing: SpacingTokens.xs) {
                ForEach([LearnRating.stillLearning, .almostGotIt, .learned]) { rating in
                    Button {
                        onRate(rating)
                    } label: {
                        VStack(spacing: SpacingTokens.xxs) {
                            Text(rating.titleKey)
                                .font(TypographyTokens.caption)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                            Text(rating.subtitleKey)
                                .font(TypographyTokens.caption)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .opacity(0.85)
                        }
                        .foregroundStyle(foregroundColor(for: rating))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, SpacingTokens.sm)
                        .background(backgroundColor(for: rating), in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
                    }
                    .buttonStyle(.plain)
                }
            }

            Button {
                onRate(.alreadyKnow)
            } label: {
                HStack(spacing: SpacingTokens.xs) {
                    Image(systemName: "checkmark.seal")
                    VStack(spacing: SpacingTokens.xxs) {
                        Text(LearnRating.alreadyKnow.titleKey)
                            .font(TypographyTokens.caption)
                        Text(LearnRating.alreadyKnow.subtitleKey)
                            .font(TypographyTokens.caption)
                            .foregroundStyle(ColorTokens.textTertiary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "arrow.uturn.backward")
                        .foregroundStyle(ColorTokens.textTertiary)
                }
                .foregroundStyle(ColorTokens.textSecondary)
                .padding(.horizontal, SpacingTokens.md)
                .padding(.vertical, SpacingTokens.xs)
                .frame(maxWidth: .infinity)
                .background(ColorTokens.surfaceInset, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
                .overlay {
                    RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                        .stroke(ColorTokens.borderSubtle, lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func backgroundColor(for rating: LearnRating) -> Color {
        switch rating {
        case .stillLearning: return ColorTokens.ratingStill
        case .almostGotIt: return ColorTokens.ratingAlmost
        case .learned: return ColorTokens.ratingLearned
        case .alreadyKnow: return ColorTokens.surfaceInset
        }
    }

    private func foregroundColor(for rating: LearnRating) -> Color {
        rating == .almostGotIt ? ColorTokens.ratingAlmostForeground : ColorTokens.textOnAccent
    }
}
