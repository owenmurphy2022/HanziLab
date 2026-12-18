//
//  StreakDayDetailStrip.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import SwiftUI

struct StreakDayDetailStrip: View {
    let month: Int
    let day: Int
    let isToday: Bool
    let record: DayStudyRecord
    let dailyGoal: Int

    private var progress: Double {
        guard dailyGoal > 0 else { return 0 }
        return min(Double(record.totalCharacters) / Double(dailyGoal), 1.0)
    }

    private var accentColor: Color {
        record.status == .freeze ? ColorTokens.accentPreferences : ColorTokens.accentStreak
    }

    var body: some View {
        VStack(spacing: SpacingTokens.xs) {
            HStack {
                Text("\(month)月\(day)日" + (isToday ? " · 今天" : ""))
                    .font(TypographyTokens.caption.weight(.bold))
                    .foregroundStyle(ColorTokens.textPrimary)
                Spacer()
                Text("\(record.totalCharacters) / \(dailyGoal) 字")
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(record.totalCharacters >= dailyGoal ? ColorTokens.accentStreak : ColorTokens.textSecondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(ColorTokens.surfaceCard)
                    Capsule()
                        .fill(accentColor)
                        .frame(width: max(0, geo.size.width * progress))
                        .animation(.easeInOut(duration: 0.25), value: progress)
                }
            }
            .frame(height: 8)

            HStack {
                Text("时长：\(record.durationMinutes) 分钟")
                    .font(.system(size: 11))
                    .foregroundStyle(ColorTokens.textSecondary)
                Spacer()
                Text(record.completedReading ? "阅读挑战：✓ 已完成" : "阅读挑战：未完成")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(record.completedReading ? ColorTokens.accentReading : ColorTokens.textTertiary)
            }
        }
        .padding(SpacingTokens.sm)
        .background(ColorTokens.bgCanvas)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
