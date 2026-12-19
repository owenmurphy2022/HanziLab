import SwiftUI

struct DailyPromptCommunityBanner: View {
    let onViewCommunity: () -> Void

    var body: some View {
        VStack(spacing: SpacingTokens.sm) {
            Text(L10n.DailyPrompt.banner)
                .font(TypographyTokens.body)
                .foregroundStyle(ColorTokens.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: SpacingTokens.xxl * 9)

            Button(action: onViewCommunity) {
                Text(L10n.DailyPrompt.viewCommunity)
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.textOnAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, SpacingTokens.sm)
                    .background(ColorTokens.accentSaved, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
            }
            .buttonStyle(.plain)
        }
        .padding(SpacingTokens.lg)
        .frame(maxWidth: .infinity)
        .background(ColorTokens.surfaceCard, in: RoundedRectangle(cornerRadius: RadiusTokens.card))
        .overlay {
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        }
    }
}

struct DailyPromptPromptCard: View {
    let prompt: DailyPrompt
    let revealStep: Int
    let chineseFont: ChineseFontStyle
    let useTraditionalCharacters: Bool
    let usesChinese: Bool
    let onReveal: () -> Void
    let onCompose: () -> Void
    let onSpeak: () -> Void

    var body: some View {
        VStack(spacing: SpacingTokens.md) {
            HStack(spacing: SpacingTokens.xs) {
                Button(action: onCompose) {
                    Image(systemName: "square.and.pencil")
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.accentSaved)
                        .frame(width: SpacingTokens.xl, height: SpacingTokens.xl)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.DailyPrompt.typeAnswer)

                Button(action: onCompose) {
                    Text(L10n.DailyPrompt.typeAnswer)
                        .font(TypographyTokens.body)
                        .foregroundStyle(ColorTokens.textTertiary)
                }
                .buttonStyle(.plain)

                Spacer()

                Button(action: onSpeak) {
                    Image(systemName: "speaker.wave.2")
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(width: SpacingTokens.xl, height: SpacingTokens.xl)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.DailyPrompt.playAudio)
            }

            Button(action: onReveal) {
                DailyPromptTextBlock(
                    content: prompt.content,
                    revealStep: revealStep,
                    chineseFont: chineseFont,
                    useTraditionalCharacters: useTraditionalCharacters,
                    usesChinese: usesChinese,
                    isPrompt: true
                )
            }
            .buttonStyle(.plain)
        }
        .padding(SpacingTokens.lg)
        .frame(maxWidth: .infinity)
        .background(ColorTokens.surfaceCard, in: RoundedRectangle(cornerRadius: RadiusTokens.card))
        .overlay {
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        }
    }
}

struct DailyPromptPostCard: View {
    let post: DailyPromptPost
    let revealStep: Int
    let chineseFont: ChineseFontStyle
    let useTraditionalCharacters: Bool
    let usesChinese: Bool
    let onReveal: () -> Void
    let onSpeak: () -> Void
    let onReact: (String) -> Void
    let onComments: () -> Void
    let onMore: () -> Void

    @State private var isReactionPickerPresented = false

    var body: some View {
        VStack(spacing: SpacingTokens.sm) {
            HStack(spacing: SpacingTokens.xs) {
                DailyPromptAvatar(author: post.author)

                Text(post.author)
                    .font(TypographyTokens.body.weight(.semibold))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .lineLimit(1)

                Spacer()

                Button(action: onSpeak) {
                    Image(systemName: "speaker.wave.2")
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(width: SpacingTokens.xl, height: SpacingTokens.xl)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.DailyPrompt.playAudio)

                Menu {
                    Button(action: onMore) {
                        Label(L10n.DailyPrompt.moreOptions, systemImage: "ellipsis")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(width: SpacingTokens.xl, height: SpacingTokens.xl)
                }
                .accessibilityLabel(L10n.DailyPrompt.moreOptions)
            }

            Button(action: onReveal) {
                DailyPromptTextBlock(
                    content: post.content,
                    revealStep: revealStep,
                    chineseFont: chineseFont,
                    useTraditionalCharacters: useTraditionalCharacters,
                    usesChinese: usesChinese
                )
            }
            .buttonStyle(.plain)

            HStack(spacing: SpacingTokens.md) {
                Button {
                    isReactionPickerPresented = true
                } label: {
                    HStack(spacing: SpacingTokens.xxs) {
                        if let reaction = post.reactions.first {
                            Text(reaction.emoji)
                                .font(TypographyTokens.cardTitle)
                        } else {
                            Image(systemName: "face.smiling")
                                .font(TypographyTokens.cardTitle)
                        }
                        Text("\(post.reactionCount)")
                            .font(TypographyTokens.caption)
                    }
                    .foregroundStyle(ColorTokens.textPrimary)
                    .padding(.vertical, SpacingTokens.xxs)
                    .padding(.trailing, SpacingTokens.xs)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.DailyPrompt.reaction)
                .popover(
                    isPresented: $isReactionPickerPresented,
                    attachmentAnchor: .rect(.bounds),
                    arrowEdge: .bottom
                ) {
                    DailyPromptReactionPicker(
                        onSelect: { emoji in
                            isReactionPickerPresented = false
                            onReact(emoji)
                        },
                        onMore: {
                            isReactionPickerPresented = false
                            onMore()
                        }
                    )
                    .presentationCompactAdaptation(.popover)
                }

                Button(action: onComments) {
                    Label("\(post.commentCount)", systemImage: "bubble.right")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textPrimary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.DailyPrompt.comments)
                .accessibilityValue("\(post.commentCount)")

                Spacer()

                timeAgoLabel(post.hoursAgo)
            }
            .padding(.top, SpacingTokens.xxs)
        }
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.vertical, SpacingTokens.md)
        .background(ColorTokens.surfaceCard, in: RoundedRectangle(cornerRadius: RadiusTokens.card))
        .overlay {
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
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

private struct DailyPromptReactionPicker: View {
    let onSelect: (String) -> Void
    let onMore: () -> Void

    var body: some View {
        HStack(spacing: SpacingTokens.xs) {
            ForEach(["❤️", "👏", "💡", "😊", "🎉"], id: \.self) { emoji in
                Button {
                    onSelect(emoji)
                } label: {
                    Text(emoji)
                        .font(TypographyTokens.sectionTitle)
                        .frame(width: SpacingTokens.xxl + SpacingTokens.xs, height: SpacingTokens.xxl + SpacingTokens.xs)
                        .background(ColorTokens.surfaceElevated, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(emoji)
            }

            Button(action: onMore) {
                Image(systemName: "plus")
                    .font(TypographyTokens.sectionTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
                    .frame(width: SpacingTokens.xxl + SpacingTokens.xs, height: SpacingTokens.xxl + SpacingTokens.xs)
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
        .padding(.horizontal, SpacingTokens.xs)
        .padding(.vertical, SpacingTokens.xxs)
    }
}

struct DailyPromptTextBlock: View {
    let content: DailyPromptContent
    let revealStep: Int
    let chineseFont: ChineseFontStyle
    let useTraditionalCharacters: Bool
    let usesChinese: Bool
    var isPrompt = false

    var body: some View {
        VStack(spacing: SpacingTokens.xs) {
            Text(content.text(useTraditional: useTraditionalCharacters))
                .font(chineseFont.font(size: isPrompt ? TypographyTokens.learnExampleSize : TypographyTokens.learnPreviewSize))
                .foregroundStyle(ColorTokens.textPrimary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            if revealStep >= 1 {
                Text(content.pinyin)
                    .font(TypographyTokens.caption)
                    .foregroundStyle(ColorTokens.accentSaved)
                    .multilineTextAlignment(.center)
            }

            if revealStep >= 2 {
                Text(content.meaning(useTraditional: useTraditionalCharacters, usesChinese: usesChinese))
                    .font(TypographyTokens.body)
                    .foregroundStyle(ColorTokens.textSecondary)
                    .multilineTextAlignment(.center)
            } else {
                Text(L10n.Learn.reveal)
                    .font(TypographyTokens.caption)
                    .foregroundStyle(ColorTokens.textTertiary)
                    .padding(.top, revealStep == 0 ? SpacingTokens.xxs : 0)
            }
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

struct DailyPromptAvatar: View {
    let author: String

    var body: some View {
        Text(String(author.prefix(1)).uppercased())
            .font(TypographyTokens.caption)
            .foregroundStyle(ColorTokens.textOnAccent)
            .frame(width: SpacingTokens.xl, height: SpacingTokens.xl)
            .background(ColorTokens.accentPreferences, in: Circle())
            .accessibilityHidden(true)
    }
}
