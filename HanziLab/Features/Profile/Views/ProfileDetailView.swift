import SwiftUI

struct ProfileDetailView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ProfileDetailViewModel()
    @State private var isSocialSheetPresented = false
    @State private var activeSocialTab: ProfileSocialTab = .following
    @State private var isShowingPlaceholder = false

    var body: some View {
        ZStack {
            ColorTokens.bgCanvas.ignoresSafeArea()

            VStack(spacing: 0) {
                navigationBar

                ScrollView(showsIndicators: false) {
                    VStack(spacing: SpacingTokens.sm + 2) {
                        profileHeader
                            .padding(.horizontal, 2)

                        actionButtons
                        trendCard
                        levelProgressCard
                        profileSummary
                    }
                    .padding(.horizontal, SpacingTokens.md)
                    .padding(.top, SpacingTokens.xs)
                    .padding(.bottom, SpacingTokens.xl)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $isSocialSheetPresented) {
            socialSheet
                .presentationDetents([.fraction(0.68), .large])
                .presentationDragIndicator(.hidden)
                .presentationBackground(ColorTokens.bgCanvas)
        }
        .alert(L10n.ProfileDetail.comingSoon, isPresented: $isShowingPlaceholder) {
            Button(L10n.ProfileDetail.close, role: .cancel) {}
        }
    }

    private var navigationBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(L10n.ProfileDetail.back)

            Spacer()

            Text(L10n.ProfileDetail.title)
                .font(TypographyTokens.pageTitle)
                .foregroundStyle(ColorTokens.textPrimary)

            Spacer()

            Button {
                router.pathBinding(for: .me).wrappedValue.append(ProfileRoute.settings)
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(L10n.Settings.title)
        }
        .padding(.horizontal, SpacingTokens.md)
        .frame(height: 44)
    }

    private var profileHeader: some View {
        HStack(spacing: SpacingTokens.sm + 2) {
            ZStack {
                Circle()
                    .stroke(ColorTokens.borderSubtle, lineWidth: 3.5)
                Circle()
                    .trim(from: 0, to: 0.72)
                    .stroke(
                        ColorTokens.accentSaved,
                        style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                Circle()
                    .fill(ColorTokens.accentStreak.opacity(0.22))
                    .frame(width: 56, height: 56)
                    .overlay {
                        Text(String(viewModel.profile.displayName.prefix(1)).uppercased())
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(ColorTokens.textPrimary)
                    }
            }
            .frame(width: 72, height: 72)
            .accessibilityLabel(Text(L10n.ProfileDetail.avatarProgress))

            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.profile.displayName)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                HStack(spacing: SpacingTokens.xxs) {
                    Text(viewModel.profile.handle)
                        .foregroundStyle(ColorTokens.textSecondary)
                    Text("·")
                        .foregroundStyle(ColorTokens.textSecondary)
                    Text(viewModel.profile.currentLevel)
                        .fontWeight(.semibold)
                        .foregroundStyle(ColorTokens.accentSaved)
                }
                .font(TypographyTokens.caption)
                .lineLimit(1)

                HStack(spacing: SpacingTokens.xs) {
                    socialCountButton(
                        tab: .following,
                        count: viewModel.profile.followingCount
                    )
                    socialCountButton(
                        tab: .followers,
                        count: viewModel.profile.followersCount
                    )
                }
                .padding(.top, SpacingTokens.xxs)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, SpacingTokens.xs)
    }

    private func socialCountButton(tab: ProfileSocialTab, count: Int) -> some View {
        Button {
            activeSocialTab = tab
            isSocialSheetPresented = true
        } label: {
            HStack(spacing: 3) {
                Text("\(count)")
                    .fontWeight(.bold)
                    .foregroundStyle(ColorTokens.textPrimary)
                Text(tab == .following ? L10n.ProfileDetail.following : L10n.ProfileDetail.followers)
                    .foregroundStyle(ColorTokens.textSecondary)
            }
            .font(TypographyTokens.caption)
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.titleKey)
    }

    private var actionButtons: some View {
        HStack(spacing: SpacingTokens.xs) {
            Button {
                isShowingPlaceholder = true
            } label: {
                Text(L10n.ProfileDetail.editProfile)
                    .font(TypographyTokens.caption.weight(.semibold))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, SpacingTokens.sm)
                    .background(ColorTokens.surfaceCard)
                    .overlay {
                        Capsule().stroke(ColorTokens.borderSubtle, lineWidth: 1)
                    }
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Button {
                isShowingPlaceholder = true
            } label: {
                Text(L10n.ProfileDetail.shareProfile)
                    .font(TypographyTokens.caption.weight(.semibold))
                    .foregroundStyle(ColorTokens.textOnAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, SpacingTokens.sm)
                    .background(ColorTokens.accentSaved)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var trendCard: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            HStack(alignment: .top, spacing: SpacingTokens.xs) {
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text(L10n.ProfileDetail.trendTitle)
                        .font(TypographyTokens.caption.weight(.semibold))
                        .foregroundStyle(ColorTokens.textSecondary)

                    HStack(alignment: .firstTextBaseline, spacing: SpacingTokens.xxs) {
                        Text("≈ \(viewModel.profile.estimatedKnownWords)")
                            .font(.system(size: 26, weight: .heavy, design: .rounded))
                            .foregroundStyle(ColorTokens.textPrimary)
                        Text(L10n.ProfileDetail.wordUnit)
                            .font(TypographyTokens.caption.weight(.semibold))
                            .foregroundStyle(ColorTokens.textSecondary)
                    }

                    HStack(spacing: 3) {
                        Text(L10n.ProfileDetail.nextTargetPrefix)
                        Text("\(viewModel.profile.wordsToNextLevel)")
                            .fontWeight(.semibold)
                            .foregroundStyle(ColorTokens.accentSaved)
                        Text(L10n.ProfileDetail.nextTargetSuffix)
                    }
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(ColorTokens.textSecondary)
                }

                Spacer(minLength: 0)

                Text(viewModel.profile.growthStatus)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(ColorTokens.accentSaved)
                    .padding(.horizontal, SpacingTokens.xs)
                    .padding(.vertical, SpacingTokens.xxs)
                    .background(ColorTokens.accentSaved.opacity(0.16))
                    .clipShape(Capsule())
                    .fixedSize()
            }

            ProfileTrendChart(values: viewModel.profile.trend)
        }
        .padding(SpacingTokens.md)
        .profileCardStyle()
    }

    private var levelProgressCard: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.md) {
            HStack(alignment: .top, spacing: SpacingTokens.xs) {
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text(L10n.ProfileDetail.hskProgressTitle)
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textPrimary)
                    Text(L10n.ProfileDetail.hskProgressSubtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(ColorTokens.textSecondary)
                }

                Spacer(minLength: 0)

                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("≈ \(viewModel.profile.estimatedKnownWords)")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                    Text(L10n.ProfileDetail.wordUnit)
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(ColorTokens.accentLearned)
            }

            VStack(spacing: SpacingTokens.sm) {
                ForEach(viewModel.profile.levels) { level in
                    ProfileLevelRow(level: level)
                }
            }
        }
        .padding(SpacingTokens.md)
        .profileCardStyle()
    }

    private var profileSummary: some View {
        HStack(spacing: SpacingTokens.xxs) {
            Text(viewModel.profile.joinDate)
            Text("·")
            Text("\(viewModel.profile.currentStreak)")
                .foregroundStyle(ColorTokens.textSecondary)
            Text(L10n.ProfileDetail.streakUnit)
            Text("·")
            Text("\(viewModel.profile.learnedCharacters)")
                .foregroundStyle(ColorTokens.textSecondary)
            Text(L10n.ProfileDetail.learnedUnit)
        }
        .font(.system(size: 11))
        .foregroundStyle(ColorTokens.textTertiary)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, SpacingTokens.xxs)
    }

    private var socialSheet: some View {
        VStack(spacing: SpacingTokens.md) {
            Capsule()
                .fill(ColorTokens.borderSubtle)
                .frame(width: 38, height: 4)
                .padding(.top, SpacingTokens.xs)

            HStack {
                Text(viewModel.profile.handle)
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
                Spacer()
                Button {
                    isSocialSheetPresented = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(ColorTokens.surfaceCard)
                        .clipShape(Circle())
                }
                .accessibilityLabel(L10n.ProfileDetail.close)
            }

            HStack(spacing: SpacingTokens.xxs) {
                ForEach(ProfileSocialTab.allCases) { tab in
                    Button {
                        activeSocialTab = tab
                    } label: {
                        HStack(spacing: SpacingTokens.xxs) {
                            Text("\(count(for: tab))")
                                .fontWeight(.bold)
                            Text(tab.titleKey)
                        }
                        .font(TypographyTokens.body.weight(.semibold))
                        .foregroundStyle(activeSocialTab == tab ? ColorTokens.textOnAccent : ColorTokens.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, SpacingTokens.xs)
                        .background(activeSocialTab == tab ? ColorTokens.accentSaved : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.compactCard))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(SpacingTokens.xxs)
            .background(ColorTokens.surfaceCard)
            .overlay {
                RoundedRectangle(cornerRadius: RadiusTokens.compactCard)
                    .stroke(ColorTokens.borderSubtle, lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.compactCard))

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: SpacingTokens.xs) {
                    ForEach(viewModel.people(for: activeSocialTab)) { person in
                        ProfilePersonRow(person: person) {
                            viewModel.toggleFollowing(for: person)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.bottom, SpacingTokens.md)
    }

    private func count(for tab: ProfileSocialTab) -> Int {
        switch tab {
        case .following: return viewModel.profile.followingCount
        case .followers: return viewModel.profile.followersCount
        }
    }
}

private struct ProfileLevelRow: View {
    let level: ProfileLevelProgress

    private var accent: Color {
        switch level.level {
        case "HSK 1", "HSK 2": return ColorTokens.accentLearned
        case "HSK 3": return ColorTokens.accentReview
        case "HSK 4": return ColorTokens.accentPreferences
        case "HSK 5": return ColorTokens.accentReading
        case "HSK 6": return ColorTokens.accentStreak
        default: return ColorTokens.accentSaved
        }
    }

    var body: some View {
        HStack(spacing: SpacingTokens.xs) {
            Text(level.level)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(ColorTokens.textPrimary)
                .frame(width: 58, alignment: .leading)

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(ColorTokens.bgCanvas)
                    Capsule()
                        .fill(accent)
                        .frame(width: proxy.size.width * CGFloat(min(1, max(0, level.progress))))
                }
            }
            .frame(height: 10)

            Text("\(level.learned)/\(level.total)")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(ColorTokens.textSecondary)
                .monospacedDigit()
                .frame(width: 62, alignment: .trailing)
        }
    }
}

private struct ProfilePersonRow: View {
    let person: ProfilePerson
    let onToggleFollowing: () -> Void

    private var accent: Color {
        switch person.accent {
        case .streak: return ColorTokens.accentStreak
        case .review: return ColorTokens.accentReview
        case .learned: return ColorTokens.accentLearned
        case .preferences: return ColorTokens.accentPreferences
        case .saved: return ColorTokens.accentSaved
        }
    }

    var body: some View {
        HStack(spacing: SpacingTokens.xs) {
            Circle()
                .fill(accent)
                .frame(width: 38, height: 38)
                .overlay {
                    Text(String(person.name.prefix(1)))
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(ColorTokens.textOnAccent)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(person.name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(ColorTokens.textPrimary)
                Text("\(person.handle) · \(person.level)")
                    .font(.system(size: 11))
                    .foregroundStyle(ColorTokens.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            Button(action: onToggleFollowing) {
                Text(person.isFollowing ? L10n.ProfileDetail.followedAction : L10n.ProfileDetail.followingAction)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(person.isFollowing ? ColorTokens.textSecondary : ColorTokens.textOnAccent)
                    .padding(.horizontal, SpacingTokens.sm)
                    .padding(.vertical, SpacingTokens.xs)
                    .background(person.isFollowing ? Color.clear : ColorTokens.accentSaved)
                    .overlay {
                        Capsule().stroke(
                            person.isFollowing ? ColorTokens.borderSubtle : ColorTokens.accentSaved,
                            lineWidth: 1
                        )
                    }
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, SpacingTokens.sm)
        .padding(.vertical, SpacingTokens.xs)
        .background(ColorTokens.surfaceCard)
        .overlay {
            RoundedRectangle(cornerRadius: RadiusTokens.compactCard)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.compactCard))
    }
}

private struct ProfileTrendChart: View {
    let values: [Double]

    private let referenceLevels: [(String, CGFloat, Bool)] = [
        ("HSK 3", 0.12, false),
        ("HSK 2", 0.44, true),
        ("HSK 1", 0.82, false)
    ]

    var body: some View {
        GeometryReader { proxy in
            let labelWidth: CGFloat = 40
            let plotWidth = proxy.size.width - labelWidth
            let plotHeight = proxy.size.height - 22

            ZStack(alignment: .topLeading) {
                ForEach(Array(referenceLevels.enumerated()), id: \.offset) { _, reference in
                    Path { path in
                        let y = plotHeight * reference.1
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: plotWidth, y: y))
                    }
                    .stroke(
                        reference.2 ? ColorTokens.accentSaved.opacity(0.55) : ColorTokens.borderSubtle,
                        style: StrokeStyle(lineWidth: 1, dash: [4, 4])
                    )
                }

                TrendAreaShape(values: values)
                    .fill(
                        LinearGradient(
                            colors: [ColorTokens.accentSaved.opacity(0.28), ColorTokens.accentSaved.opacity(0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: plotWidth, height: plotHeight)

                TrendLineShape(values: values)
                    .stroke(ColorTokens.accentSaved, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .frame(width: plotWidth, height: plotHeight)

                if let lastValue = values.last {
                    Circle()
                        .fill(ColorTokens.accentSaved)
                        .frame(width: 9, height: 9)
                        .overlay {
                            Circle().stroke(ColorTokens.surfaceCard, lineWidth: 2)
                        }
                        .position(
                            x: plotWidth,
                            y: plotHeight * (1 - lastValue)
                        )
                }

                ForEach(Array(referenceLevels.enumerated()), id: \.offset) { _, reference in
                    Text(reference.0)
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(reference.2 ? ColorTokens.accentSaved : ColorTokens.textTertiary)
                        .position(
                            x: plotWidth + labelWidth / 2,
                            y: plotHeight * reference.1
                        )
                }

                HStack {
                    Text(L10n.ProfileDetail.monthAugust)
                    Spacer()
                    Text(L10n.ProfileDetail.monthOctober)
                    Spacer()
                    Text(L10n.ProfileDetail.monthNovember)
                    Spacer()
                    Text(L10n.ProfileDetail.today)
                }
                .font(.system(size: 9))
                .foregroundStyle(ColorTokens.textTertiary)
                .frame(width: plotWidth)
                .position(x: plotWidth / 2, y: plotHeight + 11)
            }
        }
        .frame(height: 148)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L10n.ProfileDetail.trendChartAccessibility)
    }
}

private struct TrendLineShape: Shape {
    let values: [Double]

    func path(in rect: CGRect) -> Path {
        makeTrendPath(values: values, in: rect, closesToBaseline: false)
    }
}

private struct TrendAreaShape: Shape {
    let values: [Double]

    func path(in rect: CGRect) -> Path {
        makeTrendPath(values: values, in: rect, closesToBaseline: true)
    }
}

private func makeTrendPath(values: [Double], in rect: CGRect, closesToBaseline: Bool) -> Path {
    guard values.count > 1 else { return Path() }

    let points = values.enumerated().map { index, value in
        CGPoint(
            x: rect.width * CGFloat(index) / CGFloat(values.count - 1),
            y: rect.height * (1 - CGFloat(value))
        )
    }
    var path = Path()
    path.move(to: points[0])

    for index in 1..<points.count {
        let previous = points[index - 1]
        let point = points[index]
        let deltaX = point.x - previous.x
        path.addCurve(
            to: point,
            control1: CGPoint(x: previous.x + deltaX * 0.45, y: previous.y),
            control2: CGPoint(x: previous.x + deltaX * 0.55, y: point.y)
        )
    }

    if closesToBaseline {
        path.addLine(to: CGPoint(x: points[points.count - 1].x, y: rect.height))
        path.addLine(to: CGPoint(x: points[0].x, y: rect.height))
        path.closeSubpath()
    }
    return path
}

private extension View {
    func profileCardStyle() -> some View {
        background(ColorTokens.surfaceCard)
            .overlay {
                RoundedRectangle(cornerRadius: RadiusTokens.card)
                    .stroke(ColorTokens.borderSubtle, lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
    }
}
