//
//  StreakHistoryView.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import SwiftUI

struct StreakHistoryView: View {
    @Environment(AppPreferences.self) private var preferences
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: StreakHistoryViewModel
    let onAdjustDailyGoal: () -> Void

    init(
        repository: StreakRepositoryProtocol = MockStreakRepository(),
        onAdjustDailyGoal: @escaping () -> Void = {}
    ) {
        _viewModel = State(initialValue: StreakHistoryViewModel(repository: repository))
        self.onAdjustDailyGoal = onAdjustDailyGoal
    }

    var body: some View {
        ZStack {
            ColorTokens.bgCanvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: SpacingTokens.md) {
                    StreakHeroCard(
                        currentStreak: viewModel.overview.currentStreak,
                        subtitle: viewModel.heroSubtitle,
                        goalDays: viewModel.currentMonth.goalMetDayCount,
                        longestStreak: viewModel.currentMonth.longestStreak,
                        freezeCardsRemaining: viewModel.overview.freezeCardsRemaining
                    )

                    StreakRibbonCalendarCard(
                        viewModel: viewModel,
                        dailyGoal: preferences.dailyGoalCount
                    )

                    WeeklyReviewChartCard(
                        weeklyAverages: viewModel.currentMonth.weeklyAverages,
                        dailyGoal: preferences.dailyGoalCount
                    )

                    StreakMilestonesCard(
                        milestones: viewModel.overview.milestones,
                        currentStreak: viewModel.overview.currentStreak
                    )

                    DailyGoalShortcutCard(
                        dailyGoal: preferences.dailyGoalCount,
                        action: onAdjustDailyGoal
                    )
                }
                .padding(.horizontal, SpacingTokens.md)
                .padding(.top, SpacingTokens.sm)
                .padding(.bottom, SpacingTokens.xl)
            }
        }
        .navigationTitle(L10n.Streak.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(ColorTokens.bgCanvas, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(ColorTokens.textPrimary)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    // Hook up share sheet later
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(ColorTokens.textPrimary)
                }
            }
        }
    }
}
