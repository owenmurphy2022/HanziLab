HanziLab/
├── App/
│   ├── HanziLabApp.swift              # 应用入口，注入全局 Theme / Locale / Preferences
│   └── AppEnvironment.swift           # 依赖注入容器（以后放 API / Storage / Logger）
├── Core/
│   ├── Preferences/
│   │   ├── AppPreferences.swift       # 全局偏好状态（主题模式、应用语言）
│   │   ├── ThemeMode.swift            # system / light / dark
│   │   └── AppLanguage.swift          # system / en / zh-Hans
│   └── Localization/
│       └── L10n.swift                 # 类型安全的多语言 Key 封装
├── DesignSystem/
│   ├── Tokens/
│   │   ├── ColorTokens.swift          # 颜色令牌（深浅自适应 + 强调色）
│   │   ├── TypographyTokens.swift     # 字体排印令牌（支持 Dynamic Type 与中英文混排）
│   │   ├── SpacingTokens.swift        # 间距栅格令牌
│   │   └── RadiusTokens.swift         # 圆角令牌
│   └── Extensions/
│       └── Color+Adaptive.swift       # Hex 与 Light/Dark 动态颜色辅助方法
├── Resources/
│   └── Localizable.xcstrings          # Xcode String Catalog（多语言词条表）
└── Features/
    └── Bootstrap/
        └── ContentView.swift          # 仅用于验证主题与语言切换的最小占位壳
