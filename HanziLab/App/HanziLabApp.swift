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
            ProfileView()
                .environment(env)
                .environment(env.preferences)
                .preferredColorScheme(env.preferences.themeMode.colorScheme)
                .environment(\.locale, env.preferences.language.locale ?? .autoupdatingCurrent)
        }
    }
}
