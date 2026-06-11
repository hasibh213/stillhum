import AVFoundation

class GongPlayer {
    private var audioPlayers: [AVAudioPlayer] = []
    private var scheduledWorkItems: [DispatchWorkItem] = []
    private let gongFileName = "gong"
    private let gongFileExtension = "wav"

    // Sound duration (will be set from actual file)
    private(set) var singleGongDuration: TimeInterval = 8.3

    // Timing for 3-gong sequence: t=0, t=6, t=13
    private let firstGongTime: TimeInterval = 0
    private let secondGongTime: TimeInterval = 6
    private let thirdGongTime: TimeInterval = 13

    // Volume levels
    private let loudVolume: Float = 1.0
    private let mediumVolume: Float = 0.66
    private let quietVolume: Float = 0.33

    // Total duration of sequence (last gong start + gong duration)
    var totalSequenceDuration: TimeInterval {
        return thirdGongTime + singleGongDuration
    }

    private var gongURL: URL?
    private var isPaused = false

    // Track if a sequence is actively playing
    private(set) var isPlayingSequence = false

    init() {
        prepareGong()
    }

    private func prepareGong() {
        guard let url = Bundle.main.url(
            forResource: gongFileName,
            withExtension: gongFileExtension
        ) else {
            print("Gong file not found")
            return
        }

        gongURL = url

        // Get actual duration from file
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            singleGongDuration = player.duration
        } catch {
            print("Failed to get gong duration: \(error)")
        }
    }

    private func createPlayer(volume: Float) -> AVAudioPlayer? {
        guard let url = gongURL else { return nil }

        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = volume
            player.prepareToPlay()
            return player
        } catch {
            print("Failed to create gong player: \(error)")
            return nil
        }
    }

    /// Play start sequence: loud → medium → quiet (getting quieter)
    func playStartSequence(completion: @escaping () -> Void) {
        stopAll()
        isPaused = false
        isPlayingSequence = true

        // First gong at t=0 (loudest)
        if let player = createPlayer(volume: loudVolume) {
            audioPlayers.append(player)
            player.play()
        }

        // Second gong at t=6 (medium)
        let work2 = DispatchWorkItem { [weak self] in
            guard let self = self, !self.isPaused else { return }
            if let player = self.createPlayer(volume: self.mediumVolume) {
                self.audioPlayers.append(player)
                player.play()
            }
        }
        scheduledWorkItems.append(work2)
        DispatchQueue.main.asyncAfter(deadline: .now() + secondGongTime, execute: work2)

        // Third gong at t=13 (quietest)
        let work3 = DispatchWorkItem { [weak self] in
            guard let self = self, !self.isPaused else { return }
            if let player = self.createPlayer(volume: self.quietVolume) {
                self.audioPlayers.append(player)
                player.play()
            }
        }
        scheduledWorkItems.append(work3)
        DispatchQueue.main.asyncAfter(deadline: .now() + thirdGongTime, execute: work3)

        // Call completion when final gong finishes and clean up
        let completionWork = DispatchWorkItem { [weak self] in
            self?.isPlayingSequence = false
            self?.audioPlayers.removeAll()
            self?.scheduledWorkItems.removeAll()
            completion()
        }
        scheduledWorkItems.append(completionWork)
        DispatchQueue.main.asyncAfter(deadline: .now() + totalSequenceDuration, execute: completionWork)
    }

    /// Play end sequence: quiet → medium → loud (getting louder)
    func playEndSequence(completion: @escaping () -> Void) {
        stopAll()
        isPaused = false
        isPlayingSequence = true

        // First gong at t=0 (quietest)
        if let player = createPlayer(volume: quietVolume) {
            audioPlayers.append(player)
            player.play()
        }

        // Second gong at t=6 (medium)
        let work2 = DispatchWorkItem { [weak self] in
            guard let self = self, !self.isPaused else { return }
            if let player = self.createPlayer(volume: self.mediumVolume) {
                self.audioPlayers.append(player)
                player.play()
            }
        }
        scheduledWorkItems.append(work2)
        DispatchQueue.main.asyncAfter(deadline: .now() + secondGongTime, execute: work2)

        // Third gong at t=13 (loudest)
        let work3 = DispatchWorkItem { [weak self] in
            guard let self = self, !self.isPaused else { return }
            if let player = self.createPlayer(volume: self.loudVolume) {
                self.audioPlayers.append(player)
                player.play()
            }
        }
        scheduledWorkItems.append(work3)
        DispatchQueue.main.asyncAfter(deadline: .now() + thirdGongTime, execute: work3)

        // Call completion when final gong finishes and clean up
        let completionWork = DispatchWorkItem { [weak self] in
            self?.isPlayingSequence = false
            self?.audioPlayers.removeAll()
            self?.scheduledWorkItems.removeAll()
            completion()
        }
        scheduledWorkItems.append(completionWork)
        DispatchQueue.main.asyncAfter(deadline: .now() + totalSequenceDuration, execute: completionWork)
    }

    func pause() {
        isPaused = true
        for player in audioPlayers {
            player.pause()
        }
        // Cancel scheduled gongs
        for work in scheduledWorkItems {
            work.cancel()
        }
        scheduledWorkItems.removeAll()
    }

    func resume() {
        isPaused = false
        for player in audioPlayers {
            player.play()
        }
    }

    func stopAll() {
        isPaused = false
        isPlayingSequence = false
        for player in audioPlayers {
            player.stop()
        }
        audioPlayers.removeAll()
        for work in scheduledWorkItems {
            work.cancel()
        }
        scheduledWorkItems.removeAll()
    }
}
