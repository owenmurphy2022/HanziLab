//
//  ReviewView.swift
//  HanziLab
//

import SwiftUI

struct ReviewView: View {
    @State private var viewModel = VocabularyListViewModel(mode: .review)

    var body: some View {
        VocabularyListView(
            title: L10n.Vocabulary.reviewTitle,
            viewModel: viewModel
        )
    }
}
