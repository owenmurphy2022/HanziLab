//
//  AppTab.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import SwiftUI

enum AppTab: String, CaseIterable, Identifiable, Hashable {
    case home
    case learn
    case review
    case me

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .home: return L10n.Tab.home
        case .learn: return L10n.Tab.learn
        case .review: return L10n.Tab.review
        case .me: return L10n.Tab.me
        }
    }

    var systemImage: String {
        switch self {
        case .home: return "house"
        case .learn: return "book"
        case .review: return "clock.arrow.circlepath"
        case .me: return "person"
        }
    }

    var selectedSystemImage: String {
        switch self {
        case .home: return "house.fill"
        case .learn: return "book.fill"
        case .review: return "clock.arrow.circlepath"
        case .me: return "person.fill"
        }
    }

    var accessibilityIdentifier: String {
        "tab.\(rawValue)"
    }
}
