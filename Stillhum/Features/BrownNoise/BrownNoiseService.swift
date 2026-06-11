import AVFoundation
import Combine

@MainActor
class BrownNoiseService: ObservableObject {
    @Published var isPlaying = false
    @Published var isPaused = false
    @Published var elapsedTime: TimeInterval = 0

    private var audioPlayer: AVAudioPlayer?
    private var timer: AnyCancellable?
    private var startTime: Date?
    private var pausedElapsedTime: TimeInterval = 0

    private let noiseFileName = "brown_noise"
    private let noiseFileExtension = "wav"

    // 8 hours in seconds
    let maxDuration: TimeInterval = 8 * 60 * 60

    private var cancellables = Set<AnyCancellable>()

    // Progress for circular dial (0.0 to 1.0)
    var progress: Double {
        return elapsedTime / maxDuration
    }

    // Remaining time in seconds
    var remainingSeconds: Int {
        return Int(maxDuration - elapsedTime)
    }

    var elapsedTimeString: String {
        let hours = Int(elapsedTime) / 3600
        let minutes = (Int(elapsedTime) % 3600) / 60
        let seconds = Int(elapsedTime) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    var remainingTimeString: String {
        let remaining = maxDuration - elapsedTime
        let hours = Int(remaining) / 3600
        let minutes = (Int(remaining) % 3600) / 60
        return String(format: "%dh %dm remaining", hours, minutes)
    }

    init() {
        prepareAudio()
        setupCoordinatorCallbacks()
        setupInterruptionHandling()
    }

    private func setupCoordinatorCallbacks() {
        AudioCoordinator.shared.onStopBrownNoise = { [weak self] in
            self?.stop()
        }
    }

    private func setupInterruptionHandling() {
        NotificationCenter.default.publisher(for: .audioInterruptionBegan)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                if self?.isPlaying == true && self?.isPaused == false {
                    self?.pause()
                }
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .audioInterruptionEnded)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                if self?.isPaused == true {
                    self?.resume()
                }
            }
            .store(in: &cancellables)
    }

    private func prepareAudio() {
        guard let url = Bundle.main.url(
            forResource: noiseFileName,
            withExtension: noiseFileExtension
        ) else {
            print("Brown noise file not found")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.numberOfLoops = -1
            audioPlayer?.prepareToPlay()
        } catch {
            print("Failed to prepare brown noise: \(error)")
        }
    }

    func play() {
        // Configure audio session first
        try? AudioSessionManager.shared.configureSession()

        // Notify coordinator
        AudioCoordinator.shared.requestStart(.brownNoise)

        audioPlayer?.play()
        isPlaying = true
        isPaused = false
        startTime = Date()
        pausedElapsedTime = 0
        elapsedTime = 0

        startTimer()
    }

    func stop() {
        audioPlayer?.stop()
        audioPlayer?.currentTime = 0
        isPlaying = false
        isPaused = false
        elapsedTime = 0
        pausedElapsedTime = 0
        startTime = nil
        timer?.cancel()
        timer = nil

        AudioCoordinator.shared.featureDidStop(.brownNoise)
    }

    func pause() {
        guard isPlaying && !isPaused else { return }

        audioPlayer?.pause()
        timer?.cancel()
        timer = nil
        isPaused = true
        pausedElapsedTime = elapsedTime
    }

    func resume() {
        guard isPlaying && isPaused else { return }

        audioPlayer?.play()
        isPaused = false
        startTime = Date().addingTimeInterval(-pausedElapsedTime)

        startTimer()
    }

    func togglePause() {
        if isPaused {
            resume()
        } else if isPlaying {
            pause()
        }
    }

    func toggle() {
        if isPlaying {
            stop()
        } else {
            play()
        }
    }

    /// Seek to a specific elapsed time (for slider interaction)
    func seekTo(elapsed: TimeInterval) {
        let clampedElapsed = max(0, min(elapsed, maxDuration))
        elapsedTime = clampedElapsed
        pausedElapsedTime = clampedElapsed
        startTime = Date().addingTimeInterval(-clampedElapsed)

        // Sync audio position (approximate - brown noise is looping anyway)
        if let player = audioPlayer, player.duration > 0 {
            let audioPosition = clampedElapsed.truncatingRemainder(dividingBy: player.duration)
            player.currentTime = audioPosition
        }

        // If we seek to max, stop
        if clampedElapsed >= maxDuration {
            stop()
        }
    }

    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateElapsedTime()
            }
    }

    private func updateElapsedTime() {
        guard let startTime = startTime else { return }

        elapsedTime = Date().timeIntervalSince(startTime)

        // Auto-stop after 8 hours
        if elapsedTime >= maxDuration {
            stop()
        }
    }
}
