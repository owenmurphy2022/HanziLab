//
//  HanziLabApp.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/17.
//

import SwiftUI

@main
struct HanziLabApp: App {
    @State private var env = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(env)
                .environment(env.preferences)
                .environment(env.router)
                .preferredColorScheme(env.preferences.themeMode.colorScheme)
                .environment(\.locale, env.preferences.language.locale ?? .autoupdatingCurrent)
        }
    }
}
