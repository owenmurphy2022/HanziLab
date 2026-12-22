import SwiftUI

struct LearnCompletionView: View {
    let summary: LearnSessionSummary
    let onStartAgain: () -> Void

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        VStack(spacing: SpacingTokens.lg) {
            Image(systemName: "checkmark")
                .font(TypographyTokens.sectionTitle)
                .foregroundStyle(ColorTokens.textOnAccent)
                .frame(width: SpacingTokens.xxl * 2, height: SpacingTokens.xxl * 2)
                .background(ColorTokens.accentLearned, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))

            VStack(spacing: SpacingTokens.xs) {
                Text(L10n.Learn.finishedTitle)
                    .font(TypographyTokens.sectionTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
                Text(L10n.Learn.finishedSubtitle)
                    .font(TypographyTokens.body)
                    .foregroundStyle(ColorTokens.textSecondary)
            }

            LazyVGrid(columns: columns, spacing: SpacingTokens.sm) {
                summaryStat(value: summary.completedCount, title: L10n.Learn.completed)
                summaryStat(value: summary.reviewCount, title: L10n.Learn.reviewCompleted)
                summaryStat(value: summary.newCount, title: L10n.Learn.newCompleted)
                summaryStat(value: summary.alreadyKnownCount, title: L10n.Learn.knownCompleted)
            }

            Button(action: onStartAgain) {
                Text(L10n.Learn.startAgain)
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.textOnAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, SpacingTokens.sm)
                    .background(ColorTokens.accentLearned, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
            }
            .buttonStyle(.plain)
        }
        .padding(SpacingTokens.lg)
        .frame(maxWidth: .infinity)
        .background(ColorTokens.surfaceCard, in: RoundedRectangle(cornerRadius: RadiusTokens.card))
        .overlay {
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        }
    }

    private func summaryStat(value: Int, title: LocalizedStringKey) -> some View {
        VStack(spacing: SpacingTokens.xxs) {
            Text("\(value)")
                .font(TypographyTokens.statDisplay)
                .foregroundStyle(ColorTokens.textPrimary)
                .monospacedDigit()
            Text(title)
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(SpacingTokens.sm)
        .background(ColorTokens.surfaceInset, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
    }
}
