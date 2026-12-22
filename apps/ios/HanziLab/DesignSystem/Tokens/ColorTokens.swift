import SwiftUI

enum ColorTokens {
    // MARK: - Surfaces & Backgrounds
    /// 页面主背景（深色暖炭黑 / 浅色暖米白）
    static let bgCanvas = Color(light: "#F7F5F2", dark: "#1B1717")
    static let overlayScrim = Color(light: "#000000", dark: "#000000").opacity(0.56)
    /// 一级卡片背景（截图中的 Streak / Review 等卡片）
    static let surfaceCard = Color(light: "#FFFFFF", dark: "#2C2827")
    /// 卡片内部柔和底色
    static let surfaceInset = Color(light: "#F1EDE7", dark: "#221E1D")
    /// 浮层与交互悬停底色
    static let surfaceElevated = Color(light: "#ECE7E0", dark: "#363130")
    /// 演示规范中的汉字徽章底色与前景色
    static let badgeHanziBackground = Color(light: "#F9E5E4", dark: "#3A2524")
    static let badgeHanziForeground = Color(light: "#E34A45", dark: "#EE5550")
    /// 卡片内部柔和描边
    static let borderSubtle = Color(light: "#E6E0DA", dark: "#463F3E")
    /// 底部导航栏背景
    static let surfaceTabBar = Color(light: "#FFFFFF", dark: "#221E1E")
    /// 底部导航栏选中态胶囊底色
    static let surfaceTabActive = Color(light: "#F2E3E4", dark: "#3D2D2E")

    // MARK: - Text Hierarchy
    /// 主标题 / 大数字
    static let textPrimary = Color(light: "#1C1917", dark: "#F5F2F0")
    /// 次级描述文字
    static let textSecondary = Color(light: "#665E5A", dark: "#A8A09C")
    /// 弱化提示（如 "see all"）
    static let textTertiary = Color(light: "#968C87", dark: "#7A716D")
    /// 彩色图标底块上的反白前景
    static let textOnAccent = Color(hex: "#FFFFFF")

    // MARK: - Semantic Category Accents（对应截图中的功能色块）
    /// Streak（活力橙）
    static let accentStreak = Color(light: "#F06E00", dark: "#FF7A00")
    /// Review（柔紫）
    static let accentReview = Color(light: "#7B4B94", dark: "#86549E")
    /// Learned（翡翠绿）
    static let accentLearned = Color(light: "#389A6A", dark: "#45A878")
    /// Saved（珊瑚红）
    static let accentSaved = Color(light: "#E34A45", dark: "#EE5550")
    /// Reading Challenge（暗玫红）
    static let accentReading = Color(light: "#B3464E", dark: "#C24E56")
    /// Preferences（青黛蓝绿）
    static let accentPreferences = Color(light: "#387F87", dark: "#458F97")

    // MARK: - Learn Rating Actions
    static let ratingStill = Color(hex: "#C93A35")
    static let ratingAlmost = Color(light: "#F0AD2E", dark: "#F5B73B")
    static let ratingLearned = Color(hex: "#2D8056")
    static let ratingAlmostForeground = Color(hex: "#1C1917")
    
    // MARK: - Appearance Sheet Tokens
    /// 未选中主题按钮底色（暖白纸感）
    static let themePillSurface = Color(hex: "#FBF8F5")
    /// 未选中主题按钮文字色
    static let themePillText = Color(hex: "#1C1917")
    /// Classic 主题圆点色
    static let themeSwatchClassic = Color(hex: "#C24E56")
    /// Dark 主题圆点色
    static let themeSwatchDark = Color(hex: "#1C1917")
}
