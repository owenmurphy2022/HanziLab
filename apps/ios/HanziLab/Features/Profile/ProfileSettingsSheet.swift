//
//  ProfileSettingsSheet.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/17.
//

import SwiftUI

struct ProfileSettingsSheet: View {
    @Environment(AppPreferences.self) private var preferences

    private let themeColumns = [
        GridItem(.flexible(), spacing: SpacingTokens.sm),
        GridItem(.flexible(), spacing: SpacingTokens.sm)
    ]

    private let fontColumns = [
        GridItem(.flexible(), spacing: SpacingTokens.sm),
        GridItem(.flexible(), spacing: SpacingTokens.sm),
        GridItem(.flexible(), spacing: SpacingTokens.sm)
    ]

    var body: some View {
        VStack(spacing: SpacingTokens.xl) {
            // 1. 顶部实时预览卡片
            previewCard
                .padding(.top, SpacingTokens.lg)

            // 2. Theme（仅 Classic 与 Dark）
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                Text(L10n.Appearance.themeHeading)
                    .font(TypographyTokens.cardTitle.weight(.bold))
                    .foregroundStyle(ColorTokens.textPrimary)

                LazyVGrid(columns: themeColumns, spacing: SpacingTokens.sm) {
                    ForEach(ThemeMode.allCases) { mode in
                        ThemeOptionButton(
                            mode: mode,
                            isSelected: preferences.themeMode == mode
                        ) {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                preferences.themeMode = mode
                            }
                        }
                    }
                }
            }

            // 3. Chinese Font（Default / Kai / Serif）
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                Text(L10n.Appearance.chineseFontHeading)
                    .font(TypographyTokens.cardTitle.weight(.bold))
                    .foregroundStyle(ColorTokens.textPrimary)

                LazyVGrid(columns: fontColumns, spacing: SpacingTokens.sm) {
                    ForEach(ChineseFontStyle.allCases) { style in
                        FontOptionButton(
                            style: style,
                            isSelected: preferences.chineseFont == style
                        ) {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                preferences.chineseFont = style
                            }
                        }
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.bottom, SpacingTokens.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ColorTokens.bgCanvas.ignoresSafeArea())
        .presentationDetents([.height(470)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(28)
        .presentationBackground(ColorTokens.bgCanvas)
    }

    // MARK: - Live Preview Card
    private var previewCard: some View {
        VStack(spacing: SpacingTokens.xxs + 2) {
            Text(L10n.Appearance.previewChar)
                .font(preferences.chineseFont.font(size: 56, weight: .medium))
                .foregroundStyle(ColorTokens.textPrimary)

            Text(L10n.Appearance.previewPinyin)
                .font(TypographyTokens.cardTitle.weight(.semibold))
                .foregroundStyle(ColorTokens.accentSaved)

            Text(L10n.Appearance.previewMeaning)
                .font(TypographyTokens.body)
                .foregroundStyle(ColorTokens.textSecondary)
        }
        .frame(width: 190, height: 190)
        .background(ColorTokens.surfaceCard)
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
    }
}

// MARK: - Theme Option Button
private struct ThemeOptionButton: View {
    let mode: ThemeMode
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SpacingTokens.xs) {
                Circle()
                    .fill(isSelected ? ColorTokens.textOnAccent : mode.swatchColor)
                    .frame(width: 14, height: 14)

                Text(mode.titleKey)
                    .font(TypographyTokens.body.weight(.semibold))
                    .foregroundStyle(isSelected ? ColorTokens.textOnAccent : ColorTokens.themePillText)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(isSelected ? ColorTokens.accentSaved : ColorTokens.themePillSurface)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? Color.clear : ColorTokens.borderSubtle.opacity(0.6),
                        lineWidth: 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Chinese Font Option Button
private struct FontOptionButton: View {
    let style: ChineseFontStyle
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: SpacingTokens.xxs + 2) {
                Text(L10n.Appearance.fontSample)
                    .font(style.font(size: 20, weight: .medium))
                    .foregroundStyle(isSelected ? ColorTokens.textOnAccent : ColorTokens.textPrimary)

                Text(style.titleKey)
                    .font(TypographyTokens.caption.weight(.medium))
                    .foregroundStyle(isSelected ? ColorTokens.textOnAccent.opacity(0.95) : ColorTokens.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 76)
            .background(isSelected ? ColorTokens.accentSaved : ColorTokens.surfaceCard)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? Color.clear : ColorTokens.borderSubtle,
                        lineWidth: 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
private struct ProfileSettingsSheetPreviewHost: View {
    @State private var env = AppEnvironment()

    var body: some View {
        ProfileSettingsSheet()
            .environment(env)
            .environment(env.preferences)
            .preferredColorScheme(env.preferences.themeMode.colorScheme)
            .environment(\.locale, env.preferences.language.locale ?? .autoupdatingCurrent)
    }
}

#Preview {
    ProfileSettingsSheetPreviewHost()
}
