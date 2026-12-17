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

    init(preferences: AppPreferences = AppPreferences()) {
        self.preferences = preferences
    }
}
