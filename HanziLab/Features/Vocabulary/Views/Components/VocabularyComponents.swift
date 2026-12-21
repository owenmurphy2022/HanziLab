//
//  VocabularyComponents.swift
//  HanziLab
//

import SwiftUI

struct VocabularySegmentPicker<Value: Hashable & Identifiable>: View {
    let title: LocalizedStringKey?
    let values: [Value]
    let selection: Binding<Value>
    let titleForValue: (Value) -> LocalizedStringKey
    let countForValue: ((Value) -> Int)?

    init(
        title: LocalizedStringKey? = nil,
        values: [Value],
        selection: Binding<Value>,
        titleForValue: @escaping (Value) -> LocalizedStringKey,
        countForValue: ((Value) -> Int)? = nil
    ) {
        self.title = title
        self.values = values
        self.selection = selection
        self.titleForValue = titleForValue
        self.countForValue = countForValue
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: SpacingTokens.xs) {
                ForEach(values) { value in
                    Button {
                        selection.wrappedValue = value
                    } label: {
                        HStack(spacing: SpacingTokens.xxs) {
                            Text(titleForValue(value))
                            if let countForValue, countForValue(value) > 0 {
                                Text(verbatim: "\(countForValue(value))")
                            }
                        }
                        .font(TypographyTokens.caption)
                        .foregroundStyle(selection.wrappedValue == value ? ColorTokens.textOnAccent : ColorTokens.textSecondary)
                        .padding(.horizontal, SpacingTokens.sm)
                        .padding(.vertical, SpacingTokens.xs)
                        .background(selection.wrappedValue == value ? ColorTokens.accentReview : ColorTokens.surfaceInset, in: Capsule())
                        .overlay(Capsule().stroke(ColorTokens.borderSubtle, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct VocabularyCard: View {
    let entry: VocabularyEntry
    let chineseFont: ChineseFontStyle
    let useTraditionalCharacters: Bool
    let showPinyin: Bool
    let showEnglish: Bool
    let onSpeak: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: SpacingTokens.sm) {
            Button(action: onSpeak) {
                Text(verbatim: entry.text(useTraditional: useTraditionalCharacters))
                    .font(chineseFont.font(size: TypographyTokens.vocabularyHanziSize, weight: .semibold))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .frame(width: 64, height: 64)
                    .background(ColorTokens.surfaceInset, in: RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
                    .overlay(RoundedRectangle(cornerRadius: RadiusTokens.iconBadge).stroke(ColorTokens.borderSubtle, lineWidth: 1))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                if showPinyin {
                    Text(verbatim: entry.pinyin)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.accentReview)
                }
                if showEnglish {
                    Text(verbatim: entry.english)
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textPrimary)
                }
                HStack(spacing: SpacingTokens.xxs) {
                    Text(verbatim: "\(entry.stabilityDays)")
                    Text(L10n.Vocabulary.stabilityDays)
                }
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textTertiary)
            }

            Spacer(minLength: SpacingTokens.xs)

            VStack(alignment: .trailing, spacing: SpacingTokens.xs) {
                Button(action: onSpeak) {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.accentReview)
                        .frame(width: 36, height: 36)
                        .background(ColorTokens.surfaceInset, in: Circle())
                }
                .buttonStyle(.plain)

                Button(action: onRemove) {
                    Image(systemName: "trash")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textTertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.Vocabulary.remove)
            }
        }
        .padding(SpacingTokens.sm)
        .background(ColorTokens.surfaceCard, in: RoundedRectangle(cornerRadius: RadiusTokens.card))
        .overlay(RoundedRectangle(cornerRadius: RadiusTokens.card).stroke(ColorTokens.borderSubtle, lineWidth: 1))
    }
}

struct VocabularyUndoToast: View {
    let removedText: String
    let undo: () -> Void

    var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                Text(removedText)
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
                Text(L10n.Vocabulary.removed)
                    .font(TypographyTokens.caption)
                    .foregroundStyle(ColorTokens.textTertiary)
            }
            Spacer()
            Button(action: undo) {
                Text(L10n.Vocabulary.undo)
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.accentReview)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.vertical, SpacingTokens.sm)
        .background(ColorTokens.surfaceElevated, in: RoundedRectangle(cornerRadius: RadiusTokens.card))
        .overlay(RoundedRectangle(cornerRadius: RadiusTokens.card).stroke(ColorTokens.borderSubtle, lineWidth: 1))
        .padding(.horizontal, SpacingTokens.md)
    }
}
