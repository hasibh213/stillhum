import AVFoundation

class SilencePlayer {
    private var audioPlayer: AVAudioPlayer?
    private let silenceFileName = "silence"
    private let silenceFileExtension = "wav"

    var isPlaying: Bool {
        return audioPlayer?.isPlaying ?? false
    }

    init() {
        prepareSilence()
    }

    private func prepareSilence() {
        guard let url = Bundle.main.url(
            forResource: silenceFileName,
            withExtension: silenceFileExtension
        ) else {
            print("Silence file not found - CRITICAL: Background execution will fail!")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.numberOfLoops = -1  // Loop indefinitely
            audioPlayer?.volume = 0.0        // Completely silent (belt and suspenders)
            audioPlayer?.prepareToPlay()
        } catch {
            print("Failed to prepare silence: \(error)")
        }
    }

    func startLoop() {
        audioPlayer?.play()
    }

    func stopLoop() {
        audioPlayer?.stop()
        audioPlayer?.currentTime = 0
    }
}
