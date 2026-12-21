//
//  VocabularyListView.swift
//  HanziLab
//

import SwiftUI

struct VocabularyListView: View {
    let title: LocalizedStringKey
    @State var viewModel: VocabularyListViewModel
    @Environment(AppPreferences.self) private var preferences
    @Environment(\.dismiss) private var dismiss
    @State private var speechPlayer = LearnSpeechPlayer()

    var body: some View {
        ZStack(alignment: .bottom) {
            ColorTokens.bgCanvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: SpacingTokens.md) {
                    searchAndToggles
                    filterPicker

                    if viewModel.filteredEntries.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: SpacingTokens.sm) {
                            ForEach(viewModel.filteredEntries) { entry in
                                VocabularyCard(
                                    entry: entry,
                                    chineseFont: preferences.chineseFont,
                                    useTraditionalCharacters: preferences.useTraditionalCharacters,
                                    showPinyin: viewModel.showPinyin,
                                    showEnglish: viewModel.showEnglish,
                                    onSpeak: {
                                        speechPlayer.speak(
                                            entry.text(useTraditional: preferences.useTraditionalCharacters),
                                            slowly: false,
                                            useTraditional: preferences.useTraditionalCharacters
                                        )
                                    },
                                    onRemove: {
                                        withAnimation(.easeInOut(duration: 0.22)) {
                                            viewModel.remove(entry)
                                        }
                                    }
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, SpacingTokens.md)
                .padding(.top, SpacingTokens.sm)
                .padding(.bottom, viewModel.undoItem == nil ? SpacingTokens.xl : SpacingTokens.xxl * 2)
            }

            if let undoItem = viewModel.undoItem {
                VocabularyUndoToast(
                    removedText: undoItem.entry.text(useTraditional: preferences.useTraditionalCharacters),
                    undo: viewModel.undoRemove
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .padding(.bottom, SpacingTokens.md)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(ColorTokens.bgCanvas, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(ColorTokens.textPrimary)
                }
            }
        }
    }

    private var searchAndToggles: some View {
        VStack(spacing: SpacingTokens.sm) {
            HStack(spacing: SpacingTokens.xs) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(ColorTokens.textTertiary)
                TextField(text: $viewModel.searchText) {
                    Text(L10n.Vocabulary.searchPlaceholder)
                }
                .textInputAutocapitalization(.never)
                .foregroundStyle(ColorTokens.textPrimary)

                Menu {
                    Picker(L10n.Vocabulary.sortTitle, selection: $viewModel.sort) {
                        ForEach(VocabularySort.allCases) { option in
                            Text(option.titleKey).tag(option)
                        }
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(width: 36, height: 36)
                        .background(ColorTokens.surfaceInset, in: Circle())
                }
            }
            .padding(.horizontal, SpacingTokens.sm)
            .padding(.vertical, SpacingTokens.xs)
            .background(ColorTokens.surfaceCard, in: RoundedRectangle(cornerRadius: RadiusTokens.card))
            .overlay(RoundedRectangle(cornerRadius: RadiusTokens.card).stroke(ColorTokens.borderSubtle, lineWidth: 1))

            HStack(spacing: SpacingTokens.xs) {
                Button {
                    viewModel.showPinyin.toggle()
                } label: {
                    Text(L10n.Vocabulary.pinyin)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(viewModel.showPinyin ? ColorTokens.accentReview : ColorTokens.textSecondary)
                        .padding(.horizontal, SpacingTokens.sm)
                        .padding(.vertical, SpacingTokens.xs)
                        .background(viewModel.showPinyin ? ColorTokens.surfaceElevated : ColorTokens.surfaceInset, in: Capsule())
                        .overlay(Capsule().stroke(viewModel.showPinyin ? ColorTokens.accentReview : ColorTokens.borderSubtle, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    viewModel.showEnglish.toggle()
                } label: {
                    Text(L10n.Vocabulary.english)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(viewModel.showEnglish ? ColorTokens.accentReview : ColorTokens.textSecondary)
                        .padding(.horizontal, SpacingTokens.sm)
                        .padding(.vertical, SpacingTokens.xs)
                        .background(viewModel.showEnglish ? ColorTokens.surfaceElevated : ColorTokens.surfaceInset, in: Capsule())
                        .overlay(Capsule().stroke(viewModel.showEnglish ? ColorTokens.accentReview : ColorTokens.borderSubtle, lineWidth: 1))
                }
                .buttonStyle(.plain)
                Spacer()
            }
        }
    }

    @ViewBuilder
    private var filterPicker: some View {
        if viewModel.mode == .review {
            VocabularySegmentPicker(
                values: ReviewDueGroup.allCases,
                selection: $viewModel.reviewGroup,
                titleForValue: { $0.titleKey }
            )
        } else {
            VocabularySegmentPicker(
                values: LearnedFilter.allCases,
                selection: $viewModel.learnedFilter,
                titleForValue: { $0.titleKey }
            )
        }
    }

    private var emptyState: some View {
        VStack(spacing: SpacingTokens.sm) {
            Image(systemName: "checkmark.seal.fill")
                .font(TypographyTokens.sectionTitle)
                .foregroundStyle(viewModel.mode == .review ? ColorTokens.accentReview : ColorTokens.accentLearned)
            Text(L10n.Vocabulary.emptyTitle)
                .font(TypographyTokens.cardTitle)
                .foregroundStyle(ColorTokens.textPrimary)
            Text(L10n.Vocabulary.emptySubtitle)
                .font(TypographyTokens.body)
                .foregroundStyle(ColorTokens.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, SpacingTokens.xxl)
    }
}
