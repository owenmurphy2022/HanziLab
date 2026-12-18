import SwiftUI

enum L10n {
    enum Settings {
        static let title: LocalizedStringKey = "settings.title"
        static let themeTitle: LocalizedStringKey = "settings.theme.title"
        static let languageTitle: LocalizedStringKey = "settings.language.title"
        static let done: LocalizedStringKey = "settings.done"

        static let dailyGoalSection: LocalizedStringKey = "settings.dailyGoal.section"
        static let charactersPerDay: LocalizedStringKey = "settings.dailyGoal.charactersPerDay"

        static let characterTypeSection: LocalizedStringKey = "settings.characterType.section"
        static let traditionalCharacters: LocalizedStringKey = "settings.characterType.traditional"

        static let widgetSection: LocalizedStringKey = "settings.widget.section"
        static let changeEvery: LocalizedStringKey = "settings.widget.changeEvery"
        static let startTime: LocalizedStringKey = "settings.widget.startTime"
        static let endTime: LocalizedStringKey = "settings.widget.endTime"
        static let characterWidget: LocalizedStringKey = "settings.widget.characterWidget"
        static let sentenceWidget: LocalizedStringKey = "settings.widget.sentenceWidget"
        static let showPinyin: LocalizedStringKey = "settings.widget.showPinyin"
        static let showMeaning: LocalizedStringKey = "settings.widget.showMeaning"

        static let dailySentenceSection: LocalizedStringKey = "settings.dailySentence.section"
        static let sentencesPerDay: LocalizedStringKey = "settings.dailySentence.perDay"
        static let deliveredHint: LocalizedStringKey = "settings.dailySentence.hint"

        static let soundSection: LocalizedStringKey = "settings.sound.section"
        static let soundEffects: LocalizedStringKey = "settings.sound.effects"

        static let notificationsSection: LocalizedStringKey = "settings.notifications.section"
        static let dailySentence: LocalizedStringKey = "settings.notifications.dailySentence"
        static let dailyStory: LocalizedStringKey = "settings.notifications.dailyStory"
        static let dailyPrompt: LocalizedStringKey = "settings.notifications.dailyPrompt"
        static let dailyPromptSubtitle: LocalizedStringKey = "settings.notifications.dailyPromptSubtitle"

        static let feedbackSection: LocalizedStringKey = "settings.feedback.section"
        static let giveFeedback: LocalizedStringKey = "settings.feedback.giveFeedback"
        static let contactSupport: LocalizedStringKey = "settings.feedback.contactSupport"
        static let followInstagram: LocalizedStringKey = "settings.feedback.followInstagram"

        static let legalSection: LocalizedStringKey = "settings.legal.section"
        static let termsOfUse: LocalizedStringKey = "settings.legal.termsOfUse"
        static let privacyPolicy: LocalizedStringKey = "settings.legal.privacyPolicy"

        static let logOut: LocalizedStringKey = "settings.account.logOut"
        static let deleteAccount: LocalizedStringKey = "settings.account.deleteAccount"
    }

    enum Profile {
        static let title: LocalizedStringKey = "profile.title"
        static let seeAll: LocalizedStringKey = "profile.seeAll"
        static let statStreak: LocalizedStringKey = "profile.stat.streak"
        static let statReview: LocalizedStringKey = "profile.stat.review"
        static let statLearned: LocalizedStringKey = "profile.stat.learned"
        static let statSaved: LocalizedStringKey = "profile.stat.saved"
        static let readingTitle: LocalizedStringKey = "profile.reading.title"
        static let readingSubtitle: LocalizedStringKey = "profile.reading.subtitle"
        static let preferencesTitle: LocalizedStringKey = "profile.preferences.title"
        static let preferencesSubtitle: LocalizedStringKey = "profile.preferences.subtitle"
    }
    
    enum Appearance {
        static let themeHeading: LocalizedStringKey = "appearance.theme.heading"
        static let chineseFontHeading: LocalizedStringKey = "appearance.font.heading"
        static let previewChar: LocalizedStringKey = "appearance.preview.char"
        static let previewPinyin: LocalizedStringKey = "appearance.preview.pinyin"
        static let previewMeaning: LocalizedStringKey = "appearance.preview.meaning"
        static let fontSample: LocalizedStringKey = "appearance.font.sample"
    }
    
    enum Tab {
        static let home: LocalizedStringKey = "tab.home"
        static let learn: LocalizedStringKey = "tab.learn"
        static let review: LocalizedStringKey = "tab.review"
        static let me: LocalizedStringKey = "tab.me"
    }
}
