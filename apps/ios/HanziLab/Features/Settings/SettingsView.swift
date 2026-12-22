//
//  SettingsView.swift.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/17.
//

import SwiftUI

struct SettingsView: View {
    @Environment(AppPreferences.self) private var preferences
    @Environment(\.dismiss) private var dismiss

    @State private var showCopiedHint = false
    @State private var editingStartTime = false
    @State private var editingEndTime = false

    private let intervalOptions = [1, 2, 3, 4, 6, 12]
    private let sentenceOptions = [1, 2, 3, 4, 5]

    var body: some View {
        @Bindable var preferences = preferences

        ZStack {
            ColorTokens.bgCanvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: SpacingTokens.xl) {
                    // 1. Daily Goal
                    settingsSection(title: L10n.Settings.dailyGoalSection) {
                        SettingsCard {
                            VStack(spacing: SpacingTokens.lg) {
                                HStack {
                                    Text(L10n.Settings.charactersPerDay)
                                        .font(TypographyTokens.body)
                                        .foregroundStyle(ColorTokens.textSecondary)
                                    Spacer()
                                    Text("\(preferences.dailyGoalCount)")
                                        .font(TypographyTokens.cardTitle)
                                        .foregroundStyle(ColorTokens.accentSaved)
                                }

                                DottedGoalSlider(
                                    value: $preferences.dailyGoalCount,
                                    range: 5...30,
                                    step: 1,
                                    accentColor: ColorTokens.accentSaved
                                )
                            }
                            .padding(SpacingTokens.md)
                        }
                    }

                    // 2. Character Type
                    settingsSection(title: L10n.Settings.characterTypeSection) {
                        SettingsCard {
                            SettingsToggleRow(
                                iconName: "character.book.closed",
                                iconColor: ColorTokens.accentSaved,
                                title: L10n.Settings.traditionalCharacters,
                                subtitle: nil,
                                isOn: $preferences.useTraditionalCharacters
                            )
                        }
                    }

                    // 3. Home / Lock Screen Widget
                    settingsSection(title: L10n.Settings.widgetSection) {
                        SettingsCard {
                            VStack(spacing: 0) {
                                // Change character every
                                HStack {
                                    Text(L10n.Settings.changeEvery)
                                        .font(TypographyTokens.body)
                                        .foregroundStyle(ColorTokens.textSecondary)
                                    Spacer()
                                    Menu {
                                        ForEach(intervalOptions, id: \.self) { hour in
                                            Button(intervalLabel(hour)) {
                                                preferences.widgetIntervalHours = hour
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 6) {
                                            Text(intervalLabel(preferences.widgetIntervalHours))
                                                .font(TypographyTokens.body.weight(.semibold))
                                            Image(systemName: "chevron.down")
                                                .font(.system(size: 12, weight: .semibold))
                                        }
                                        .foregroundStyle(ColorTokens.accentSaved)
                                    }
                                }
                                .padding(.horizontal, SpacingTokens.md)
                                .padding(.vertical, SpacingTokens.md)

                                // Start Time
                                Button {
                                    editingStartTime = true
                                } label: {
                                    HStack {
                                        Text(L10n.Settings.startTime)
                                            .font(TypographyTokens.body)
                                            .foregroundStyle(ColorTokens.textSecondary)
                                        Spacer()
                                        HStack(spacing: 6) {
                                            Text(preferences.widgetStartTime, style: .time)
                                                .font(TypographyTokens.body.weight(.semibold))
                                            Image(systemName: "clock")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundStyle(ColorTokens.textPrimary)
                                        }
                                        .foregroundStyle(ColorTokens.accentSaved)
                                    }
                                    .padding(.horizontal, SpacingTokens.md)
                                    .padding(.vertical, SpacingTokens.sm + 2)
                                }
                                .buttonStyle(.plain)

                                // End Time
                                Button {
                                    editingEndTime = true
                                } label: {
                                    HStack {
                                        Text(L10n.Settings.endTime)
                                            .font(TypographyTokens.body)
                                            .foregroundStyle(ColorTokens.textSecondary)
                                        Spacer()
                                        HStack(spacing: 6) {
                                            Text(preferences.widgetEndTime, style: .time)
                                                .font(TypographyTokens.body.weight(.semibold))
                                            Image(systemName: "clock")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundStyle(ColorTokens.textPrimary)
                                        }
                                        .foregroundStyle(ColorTokens.accentSaved)
                                    }
                                    .padding(.horizontal, SpacingTokens.md)
                                    .padding(.vertical, SpacingTokens.sm + 2)
                                }
                                .buttonStyle(.plain)

                                // Character Widget
                                Text(L10n.Settings.characterWidget)
                                    .font(TypographyTokens.body.weight(.bold))
                                    .foregroundStyle(ColorTokens.textPrimary)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(.top, SpacingTokens.sm)
                                    .padding(.bottom, SpacingTokens.xs)

                                SettingsToggleRow(
                                    iconName: nil,
                                    iconColor: nil,
                                    title: L10n.Settings.showPinyin,
                                    subtitle: nil,
                                    isOn: $preferences.charWidgetShowPinyin
                                )
                                SettingsToggleRow(
                                    iconName: nil,
                                    iconColor: nil,
                                    title: L10n.Settings.showMeaning,
                                    subtitle: nil,
                                    isOn: $preferences.charWidgetShowMeaning
                                )

                                // Sentence Widget
                                Text(L10n.Settings.sentenceWidget)
                                    .font(TypographyTokens.body.weight(.bold))
                                    .foregroundStyle(ColorTokens.textPrimary)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(.top, SpacingTokens.sm)
                                    .padding(.bottom, SpacingTokens.xs)

                                SettingsToggleRow(
                                    iconName: nil,
                                    iconColor: nil,
                                    title: L10n.Settings.showPinyin,
                                    subtitle: nil,
                                    isOn: $preferences.sentenceWidgetShowPinyin
                                )
                                SettingsToggleRow(
                                    iconName: nil,
                                    iconColor: nil,
                                    title: L10n.Settings.showMeaning,
                                    subtitle: nil,
                                    isOn: $preferences.sentenceWidgetShowMeaning
                                )
                                .padding(.bottom, SpacingTokens.xs)
                            }
                        }
                    }

                    // 4. Daily Sentence
                    settingsSection(title: L10n.Settings.dailySentenceSection) {
                        SettingsCard {
                            VStack(alignment: .leading, spacing: SpacingTokens.md) {
                                HStack {
                                    Text(L10n.Settings.sentencesPerDay)
                                        .font(TypographyTokens.body)
                                        .foregroundStyle(ColorTokens.textSecondary)
                                    Spacer()
                                    Menu {
                                        ForEach(sentenceOptions, id: \.self) { count in
                                            Button("\(count)") {
                                                preferences.dailySentencesPerDay = count
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 4) {
                                            Text("\(preferences.dailySentencesPerDay)")
                                                .font(TypographyTokens.body.weight(.semibold))
                                            Image(systemName: "chevron.down")
                                                .font(.system(size: 12, weight: .semibold))
                                        }
                                        .foregroundStyle(ColorTokens.accentSaved)
                                    }
                                }

                                Text(L10n.Settings.deliveredHint)
                                    .font(TypographyTokens.caption)
                                    .foregroundStyle(ColorTokens.textSecondary)
                            }
                            .padding(SpacingTokens.md)
                        }
                    }

                    // 5. Sound
                    settingsSection(title: L10n.Settings.soundSection) {
                        SettingsCard {
                            SettingsToggleRow(
                                iconName: "speaker.wave.2.fill",
                                iconColor: ColorTokens.accentSaved,
                                title: L10n.Settings.soundEffects,
                                subtitle: nil,
                                isOn: $preferences.soundEffectsEnabled
                            )
                        }
                    }

                    // 6. Notifications
                    settingsSection(title: L10n.Settings.notificationsSection) {
                        VStack(spacing: SpacingTokens.sm) {
                            SettingsCard {
                                SettingsToggleRow(
                                    iconName: "book.fill",
                                    iconColor: ColorTokens.accentSaved,
                                    title: L10n.Settings.dailySentence,
                                    subtitle: nil,
                                    isOn: $preferences.notifyDailySentence
                                )
                            }

                            SettingsCard {
                                SettingsToggleRow(
                                    iconName: "magazine.fill",
                                    iconColor: ColorTokens.accentSaved,
                                    title: L10n.Settings.dailyStory,
                                    subtitle: nil,
                                    isOn: $preferences.notifyDailyStory
                                )
                            }

                            SettingsCard {
                                SettingsToggleRow(
                                    iconName: "person.2.fill",
                                    iconColor: ColorTokens.accentSaved,
                                    title: L10n.Settings.dailyPrompt,
                                    subtitle: L10n.Settings.dailyPromptSubtitle,
                                    isOn: $preferences.notifyDailyPrompt
                                )
                            }
                        }
                    }

                    // 7. Feedback
                    settingsSection(title: L10n.Settings.feedbackSection) {
                        SettingsCard {
                            VStack(spacing: 0) {
                                SettingsLinkRow(
                                    title: L10n.Settings.giveFeedback,
                                    trailingIcon: "chevron.right"
                                ) {
                                    // 后续接入反馈页面
                                }

                                rowDivider

                                SettingsLinkRow(
                                    title: L10n.Settings.contactSupport,
                                    trailingIcon: "doc.on.doc"
                                ) {
                                    UIPasteboard.general.string = "support@hanzilab.app"
                                    showCopiedHint = true
                                }

                                rowDivider

                                SettingsLinkRow(
                                    title: L10n.Settings.followInstagram,
                                    trailingIcon: "arrow.up.right.square"
                                ) {
                                    // 后续接入外部链接
                                }
                            }
                        }
                    }

                    // 8. Legal
                    settingsSection(title: L10n.Settings.legalSection) {
                        SettingsCard {
                            VStack(spacing: 0) {
                                SettingsLinkRow(
                                    title: L10n.Settings.termsOfUse,
                                    trailingIcon: "arrow.up.right.square"
                                ) {
                                    // 后续接入条款链接
                                }

                                rowDivider

                                SettingsLinkRow(
                                    title: L10n.Settings.privacyPolicy,
                                    trailingIcon: "arrow.up.right.square"
                                ) {
                                    // 后续接入隐私政策链接
                                }
                            }
                        }
                    }

                    // 9. Account Actions
                    VStack(spacing: SpacingTokens.lg) {
                        Button {
                            // 后续接入登出逻辑
                        } label: {
                            HStack(spacing: SpacingTokens.xs) {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .font(.system(size: 16, weight: .semibold))
                                Text(L10n.Settings.logOut)
                                    .font(TypographyTokens.cardTitle)
                            }
                            .foregroundStyle(ColorTokens.accentSaved)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, SpacingTokens.md)
                            .background(ColorTokens.bgCanvas)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(ColorTokens.accentSaved.opacity(0.65), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .buttonStyle(.plain)

                        Button {
                            // 后续接入注销确认弹窗
                        } label: {
                            Text(L10n.Settings.deleteAccount)
                                .font(TypographyTokens.body.weight(.semibold))
                                .foregroundStyle(ColorTokens.accentSaved)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, SpacingTokens.xs)
                    .padding(.bottom, SpacingTokens.xxl)
                }
                .padding(.horizontal, SpacingTokens.md)
                .padding(.top, SpacingTokens.md)
            }
        }
        .navigationTitle(L10n.Settings.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(ColorTokens.bgCanvas, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(ColorTokens.textPrimary)
                }
            }
        }
        .sheet(isPresented: $editingStartTime) {
            TimePickerSheet(title: L10n.Settings.startTime, selection: $preferences.widgetStartTime)
        }
        .sheet(isPresented: $editingEndTime) {
            TimePickerSheet(title: L10n.Settings.endTime, selection: $preferences.widgetEndTime)
        }
        .alert("Copied", isPresented: $showCopiedHint) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("support@hanzilab.app")
        }
    }

    // MARK: - Helpers
    private func settingsSection<Content: View>(
        title: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            Text(title)
                .font(TypographyTokens.sectionTitle)
                .foregroundStyle(ColorTokens.textPrimary)
                .padding(.leading, 2)
            content()
        }
    }

    private var rowDivider: some View {
        Divider()
            .background(ColorTokens.borderSubtle)
            .padding(.horizontal, SpacingTokens.md)
    }

    private func intervalLabel(_ hour: Int) -> String {
        if preferences.language == .simplifiedChinese {
            return "\(hour) 小时"
        }
        return hour == 1 ? "1 hour" : "\(hour) hours"
    }
}

// MARK: - Reusable Components

private struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ColorTokens.surfaceCard)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(ColorTokens.borderSubtle.opacity(0.65), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct SettingsToggleRow: View {
    let iconName: String?
    let iconColor: Color?
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey?
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: SpacingTokens.md) {
            if let iconName, let iconColor {
                Image(systemName: iconName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(iconColor)
                    .frame(width: 24)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(TypographyTokens.body)
                    .foregroundStyle(ColorTokens.textSecondary)

                if let subtitle {
                    Text(subtitle)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textPrimary)
                }
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(ColorTokens.accentSaved)
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.vertical, SpacingTokens.sm + 2)
    }
}

private struct SettingsLinkRow: View {
    let title: LocalizedStringKey
    let trailingIcon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(TypographyTokens.body.weight(.medium))
                    .foregroundStyle(ColorTokens.textPrimary)
                Spacer()
                Image(systemName: trailingIcon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(ColorTokens.textPrimary)
            }
            .padding(.horizontal, SpacingTokens.md)
            .padding(.vertical, SpacingTokens.md + 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct DottedGoalSlider: View {
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int
    let accentColor: Color

    var body: some View {
        GeometryReader { geo in
            let totalWidth = geo.size.width
            let thumbSize: CGFloat = 22
            let span = CGFloat(range.upperBound - range.lowerBound)
            let progress = CGFloat(value - range.lowerBound) / max(span, 1)
            let thumbX = progress * max(totalWidth - thumbSize, 1)

            ZStack(alignment: .leading) {
                // 未填充轨道 + 圆点刻度
                Capsule()
                    .fill(accentColor.opacity(0.28))
                    .frame(height: 6)

                HStack(spacing: 0) {
                    ForEach(0..<18, id: \.self) { _ in
                        Circle()
                            .fill(accentColor.opacity(0.45))
                            .frame(width: 2.5, height: 2.5)
                        Spacer(minLength: 0)
                    }
                }
                .padding(.horizontal, 6)

                // 已填充轨道
                Capsule()
                    .fill(accentColor)
                    .frame(width: max(thumbX + thumbSize / 2, 6), height: 6)

                // 拖拽圆点
                Circle()
                    .fill(accentColor)
                    .frame(width: thumbSize, height: thumbSize)
                    .offset(x: thumbX)
            }
            .frame(height: thumbSize)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let clamped = min(max(gesture.location.x - thumbSize / 2, 0), totalWidth - thumbSize)
                        let ratio = clamped / max(totalWidth - thumbSize, 1)
                        let raw = CGFloat(range.lowerBound) + ratio * span
                        let stepped = Int((raw / CGFloat(step)).rounded()) * step
                        value = min(max(stepped, range.lowerBound), range.upperBound)
                    }
            )
        }
        .frame(height: 24)
    }
}

private struct TimePickerSheet: View {
    let title: LocalizedStringKey
    @Binding var selection: Date
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            DatePicker(title, selection: $selection, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .padding()
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(L10n.Settings.done) {
                            dismiss()
                        }
                    }
                }
        }
        .presentationDetents([.height(300)])
    }
}

// MARK: - Preview
private struct SettingsViewPreviewHost: View {
    @State private var env = AppEnvironment()

    var body: some View {
        NavigationStack {
            SettingsView()
                .environment(env)
                .environment(env.preferences)
                .preferredColorScheme(env.preferences.themeMode.colorScheme)
                .environment(\.locale, env.preferences.language.locale ?? .autoupdatingCurrent)
        }
    }
}

#Preview {
    SettingsViewPreviewHost()
}
