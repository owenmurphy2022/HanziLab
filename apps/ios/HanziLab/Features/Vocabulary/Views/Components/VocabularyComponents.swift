import SwiftUI

struct VocabularyTopHeader: View {
    let title: LocalizedStringKey
    let sort: VocabularySort
    let isReview: Bool
    let action: () -> Void
    let toggleSort: () -> Void

    var body: some View {
        ZStack {
            Text(title)
                .font(TypographyTokens.pageTitle)
                .foregroundStyle(ColorTokens.textPrimary)

            HStack {
                Button(action: action) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(ColorTokens.textPrimary)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(ColorTokens.surfaceCard.opacity(0.01)))
                        .contentShape(Circle())
                }

                Spacer()

                Button(action: toggleSort) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 10, weight: .bold))
                        Text(sort == .due
                             ? (isReview ? L10n.Vocabulary.dueSort : L10n.Vocabulary.srsSort)
                             : L10n.Vocabulary.azSort)
                            .font(TypographyTokens.caption)
                    }
                    .foregroundStyle(ColorTokens.textSecondary)
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .background(ColorTokens.surfaceCard)
                    .overlay(Capsule().stroke(ColorTokens.borderSubtle, lineWidth: 1))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(height: 48)
    }
}

struct VocabularySearchBar: View {
    @Binding var query: String

    var body: some View {
        HStack(spacing: SpacingTokens.xs) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(ColorTokens.textTertiary)

            TextField(L10n.Vocabulary.searchPlaceholder, text: $query)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .font(TypographyTokens.body)
                .foregroundStyle(ColorTokens.textPrimary)

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(ColorTokens.surfaceElevated))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 40)
        .background(ColorTokens.surfaceInset)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(ColorTokens.borderSubtle, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct VocabularyDisplayToggles: View {
    @Binding var showPinyin: Bool
    @Binding var showEnglish: Bool

    var body: some View {
        HStack(spacing: 14) {
            ToggleRow(title: L10n.Vocabulary.pinyin, isOn: $showPinyin)
            ToggleRow(title: L10n.Vocabulary.english, isOn: $showEnglish)
        }
    }
}

private struct ToggleRow: View {
    let title: LocalizedStringKey
    @Binding var isOn: Bool

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                isOn.toggle()
            }
        } label: {
            HStack(spacing: 8) {
                Text(title)
                    .font(TypographyTokens.caption)
                    .foregroundStyle(ColorTokens.textSecondary)

                ZStack(alignment: isOn ? .trailing : .leading) {
                    RoundedRectangle(cornerRadius: RadiusTokens.pill)
                        .fill(isOn ? ColorTokens.accentSaved : ColorTokens.borderSubtle)
                    Circle()
                        .fill(ColorTokens.textOnAccent)
                        .padding(2)
                }
                .frame(width: 44, height: 26)
            }
        }
        .buttonStyle(.plain)
    }
}

struct ReviewDueTabs: View {
    @Bindable var viewModel: VocabularyViewModel
    let counts: [DueBucket: Int]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(DueBucket.allCases) { bucket in
                let active = viewModel.selectedBucket == bucket
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        viewModel.selectedBucket = bucket
                    }
                } label: {
                    VStack(spacing: 0) {
                        HStack(spacing: 6) {
                            Text(bucket.titleKey)
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundStyle(active ? ColorTokens.textPrimary : ColorTokens.textSecondary)

                            Text("\(counts[bucket] ?? 0)")
                                .font(.system(size: 10.5, weight: .bold))
                                .foregroundStyle(active ? ColorTokens.textOnAccent : ColorTokens.textTertiary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 1)
                                .background(Capsule().fill(active ? bucket.accentColor : ColorTokens.surfaceInset))
                                .clipShape(Capsule())
                        }
                        .frame(height: 38)

                        Rectangle()
                            .fill(active ? ColorTokens.accentSaved : Color.clear)
                            .frame(height: 2.5)
                            .padding(.horizontal, 12)
                    }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
            }
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(ColorTokens.borderSubtle)
                .frame(height: 1)
        }
    }
}

struct LearnedFilterChips: View {
    @Bindable var viewModel: VocabularyViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(LearnedStabilityFilter.allCases) { filter in
                    let active = viewModel.stabilityFilter == filter
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            viewModel.stabilityFilter = filter
                        }
                    } label: {
                        Text(filter.titleKey)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(active ? ColorTokens.textOnAccent : ColorTokens.textSecondary)
                            .padding(.horizontal, 14)
                            .frame(height: 30)
                            .background(Capsule().fill(active ? ColorTokens.accentLearned : ColorTokens.surfaceInset))
                            .overlay(
                                Capsule().stroke(active ? Color.clear : ColorTokens.borderSubtle, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct VocabularyUndoToast: View {
    let word: VocabularyWord
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(L10n.Vocabulary.removed)
                .foregroundStyle(ColorTokens.textPrimary)
                + Text(" \"\(word.simplifiedHanzi)\"")
                .foregroundStyle(ColorTokens.textPrimary)

            Button(action: action) {
                Text(L10n.Vocabulary.undo)
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundStyle(ColorTokens.accentSaved)
                    .padding(.leading, 8)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(ColorTokens.borderSubtle)
                            .frame(width: 1, height: 18)
                    }
            }
            .buttonStyle(.plain)
        }
        .font(.system(size: 12.5, weight: .medium))
        .padding(.horizontal, 16)
        .frame(height: 42)
        .background(ColorTokens.surfaceElevated)
        .overlay(Capsule().stroke(ColorTokens.borderSubtle, lineWidth: 1))
        .clipShape(Capsule())
        .shadow(color: ColorTokens.overlayScrim.opacity(0.18), radius: 10, x: 0, y: 4)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
