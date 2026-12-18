//
//  Untitled.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

// Features/Home/HomeView.swift
import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                ColorTokens.bgCanvas.ignoresSafeArea()
                Text(L10n.Tab.home)
                    .font(TypographyTokens.sectionTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
