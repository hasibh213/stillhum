import SwiftUI

@main
struct StillhumApp: App {
    init() {
        // Configure audio session at app launch
        try? AudioSessionManager.shared.configureSession()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}
