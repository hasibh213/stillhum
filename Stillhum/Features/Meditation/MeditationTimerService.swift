import Foundation
import Combine

enum MeditationPhase {
    case idle
    case active      // Timer running (includes gong sequences)
    case paused
    case complete
}

@MainActor
class MeditationTimerService: ObservableObject {
    @Published var phase: MeditationPhase = .idle
    @Published var remainingSeconds: Int = 0
    @Published var selectedDuration: MeditationDuration = .min10

    private var timer: AnyCancellable?
    private let gongPlayer = GongPlayer()
    private let silencePlayer = SilencePlayer()

    private var cancellables = Set<AnyCancellable>()
    private var hasPlayedStartGongs = false
    private var hasStartedEndGongs = false

    // For progress calculation
    var totalDuration: Int {
        return selectedDuration.rawValue
    }

    var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return 1.0 - (Double(remainingSeconds) / Double(totalDuration))
    }

    var displayTime: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var isActive: Bool {
        return phase == .active
    }

    init() {
        setupCoordinatorCallbacks()
        setupInterruptionHandling()
    }

    private func setupCoordinatorCallbacks() {
        AudioCoordinator.shared.onStopMeditation = { [weak self] in
            self?.stop()
        }
    }

    private func setupInterruptionHandling() {
        NotificationCenter.default.publisher(for: .audioInterruptionBegan)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                if self?.phase == .active {
                    self?.pause()
                }
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .audioInterruptionEnded)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                if self?.phase == .paused {
                    self?.resume()
                }
            }
            .store(in: &cancellables)
    }

    func start() {
        // Configure audio session first
        try? AudioSessionManager.shared.configureSession()

        // Notify coordinator
        AudioCoordinator.shared.requestStart(.meditation)

        // Reset state
        hasPlayedStartGongs = false
        hasStartedEndGongs = false

        // Set initial state - timer starts IMMEDIATELY
        phase = .active
        remainingSeconds = selectedDuration.rawValue

        // Start silence loop for background execution
        silencePlayer.startLoop()

        // Start the timer immediately
        startTimer()

        // Play start gongs (they play while timer is running)
        gongPlayer.playStartSequence { [weak self] in
            self?.hasPlayedStartGongs = true
        }
    }

    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    func pause() {
        guard phase == .active else { return }

        timer?.cancel()
        timer = nil
        silencePlayer.stopLoop()
        gongPlayer.pause()
        phase = .paused
    }

    func resume() {
        guard phase == .paused else { return }

        phase = .active
        silencePlayer.startLoop()
        // Only resume gongs if they were actually playing when paused
        if gongPlayer.isPlayingSequence {
            gongPlayer.resume()
        }
        startTimer()
    }

    func togglePause() {
        if phase == .active {
            pause()
        } else if phase == .paused {
            resume()
        }
    }

    /// Seek to a specific time (for slider interaction)
    func seekTo(seconds: Int) {
        let clampedSeconds = max(0, min(seconds, totalDuration))
        remainingSeconds = clampedSeconds

        // Stop any currently playing gongs when seeking
        gongPlayer.stopAll()

        // Reset gong flags based on new position
        let endGongStartTime = Int(ceil(gongPlayer.totalSequenceDuration))
        let startGongEndTime = Int(ceil(gongPlayer.totalSequenceDuration))
        let elapsedTime = totalDuration - clampedSeconds

        // If we're past the start gong period, mark as played
        hasPlayedStartGongs = elapsedTime >= startGongEndTime

        // If we seek to 0, complete immediately
        if clampedSeconds == 0 && (phase == .active || phase == .paused) {
            hasStartedEndGongs = true
            complete()
            return
        }

        // If we seek into the end gong zone, start the end gongs
        if clampedSeconds <= endGongStartTime && clampedSeconds > 0 && phase == .active {
            hasStartedEndGongs = true
            gongPlayer.playEndSequence { [weak self] in
                self?.complete()
            }
        } else {
            // Outside the end gong zone
            hasStartedEndGongs = false
        }
    }

    private func tick() {
        guard remainingSeconds > 0 else {
            return
        }

        remainingSeconds -= 1

        // Check if it's time to start ending gongs
        let endGongStartTime = Int(ceil(gongPlayer.totalSequenceDuration))

        if remainingSeconds == endGongStartTime && !hasStartedEndGongs {
            hasStartedEndGongs = true
            gongPlayer.playEndSequence { [weak self] in
                self?.complete()
            }
        }

        if remainingSeconds == 0 && !hasStartedEndGongs {
            // Edge case: duration shorter than gong sequence
            complete()
        }
    }

    private func complete() {
        timer?.cancel()
        timer = nil
        silencePlayer.stopLoop()
        gongPlayer.stopAll()
        phase = .complete
        remainingSeconds = 0

        AudioCoordinator.shared.featureDidStop(.meditation)
    }

    func stop() {
        timer?.cancel()
        timer = nil
        gongPlayer.stopAll()
        silencePlayer.stopLoop()
        phase = .idle
        remainingSeconds = 0
        hasPlayedStartGongs = false
        hasStartedEndGongs = false

        AudioCoordinator.shared.featureDidStop(.meditation)
    }
}
