import SwiftUI

enum ThemeMode: String, CaseIterable, Identifiable {
    case classic
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme {
        switch self {
        case .classic: return .light
        case .dark: return .dark
        }
    }

    var titleKey: LocalizedStringKey {
        switch self {
        case .classic: return "settings.theme.classic"
        case .dark: return "settings.theme.dark"
        }
    }

    /// 未选中状态下左侧圆点的预览色
    var swatchColor: Color {
        switch self {
        case .classic: return ColorTokens.themeSwatchClassic
        case .dark: return ColorTokens.themeSwatchDark
        }
    }
}
