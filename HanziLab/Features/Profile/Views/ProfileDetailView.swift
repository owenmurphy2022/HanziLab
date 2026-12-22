import SwiftUI

struct ProfileDetailView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ProfileDetailViewModel
    @State private var showConnections = false

    init(repository: ProfileRepositoryProtocol = MockProfileRepository()) {
        _viewModel = State(initialValue: ProfileDetailViewModel(repository: repository))
    }

    var body: some View {
        ZStack {
            ColorTokens.bgCanvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: SpacingTokens.md) {
                    identityHeader
                    profileActions
                    vocabularyTrendCard
                    hskProgressCard
                    studySummary
                }
                .padding(.horizontal, SpacingTokens.md)
                .padding(.top, SpacingTokens.xs)
                .padding(.bottom, SpacingTokens.xl)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            navigationBar
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showConnections) {
            ProfileConnectionsSheet(viewModel: viewModel)
                .presentationDetents([.fraction(0.68), .large])
                .presentationDragIndicator(.hidden)
                .presentationCornerRadius(26)
        }
    }

    private var navigationBar: some View {
        ZStack {
            Text(L10n.ProfileDetail.title)
                .font(TypographyTokens.pageTitle)
                .foregroundStyle(ColorTokens.textPrimary)

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(ColorTokens.textPrimary)
                        .frame(width: 36, height: 36)
                }
                .accessibilityLabel(L10n.ProfileDetail.back)

                Spacer()

                Button {
                    router.pathBinding(for: .me).wrappedValue.append(ProfileRoute.settings)
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(ColorTokens.textPrimary)
                        .frame(width: 36, height: 36)
                }
                .accessibilityLabel(L10n.ProfileDetail.settings)
            }
            .padding(.horizontal, SpacingTokens.md)
        }
        .frame(height: 44)
        .background(ColorTokens.bgCanvas)
    }

    private var identityHeader: some View {
        HStack(spacing: SpacingTokens.md) {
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
                Text(String(viewModel.profile.displayName.prefix(1)).uppercased())
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(ColorTokens.textPrimary)
            }
            .frame(width: 72, height: 72)
            .accessibilityLabel(L10n.ProfileDetail.avatarProgress)

            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                Text(viewModel.profile.displayName)
                    .font(TypographyTokens.cardTitle)
                    .foregroundStyle(ColorTokens.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                HStack(spacing: SpacingTokens.xxs) {
                    Text(viewModel.profile.handle)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text("·")
                        .foregroundStyle(ColorTokens.textTertiary)
                    Text("profile.detail.hsk \(viewModel.profile.currentHSKLevel)")
                        .fontWeight(.semibold)
                        .foregroundStyle(ColorTokens.accentSaved)
                        .lineLimit(1)
                }
                .font(TypographyTokens.caption)

                HStack(spacing: SpacingTokens.md) {
                    connectionCount(
                        count: viewModel.profile.followingCount,
                        label: L10n.ProfileDetail.following,
                        list: .following
                    )
                    connectionCount(
                        count: viewModel.profile.followerCount,
                        label: L10n.ProfileDetail.followers,
                        list: .followers
                    )
                }
                .padding(.top, 2)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 2)
        .padding(.vertical, SpacingTokens.xs)
    }

    private func connectionCount(
        count: Int,
        label: LocalizedStringKey,
        list: ProfileConnectionList
    ) -> some View {
        Button {
            viewModel.selectConnections(list)
            showConnections = true
        } label: {
            HStack(spacing: 3) {
                Text(count, format: .number)
                    .fontWeight(.bold)
                    .foregroundStyle(ColorTokens.textPrimary)
                Text(label)
                    .foregroundStyle(ColorTokens.textSecondary)
            }
            .font(TypographyTokens.caption)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var profileActions: some View {
        HStack(spacing: SpacingTokens.sm) {
            Button {} label: {
                Text(L10n.ProfileDetail.editProfile)
                    .font(TypographyTokens.caption.weight(.semibold))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, SpacingTokens.sm)
                    .background(ColorTokens.surfaceCard)
                    .overlay(
                        Capsule().stroke(ColorTokens.borderSubtle, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)

            Button {} label: {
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

    private var vocabularyTrendCard: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.md) {
            HStack(alignment: .top, spacing: SpacingTokens.xs) {
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text(L10n.ProfileDetail.trendTitle)
                        .font(TypographyTokens.caption.weight(.semibold))
                        .foregroundStyle(ColorTokens.textSecondary)
                    HStack(alignment: .firstTextBaseline, spacing: SpacingTokens.xxs) {
                        Text("≈ \(viewModel.profile.estimatedKnownWords)")
                            .font(.system(size: 26, weight: .heavy, design: .rounded))
                            .foregroundStyle(ColorTokens.textPrimary)
                        Text(L10n.ProfileDetail.wordsUnit)
                            .font(TypographyTokens.body.weight(.semibold))
                            .foregroundStyle(ColorTokens.textSecondary)
                    }
                    Text("profile.detail.distance \(viewModel.profile.nextHSKTarget - viewModel.profile.estimatedKnownWords)")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                }

                Spacer(minLength: SpacingTokens.xxs)

                Text(L10n.ProfileDetail.growing)
                    .font(TypographyTokens.caption.weight(.bold))
                    .foregroundStyle(ColorTokens.accentSaved)
                    .padding(.horizontal, SpacingTokens.sm)
                    .padding(.vertical, SpacingTokens.xxs)
                    .background(ColorTokens.accentSaved.opacity(0.14))
                    .clipShape(Capsule())
                    .fixedSize()
            }

            ProfileVocabularyChart(points: viewModel.profile.trend)
                .frame(height: 156)
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.surfaceCard)
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
    }

    private var hskProgressCard: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.md) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text(L10n.ProfileDetail.progressTitle)
                        .font(TypographyTokens.cardTitle)
                        .foregroundStyle(ColorTokens.textPrimary)
                    Text(L10n.ProfileDetail.progressSubtitle)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                }
                Spacer(minLength: SpacingTokens.xxs)
                Text("≈ \(viewModel.profile.estimatedKnownWords) \(L10n.ProfileDetail.wordsUnit)")
                    .font(TypographyTokens.caption.weight(.heavy))
                    .foregroundStyle(ColorTokens.accentLearned)
                    .fixedSize()
            }

            VStack(spacing: SpacingTokens.sm) {
                ForEach(viewModel.profile.levels) { level in
                    HSKProgressRow(progress: level)
                }
            }
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.surfaceCard)
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.card)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.card))
    }

    private var studySummary: some View {
        HStack(spacing: SpacingTokens.xs) {
            Text("profile.detail.joinedDate \(viewModel.profile.joinDate, format: .dateTime.year().month(.abbreviated))")
                .foregroundStyle(ColorTokens.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            summaryDivider
            Text("profile.detail.streakSummary \(viewModel.profile.currentStreak)")
                .foregroundStyle(ColorTokens.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            summaryDivider
            Text("profile.detail.learnedSummary \(viewModel.profile.learnedCharacters)")
                .foregroundStyle(ColorTokens.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .font(TypographyTokens.caption)
        .foregroundStyle(ColorTokens.textTertiary)
        .frame(maxWidth: .infinity)
        .padding(.top, SpacingTokens.xxs)
    }

    private var summaryDivider: some View {
        Circle()
            .fill(ColorTokens.textTertiary)
            .frame(width: 3, height: 3)
    }

}

private struct ProfileVocabularyChart: View {
    let points: [ProfileTrendPoint]

    private let guideLevels: [(value: CGFloat, label: LocalizedStringKey)] = [
        (34, "profile.detail.hskOne"),
        (62, "profile.detail.hskTwo"),
        (91, "profile.detail.hskThree")
    ]

    var body: some View {
        VStack(spacing: SpacingTokens.xxs) {
            GeometryReader { geometry in
                let plotWidth = max(0, geometry.size.width - 42)
                let plotSize = CGSize(width: plotWidth, height: geometry.size.height - 18)
                ZStack(alignment: .topLeading) {
                    ForEach(Array(guideLevels.enumerated()), id: \.offset) { item in
                        let guide = item.element
                        let y = plotSize.height * (1 - guide.value / 100)
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: plotWidth, y: y))
                        }
                        .stroke(
                            guide.value == 62 ? ColorTokens.accentSaved.opacity(0.55) : ColorTokens.borderSubtle,
                            style: StrokeStyle(lineWidth: 1, dash: [4, 4])
                        )

                        Text(guide.label)
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(guide.value == 62 ? ColorTokens.accentSaved : ColorTokens.textTertiary)
                            .position(x: plotWidth + 21, y: y)
                    }

                    ProfileTrendShape(values: points.map(\.value), closesToBottom: true)
                        .fill(
                            LinearGradient(
                                colors: [ColorTokens.accentSaved.opacity(0.28), ColorTokens.accentSaved.opacity(0)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: plotWidth, height: plotSize.height)

                    ProfileTrendShape(values: points.map(\.value), closesToBottom: false)
                        .stroke(
                            ColorTokens.accentSaved,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                        .frame(width: plotWidth, height: plotSize.height)

                    if let last = points.last {
                        Circle()
                            .fill(ColorTokens.accentSaved)
                            .frame(width: 9, height: 9)
                            .overlay(Circle().stroke(ColorTokens.surfaceCard, lineWidth: 2))
                            .position(
                                x: plotWidth,
                                y: plotSize.height * (1 - CGFloat(last.value) / 100)
                            )
                    }
                }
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
            .font(.system(size: 9, weight: .medium))
            .foregroundStyle(ColorTokens.textTertiary)
        }
    }
}

private struct ProfileTrendShape: Shape {
    let values: [Double]
    let closesToBottom: Bool

    func path(in rect: CGRect) -> Path {
        guard !values.isEmpty else { return Path() }
        let points = values.enumerated().map { index, value in
            CGPoint(
                x: rect.width * CGFloat(index) / CGFloat(max(values.count - 1, 1)),
                y: rect.height * (1 - CGFloat(value) / 100)
            )
        }

        var path = Path()
        path.move(to: points[0])
        for index in 1..<points.count {
            let previous = points[index - 1]
            let current = points[index]
            let midpoint = (previous.x + current.x) / 2
            path.addCurve(
                to: current,
                control1: CGPoint(x: midpoint, y: previous.y),
                control2: CGPoint(x: midpoint, y: current.y)
            )
        }
        if closesToBottom {
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }
}

private struct HSKProgressRow: View {
    let progress: ProfileLevelProgress

    private let colors = [
        ColorTokens.accentLearned,
        ColorTokens.accentReview,
        ColorTokens.accentPreferences,
        ColorTokens.accentReading,
        ColorTokens.accentStreak,
        ColorTokens.accentSaved
    ]

    var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            Text(progress.level)
                .font(TypographyTokens.caption.weight(.bold))
                .foregroundStyle(ColorTokens.textPrimary)
                .frame(width: 54, alignment: .leading)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(ColorTokens.bgCanvas)
                    Capsule()
                        .fill(colors[progress.colorIndex])
                        .frame(width: geometry.size.width * min(max(progress.progress, 0), 1))
                }
            }
            .frame(height: 10)

            Text("\(progress.learned)/\(progress.total)")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(ColorTokens.textSecondary)
                .monospacedDigit()
                .frame(width: 62, alignment: .trailing)
        }
        .frame(height: 14)
    }
}

private struct ProfileConnectionsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: ProfileDetailViewModel

    private let avatarColors = [
        ColorTokens.accentLearned,
        ColorTokens.accentReview,
        ColorTokens.accentPreferences,
        ColorTokens.accentReading,
        ColorTokens.accentStreak,
        ColorTokens.accentSaved
    ]

    var body: some View {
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
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(ColorTokens.surfaceCard)
                        .clipShape(Circle())
                }
                .accessibilityLabel(L10n.ProfileDetail.close)
            }

            HStack(spacing: SpacingTokens.xxs) {
                connectionTab(.following, title: L10n.ProfileDetail.following, count: viewModel.profile.followingCount)
                connectionTab(.followers, title: L10n.ProfileDetail.followers, count: viewModel.profile.followerCount)
            }
            .padding(SpacingTokens.xxs)
            .background(ColorTokens.surfaceCard)
            .overlay(
                RoundedRectangle(cornerRadius: RadiusTokens.iconBadge)
                    .stroke(ColorTokens.borderSubtle, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.iconBadge))

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: SpacingTokens.xs) {
                    ForEach(viewModel.displayedConnections) { connection in
                        connectionRow(connection)
                    }
                }
                .padding(.bottom, SpacingTokens.md)
            }
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.bottom, SpacingTokens.sm)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(ColorTokens.bgCanvas.ignoresSafeArea())
    }

    private func connectionTab(
        _ list: ProfileConnectionList,
        title: LocalizedStringKey,
        count: Int
    ) -> some View {
        let isSelected = viewModel.selectedConnectionList == list
        return Button {
            viewModel.selectConnections(list)
        } label: {
            HStack(spacing: SpacingTokens.xxs) {
                Text(title)
                Text(count, format: .number)
            }
            .font(TypographyTokens.caption.weight(.semibold))
            .foregroundStyle(isSelected ? ColorTokens.textOnAccent : ColorTokens.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, SpacingTokens.xs)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: RadiusTokens.compactCard)
                        .fill(ColorTokens.accentSaved)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func connectionRow(_ connection: ProfileConnection) -> some View {
        HStack(spacing: SpacingTokens.sm) {
            Circle()
                .fill(avatarColors[connection.colorIndex])
                .frame(width: 38, height: 38)
                .overlay {
                    Text(String(connection.displayName.prefix(1)))
                        .font(TypographyTokens.body.weight(.bold))
                        .foregroundStyle(ColorTokens.textOnAccent)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(connection.displayName)
                    .font(TypographyTokens.caption.weight(.semibold))
                    .foregroundStyle(ColorTokens.textPrimary)
                    .lineLimit(1)
                Text("\(connection.handle) · HSK \(connection.hskLevel)")
                    .font(.system(size: 11))
                    .foregroundStyle(ColorTokens.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: SpacingTokens.xxs)

            Button {
                viewModel.toggleFollowing(for: connection)
            } label: {
                Text(connection.isFollowing ? L10n.ProfileDetail.followingState : L10n.ProfileDetail.follow)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(connection.isFollowing ? ColorTokens.textSecondary : ColorTokens.textOnAccent)
                    .padding(.horizontal, SpacingTokens.sm)
                    .padding(.vertical, SpacingTokens.xs)
                    .background(connection.isFollowing ? Color.clear : ColorTokens.accentSaved)
                    .overlay(
                        Capsule().stroke(
                            connection.isFollowing ? ColorTokens.borderSubtle : ColorTokens.accentSaved,
                            lineWidth: 1
                        )
                    )
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, SpacingTokens.sm)
        .padding(.vertical, SpacingTokens.xs)
        .background(ColorTokens.surfaceCard)
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.compactCard)
                .stroke(ColorTokens.borderSubtle, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.compactCard))
    }
}
