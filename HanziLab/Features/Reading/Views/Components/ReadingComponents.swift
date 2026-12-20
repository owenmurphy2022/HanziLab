import SwiftUI

struct ReadingSubtabPicker: View {
    @Binding var selection: ReadingSection

    var body: some View {
        HStack(spacing: 0) {
            ForEach(ReadingSection.allCases) { section in
                Button {
                    selection = section
                } label: {
                    Text(section.titleKey)
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(selection == section ? ColorTokens.accentSaved : ColorTokens.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, SpacingTokens.sm)
                        .overlay(alignment: .bottom) {
                            if selection == section {
                                Rectangle()
                                    .fill(ColorTokens.accentSaved)
                                    .frame(height: 2)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == section ? .isSelected : [])
            }
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(ColorTokens.borderSubtle)
                .frame(height: 1)
                .allowsHitTesting(false)
        }
    }
}

struct ReadingDateBadge: View {
    let date: Date
    let isRead: Bool
    var includesTime = false

    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: SpacingTokens.xs) {
            ZStack {
                Circle()
                    .fill(isRead ? ColorTokens.accentReading : Color.clear)
                Circle()
                    .stroke(isRead ? Color.clear : ColorTokens.textTertiary, lineWidth: 1.5)
                if isRead {
                    Image(systemName: "checkmark")
                        .font(TypographyTokens.caption.weight(.bold))
                        .foregroundStyle(ColorTokens.textOnAccent)
                }
            }
            .frame(width: SpacingTokens.md, height: SpacingTokens.md)
            .accessibilityHidden(true)

            dateText
                .font(TypographyTokens.caption.weight(.bold))
                .tracking(0.5)
                .foregroundStyle(ColorTokens.textSecondary)
                .textCase(.uppercase)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isToday ? Text(L10n.Reading.today) : Text(verbatim: dateLabel))
        .accessibilityValue(isRead ? Text(L10n.Reading.readStatus) : Text(L10n.Reading.unreadStatus))
    }

    @ViewBuilder
    private var dateText: some View {
        if isToday {
            Text(L10n.Reading.today)
        } else {
            Text(verbatim: dateLabel)
        }
    }

    private var isToday: Bool {
        !includesTime && Calendar.current.isDateInToday(date)
    }

    private var dateLabel: String {
        let dateStyle = Date.FormatStyle()
            .month(.abbreviated)
            .day()
        let style = includesTime ? dateStyle.hour() : dateStyle
        return date.formatted(style.locale(locale))
    }
}

struct ReadingReadButton: View {
    let isRead: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(L10n.Reading.read, systemImage: isRead ? "checkmark" : "checkmark.circle.fill")
                .font(TypographyTokens.cardTitle)
                .foregroundStyle(isRead ? ColorTokens.accentLearned : ColorTokens.textOnAccent)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .background(isRead ? ColorTokens.surfaceInset : ColorTokens.accentReading)
                .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))
                .overlay {
                    RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                        .stroke(isRead ? ColorTokens.accentLearned.opacity(0.4) : Color.clear, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityValue(isRead ? Text(L10n.Reading.readStatus) : Text(L10n.Reading.unreadStatus))
    }
}
