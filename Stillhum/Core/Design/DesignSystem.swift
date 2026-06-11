import SwiftUI

// MARK: - Organic Light Color Palette

extension Color {
    // Background - Warm off-white
    static let zenPaper = Color(red: 0.961, green: 0.957, blue: 0.937)  // #F5F4EF

    // Surface - Cards/Sheets
    static let zenSurface = Color(red: 0.933, green: 0.925, blue: 0.898)  // #EEECE5

    // Primary Text - Soft iron/charcoal
    static let zenInk = Color(red: 0.176, green: 0.165, blue: 0.149)  // #2D2A26

    // Primary Brand - Dark olive green
    static let zenSage = Color(red: 0.290, green: 0.365, blue: 0.290)  // #4A5D4A

    // Secondary - Inactive elements
    static let zenStone = Color(red: 0.722, green: 0.690, blue: 0.643)  // #B8B0A4

    // Accent - Earth tone for stops/highlights
    static let zenClay = Color(red: 0.780, green: 0.490, blue: 0.388)  // #C77D63
}

// MARK: - Typography (SF Pro - System Sans-Serif)

extension Font {
    // Primary text font - SF Pro (classy sans-serif)
    static func zenText(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        return .system(size: size, weight: weight, design: .default)
    }

    // Timer display - SF Pro light weight for elegance
    static func zenTimer(_ size: CGFloat) -> Font {
        return .system(size: size, weight: .light, design: .default)
    }
}

// MARK: - Solid Color "Gradients" (for compatibility)

extension LinearGradient {
    // Meditation progress - Solid sage
    static let zenMeditationGradient = LinearGradient(
        colors: [Color.zenSage, Color.zenSage],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Brown noise progress - Solid stone
    static let zenBrownNoiseGradient = LinearGradient(
        colors: [Color.zenStone, Color.zenStone],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Draggable Circular Slider

struct DraggableCircularSlider: View {
    @Binding var progress: Double
    let lineWidth: CGFloat
    let gradient: LinearGradient
    let size: CGFloat
    var onSeek: ((Double) -> Void)?
    var isEnabled: Bool = true

    @State private var isDragging = false
    @State private var dragProgress: Double = 0

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background track
                Circle()
                    .stroke(Color.zenStone.opacity(0.25), lineWidth: lineWidth)

                // Progress arc
                Circle()
                    .trim(from: 0, to: CGFloat(min(max(isDragging ? dragProgress : progress, 0), 1.0)))
                    .stroke(gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(isDragging ? nil : .easeOut(duration: 0.3), value: progress)

                // Invisible wider track for easier touch
                if isEnabled {
                    Circle()
                        .stroke(Color.clear, lineWidth: 60)
                        .contentShape(Circle().stroke(lineWidth: 60))
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    isDragging = true
                                    updateDragProgress(for: value.location, in: geometry.size)
                                }
                                .onEnded { _ in
                                    progress = dragProgress
                                    onSeek?(dragProgress)
                                    isDragging = false
                                }
                        )
                }

                // Visible handle
                if isEnabled {
                    Circle()
                        .fill(Color.zenPaper)
                        .frame(width: lineWidth + 20, height: lineWidth + 20)
                        .overlay(
                            Circle()
                                .stroke(Color.zenStone.opacity(0.3), lineWidth: 1)
                        )
                        .offset(x: handleOffset(in: geometry.size).x, y: handleOffset(in: geometry.size).y)
                        .allowsHitTesting(false)
                }
            }
        }
        .frame(width: size, height: size)
        .onChange(of: progress) { newValue in
            if !isDragging {
                dragProgress = newValue
            }
        }
        .onAppear {
            dragProgress = progress
        }
    }

    private func handleOffset(in size: CGSize) -> CGPoint {
        let radius = (size.width / 2) - (lineWidth / 2)
        let currentProgress = isDragging ? dragProgress : progress
        let angle = CGFloat(currentProgress * 360 - 90) * .pi / 180
        return CGPoint(
            x: cos(angle) * radius,
            y: sin(angle) * radius
        )
    }

    private func updateDragProgress(for location: CGPoint, in size: CGSize) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let dx = location.x - center.x
        let dy = location.y - center.y

        var angle = atan2(dy, dx) + .pi / 2
        if angle < 0 { angle += 2 * .pi }

        let newProgress = angle / (2 * .pi)
        dragProgress = min(max(newProgress, 0), 1)
    }
}

// MARK: - Button Styles

struct ZenPrimaryButtonStyle: ButtonStyle {
    let color: Color

    init(color: Color = .zenSage) {
        self.color = color
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.zenText(18, weight: .medium))
            .foregroundColor(.zenPaper)
            .frame(width: 180, height: 52)
            .background(
                Capsule()
                    .fill(color)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct ZenSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.zenText(16, weight: .medium))
            .foregroundColor(.zenInk)
            .frame(width: 52, height: 52)
            .background(
                Circle()
                    .fill(Color.zenSurface)
            )
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Background View

struct ZenBackground: View {
    var body: some View {
        Color.zenPaper
            .ignoresSafeArea()
    }
}

// MARK: - Floating Tab Bar

struct FloatingTabBar: View {
    @Binding var selectedTab: Int
    var onTabChange: ((Int) -> Void)?

    var body: some View {
        HStack(spacing: 0) {
            TabBarItem(
                icon: "brain.head.profile",
                label: "Meditate",
                isSelected: selectedTab == 0
            ) {
                if let onChange = onTabChange {
                    onChange(0)
                } else {
                    selectedTab = 0
                }
            }

            TabBarItem(
                icon: "moon.fill",
                label: "Sleep",
                isSelected: selectedTab == 1
            ) {
                if let onChange = onTabChange {
                    onChange(1)
                } else {
                    selectedTab = 1
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color.zenSurface)
        )
        .padding(.horizontal, 80)
        .padding(.bottom, 28)
    }
}

struct TabBarItem: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .regular))
                Text(label)
                    .font(.zenText(12))
            }
            .foregroundColor(isSelected ? .zenSage : .zenInk.opacity(0.4))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }
}
