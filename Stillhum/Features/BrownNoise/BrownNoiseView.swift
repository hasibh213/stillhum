import SwiftUI

struct BrownNoiseView: View {
    @StateObject private var service = BrownNoiseService()
    @State private var sliderProgress: Double = 0

    var body: some View {
        ZStack {
            ZenBackground()

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 100)

                // Circular progress with icon
                ZStack {
                    DraggableCircularSlider(
                        progress: $sliderProgress,
                        lineWidth: 8,
                        gradient: .zenBrownNoiseGradient,
                        size: 280,
                        onSeek: { newProgress in
                            if service.isPlaying {
                                let newElapsed = newProgress * service.maxDuration
                                service.seekTo(elapsed: newElapsed)
                            }
                        },
                        isEnabled: service.isPlaying
                    )
                    .opacity(service.isPlaying ? 1 : 0.4)

                    // Center content
                    VStack(spacing: 8) {
                        if service.isPlaying {
                            Text(service.elapsedTimeString)
                                .font(.zenTimer(60))
                                .foregroundColor(.zenInk)

                            if service.isPaused {
                                Text("Paused")
                                    .font(.zenText(15))
                                    .foregroundColor(.zenInk.opacity(0.6))
                                    .tracking(1)
                            }
                        } else {
                            Image(systemName: "speaker.wave.2")
                                .font(.system(size: 48, weight: .ultraLight))
                                .foregroundColor(.zenInk.opacity(0.6))
                        }
                    }
                }

                Spacer()
                    .frame(height: 40)

                // Info section - matches meditation layout
                VStack(spacing: 16) {
                    Text("Brown Noise")
                        .font(.zenText(20, weight: .medium))
                        .foregroundColor(.zenInk)

                    if service.isPlaying {
                        Text(service.remainingTimeString)
                            .font(.zenText(15))
                            .foregroundColor(.zenInk.opacity(0.6))
                    } else {
                        Text("8 hours")
                            .font(.zenText(15))
                            .foregroundColor(.zenInk.opacity(0.6))
                    }

                    Spacer()
                        .frame(height: 100)
                }
                .frame(height: 180)

                Spacer()

                // Control buttons
                HStack(spacing: 24) {
                    if service.isPlaying {
                        Button(action: service.togglePause) {
                            Image(systemName: service.isPaused ? "play.fill" : "pause.fill")
                                .font(.system(size: 18))
                        }
                        .buttonStyle(ZenSecondaryButtonStyle())
                    }

                    Button(action: handleButtonTap) {
                        Text(service.isPlaying ? "End" : "Begin")
                    }
                    .buttonStyle(ZenPrimaryButtonStyle(color: buttonColor))
                }
                .padding(.bottom, 120)
            }
        }
        .onChange(of: service.progress) { newValue in
            sliderProgress = newValue
        }
        .onAppear {
            sliderProgress = service.progress
        }
    }

    private var buttonColor: Color {
        return service.isPlaying ? .zenClay : .zenSage
    }

    private func handleButtonTap() {
        if service.isPlaying {
            service.stop()
            sliderProgress = 0
        } else {
            sliderProgress = 0
            service.play()
        }
    }
}

#Preview {
    BrownNoiseView()
}
