//
//  DailyGoalShortcutCard.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import SwiftUI

struct DailyGoalShortcutCard: View {
    let dailyGoal: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SpacingTokens.md) {
                RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                    .fill(ColorTokens.accentPreferences)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "gearshape")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(ColorTokens.textOnAccent)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("调整每日目标 (\(dailyGoal)字/天)")
                        .font(TypographyTokens.body.weight(.semibold))
                        .foregroundStyle(ColorTokens.textPrimary)
                    Text(L10n.Streak.adjustGoalSubtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(ColorTokens.textSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ColorTokens.textSecondary)
            }
            .padding(SpacingTokens.md)
            .background(ColorTokens.surfaceCard)
            .overlay(
                RoundedRectangle(cornerRadius: RadiusTokens.card)
                    .stroke(ColorTokens.borderSubtle, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
        }
        .buttonStyle(.plain)
    }
}
