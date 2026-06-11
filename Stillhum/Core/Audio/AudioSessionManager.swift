import AVFoundation

class AudioSessionManager {
    static let shared = AudioSessionManager()

    private init() {}

    func configureSession() throws {
        let session = AVAudioSession.sharedInstance()

        // .playback = plays even when silent switch is on
        // .duckOthers = lower other audio instead of stopping it
        try session.setCategory(
            .playback,
            mode: .default,
            options: [.duckOthers]
        )

        try session.setActive(true)

        setupNotifications()
    }

    private func setupNotifications() {
        let notificationCenter = NotificationCenter.default

        // Handle interruptions (phone calls, Siri, etc.)
        notificationCenter.addObserver(
            self,
            selector: #selector(handleInterruption),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )

        // NEW: Handle route changes (headphones unplugged, etc.)
        notificationCenter.addObserver(
            self,
            selector: #selector(handleRouteChange),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )
    }

    @objc private func handleInterruption(notification: Notification) {
        guard let info = notification.userInfo,
              let typeValue = info[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }

        switch type {
        case .began:
            // Phone call started - audio automatically pauses
            NotificationCenter.default.post(name: .audioInterruptionBegan, object: nil)
        case .ended:
            guard let optionsValue = info[AVAudioSessionInterruptionOptionKey] as? UInt else { return }
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            if options.contains(.shouldResume) {
                NotificationCenter.default.post(name: .audioInterruptionEnded, object: nil)
            }
        @unknown default:
            break
        }
    }

    // NEW: Handle headphone disconnect and other route changes
    @objc private func handleRouteChange(notification: Notification) {
        guard let info = notification.userInfo,
              let reasonValue = info[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return
        }

        switch reason {
        case .oldDeviceUnavailable:
            // Headphones were unplugged - pause playback for safety
            // This prevents audio from blasting through speakers unexpectedly
            NotificationCenter.default.post(name: .audioRouteChangedToSpeaker, object: nil)
        case .newDeviceAvailable:
            // New device connected (e.g., headphones plugged in)
            // Optionally resume playback - for now, do nothing (user can manually resume)
            break
        default:
            break
        }
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let audioInterruptionBegan = Notification.Name("audioInterruptionBegan")
    static let audioInterruptionEnded = Notification.Name("audioInterruptionEnded")
    static let audioRouteChangedToSpeaker = Notification.Name("audioRouteChangedToSpeaker")
}
