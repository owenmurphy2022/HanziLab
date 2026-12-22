import SwiftUI

struct DailyPromptAnswerSheet: View {
    let prompt: String
    let chineseFont: ChineseFontStyle
    let onPost: (String) -> Void

    @State private var answer = ""
    @FocusState private var isAnswerFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.md) {
            Text(L10n.DailyPrompt.typeAnswer)
                .font(TypographyTokens.sectionTitle)
                .foregroundStyle(ColorTokens.textPrimary)

            Text(prompt)
                .font(chineseFont.font(size: TypographyTokens.learnPreviewSize))
                .foregroundStyle(ColorTokens.textSecondary)

            ZStack(alignment: .topLeading) {
                TextEditor(text: $answer)
                    .font(chineseFont.font(size: TypographyTokens.learnPreviewSize, weight: .regular))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(SpacingTokens.sm)
                    .focused($isAnswerFocused)

                if answer.isEmpty {
                    Text(L10n.DailyPrompt.answerPlaceholder)
                        .font(TypographyTokens.body)
                        .foregroundStyle(ColorTokens.textTertiary)
                        .padding(SpacingTokens.md)
                        .allowsHitTesting(false)
                }
            }
            .frame(minHeight: SpacingTokens.xxl * 4)
            .background(ColorTokens.surfaceInset, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
            .accessibilityLabel(L10n.DailyPrompt.answerPlaceholder)

            Button {
                let text = answer.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { return }
                onPost(text)
            } label: {
                Text(L10n.DailyPrompt.postAnswer)
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.textOnAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, SpacingTokens.sm)
                    .background(ColorTokens.accentSaved, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
            }
            .buttonStyle(.plain)
            .disabled(answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.6 : 1)
        }
        .padding(SpacingTokens.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(ColorTokens.surfaceCard)
        .task {
            isAnswerFocused = true
        }
    }
}

struct DailyPromptConversationSheet: View {
    let postID: String
    let viewModel: DailyPromptViewModel
    let chineseFont: ChineseFontStyle
    let useTraditionalCharacters: Bool
    let usesChinese: Bool

    @State private var selectedTab: DailyPromptSheetTab = .comments
    @State private var commentDraft = ""
    @FocusState private var isCommentFocused: Bool

    private var post: DailyPromptPost? {
        viewModel.post(withID: postID)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(DailyPromptSheetTab.allCases) { tab in
                    Button {
                        selectedTab = tab
                        isCommentFocused = false
                    } label: {
                        VStack(spacing: SpacingTokens.xs) {
                            Text(tab.titleKey)
                                .font(TypographyTokens.cardTitle)
                                .foregroundStyle(selectedTab == tab ? ColorTokens.accentSaved : ColorTokens.textSecondary)
                            Rectangle()
                                .fill(selectedTab == tab ? ColorTokens.accentSaved : Color.clear)
                                .frame(height: SpacingTokens.xxs)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, SpacingTokens.lg)
            .padding(.top, SpacingTokens.xl)
            .overlay(alignment: .bottom) {
                Rectangle().fill(ColorTokens.borderSubtle).frame(height: 1)
            }

            if let post {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: SpacingTokens.md) {
                        if selectedTab == .reactions {
                            reactions(for: post)
                        } else {
                            comments(for: post)
                        }
                    }
                    .padding(SpacingTokens.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollIndicators(.hidden)

                if selectedTab == .comments {
                    commentComposer
                }
            } else {
                ContentUnavailableView(
                    L10n.DailyPrompt.postUnavailable,
                    systemImage: "text.bubble"
                )
            }
        }
        .background(ColorTokens.surfaceCard)
    }

    @ViewBuilder
    private func reactions(for post: DailyPromptPost) -> some View {
        if post.reactions.isEmpty {
            Text(L10n.DailyPrompt.noReactions)
                .font(TypographyTokens.body)
                .foregroundStyle(ColorTokens.textTertiary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, SpacingTokens.xxl)
        } else {
            ForEach(post.reactions) { reaction in
                HStack(spacing: SpacingTokens.sm) {
                    Text(reaction.emoji)
                        .font(TypographyTokens.sectionTitle)
                    DailyPromptAvatar(author: reaction.author)
                    Text(reaction.author)
                        .font(TypographyTokens.body.weight(.semibold))
                        .foregroundStyle(ColorTokens.textPrimary)
                }
            }
        }
    }

    @ViewBuilder
    private func comments(for post: DailyPromptPost) -> some View {
        if post.comments.isEmpty {
            Text(L10n.DailyPrompt.noComments)
                .font(TypographyTokens.body)
                .foregroundStyle(ColorTokens.textTertiary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, SpacingTokens.xxl)
        } else {
            ForEach(post.comments) { comment in
                HStack(alignment: .top, spacing: SpacingTokens.sm) {
                    DailyPromptAvatar(author: comment.author)

                    Button {
                        viewModel.revealComment(withID: comment.id)
                    } label: {
                        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                            HStack(spacing: SpacingTokens.xs) {
                                Text(comment.author)
                                    .font(TypographyTokens.body.weight(.semibold))
                                    .foregroundStyle(ColorTokens.textPrimary)

                                timeAgoLabel(comment.hoursAgo)
                            }

                            DailyPromptTextBlock(
                                content: comment.content,
                                revealStep: viewModel.commentRevealSteps[comment.id, default: 0],
                                chineseFont: chineseFont,
                                useTraditionalCharacters: useTraditionalCharacters,
                                usesChinese: usesChinese
                            )
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var commentComposer: some View {
        HStack(spacing: SpacingTokens.sm) {
            TextField(L10n.DailyPrompt.addComment, text: $commentDraft, axis: .vertical)
                .font(TypographyTokens.body)
                .foregroundStyle(ColorTokens.textPrimary)
                .lineLimit(1...4)
                .padding(.horizontal, SpacingTokens.sm)
                .padding(.vertical, SpacingTokens.xs)
                .background(ColorTokens.surfaceInset, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
                .focused($isCommentFocused)
                .submitLabel(.send)
                .onSubmit(sendComment)

            Button(action: sendComment) {
                Image(systemName: "arrow.up")
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.textOnAccent)
                    .frame(width: SpacingTokens.xxl, height: SpacingTokens.xxl)
                    .background(
                        commentDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? ColorTokens.textTertiary
                            : ColorTokens.accentSaved,
                        in: Circle()
                    )
            }
            .buttonStyle(.plain)
            .disabled(commentDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .accessibilityLabel(L10n.DailyPrompt.sendComment)
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.vertical, SpacingTokens.sm)
        .overlay(alignment: .top) {
            Rectangle().fill(ColorTokens.borderSubtle).frame(height: 1)
        }
    }

    private func sendComment() {
        let text = commentDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        if viewModel.createComment(text: text, for: postID) {
            commentDraft = ""
            isCommentFocused = false
        }
    }

    @ViewBuilder
    private func timeAgoLabel(_ hours: Int) -> some View {
        if hours == 0 {
            Text(L10n.DailyPrompt.justNow)
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textTertiary)
        } else {
            Text("\(hours) hours ago")
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textTertiary)
        }
    }
}
