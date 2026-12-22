//
//  MainTabView.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import SwiftUI

// App/MainTabView.swift
struct MainTabView: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router

        VStack(spacing: 0) {
            TabView(selection: $router.selectedTab) {
                HomeView()
                    .tag(AppTab.home)
                    .toolbar(.hidden, for: .tabBar)

                LearnView()
                    .tag(AppTab.learn)
                    .toolbar(.hidden, for: .tabBar)

                ReadingView()
                    .tag(AppTab.reading)
                    .toolbar(.hidden, for: .tabBar)

                ProfileView()
                    .tag(AppTab.me)
                    .toolbar(.hidden, for: .tabBar)
            }

            TabBarChrome(selectedTab: router.selectedTab) { tab in
                withAnimation(.easeInOut(duration: 0.16)) {
                    router.select(tab)
                }
            }
        }
    }
}

private struct TabBarChrome: View {
    let selectedTab: AppTab
    let onSelect: (AppTab) -> Void

    var body: some View {
        HStack(spacing: SpacingTokens.xs) {
            ForEach(AppTab.allCases) { tab in
                let isSelected = tab == selectedTab

                Button {
                    onSelect(tab)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: isSelected ? tab.selectedSystemImage : tab.systemImage)
                            .font(.system(size: 18, weight: isSelected ? .semibold : .medium))
                            .frame(width: 56, height: 32)
                            .background(
                                Capsule()
                                    .fill(isSelected ? ColorTokens.surfaceTabActive : Color.clear)
                            )

                        Text(tab.titleKey)
                            .font(TypographyTokens.caption)
                    }
                    .foregroundStyle(isSelected ? ColorTokens.accentSaved : ColorTokens.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, SpacingTokens.xs)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(tab.accessibilityIdentifier)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, SpacingTokens.sm)
        .padding(.top, SpacingTokens.xs)
        .background(
            ColorTokens.surfaceTabBar
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Divider()
                .overlay(ColorTokens.borderSubtle)
        }
    }
}
