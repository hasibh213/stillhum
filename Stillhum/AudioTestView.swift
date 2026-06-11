import SwiftUI
import AVFoundation

struct AudioTestView: View {
    @State private var audioPlayer: AVAudioPlayer?
    @State private var isPlaying = false
    @State private var statusMessage = "Ready to test audio"

    var body: some View {
        VStack(spacing: 30) {
            Text("Audio Foundation Test")
                .font(.title)
                .padding()

            Text(statusMessage)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()

            Button(action: {
                if isPlaying {
                    stopSound()
                } else {
                    playSound()
                }
            }) {
                Text(isPlaying ? "Stop Sound" : "Play Sound")
                    .font(.title2)
                    .frame(width: 200, height: 56)
                    .background(isPlaying ? Color.red : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(28)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Test Checklist:")
                    .font(.headline)
                    .padding(.top)

                Group {
                    Text("✓ AUDIO-01: Sound with silent switch OFF")
                    Text("✓ AUDIO-02: Sound with silent switch ON")
                    Text("✓ AUDIO-03: Sound when screen locked")
                    Text("✓ AUDIO-04: Sound in background")
                    Text("✓ AUDIO-05: Sound during DND")
                    Text("✓ AUDIO-06: Resume after phone call")
                    Text("✓ AUDIO-07: No network required")
                    Text("✓ AUDIO-08: Headphone disconnect pauses")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .padding()

            Spacer()
        }
        .padding()
        .onAppear {
            try? AudioSessionManager.shared.configureSession()
            setupAudioPlayer()
            setupNotifications()
        }
    }

    private func setupAudioPlayer() {
        // Try to load a test sound file
        guard let url = Bundle.main.url(forResource: "test_sound", withExtension: "wav") else {
            statusMessage = "⚠️ test_sound.wav not found in bundle"
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            statusMessage = "Ready to test audio (test_sound.wav loaded)"
        } catch {
            statusMessage = "Error loading audio: \(error.localizedDescription)"
        }
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            forName: .audioInterruptionBegan,
            object: nil,
            queue: .main
        ) { _ in
            statusMessage = "Audio interrupted (phone call, etc.)"
            isPlaying = false
        }

        NotificationCenter.default.addObserver(
            forName: .audioInterruptionEnded,
            object: nil,
            queue: .main
        ) { _ in
            statusMessage = "Interruption ended - can resume"
        }

        NotificationCenter.default.addObserver(
            forName: .audioRouteChangedToSpeaker,
            object: nil,
            queue: .main
        ) { _ in
            statusMessage = "🎧 Headphones unplugged - audio paused"
            stopSound()
        }
    }

    private func playSound() {
        audioPlayer?.play()
        isPlaying = true
        statusMessage = "Playing sound..."
    }

    private func stopSound() {
        audioPlayer?.stop()
        audioPlayer?.currentTime = 0
        isPlaying = false
        statusMessage = "Sound stopped"
    }
}

#Preview {
    AudioTestView()
}
