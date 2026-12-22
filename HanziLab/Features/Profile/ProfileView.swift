//
//  ProfileView.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/17.
//

import SwiftUI

struct ProfileView: View {
    @Environment(AppRouter.self) private var router
    @State private var showAppearanceSheet = false

    private let gridColumns = [
        GridItem(.flexible(), spacing: SpacingTokens.md),
        GridItem(.flexible(), spacing: SpacingTokens.md)
    ]

    var body: some View {
        NavigationStack(path: router.pathBinding(for: .me)) {
            ZStack {
                ColorTokens.bgCanvas.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: SpacingTokens.md) {
                        headerBar
                            .padding(.bottom, SpacingTokens.xxs)

                        profileCard

                        LazyVGrid(columns: gridColumns, spacing: SpacingTokens.md) {
                            StatMetricCard(
                                iconName: "flame.fill",
                                accentColor: ColorTokens.accentStreak,
                                value: "2",
                                label: L10n.Profile.statStreak
                            ) {
                                router.pathBinding(for: .me).wrappedValue.append(ProfileRoute.streakHistory)
                            }
                            StatMetricCard(
                                iconName: "clock.arrow.circlepath",
                                accentColor: ColorTokens.accentReview,
                                value: "92",
                                label: L10n.Profile.statReview
                            ) {
                                router.pathBinding(for: .me).wrappedValue.append(ProfileRoute.review)
                            }
                            StatMetricCard(
                                iconName: "graduationcap.fill",
                                accentColor: ColorTokens.accentLearned,
                                value: "67",
                                label: L10n.Profile.statLearned
                            ) {
                                router.pathBinding(for: .me).wrappedValue.append(ProfileRoute.learned)
                            }
                            StatMetricCard(
                                iconName: "bookmark.fill",
                                accentColor: ColorTokens.accentSaved,
                                value: "0",
                                label: L10n.Profile.statSaved
                            )
                        }

                        ActionFeatureCard(
                            accentColor: ColorTokens.accentReading,
                            title: L10n.Profile.readingTitle,
                            subtitle: L10n.Profile.readingSubtitle
                        ) {
                            Image(systemName: "book.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(ColorTokens.textOnAccent)
                        } action: {
                            router.pathBinding(for: .me).wrappedValue.append(ProfileRoute.reading)
                        }

                        ActionFeatureCard(
                            accentColor: ColorTokens.accentPreferences,
                            title: L10n.Profile.preferencesTitle,
                            subtitle: L10n.Profile.preferencesSubtitle
                        ) {
                            VStack(spacing: 2) {
                                Image(systemName: "triangle.fill")
                                    .font(.system(size: 9))
                                HStack(spacing: 2) {
                                    Image(systemName: "square.fill")
                                        .font(.system(size: 8))
                                    Image(systemName: "circle.fill")
                                        .font(.system(size: 8))
                                }
                            }
                            .foregroundStyle(ColorTokens.textOnAccent)
                        } action: {
                            showAppearanceSheet = true
                        }
                    }
                    .padding(.horizontal, SpacingTokens.md)
                    .padding(.top, SpacingTokens.xs)
                    .padding(.bottom, SpacingTokens.xl)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ProfileRoute.self) { route in
                switch route {
                case .reading:
                    ReadingView()
                        .toolbar(.hidden, for: .navigationBar)
                case .detail:
                    ProfileDetailView()
                        .toolbar(.hidden, for: .navigationBar)
                case .streakHistory:
                    StreakHistoryView {
                        router.pathBinding(for: .me).wrappedValue.append(ProfileRoute.settings)
                    }
                case .review:
                    ReviewView()
                        .toolbar(.hidden, for: .navigationBar)
                case .learned:
                    LearnedView()
                        .toolbar(.hidden, for: .navigationBar)
                case .settings:
                    SettingsView()
                }
            }
            .sheet(isPresented: $showAppearanceSheet) {
                ProfileSettingsSheet()
            }
        }
    }

    // MARK: - Header
    private var headerBar: some View {
        ZStack {
            Text(L10n.Profile.title)
                .font(TypographyTokens.pageTitle)
                .foregroundStyle(ColorTokens.textPrimary)

            HStack {
                Button {
                    showAppearanceSheet = true
                } label: {
                    Image(systemName: "paintpalette.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(ColorTokens.textPrimary)
                        .frame(width: 36, height: 36)
                }

                Spacer()

                HStack(spacing: SpacingTokens.sm) {
                    Button {
                        // 后续接入分享功能
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(ColorTokens.textPrimary)
                            .frame(width: 36, height: 36)
                    }

                    Button {
                        router.pathBinding(for: .me).wrappedValue.append(ProfileRoute.settings)
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(ColorTokens.textPrimary)
                            .frame(width: 36, height: 36)
                    }
                }
            }
        }
    }

    // MARK: - Profile Identity Card
    private var profileCard: some View {
        Button {
            router.pathBinding(for: .me).wrappedValue.append(ProfileRoute.detail)
        } label: {
            HStack(spacing: SpacingTokens.md) {
                ZStack {
                    Circle()
                        .fill(ColorTokens.accentStreak.opacity(0.25))
                    Image(systemName: "person.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(ColorTokens.textPrimary)
                }
                .frame(width: 48, height: 48)
                .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text("owenmurphy2022")
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textPrimary)
                    Text("@owenmurphy2022")
                        .font(TypographyTokens.body)
                        .foregroundStyle(ColorTokens.textSecondary)
                }

                Spacer()

                Image(systemName: "pencil")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .frame(width: 36, height: 36)
            }
            .padding(.horizontal, SpacingTokens.md)
            .padding(.vertical, SpacingTokens.sm + 2)
            .background(ColorTokens.surfaceCard)
            .overlay(
                Capsule()
                    .stroke(ColorTokens.borderSubtle, lineWidth: 1)
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(L10n.ProfileDetail.openProfile))
    }
}

// MARK: - Reusable Stat Card (2x2 Grid)
private struct StatMetricCard: View {
    let iconName: String
    let accentColor: Color
    let value: String
    let label: LocalizedStringKey
    var action: (() -> Void)? = nil

    var body: some View {
        Button {
            action?()
        } label: {
            VStack(spacing: SpacingTokens.sm) {
                HStack {
                    Spacer()
                    Text(L10n.Profile.seeAll)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textTertiary)
                }

                RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                    .fill(accentColor)
                    .frame(width: 52, height: 52)
                    .overlay(
                        Image(systemName: iconName)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(ColorTokens.textOnAccent)
                    )
                    .padding(.top, SpacingTokens.xs)

                Text(value)
                    .font(TypographyTokens.statDisplay)
                    .foregroundStyle(ColorTokens.textPrimary)
                    .padding(.top, SpacingTokens.xxs)

                Text(label)
                    .font(TypographyTokens.body)
                    .foregroundStyle(ColorTokens.textSecondary)
                    .padding(.bottom, SpacingTokens.xs)
            }
            .padding(.horizontal, SpacingTokens.md)
            .padding(.vertical, SpacingTokens.sm)
            .frame(maxWidth: .infinity)
            .background(ColorTokens.surfaceCard)
            .overlay(
                RoundedRectangle(cornerRadius: RadiusTokens.card)
                    .stroke(ColorTokens.borderSubtle, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
        }
        .buttonStyle(.plain)
        .disabled(action == nil)
    }
}

// MARK: - Reusable Action Feature Card
private struct ActionFeatureCard<IconContent: View>: View {
    let accentColor: Color
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    @ViewBuilder let icon: () -> IconContent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SpacingTokens.md) {
                RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                    .fill(accentColor)
                    .frame(width: 48, height: 48)
                    .overlay(icon())

                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text(title)
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textPrimary)
                    Text(subtitle)
                        .font(TypographyTokens.body)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: SpacingTokens.xs)

                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ColorTokens.textPrimary)
            }
            .padding(SpacingTokens.md)
            .background(ColorTokens.surfaceCard)
            .overlay(
                RoundedRectangle(cornerRadius: RadiusTokens.card)
                    .stroke(ColorTokens.borderSubtle, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
private struct ProfileViewPreviewHost: View {
    @State private var env = AppEnvironment()

    var body: some View {
        ProfileView()
            .environment(env)
            .environment(env.preferences)
            .preferredColorScheme(env.preferences.themeMode.colorScheme)
            .environment(\.locale, env.preferences.language.locale ?? .autoupdatingCurrent)
    }
}

#Preview {
    ProfileViewPreviewHost()
}
