import SwiftUI

struct DailyPromptView: View {
    @Environment(AppPreferences.self) private var preferences
    @Environment(\.locale) private var locale
    @State private var viewModel = DailyPromptViewModel()
    @State private var speechPlayer = LearnSpeechPlayer()
    @State private var activeSheet: DailyPromptSheet?
    @State private var reactionTargetID: String?

    var body: some View {
        NavigationStack {
            ZStack {
                ColorTokens.bgCanvas.ignoresSafeArea()

                VStack(spacing: 0) {
                    header

                    ScrollView {
                        LazyVStack(spacing: SpacingTokens.md) {
                            DailyPromptCommunityBanner {
                                viewModel.showCommunityNotice()
                            }

                            if let prompt = viewModel.prompt {
                                DailyPromptPromptCard(
                                    prompt: prompt,
                                    revealStep: viewModel.promptRevealStep,
                                    chineseFont: preferences.chineseFont,
                                    useTraditionalCharacters: preferences.useTraditionalCharacters,
                                    usesChinese: locale.identifier.hasPrefix("zh"),
                                    onReveal: viewModel.revealPrompt,
                                    onCompose: { activeSheet = .answer },
                                    onSpeak: {
                                        speechPlayer.speak(
                                            prompt.content.text(useTraditional: preferences.useTraditionalCharacters),
                                            slowly: false,
                                            useTraditional: preferences.useTraditionalCharacters
                                        )
                                    }
                                )
                            }

                            ForEach(viewModel.posts) { post in
                                DailyPromptPostCard(
                                    post: post,
                                    revealStep: viewModel.postRevealSteps[post.id, default: 0],
                                    chineseFont: preferences.chineseFont,
                                    useTraditionalCharacters: preferences.useTraditionalCharacters,
                                    usesChinese: locale.identifier.hasPrefix("zh"),
                                    onReveal: { viewModel.revealPost(withID: post.id) },
                                    onSpeak: {
                                        speechPlayer.speak(
                                            post.content.text(useTraditional: preferences.useTraditionalCharacters),
                                            slowly: false,
                                            useTraditional: preferences.useTraditionalCharacters
                                        )
                                    },
                                    onReact: {
                                        reactionTargetID = post.id;
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                                            reactionTargetID = post.id
                                        }
                                    },
                                    onComments: { activeSheet = .conversation(postID: post.id) },
                                    onMore: viewModel.showMoreNotice
                                )
                            }
                        }
                        .padding(.horizontal, SpacingTokens.md)
                        .padding(.top, SpacingTokens.sm)
                        .padding(.bottom, SpacingTokens.xl)
                        .frame(maxWidth: 560)
                        .frame(maxWidth: .infinity)
                    }
                    .scrollIndicators(.hidden)
                }

                if let reactionTargetID {
                    reactionPicker(for: reactionTargetID)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(1)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear(perform: viewModel.loadIfNeeded)
            .sheet(item: $activeSheet) { destination in
                sheet(for: destination)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationBackground(ColorTokens.surfaceCard)
            }
            .alert(item: $viewModel.alert) { alert in
                let message = alert.errorMessage.map { Text(verbatim: $0) } ?? Text(alert.messageKey)
                return Alert(
                    title: Text(alert.titleKey),
                    message: message,
                    dismissButton: .default(Text(L10n.Learn.dismiss))
                )
            }
        }
    }

    private var header: some View {
        HStack {
            Button(action: viewModel.showHistoryNotice) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
                    .frame(width: SpacingTokens.xl, height: SpacingTokens.xl)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.DailyPrompt.history)

            Spacer()

            Text(L10n.DailyPrompt.title)
                .font(TypographyTokens.pageTitle)
                .foregroundStyle(ColorTokens.textPrimary)

            Spacer()

            Button(action: viewModel.showMembersNotice) {
                Image(systemName: "person.2.fill")
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
                    .frame(width: SpacingTokens.xl, height: SpacingTokens.xl)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.DailyPrompt.members)
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.vertical, SpacingTokens.xs)
    }

    // reactionPicker 方法
    private func reactionPicker(for postID: String) -> some View {
        ZStack(alignment: .bottom) {
            ColorTokens.overlayScrim
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeOut(duration: 0.18)) {
                        reactionTargetID = nil
                    }
                }
                .accessibilityLabel(L10n.DailyPrompt.dismiss)

            HStack(spacing: SpacingTokens.xs) {
                ForEach(["❤️", "👏", "💡", "😊", "🎉"], id: \.self) { emoji in
                    Button {
                        viewModel.addReaction(emoji, to: postID)
                        withAnimation(.easeOut(duration: 0.18)) {
                            reactionTargetID = nil
                        }
                    } label: {
                        Text(emoji)
                            .font(TypographyTokens.sectionTitle)
                            .frame(maxWidth: .infinity)
                            .frame(height: SpacingTokens.xxl + SpacingTokens.xl)
                            .background(ColorTokens.surfaceElevated, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(emoji)
                }

                Button {
                    reactionTargetID = nil
                    viewModel.showMoreNotice()
                } label: {
                    Image(systemName: "plus")
                        .font(TypographyTokens.sectionTitle)
                        .foregroundStyle(ColorTokens.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: SpacingTokens.xxl + SpacingTokens.xl)
                        .background(ColorTokens.surfaceElevated, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.DailyPrompt.moreEmojis)
            }
            .padding(.horizontal, SpacingTokens.sm)
            .padding(.vertical, SpacingTokens.xs)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay {
                Capsule().stroke(ColorTokens.borderSubtle, lineWidth: 1)
            }
            .padding(.horizontal, SpacingTokens.md)
            .padding(.bottom, SpacingTokens.md)
        }
    }

    @ViewBuilder
    private func sheet(for destination: DailyPromptSheet) -> some View {
        switch destination {
        case .answer:
            if let prompt = viewModel.prompt {
                DailyPromptAnswerSheet(
                    prompt: prompt.content.text(useTraditional: preferences.useTraditionalCharacters),
                    chineseFont: preferences.chineseFont,
                    onPost: { text in
                        if viewModel.createPost(text: text) {
                            activeSheet = nil
                        }
                    }
                )
            }
        case let .conversation(postID):
            if let post = viewModel.post(withID: postID) {
                DailyPromptConversationSheet(
                    postID: post.id,
                    viewModel: viewModel,
                    chineseFont: preferences.chineseFont,
                    useTraditionalCharacters: preferences.useTraditionalCharacters,
                    usesChinese: locale.identifier.hasPrefix("zh")
                )
            }
        }
    }
}
