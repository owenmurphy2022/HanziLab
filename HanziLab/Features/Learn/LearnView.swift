import SwiftUI

struct LearnView: View {
    @Environment(AppPreferences.self) private var preferences
    @State private var viewModel = LearnViewModel()
    @State private var speechPlayer = LearnSpeechPlayer()

    var body: some View {
        NavigationStack {
            ZStack {
                ColorTokens.bgCanvas.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: SpacingTokens.md) {
                        forYouButton
                        LearnProgressView(viewModel: viewModel)
                        quickToggles

                        if viewModel.isPreviewVisible, !viewModel.previewCards.isEmpty {
                            LearnPreviewQueueView(
                                cards: viewModel.previewCards,
                                chineseFont: preferences.chineseFont,
                                useTraditionalCharacters: preferences.useTraditionalCharacters
                            )
                        }

                        if let card = viewModel.currentCard {
                            LearnFlashcardView(
                                card: card,
                                chineseFont: preferences.chineseFont,
                                useTraditionalCharacters: preferences.useTraditionalCharacters,
                                isClozeEnabled: viewModel.isClozeEnabled,
                                isFavorite: viewModel.favoriteCardIDs.contains(card.id),
                                revealStep: viewModel.revealStep,
                                isClozeAnswerRevealed: viewModel.clozeAnswerRevealed,
                                isSlowAudioEnabled: viewModel.isSlowAudioEnabled,
                                onReveal: viewModel.reveal,
                                onToggleClozeAnswer: viewModel.toggleClozeAnswer,
                                onToggleFavorite: { viewModel.toggleFavorite(for: card) },
                                onReport: viewModel.showReportPlaceholder,
                                onToggleSlowAudio: { viewModel.isSlowAudioEnabled.toggle() },
                                onSpeak: { slowly in
                                    speechPlayer.speak(
                                        card.text(useTraditional: preferences.useTraditionalCharacters),
                                        slowly: slowly,
                                        useTraditional: preferences.useTraditionalCharacters
                                    )
                                },
                                onSwipeRating: viewModel.rateCurrentCard
                            )
                            .frame(minHeight: SpacingTokens.xxl * 10)

                            LearnRatingBar(onRate: viewModel.rateCurrentCard)
                        } else if viewModel.isComplete {
                            LearnCompletionView(
                                summary: viewModel.summary,
                                onStartAgain: viewModel.startNewSession
                            )
                        } else {
                            ProgressView()
                                .tint(ColorTokens.accentSaved)
                                .frame(maxWidth: .infinity, minHeight: SpacingTokens.xxl * 10)
                        }

                        if viewModel.canUndo {
                            undoBanner
                        }
                    }
                    .frame(maxWidth: 560)
                    .padding(.horizontal, SpacingTokens.lg)
                    .padding(.top, SpacingTokens.sm)
                    .padding(.bottom, SpacingTokens.md)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert(item: $viewModel.alert) { alert in
                let message = alert.errorMessage.map { Text(verbatim: $0) } ?? Text(alert.messageKey)
                return Alert(
                    title: Text(alert.titleKey),
                    message: message,
                    dismissButton: .default(Text(L10n.Learn.dismiss))
                )
            }
        }
        .onAppear(perform: viewModel.loadSessionIfNeeded)
    }

    private var forYouButton: some View {
        Button(action: viewModel.showForYouPlaceholder) {
            HStack(spacing: SpacingTokens.xs) {
                Text(L10n.Learn.forYou)
                    .font(TypographyTokens.cardTitle)
                Image(systemName: "chevron.down")
                    .font(TypographyTokens.caption)
            }
            .foregroundStyle(ColorTokens.textPrimary)
            .padding(.horizontal, SpacingTokens.md)
            .padding(.vertical, SpacingTokens.xs)
            .background(ColorTokens.surfaceCard, in: Capsule())
            .overlay {
                Capsule()
                    .stroke(ColorTokens.borderSubtle, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .accessibilityHint(L10n.Learn.forYouPlaceholder)
    }

    private var quickToggles: some View {
        HStack(spacing: SpacingTokens.xs) {
            Button {
                viewModel.isClozeEnabled.toggle()
            } label: {
                Label(L10n.Learn.cloze, systemImage: viewModel.isClozeEnabled ? "text.quote" : "text.alignleft")
                    .font(TypographyTokens.caption)
                    .foregroundStyle(viewModel.isClozeEnabled ? ColorTokens.accentReview : ColorTokens.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, SpacingTokens.xs)
                    .background(
                        viewModel.isClozeEnabled ? ColorTokens.surfaceElevated : ColorTokens.surfaceCard,
                        in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                    )
            }
            .buttonStyle(.plain)

            Button {
                viewModel.isPreviewVisible.toggle()
            } label: {
                Label(
                    L10n.Learn.preview,
                    systemImage: viewModel.isPreviewVisible ? "rectangle.compress.vertical" : "rectangle.expand.vertical"
                )
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, SpacingTokens.xs)
                .background(ColorTokens.surfaceCard, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
            }
            .buttonStyle(.plain)
        }
    }

    private var undoBanner: some View {
        HStack(spacing: SpacingTokens.sm) {
            Text(viewModel.undoMessageKey)
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)
            Spacer()
            Button(action: viewModel.undoLastAction) {
                Text(L10n.Learn.undo)
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.accentSaved)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.vertical, SpacingTokens.xs)
        .background(ColorTokens.surfaceCard, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
        .overlay {
            RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        }
    }
}
