//
//  ChineseFontStyle.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/17.
//

import SwiftUI

enum ChineseFontStyle: String, CaseIterable, Identifiable {
    case `default`
    case kai
    case serif

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .default: return "appearance.font.default"
        case .kai: return "appearance.font.kai"
        case .serif: return "appearance.font.serif"
        }
    }

    func font(size: CGFloat, weight: Font.Weight = .medium) -> Font {
        switch self {
        case .default:
            return .system(size: size, weight: weight, design: .default)
        case .kai:
            return .custom("Kaiti SC", size: size).weight(weight)
        case .serif:
            return .system(size: size, weight: weight, design: .serif)
        }
    }
}
