//
//  StreakMilestonesCard.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import SwiftUI

struct StreakMilestonesCard: View {
    let milestones: [StreakMilestone]
    let currentStreak: Int

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            HStack {
                Text(L10n.Streak.milestonesTitle)
                    .font(TypographyTokens.body.weight(.bold))
                    .foregroundStyle(ColorTokens.textPrimary)
                Spacer()
                Text(L10n.Streak.milestonesSubtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(ColorTokens.textTertiary)
            }

            ForEach(Array(milestones.enumerated()), id: \.element.id) { index, item in
                let progress = min(Double(currentStreak) / Double(max(1, item.targetDays)), 1.0)
                VStack(spacing: 6) {
                    HStack {
                        HStack(spacing: 6) {
                            Text(item.emoji)
                            Text(item.title)
                                .font(TypographyTokens.caption.weight(.semibold))
                                .foregroundStyle(ColorTokens.textPrimary)

                            if index == 0 && currentStreak < item.targetDays {
                                Text(L10n.Streak.milestoneActive)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(ColorTokens.accentStreak)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(ColorTokens.accentStreak.opacity(0.18))
                                    .clipShape(Capsule())
                            }
                        }
                        Spacer()
                        Text("\(min(currentStreak, item.targetDays)) / \(item.targetDays) 天")
                            .font(.system(.caption, design: .rounded).weight(.semibold))
                            .foregroundStyle(ColorTokens.textSecondary)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(ColorTokens.bgCanvas)
                            Capsule()
                                .fill(ColorTokens.accentStreak)
                                .frame(width: max(0, geo.size.width * progress))
                        }
                    }
                    .frame(height: 8)
                }
            }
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
