//
//  StreakHistoryViewModel.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import Observation
import Foundation

@Observable
final class StreakHistoryViewModel {
    private let repository: StreakRepositoryProtocol
    let overview: StreakOverview

    var currentMonthIndex: Int
    var selectedDay: Int

    init(repository: StreakRepositoryProtocol = MockStreakRepository()) {
        self.repository = repository
        let data = repository.fetchStreakOverview()
        self.overview = data
        self.currentMonthIndex = max(0, data.months.count - 1)
        self.selectedDay = data.todayDay
    }

    var currentMonth: MonthStreakData {
        overview.months[currentMonthIndex]
    }

    var selectedRecord: DayStudyRecord {
        currentMonth.record(for: selectedDay)
    }

    var canGoPrevious: Bool { currentMonthIndex > 0 }
    var canGoNext: Bool { currentMonthIndex < overview.months.count - 1 }

    var heroSubtitle: String {
        if currentMonth.month == overview.todayMonth && currentMonth.year == overview.todayYear {
            let remaining = max(0, currentMonth.longestStreak - overview.currentStreak)
            return "距离本月最长记录 \(currentMonth.longestStreak) 天还差 \(remaining) 天"
        }
        return "\(currentMonth.monthTitle) 共达标 \(currentMonth.goalMetDayCount) 天，最长连胜 \(currentMonth.longestStreak) 天"
    }

    func isToday(_ day: Int) -> Bool {
        currentMonth.year == overview.todayYear &&
        currentMonth.month == overview.todayMonth &&
        day == overview.todayDay
    }

    func ribbonPosition(for day: Int) -> RibbonPosition {
        let rec = currentMonth.record(for: day)
        guard rec.isActiveForRibbon else { return .none }

        let colIndex = (currentMonth.firstWeekdayOffset + day - 1) % 7
        let prevActive = day > 1 && colIndex != 0 && currentMonth.record(for: day - 1).isActiveForRibbon
        let nextActive = day < currentMonth.daysInMonth && colIndex != 6 && currentMonth.record(for: day + 1).isActiveForRibbon

        switch (prevActive, nextActive) {
        case (false, false): return .solo
        case (false, true): return .start
        case (true, false): return .end
        case (true, true): return .middle
        }
    }

    func selectDay(_ day: Int) {
        selectedDay = day
    }

    func changeMonth(by delta: Int) {
        let next = currentMonthIndex + delta
        guard next >= 0 && next < overview.months.count else { return }
        currentMonthIndex = next
        let month = overview.months[next]
        if month.year == overview.todayYear && month.month == overview.todayMonth {
            selectedDay = overview.todayDay
        } else {
            selectedDay = min(selectedDay, month.daysInMonth)
        }
    }
}
