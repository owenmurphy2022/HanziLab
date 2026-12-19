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

    enum Learn {
        static let forYou: LocalizedStringKey = "learn.forYou"
        static let forYouPlaceholder: LocalizedStringKey = "learn.forYou.placeholder"
        static let review: LocalizedStringKey = "learn.kind.review"
        static let new: LocalizedStringKey = "learn.kind.new"
        static let progress: LocalizedStringKey = "learn.progress"
        static let cloze: LocalizedStringKey = "learn.cloze"
        static let preview: LocalizedStringKey = "learn.preview"
        static let partOfSpeechNoun: LocalizedStringKey = "learn.partOfSpeech.noun"
        static let partOfSpeechVerb: LocalizedStringKey = "learn.partOfSpeech.verb"
        static let partOfSpeechAdjective: LocalizedStringKey = "learn.partOfSpeech.adjective"
        static let partOfSpeechNounVerb: LocalizedStringKey = "learn.partOfSpeech.nounVerb"
        static let stillLearning: LocalizedStringKey = "learn.rating.still"
        static let stillLearningSubtitle: LocalizedStringKey = "learn.rating.still.subtitle"
        static let almostGotIt: LocalizedStringKey = "learn.rating.almost"
        static let almostGotItSubtitle: LocalizedStringKey = "learn.rating.almost.subtitle"
        static let learned: LocalizedStringKey = "learn.rating.learned"
        static let learnedSubtitle: LocalizedStringKey = "learn.rating.learned.subtitle"
        static let alreadyKnow: LocalizedStringKey = "learn.rating.known"
        static let alreadyKnowSubtitle: LocalizedStringKey = "learn.rating.known.subtitle"
        static let favorite: LocalizedStringKey = "learn.favorite"
        static let report: LocalizedStringKey = "learn.report"
        static let reportTitle: LocalizedStringKey = "learn.report.title"
        static let reportPlaceholder: LocalizedStringKey = "learn.report.placeholder"
        static let slowAudio: LocalizedStringKey = "learn.audio.slow"
        static let slowAudioRate: LocalizedStringKey = "learn.audio.rate"
        static let example: LocalizedStringKey = "learn.example"
        static let reveal: LocalizedStringKey = "learn.reveal"
        static let showAnswer: LocalizedStringKey = "learn.showAnswer"
        static let undo: LocalizedStringKey = "learn.undo"
        static let undoKnownMessage: LocalizedStringKey = "learn.undo.knownMessage"
        static let undoRatingMessage: LocalizedStringKey = "learn.undo.ratingMessage"
        static let finishedTitle: LocalizedStringKey = "learn.finished.title"
        static let finishedSubtitle: LocalizedStringKey = "learn.finished.subtitle"
        static let completed: LocalizedStringKey = "learn.finished.completed"
        static let reviewCompleted: LocalizedStringKey = "learn.finished.review"
        static let newCompleted: LocalizedStringKey = "learn.finished.new"
        static let knownCompleted: LocalizedStringKey = "learn.finished.known"
        static let startAgain: LocalizedStringKey = "learn.finished.startAgain"
        static let errorTitle: LocalizedStringKey = "learn.error.title"
        static let dismiss: LocalizedStringKey = "learn.dismiss"
    }

    enum DailyPrompt {
        static let title: LocalizedStringKey = "dailyPrompt.title"
        static let history: LocalizedStringKey = "dailyPrompt.history"
        static let members: LocalizedStringKey = "dailyPrompt.members"
        static let banner: LocalizedStringKey = "dailyPrompt.banner"
        static let viewCommunity: LocalizedStringKey = "dailyPrompt.viewCommunity"
        static let typeAnswer: LocalizedStringKey = "dailyPrompt.typeAnswer"
        static let playAudio: LocalizedStringKey = "dailyPrompt.playAudio"
        static let reactions: LocalizedStringKey = "dailyPrompt.reactions"
        static let comments: LocalizedStringKey = "dailyPrompt.comments"
        static let reaction: LocalizedStringKey = "dailyPrompt.reaction"
        static let noReactions: LocalizedStringKey = "dailyPrompt.noReactions"
        static let noComments: LocalizedStringKey = "dailyPrompt.noComments"
        static let addComment: LocalizedStringKey = "dailyPrompt.addComment"
        static let sendComment: LocalizedStringKey = "dailyPrompt.sendComment"
        static let postAnswer: LocalizedStringKey = "dailyPrompt.postAnswer"
        static let answerPlaceholder: LocalizedStringKey = "dailyPrompt.answerPlaceholder"
        static let postUnavailable: LocalizedStringKey = "dailyPrompt.postUnavailable"
        static let justNow: LocalizedStringKey = "dailyPrompt.justNow"
        static let moreOptions: LocalizedStringKey = "dailyPrompt.moreOptions"
        static let moreEmojis: LocalizedStringKey = "dailyPrompt.moreEmojis"
        static let dismiss: LocalizedStringKey = "dailyPrompt.dismiss"
        static let historyTitle: LocalizedStringKey = "dailyPrompt.history.title"
        static let historyMessage: LocalizedStringKey = "dailyPrompt.history.message"
        static let communityTitle: LocalizedStringKey = "dailyPrompt.community.title"
        static let communityMessage: LocalizedStringKey = "dailyPrompt.community.message"
        static let membersTitle: LocalizedStringKey = "dailyPrompt.members.title"
        static let membersMessage: LocalizedStringKey = "dailyPrompt.members.message"
        static let moreTitle: LocalizedStringKey = "dailyPrompt.more.title"
        static let moreMessage: LocalizedStringKey = "dailyPrompt.more.message"
    }
    
    enum Streak {
        static let title: LocalizedStringKey = "streak.title"
        static let heroUnit: LocalizedStringKey = "streak.hero.unit"
        static let heroDistanceHint: LocalizedStringKey = "streak.hero.distanceHint"
        static let heroMonthSummary: LocalizedStringKey = "streak.hero.monthSummary"
        static let statGoalDays: LocalizedStringKey = "streak.stat.goalDays"
        static let statLongest: LocalizedStringKey = "streak.stat.longest"
        static let statFreezes: LocalizedStringKey = "streak.stat.freezes"
        static let daysUnit: LocalizedStringKey = "streak.unit.days"
        static let ticketsUnit: LocalizedStringKey = "streak.unit.tickets"

        static let goalLabel: LocalizedStringKey = "streak.calendar.goal"
        static let legendNone: LocalizedStringKey = "streak.calendar.legend.none"
        static let legendFull: LocalizedStringKey = "streak.calendar.legend.full"
        static let todayTag: LocalizedStringKey = "streak.detail.today"
        static let durationLabel: LocalizedStringKey = "streak.detail.duration"
        static let readingLabel: LocalizedStringKey = "streak.detail.reading"
        static let readingDone: LocalizedStringKey = "streak.detail.reading.done"
        static let readingPending: LocalizedStringKey = "streak.detail.reading.pending"

        static let weeklyTitle: LocalizedStringKey = "streak.weekly.title"
        static let weeklyTargetHint: LocalizedStringKey = "streak.weekly.targetHint"
        static let milestonesTitle: LocalizedStringKey = "streak.milestones.title"
        static let milestonesSubtitle: LocalizedStringKey = "streak.milestones.subtitle"
        static let milestoneActive: LocalizedStringKey = "streak.milestones.active"

        static let adjustGoalTitle: LocalizedStringKey = "streak.shortcut.adjustGoal.title"
        static let adjustGoalSubtitle: LocalizedStringKey = "streak.shortcut.adjustGoal.subtitle"
    }
}
