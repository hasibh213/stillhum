import SwiftUI

/// App Icon Design - Export at 1024x1024 for App Store
struct AppIconView: View {
    let size: CGFloat

    init(size: CGFloat = 1024) {
        self.size = size
    }

    var body: some View {
        ZStack {
            // Background - warm paper
            Color.zenPaper

            // Outer ring - subtle sage
            Circle()
                .stroke(
                    Color.zenSage.opacity(0.3),
                    lineWidth: size * 0.04
                )
                .frame(width: size * 0.7, height: size * 0.7)

            // Inner content - stylized "S" wave
            StillhumLogo(size: size * 0.35)
                .foregroundColor(.zenSage)
        }
        .frame(width: size, height: size)
    }
}

/// Stylized logo mark - a gentle wave/breath symbol
struct StillhumLogo: View {
    let size: CGFloat

    var body: some View {
        Canvas { context, canvasSize in
            let width = canvasSize.width
            let height = canvasSize.height
            let centerY = height / 2

            // Draw a gentle S-curve / wave
            var path = Path()

            // Start from left
            path.move(to: CGPoint(x: width * 0.15, y: centerY + height * 0.15))

            // First curve (going up)
            path.addQuadCurve(
                to: CGPoint(x: width * 0.5, y: centerY),
                control: CGPoint(x: width * 0.35, y: centerY - height * 0.25)
            )

            // Second curve (going down)
            path.addQuadCurve(
                to: CGPoint(x: width * 0.85, y: centerY - height * 0.15),
                control: CGPoint(x: width * 0.65, y: centerY + height * 0.25)
            )

            context.stroke(
                path,
                with: .foreground,
                style: StrokeStyle(
                    lineWidth: size * 0.08,
                    lineCap: .round,
                    lineJoin: .round
                )
            )
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Icon Exporter View (Run in Simulator to export)

struct IconExporterView: View {
    @State private var exported = false

    var body: some View {
        VStack(spacing: 40) {
            AppIconView(size: 200)
                .clipShape(RoundedRectangle(cornerRadius: 40))

            Text("Stillhum")
                .font(.zenText(32, weight: .medium))
                .foregroundColor(.zenInk)

            Button("Export App Icon (1024x1024)") {
                exportIcon()
            }
            .font(.zenText(16, weight: .medium))
            .foregroundColor(.zenPaper)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(Color.zenSage)
            .clipShape(Capsule())

            if exported {
                Text("Saved to Photos!")
                    .font(.zenText(14))
                    .foregroundColor(.zenSage)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.zenPaper)
    }

    @MainActor
    private func exportIcon() {
        let renderer = ImageRenderer(content: AppIconView(size: 1024))
        renderer.scale = 1.0

        if let uiImage = renderer.uiImage {
            UIImageWriteToSavedPhotosAlbum(uiImage, nil, nil, nil)
            exported = true
        }
    }
}

// Dark mode variant
struct AppIconDarkView: View {
    let size: CGFloat

    init(size: CGFloat = 1024) {
        self.size = size
    }

    var body: some View {
        ZStack {
            // Background - deep ink
            Color.zenInk

            // Outer ring - sage on dark
            Circle()
                .stroke(
                    Color.zenSage.opacity(0.5),
                    lineWidth: size * 0.04
                )
                .frame(width: size * 0.7, height: size * 0.7)

            // Inner content
            StillhumLogo(size: size * 0.35)
                .foregroundColor(.zenSage)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Previews

#Preview("Export Icon") {
    IconExporterView()
}

#Preview("App Icon Light") {
    AppIconView(size: 512)
        .previewLayout(.fixed(width: 512, height: 512))
}

#Preview("App Icon Dark") {
    AppIconDarkView(size: 512)
        .previewLayout(.fixed(width: 512, height: 512))
}
