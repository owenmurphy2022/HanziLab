import SwiftUI

struct ReadingView: View {
    @Environment(AppPreferences.self) private var preferences
    @State private var viewModel: ReadingViewModel
    @State private var speechPlayer = LearnSpeechPlayer()
    @State private var path: [ReadingRoute] = []

    init(repository: ReadingRepositoryProtocol = MockReadingRepository()) {
        _viewModel = State(initialValue: ReadingViewModel(repository: repository))
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack(path: $path) {
            ZStack {
                ColorTokens.bgCanvas.ignoresSafeArea()

                VStack(spacing: 0) {
                    header
                    ReadingSubtabPicker(selection: $viewModel.selectedSection)

                    if viewModel.hasLoaded {
                        content
                    } else {
                        ProgressView()
                            .tint(ColorTokens.accentReading)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ReadingRoute.self) { route in
                switch route {
                case .story(let id):
                    if let story = viewModel.story(withID: id) {
                        ReadingStoryDetailView(
                            initialStory: story,
                            viewModel: viewModel,
                            onSpeak: { text in
                                speechPlayer.speak(
                                    text,
                                    slowly: false,
                                    useTraditional: preferences.useTraditionalCharacters
                                )
                            }
                        )
                    } else {
                        ProgressView()
                            .tint(ColorTokens.accentReading)
                            .background(ColorTokens.bgCanvas.ignoresSafeArea())
                    }
                }
            }
            .alert(
                L10n.Reading.errorTitle,
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.dismissError() } }
                )
            ) {
                Button(L10n.Learn.dismiss, role: .cancel) {
                    viewModel.dismissError()
                }
            } message: {
                Text(verbatim: viewModel.errorMessage ?? "")
            }
            .onAppear(perform: viewModel.loadContentIfNeeded)
        }
    }

    private var header: some View {
        Text(L10n.Reading.title)
            .font(TypographyTokens.pageTitle)
            .foregroundStyle(ColorTokens.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
    }

    private var content: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: SpacingTokens.md) {
                switch viewModel.selectedSection {
                case .stories:
                    ForEach(viewModel.stories) { story in
                        ReadingStoryCard(
                            story: story,
                            useTraditionalCharacters: preferences.useTraditionalCharacters
                        )
                    }
                case .sentences:
                    ForEach(viewModel.sentences) { sentence in
                        ReadingSentenceCard(
                            sentence: sentence,
                            revealStep: viewModel.revealStep(for: sentence.id),
                            useTraditionalCharacters: preferences.useTraditionalCharacters,
                            chineseFont: preferences.chineseFont,
                            onReveal: {
                                withAnimation(.easeInOut(duration: 0.16)) {
                                    viewModel.advanceSentence(sentence)
                                }
                            },
                            onSpeak: {
                                speechPlayer.speak(
                                    sentence.chineseText(useTraditional: preferences.useTraditionalCharacters),
                                    slowly: false,
                                    useTraditional: preferences.useTraditionalCharacters
                                )
                            },
                            onToggleRead: {
                                viewModel.toggleRead(for: sentence)
                            }
                        )
                    }
                }
            }
            .frame(maxWidth: 560)
            .padding(.horizontal, SpacingTokens.md)
            .padding(.top, SpacingTokens.md)
            .padding(.bottom, SpacingTokens.xl)
            .frame(maxWidth: .infinity)
        }
    }
}
