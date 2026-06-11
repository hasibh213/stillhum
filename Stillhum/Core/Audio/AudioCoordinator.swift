import Foundation
import Combine

enum ActiveAudioFeature {
    case none
    case meditation
    case brownNoise
}

@MainActor
class AudioCoordinator: ObservableObject {
    static let shared = AudioCoordinator()

    @Published private(set) var activeFeature: ActiveAudioFeature = .none

    // Callbacks for stopping services
    var onStopMeditation: (() -> Void)?
    var onStopBrownNoise: (() -> Void)?

    private var cancellables = Set<AnyCancellable>()

    private init() {
        setupRouteChangeHandling()
    }

    private func setupRouteChangeHandling() {
        // When headphones are unplugged, stop all audio
        NotificationCenter.default.publisher(for: .audioRouteChangedToSpeaker)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.stopAllAudio()
            }
            .store(in: &cancellables)
    }

    /// Request to start a feature. Stops any currently playing feature first.
    func requestStart(_ feature: ActiveAudioFeature) {
        // Stop whatever is currently playing
        stopAllAudio()

        // Set new active feature
        activeFeature = feature
    }

    /// Stop all audio playback
    func stopAllAudio() {
        switch activeFeature {
        case .meditation:
            onStopMeditation?()
        case .brownNoise:
            onStopBrownNoise?()
        case .none:
            break
        }
        activeFeature = .none
    }

    /// Called when a feature stops itself (e.g., meditation completes)
    func featureDidStop(_ feature: ActiveAudioFeature) {
        if activeFeature == feature {
            activeFeature = .none
        }
    }
}
