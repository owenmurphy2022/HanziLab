import AVFoundation

@MainActor
final class LearnSpeechPlayer {
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String, slowly: Bool, useTraditional: Bool) {
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: useTraditional ? "zh-TW" : "zh-CN")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * (slowly ? 0.8 : 1)
        synthesizer.speak(utterance)
    }
}
