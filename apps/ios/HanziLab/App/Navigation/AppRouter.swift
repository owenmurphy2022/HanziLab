//
//  Untitled.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import Observation
import SwiftUI

enum ProfileRoute: Hashable {
    case detail
    case reading
    case streakHistory
    case review
    case learned
    case settings
}

@Observable
final class AppRouter {
    var selectedTab: AppTab = .home
    var paths: [AppTab: NavigationPath] = [:]

    /// Selects a tab, or pops it to root if it is already active.
    func select(_ tab: AppTab) {
        if selectedTab == tab {
            popToRoot(tab)
        } else {
            selectedTab = tab
        }
    }

    func popToRoot(_ tab: AppTab) {
        paths[tab] = NavigationPath()
    }

    func pathBinding(for tab: AppTab) -> Binding<NavigationPath> {
        Binding(
            get: { self.paths[tab] ?? NavigationPath() },
            set: { self.paths[tab] = $0 }
        )
    }
}
