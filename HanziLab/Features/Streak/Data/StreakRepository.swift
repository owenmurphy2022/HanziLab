//
//  StreakRepository.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import Foundation

protocol StreakRepositoryProtocol {
    func fetchStreakOverview() -> StreakOverview
}

struct MockStreakRepository: StreakRepositoryProtocol {
    func fetchStreakOverview() -> StreakOverview {
        StreakOverview(
            currentStreak: 2,
            freezeCardsRemaining: 2,
            todayYear: 2026,
            todayMonth: 12,
            todayDay: 17,
            months: [october2026, november2026, december2026],
            milestones: [
                StreakMilestone(id: "m3", emoji: "🔥", title: "3天起步", targetDays: 3),
                StreakMilestone(id: "m7", emoji: "🌱", title: "7天习惯养成", targetDays: 7),
                StreakMilestone(id: "m30", emoji: "🏆", title: "30天月度徽章", targetDays: 30)
            ]
        )
    }

    private var october2026: MonthStreakData {
        MonthStreakData(
            year: 2026, month: 10, daysInMonth: 31, firstWeekdayOffset: 3,
            longestStreak: 6, weeklyAverages: [18, 22, 16, 24, 14],
            records: [
                1: .init(status: .goalMet, newCharacters: 8, reviewedCharacters: 14, durationMinutes: 18, completedReading: true),
                2: .init(status: .goalMet, newCharacters: 6, reviewedCharacters: 16, durationMinutes: 20, completedReading: true),
                3: .init(status: .partial, newCharacters: 4, reviewedCharacters: 8, durationMinutes: 9, completedReading: false),
                6: .init(status: .goalMet, newCharacters: 10, reviewedCharacters: 15, durationMinutes: 24, completedReading: true),
                7: .init(status: .goalMet, newCharacters: 7, reviewedCharacters: 14, durationMinutes: 19, completedReading: false),
                8: .init(status: .goalMet, newCharacters: 9, reviewedCharacters: 12, durationMinutes: 21, completedReading: true),
                9: .init(status: .freeze, newCharacters: 0, reviewedCharacters: 0, durationMinutes: 0, completedReading: false),
                10: .init(status: .goalMet, newCharacters: 8, reviewedCharacters: 15, durationMinutes: 22, completedReading: true),
                11: .init(status: .goalMet, newCharacters: 5, reviewedCharacters: 17, durationMinutes: 19, completedReading: true)
            ]
        )
    }

    private var november2026: MonthStreakData {
        MonthStreakData(
            year: 2026, month: 11, daysInMonth: 30, firstWeekdayOffset: 6,
            longestStreak: 8, weeklyAverages: [21, 25, 19, 23, 18],
            records: [
                1: .init(status: .goalMet, newCharacters: 8, reviewedCharacters: 14, durationMinutes: 19, completedReading: true),
                2: .init(status: .goalMet, newCharacters: 7, reviewedCharacters: 15, durationMinutes: 20, completedReading: true),
                3: .init(status: .goalMet, newCharacters: 6, reviewedCharacters: 16, durationMinutes: 18, completedReading: false),
                4: .init(status: .goalMet, newCharacters: 9, reviewedCharacters: 13, durationMinutes: 22, completedReading: true),
                5: .init(status: .goalMet, newCharacters: 8, reviewedCharacters: 14, durationMinutes: 21, completedReading: true),
                6: .init(status: .freeze, newCharacters: 0, reviewedCharacters: 0, durationMinutes: 0, completedReading: false),
                7: .init(status: .goalMet, newCharacters: 7, reviewedCharacters: 15, durationMinutes: 20, completedReading: true),
                8: .init(status: .goalMet, newCharacters: 6, reviewedCharacters: 14, durationMinutes: 18, completedReading: false)
            ]
        )
    }

    private var december2026: MonthStreakData {
        MonthStreakData(
            year: 2026, month: 12, daysInMonth: 31, firstWeekdayOffset: 1,
            longestStreak: 9, weeklyAverages: [24, 19, 22, 0],
            records: [
                1: .init(status: .goalMet, newCharacters: 8, reviewedCharacters: 14, durationMinutes: 19, completedReading: true),
                2: .init(status: .goalMet, newCharacters: 7, reviewedCharacters: 15, durationMinutes: 21, completedReading: true),
                3: .init(status: .goalMet, newCharacters: 9, reviewedCharacters: 13, durationMinutes: 22, completedReading: false),
                4: .init(status: .freeze, newCharacters: 0, reviewedCharacters: 0, durationMinutes: 0, completedReading: false),
                5: .init(status: .goalMet, newCharacters: 6, reviewedCharacters: 16, durationMinutes: 20, completedReading: true),
                6: .init(status: .goalMet, newCharacters: 10, reviewedCharacters: 14, durationMinutes: 25, completedReading: true),
                7: .init(status: .goalMet, newCharacters: 8, reviewedCharacters: 15, durationMinutes: 21, completedReading: true),
                8: .init(status: .goalMet, newCharacters: 7, reviewedCharacters: 14, durationMinutes: 19, completedReading: false),
                9: .init(status: .goalMet, newCharacters: 8, reviewedCharacters: 13, durationMinutes: 20, completedReading: true),
                11: .init(status: .partial, newCharacters: 4, reviewedCharacters: 8, durationMinutes: 10, completedReading: false),
                12: .init(status: .goalMet, newCharacters: 6, reviewedCharacters: 16, durationMinutes: 21, completedReading: true),
                14: .init(status: .partial, newCharacters: 3, reviewedCharacters: 5, durationMinutes: 7, completedReading: false),
                16: .init(status: .goalMet, newCharacters: 8, reviewedCharacters: 14, durationMinutes: 20, completedReading: true),
                17: .init(status: .goalMet, newCharacters: 6, reviewedCharacters: 16, durationMinutes: 18, completedReading: true)
            ]
        )
    }
}
