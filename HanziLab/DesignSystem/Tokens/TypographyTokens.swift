import SwiftUI
import CoreFoundation

enum TypographyTokens {
    /// 大数字统计（例如 2 / 92 / 67 / 0）
    static let statDisplay = Font.system(.largeTitle, design: .rounded).weight(.bold)
    /// 页面顶部标题
    static let pageTitle = Font.system(.headline, design: .default).weight(.semibold)
    /// 区块标题（例如 Stats overview）
    static let sectionTitle = Font.system(.title3, design: .default).weight(.bold)
    /// 卡片标题 / 列表主标题
    static let cardTitle = Font.system(.body, design: .default).weight(.semibold)
    /// 正文 / 副标题
    static let body = Font.system(.subheadline, design: .default).weight(.regular)
    /// 弱化标签 / 按钮小字（例如 see all）
    static let caption = Font.system(.caption, design: .default).weight(.medium)
    /// 汉字大号展示（后续学习页可扩展自定义字体）
    static let hanziDisplay = Font.system(size: 56, weight: .medium, design: .serif)
    static let learnHanziDisplaySize: CGFloat = 56
    static let learnPreviewSize: CGFloat = 16
    static let learnExampleSize: CGFloat = 18
    static let learnPinyin = Font.system(.title3, design: .rounded).weight(.semibold)
    static let learnPreview = Font.system(.callout, design: .serif)
    static let learnExample = Font.system(.body, design: .serif)
    static let vocabularyHanziSize: CGFloat = 28

    static let readingStoryTitle = Font.system(.title3, design: .default).weight(.bold)
    static let readingEnglishSubtitle = Font.system(.caption, design: .default).weight(.semibold)
    static let readingMeta = Font.system(.caption, design: .default).weight(.semibold)
    static let readingBodySize: CGFloat = 18
    static let readingSentenceSize: CGFloat = 17
    static let readingWordSize: CGFloat = 16
    static let readingPinyin = Font.system(.subheadline, design: .rounded).weight(.medium)
    static let readingStructure = Font.system(.caption, design: .default)
}
