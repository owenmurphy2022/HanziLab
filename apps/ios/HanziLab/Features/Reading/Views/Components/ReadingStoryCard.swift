import SwiftUI

struct ReadingStoryCard: View {
    let story: ReadingStory
    let useTraditionalCharacters: Bool

    var body: some View {
        NavigationLink(value: ReadingRoute.story(story.id)) {
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                HStack {
                    ReadingDateBadge(date: story.date, isRead: story.isRead)
                    Spacer(minLength: SpacingTokens.xs)
                    Image(systemName: "chevron.right")
                        .font(TypographyTokens.caption.weight(.semibold))
                        .foregroundStyle(ColorTokens.textTertiary)
                        .accessibilityHidden(true)
                }

                Text(verbatim: story.titleText(useTraditional: useTraditionalCharacters))
                    .font(TypographyTokens.readingStoryTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(verbatim: story.excerptText(useTraditional: useTraditionalCharacters))
                    .font(TypographyTokens.body)
                    .foregroundStyle(ColorTokens.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, SpacingTokens.lg)
            .padding(.vertical, SpacingTokens.md)
            .background(ColorTokens.surfaceCard)
            .overlay {
                RoundedRectangle(cornerRadius: RadiusTokens.card)
                    .stroke(ColorTokens.borderSubtle, lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
            .contentShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
        }
        .buttonStyle(.plain)
    }
}
