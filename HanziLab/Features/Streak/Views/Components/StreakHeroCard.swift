//
//  StreakHeroCard.swift.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import SwiftUI

struct StreakHeroCard: View {
    let currentStreak: Int
    let subtitle: String
    let goalDays: Int
    let longestStreak: Int
    let freezeCardsRemaining: Int

    var body: some View {
        VStack(spacing: SpacingTokens.xs) {
            RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                .fill(ColorTokens.accentStreak)
                .frame(width: 64, height: 64)
                .shadow(color: ColorTokens.accentStreak.opacity(0.32), radius: 12, y: 6)
                .overlay(
                    Image(systemName: "flame.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(ColorTokens.textOnAccent)
                )
                .padding(.bottom, SpacingTokens.xxs)

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(currentStreak)")
                    .font(.system(size: 38, weight: .heavy, design: .rounded))
                    .foregroundStyle(ColorTokens.textPrimary)
                Text(L10n.Streak.heroUnit)
                    .font(TypographyTokens.sectionTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
            }

            Text(subtitle)
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)

            Divider()
                .overlay(ColorTokens.borderSubtle)
                .padding(.vertical, SpacingTokens.xs)

            HStack(spacing: 0) {
                summaryItem(value: "\(goalDays)", label: L10n.Streak.statGoalDays, color: ColorTokens.textPrimary)

                Rectangle()
                    .fill(ColorTokens.borderSubtle)
                    .frame(width: 1, height: 34)

                summaryItem(value: "\(longestStreak) 天", label: L10n.Streak.statLongest, color: ColorTokens.accentStreak)

                Rectangle()
                    .fill(ColorTokens.borderSubtle)
                    .frame(width: 1, height: 34)

                summaryItem(value: "\(freezeCardsRemaining) 张", label: L10n.Streak.statFreezes, color: ColorTokens.accentPreferences)
            }
        }
        .padding(SpacingTokens.lg)
        .frame(maxWidth: .infinity)
        .background(ColorTokens.surfaceCard)
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
    }

    private func summaryItem(value: String, label: LocalizedStringKey, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(ColorTokens.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}
