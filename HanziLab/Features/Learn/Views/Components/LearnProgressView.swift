import SwiftUI

struct LearnProgressView: View {
    let viewModel: LearnViewModel

    private var totalCount: Int { max(viewModel.totalCount, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
            HStack {
                Text(L10n.Learn.progress)
                    .font(TypographyTokens.caption)
                    .foregroundStyle(ColorTokens.textSecondary)
                Spacer()
                HStack(spacing: SpacingTokens.xxs) {
                    Text("\(viewModel.completedCount)")
                        .foregroundStyle(ColorTokens.accentLearned)
                    Text("/")
                        .foregroundStyle(ColorTokens.textTertiary)
                    Text("\(viewModel.totalCount)")
                        .foregroundStyle(ColorTokens.textSecondary)
                }
                .font(TypographyTokens.cardTitle)
                .monospacedDigit()
            }

            GeometryReader { geometry in
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(ColorTokens.accentReview)
                        .frame(width: geometry.size.width * CGFloat(viewModel.completedReviewCount) / CGFloat(totalCount))
                    Rectangle()
                        .fill(ColorTokens.accentLearned)
                        .frame(width: geometry.size.width * CGFloat(viewModel.completedNewCount) / CGFloat(totalCount))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ColorTokens.surfaceInset)
                .clipShape(Capsule())
            }
            .frame(height: SpacingTokens.xs)

            HStack(spacing: SpacingTokens.md) {
                legendItem(
                    title: L10n.Learn.review,
                    completed: viewModel.completedReviewCount,
                    total: viewModel.reviewCount,
                    color: ColorTokens.accentReview
                )
                legendItem(
                    title: L10n.Learn.new,
                    completed: viewModel.completedNewCount,
                    total: viewModel.newCount,
                    color: ColorTokens.accentLearned
                )
                Spacer()
            }
        }
    }

    private func legendItem(title: LocalizedStringKey, completed: Int, total: Int, color: Color) -> some View {
        HStack(spacing: SpacingTokens.xxs) {
            Circle()
                .fill(color)
                .frame(width: SpacingTokens.xxs, height: SpacingTokens.xxs)
            Text(title)
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textTertiary)
            Text("\(completed)/\(total)")
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)
                .monospacedDigit()
        }
    }
}
