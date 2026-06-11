import SwiftUI

struct MeditationTimerView: View {
    @StateObject private var service = MeditationTimerService()
    @State private var sliderProgress: Double = 0

    var body: some View {
        ZStack {
            ZenBackground()

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 100)

                // Circular progress with timer
                ZStack {
                    DraggableCircularSlider(
                        progress: $sliderProgress,
                        lineWidth: 8,
                        gradient: .zenMeditationGradient,
                        size: 280,
                        onSeek: { newProgress in
                            if service.phase == .active || service.phase == .paused {
                                let newSeconds = Int(Double(service.totalDuration) * (1 - newProgress))
                                service.seekTo(seconds: newSeconds)
                            }
                        },
                        isEnabled: service.phase == .active || service.phase == .paused
                    )
                    .opacity(service.phase == .idle ? 0.4 : 1)

                    // Center content
                    VStack(spacing: 8) {
                        Text(service.displayTime)
                            .font(.zenTimer(60))
                            .foregroundColor(.zenInk)

                        if service.phase == .paused {
                            Text("Paused")
                                .font(.zenText(15))
                                .foregroundColor(.zenInk.opacity(0.6))
                                .tracking(1)
                        }
                    }
                }

                Spacer()
                    .frame(height: 40)

                // Info section
                VStack(spacing: 16) {
                    if service.phase == .idle || service.phase == .complete {
                        Text("Duration")
                            .font(.zenText(20, weight: .medium))
                            .foregroundColor(.zenInk)

                        Picker("Duration", selection: $service.selectedDuration) {
                            ForEach(MeditationDuration.allCases) { duration in
                                Text(duration.displayString)
                                    .foregroundColor(.zenInk)
                                    .tag(duration)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(height: 140)
                        .tint(.zenInk)
                    } else {
                        Text("Meditation")
                            .font(.zenText(20, weight: .medium))
                            .foregroundColor(.zenInk)

                        Spacer()
                            .frame(height: 140)
                    }
                }
                .frame(height: 180)

                Spacer()

                // Control buttons
                HStack(spacing: 24) {
                    if service.phase == .active || service.phase == .paused {
                        Button(action: service.togglePause) {
                            Image(systemName: service.phase == .paused ? "play.fill" : "pause.fill")
                                .font(.system(size: 18))
                        }
                        .buttonStyle(ZenSecondaryButtonStyle())
                    }

                    Button(action: handleButtonTap) {
                        Text(buttonText)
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

    private var buttonText: String {
        switch service.phase {
        case .idle, .complete: return "Begin"
        default: return "End"
        }
    }

    private var buttonColor: Color {
        switch service.phase {
        case .idle, .complete: return .zenSage
        default: return .zenClay
        }
    }

    private func handleButtonTap() {
        switch service.phase {
        case .idle, .complete:
            sliderProgress = 0
            service.start()
        default:
            service.stop()
            sliderProgress = 0
        }
    }
}

#Preview {
    MeditationTimerView()
}
