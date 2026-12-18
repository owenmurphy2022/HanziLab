//
//  AppEnvironment.swift.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/17.
//

import Foundation

@Observable
final class AppEnvironment {
    let preferences: AppPreferences
    let router: AppRouter

    init(
        preferences: AppPreferences = AppPreferences(),
        router: AppRouter = AppRouter()
    ) {
        self.preferences = preferences
        self.router = router
    }
}
