//
//  LearnedView.swift
//  HanziLab
//

import SwiftUI

struct LearnedView: View {
    @State private var viewModel = VocabularyListViewModel(mode: .learned)

    var body: some View {
        VocabularyListView(
            title: L10n.Vocabulary.learnedTitle,
            viewModel: viewModel
        )
    }
}
