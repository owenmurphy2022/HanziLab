//
//  StreakModels.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import Foundation

enum DayStudyStatus: Equatable, Hashable {
    case none
    case partial
    case goalMet
    case freeze
}

enum RibbonPosition: Equatable {
    case none
    case solo
    case start
    case middle
    case end
}

struct DayStudyRecord: Equatable, Hashable {
    let status: DayStudyStatus
    let newCharacters: Int
    let reviewedCharacters: Int
    let durationMinutes: Int
    let completedReading: Bool

    var totalCharacters: Int { newCharacters + reviewedCharacters }
    var isActiveForRibbon: Bool { status == .goalMet || status == .freeze }

    static let empty = DayStudyRecord(
        status: .none,
        newCharacters: 0,
        reviewedCharacters: 0,
        durationMinutes: 0,
        completedReading: false
    )
}

struct MonthStreakData: Identifiable, Equatable {
    let year: Int
    let month: Int
    let daysInMonth: Int
    /// Monday = 0 ... Sunday = 6
    let firstWeekdayOffset: Int
    let longestStreak: Int
    let weeklyAverages: [Int]
    let records: [Int: DayStudyRecord]

    var id: String { "\(year)-\(month)" }
    var monthTitle: String { "\(year)年\(month)月" }

    var goalMetDayCount: Int {
        records.values.filter { $0.status == .goalMet }.count
    }

    func record(for day: Int) -> DayStudyRecord {
        records[day] ?? .empty
    }
}

struct StreakMilestone: Identifiable, Equatable {
    let id: String
    let emoji: String
    let title: String
    let targetDays: Int
}

struct StreakOverview: Equatable {
    let currentStreak: Int
    let freezeCardsRemaining: Int
    let todayYear: Int
    let todayMonth: Int
    let todayDay: Int
    let months: [MonthStreakData]
    let milestones: [StreakMilestone]
}
