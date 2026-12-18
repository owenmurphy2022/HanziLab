//
//  ReviewView.swift
//  HanziLab
//
//  Created by Owen Li Murphy on 2026/12/18.
//

import SwiftUI

struct ReviewView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                ColorTokens.bgCanvas.ignoresSafeArea()
                Text(L10n.Tab.review)
                    .font(TypographyTokens.sectionTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
