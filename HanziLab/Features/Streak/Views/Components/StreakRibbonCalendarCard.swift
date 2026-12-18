//
//  StreakRibbonCalendarCard.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import SwiftUI

struct StreakRibbonCalendarCard: View {
    let viewModel: StreakHistoryViewModel
    let dailyGoal: Int

    private let weekdays = ["一", "二", "三", "四", "五", "六", "日"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        VStack(spacing: SpacingTokens.sm) {
            // Month Header
            HStack {
                monthNavButton(systemName: "chevron.left", enabled: viewModel.canGoPrevious) {
                    viewModel.changeMonth(by: -1)
                }
                Spacer()
                Text(viewModel.currentMonth.monthTitle)
                    .font(TypographyTokens.body.weight(.bold))
                    .foregroundStyle(ColorTokens.textPrimary)
                Spacer()
                monthNavButton(systemName: "chevron.right", enabled: viewModel.canGoNext) {
                    viewModel.changeMonth(by: 1)
                }
            }

            // Weekday Headers
            LazyVGrid(columns: columns, spacing: 0) {
                ForEach(weekdays, id: \.self) { label in
                    Text(label)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(ColorTokens.textTertiary)
                        .frame(height: 20)
                }
            }

            // Ribbon Calendar Grid
            LazyVGrid(columns: columns, spacing: SpacingTokens.xs) {
                ForEach(0..<viewModel.currentMonth.firstWeekdayOffset, id: \.self) { _ in
                    Color.clear.frame(height: 44)
                }

                ForEach(1...viewModel.currentMonth.daysInMonth, id: \.self) { day in
                    dayCell(for: day)
                }
            }

            Divider()
                .overlay(ColorTokens.borderSubtle)
                .padding(.top, SpacingTokens.xxs)

            // Plan B Inline Goal & Legend Footer
            HStack {
                Text("目标：\(dailyGoal) 字/天")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(ColorTokens.textTertiary)

                Spacer()

                HStack(spacing: 6) {
                    Text(L10n.Streak.legendNone)
                    swatch(ColorTokens.bgCanvas, bordered: true)
                    swatch(ColorTokens.accentStreak.opacity(0.22))
                    swatch(ColorTokens.accentStreak.opacity(0.48))
                    swatch(ColorTokens.accentStreak)
                    Text(L10n.Streak.legendFull)
                }
                .font(.system(size: 10))
                .foregroundStyle(ColorTokens.textTertiary)
            }

            // Plan B Inline Selected Day Detail Strip
            StreakDayDetailStrip(
                month: viewModel.currentMonth.month,
                day: viewModel.selectedDay,
                isToday: viewModel.isToday(viewModel.selectedDay),
                record: viewModel.selectedRecord,
                dailyGoal: dailyGoal
            )
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.surfaceCard)
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
    }

    private func monthNavButton(systemName: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(enabled ? ColorTokens.textPrimary : ColorTokens.textTertiary)
                .frame(width: 32, height: 32)
                .background(ColorTokens.bgCanvas)
                .overlay(Circle().stroke(ColorTokens.borderSubtle, lineWidth: 1))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }

    private func swatch(_ color: Color, bordered: Bool = false) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(color)
            .frame(width: 12, height: 12)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(bordered ? ColorTokens.borderSubtle : .clear, lineWidth: 1)
            )
    }

    private func dayCell(for day: Int) -> some View {
        let rec = viewModel.currentMonth.record(for: day)
        let ribbonPos = viewModel.ribbonPosition(for: day)
        let isSelected = day == viewModel.selectedDay
        let isToday = viewModel.isToday(day)

        return Button {
            withAnimation(.easeInOut(duration: 0.16)) {
                viewModel.selectDay(day)
            }
        } label: {
            ZStack {
                if ribbonPos != .none {
                    ribbonBackground(pos: ribbonPos, isFreeze: rec.status == .freeze)
                }

                Text("\(day)")
                    .font(.system(size: 13, weight: (rec.status == .goalMet || isToday || isSelected) ? .bold : .medium))
                    .foregroundStyle(dayTextColor(rec: rec, isSelected: isSelected, isToday: isToday))
                    .frame(width: 34, height: 34)
                    .background(
                        Circle()
                            .fill(isSelected ? (rec.status == .freeze ? ColorTokens.accentPreferences : ColorTokens.accentStreak) : .clear)
                    )
                    .overlay(
                        Circle()
                            .stroke(isToday && !isSelected ? ColorTokens.accentStreak : .clear, lineWidth: 2)
                    )
            }
            .frame(height: 44)
            .overlay(alignment: .topTrailing) {
                if rec.status == .goalMet {
                    Text("🔥").font(.system(size: 9)).padding(.top, 1).padding(.trailing, 2)
                } else if rec.status == .freeze {
                    Text("❄️").font(.system(size: 9)).padding(.top, 1).padding(.trailing, 2)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func ribbonBackground(pos: RibbonPosition, isFreeze: Bool) -> some View {
        let fillColor = isFreeze ? ColorTokens.accentPreferences.opacity(0.20) : ColorTokens.accentStreak.opacity(0.22)
        let radii: RectangleCornerRadii = switch pos {
        case .solo:
            .init(topLeading: 999, bottomLeading: 999, bottomTrailing: 999, topTrailing: 999)
        case .start:
            .init(topLeading: 999, bottomLeading: 999, bottomTrailing: 0, topTrailing: 0)
        case .end:
            .init(topLeading: 0, bottomLeading: 0, bottomTrailing: 999, topTrailing: 999)
        case .middle, .none:
            .init()
        }
        let leadingPad: CGFloat = (pos == .solo || pos == .start) ? 4 : 0
        let trailingPad: CGFloat = (pos == .solo || pos == .end) ? 4 : 0

        return UnevenRoundedRectangle(cornerRadii: radii)
            .fill(fillColor)
            .padding(.vertical, 4)
            .padding(.leading, leadingPad)
            .padding(.trailing, trailingPad)
    }

    private func dayTextColor(rec: DayStudyRecord, isSelected: Bool, isToday: Bool) -> Color {
        if isSelected { return ColorTokens.textOnAccent }
        if rec.status == .goalMet || isToday { return ColorTokens.textPrimary }
        return ColorTokens.textSecondary
    }
}
