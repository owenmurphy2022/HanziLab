//
//  WeeklyReviewChartCard.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import SwiftUI

struct WeeklyReviewChartCard: View {
    let weeklyAverages: [Int]
    let dailyGoal: Int

    private var maxValue: Double {
        Double(max(30, dailyGoal + 10, weeklyAverages.max() ?? 30))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            HStack {
                Text(L10n.Streak.weeklyTitle)
                    .font(TypographyTokens.body.weight(.bold))
                    .foregroundStyle(ColorTokens.textPrimary)
                Spacer()
                Text("虚线 = \(dailyGoal)字/天目标")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(ColorTokens.accentStreak)
            }

            GeometryReader { geo in
                let barAreaHeight = geo.size.height - 28
                let targetY = barAreaHeight * (1 - CGFloat(dailyGoal) / CGFloat(maxValue))

                ZStack(alignment: .top) {
                    // Dashed Goal Line
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: max(0, targetY)))
                        path.addLine(to: CGPoint(x: geo.size.width, y: max(0, targetY)))
                    }
                    .stroke(
                        ColorTokens.accentStreak.opacity(0.65),
                        style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])
                    )

                    HStack(alignment: .bottom, spacing: 0) {
                        ForEach(Array(weeklyAverages.enumerated()), id: \.offset) { index, value in
                            let isMet = value >= dailyGoal
                            let heightRatio = CGFloat(value) / CGFloat(maxValue)
                            let barHeight = max(value > 0 ? 8 : 3, barAreaHeight * heightRatio)

                            VStack(spacing: 4) {
                                Text(value > 0 ? "\(value)" : "-")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(isMet ? ColorTokens.accentStreak : ColorTokens.textSecondary)

                                UnevenRoundedRectangle(
                                    topLeadingRadius: 8, bottomLeadingRadius: 0,
                                    bottomTrailingRadius: 0, topTrailingRadius: 8
                                )
                                .fill(isMet ? ColorTokens.accentStreak : ColorTokens.accentStreak.opacity(value > 0 ? 0.45 : 0.18))
                                .frame(width: 28, height: barHeight)

                                Text("第\(index + 1)周")
                                    .font(.system(size: 10))
                                    .foregroundStyle(ColorTokens.textTertiary)
                                    .padding(.top, 2)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .frame(height: 132)
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.surfaceCard)
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
    }
}
