import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var pendingTab: Int? = nil
    @State private var showEndSessionAlert = false
    @StateObject private var coordinator = AudioCoordinator.shared

    var body: some View {
        ZStack(alignment: .bottom) {
            // Content
            Group {
                if selectedTab == 0 {
                    MeditationTimerView()
                } else {
                    BrownNoiseView()
                }
            }

            // Floating tab bar
            FloatingTabBar(selectedTab: $selectedTab, onTabChange: handleTabChange)
        }
        .alert("End Session?", isPresented: $showEndSessionAlert) {
            Button("Cancel", role: .cancel) {
                pendingTab = nil
            }
            Button("End", role: .destructive) {
                if let tab = pendingTab {
                    coordinator.stopAllAudio()
                    selectedTab = tab
                    pendingTab = nil
                }
            }
        } message: {
            Text("You have an active session. Are you sure you want to end it?")
        }
    }

    private func handleTabChange(_ newTab: Int) {
        // If trying to switch to a different tab while audio is playing
        if newTab != selectedTab && coordinator.activeFeature != .none {
            pendingTab = newTab
            showEndSessionAlert = true
        } else {
            selectedTab = newTab
        }
    }
}

#Preview {
    ContentView()
}
