import Observation
import Foundation

@Observable
final class AppPreferences {
    private enum Keys {
        static let themeMode = "app.preferences.themeMode"
        static let language = "app.preferences.language"

        static let dailyGoalCount = "app.preferences.dailyGoalCount"
        static let useTraditionalCharacters = "app.preferences.useTraditionalCharacters"

        static let widgetIntervalHours = "app.preferences.widgetIntervalHours"
        static let widgetStartTime = "app.preferences.widgetStartTime"
        static let widgetEndTime = "app.preferences.widgetEndTime"
        static let charWidgetShowPinyin = "app.preferences.charWidgetShowPinyin"
        static let charWidgetShowMeaning = "app.preferences.charWidgetShowMeaning"
        static let sentenceWidgetShowPinyin = "app.preferences.sentenceWidgetShowPinyin"
        static let sentenceWidgetShowMeaning = "app.preferences.sentenceWidgetShowMeaning"

        static let dailySentencesPerDay = "app.preferences.dailySentencesPerDay"
        static let soundEffectsEnabled = "app.preferences.soundEffectsEnabled"

        static let notifyDailySentence = "app.preferences.notifyDailySentence"
        static let notifyDailyStory = "app.preferences.notifyDailyStory"
        static let notifyDailyPrompt = "app.preferences.notifyDailyPrompt"
        
        static let chineseFont =
            "app.preferences.chineseFont"
    }

    private let defaults: UserDefaults

    // MARK: - Appearance & Language
    var themeMode: ThemeMode {
        didSet { defaults.set(themeMode.rawValue, forKey: Keys.themeMode) }
    }

    var language: AppLanguage {
        didSet { defaults.set(language.rawValue, forKey: Keys.language) }
    }

    // MARK: - Daily Goal & Character Type
    var dailyGoalCount: Int {
        didSet { defaults.set(dailyGoalCount, forKey: Keys.dailyGoalCount) }
    }

    var useTraditionalCharacters: Bool {
        didSet { defaults.set(useTraditionalCharacters, forKey: Keys.useTraditionalCharacters) }
    }

    // MARK: - Home / Lock Screen Widget
    var widgetIntervalHours: Int {
        didSet { defaults.set(widgetIntervalHours, forKey: Keys.widgetIntervalHours) }
    }

    var widgetStartTime: Date {
        didSet { defaults.set(widgetStartTime.timeIntervalSince1970, forKey: Keys.widgetStartTime) }
    }

    var widgetEndTime: Date {
        didSet { defaults.set(widgetEndTime.timeIntervalSince1970, forKey: Keys.widgetEndTime) }
    }

    var charWidgetShowPinyin: Bool {
        didSet { defaults.set(charWidgetShowPinyin, forKey: Keys.charWidgetShowPinyin) }
    }

    var charWidgetShowMeaning: Bool {
        didSet { defaults.set(charWidgetShowMeaning, forKey: Keys.charWidgetShowMeaning) }
    }

    var sentenceWidgetShowPinyin: Bool {
        didSet { defaults.set(sentenceWidgetShowPinyin, forKey: Keys.sentenceWidgetShowPinyin) }
    }

    var sentenceWidgetShowMeaning: Bool {
        didSet { defaults.set(sentenceWidgetShowMeaning, forKey: Keys.sentenceWidgetShowMeaning) }
    }

    // MARK: - Daily Sentence & Sound
    var dailySentencesPerDay: Int {
        didSet { defaults.set(dailySentencesPerDay, forKey: Keys.dailySentencesPerDay) }
    }

    var soundEffectsEnabled: Bool {
        didSet { defaults.set(soundEffectsEnabled, forKey: Keys.soundEffectsEnabled) }
    }

    // MARK: - Notifications
    var notifyDailySentence: Bool {
        didSet { defaults.set(notifyDailySentence, forKey: Keys.notifyDailySentence) }
    }

    var notifyDailyStory: Bool {
        didSet { defaults.set(notifyDailyStory, forKey: Keys.notifyDailyStory) }
    }

    var notifyDailyPrompt: Bool {
        didSet { defaults.set(notifyDailyPrompt, forKey: Keys.notifyDailyPrompt) }
    }
    
    var chineseFont: ChineseFontStyle {
        didSet { defaults.set(chineseFont.rawValue, forKey: Keys.chineseFont) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let savedTheme = defaults.string(forKey: Keys.themeMode) ?? ThemeMode.dark.rawValue
        if savedTheme == "light" {
            self.themeMode = .classic
        } else {
            self.themeMode = ThemeMode(rawValue: savedTheme) ?? .dark
        }

        let savedFont = defaults.string(forKey: Keys.chineseFont) ?? ChineseFontStyle.serif.rawValue
        self.chineseFont = ChineseFontStyle(rawValue: savedFont) ?? .serif

        let savedLang = defaults.string(forKey: Keys.language) ?? AppLanguage.system.rawValue
        self.language = AppLanguage(rawValue: savedLang) ?? .system

        self.dailyGoalCount = defaults.object(forKey: Keys.dailyGoalCount) as? Int ?? 20
        self.useTraditionalCharacters = defaults.object(forKey: Keys.useTraditionalCharacters) as? Bool ?? false

        self.widgetIntervalHours = defaults.object(forKey: Keys.widgetIntervalHours) as? Int ?? 1

        if let startTS = defaults.object(forKey: Keys.widgetStartTime) as? TimeInterval {
            self.widgetStartTime = Date(timeIntervalSince1970: startTS)
        } else {
            self.widgetStartTime = Self.makeTime(hour: 5, minute: 0)
        }

        if let endTS = defaults.object(forKey: Keys.widgetEndTime) as? TimeInterval {
            self.widgetEndTime = Date(timeIntervalSince1970: endTS)
        } else {
            self.widgetEndTime = Self.makeTime(hour: 21, minute: 0)
        }

        self.charWidgetShowPinyin = defaults.object(forKey: Keys.charWidgetShowPinyin) as? Bool ?? true
        self.charWidgetShowMeaning = defaults.object(forKey: Keys.charWidgetShowMeaning) as? Bool ?? true
        self.sentenceWidgetShowPinyin = defaults.object(forKey: Keys.sentenceWidgetShowPinyin) as? Bool ?? true
        self.sentenceWidgetShowMeaning = defaults.object(forKey: Keys.sentenceWidgetShowMeaning) as? Bool ?? true

        self.dailySentencesPerDay = defaults.object(forKey: Keys.dailySentencesPerDay) as? Int ?? 2
        self.soundEffectsEnabled = defaults.object(forKey: Keys.soundEffectsEnabled) as? Bool ?? true

        self.notifyDailySentence = defaults.object(forKey: Keys.notifyDailySentence) as? Bool ?? true
        self.notifyDailyStory = defaults.object(forKey: Keys.notifyDailyStory) as? Bool ?? true
        self.notifyDailyPrompt = defaults.object(forKey: Keys.notifyDailyPrompt) as? Bool ?? true
    }

    private static func makeTime(hour: Int, minute: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
    }
}
