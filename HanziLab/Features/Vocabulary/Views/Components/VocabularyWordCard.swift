import SwiftUI

struct VocabularyWordCard: View {
    let word: VocabularyWord
    let chineseFont: ChineseFontStyle
    let useTraditionalCharacters: Bool
    let showPinyin: Bool
    let showEnglish: Bool
    let remove: () -> Void

    @State private var speechPlayer = LearnSpeechPlayer()
    @State private var privateScale: CGFloat = 1

    var body: some View {
        HStack(spacing: 12) {
            HanziBadge(
                text: word.hanzi(useTraditional: useTraditionalCharacters),
                chineseFont: chineseFont,
                scale: $privateScale
            ) {
                animateBadge()
                speechPlayer.speak(
                    word.hanzi(useTraditional: useTraditionalCharacters),
                    slowly: false,
                    useTraditional: useTraditionalCharacters
                )
            }

            VStack(alignment: .leading, spacing: 0) {
                if showPinyin {
                    Text(word.pinyin)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(ColorTokens.textPrimary)
                        .lineLimit(1)
                }

                if showEnglish {
                    Text(word.meaning)
                        .font(.system(size: 12.5, weight: .regular))
                        .foregroundStyle(ColorTokens.textSecondary)
                        .lineLimit(1)
                        .padding(.top, showPinyin ? 2 : 0)
                }

                HStack(spacing: 6) {
                    Text(word.status)
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(word.tone.foregroundColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(word.tone.backgroundColor))

                    Text("\(word.ease) · \(word.repetitions)")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(ColorTokens.textTertiary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(ColorTokens.surfaceInset))
                }
                .padding(.top, showPinyin || showEnglish ? 6 : 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 2) {
                Button {
                    animateBadge()
                    speechPlayer.speak(
                        word.hanzi(useTraditional: useTraditionalCharacters),
                        slowly: false,
                        useTraditional: useTraditionalCharacters
                    )
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(width: 28, height: 28)
                        .contentShape(Circle())
                }

                Button(action: remove) {
                    Text("×")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(ColorTokens.textPrimary)
                        .frame(width: 28, height: 28)
                        .contentShape(Circle())
                }
                .accessibilityLabel(L10n.Vocabulary.remove)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .frame(minHeight: 80)
        .background(ColorTokens.surfaceCard)
        .overlay(RoundedRectangle(cornerRadius: RadiusTokens.compactCard).stroke(ColorTokens.borderSubtle, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.compactCard))
        .shadow(color: ColorTokens.overlayScrim.opacity(0.12), radius: 8, x: 0, y: 2)
    }

    private func animateBadge() {
        withAnimation(.easeInOut(duration: 0.14)) { privateScale = 0.92 }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 140_000_000)
            withAnimation(.easeInOut(duration: 0.14)) { privateScale = 1 }
        }
    }
}

private struct HanziBadge: View {
    let text: String
    let chineseFont: ChineseFontStyle
    @Binding var scale: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(chineseFont.font(size: badgeFontSize, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.45)
                .foregroundStyle(ColorTokens.badgeHanziForeground)
                .frame(width: 56, height: 56)
                .background(ColorTokens.badgeHanziBackground)
                .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
                .scaleEffect(scale)
        }
        .buttonStyle(.plain)
    }

    private var badgeFontSize: CGFloat {
        switch text.count {
        case 1: return 27
        case 2: return 19
        case 3: return 14.5
        default: return 11.5
        }
    }
}
