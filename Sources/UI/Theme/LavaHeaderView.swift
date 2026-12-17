import SwiftUI
import CoreGraphics

/// Exact 1-to-1 port of Android LavaHeader.java (5-metaball scalar field)
/// + YouTTheme.scallopedHeroBadge (spinning 130pt cookie + white qTT emblem).
struct LavaHeaderView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var spinAngle: Double = 0
    let onCheckUpdates: () -> Void

    private var heroInk: Color {
        scheme == .dark ? Color(qttHex: "#FFEDF4") : Color(qttHex: "#542238")
    }

    private var badgeFill: Color {
        scheme == .dark ? Color(qttHex: "#D23C76") : Color(qttHex: "#E83776")
    }

    var body: some View {
        ZStack(alignment: .top) {
            LavaScalarFieldView(dark: scheme == .dark)

            VStack(spacing: 0) {
                // Spinning scalloped hero badge (exact 130dp from YouTSettingsHome.java:497)
                ZStack {
                    ScallopedBadgeShape(petals: 10)
                        .fill(badgeFill)
                        .frame(width: 130, height: 130)
                        .rotationEffect(.degrees(spinAngle))
                        .onAppear {
                            withAnimation(.linear(duration: 18).repeatForever(autoreverses: false)) {
                                spinAngle = 360
                            }
                        }

                    if let fg = QTTAssets.imageNamed("qtt_foreground") {
                        Image(uiImage: fg)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(Color.white)
                            .frame(width: 68, height: 68)
                    } else if let logo = QTTAssets.imageNamed("qtt_logo") {
                        Image(uiImage: logo)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 72, height: 72)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    } else {
                        Image(systemName: "music.note")
                            .font(.system(size: 52, weight: .bold))
                            .foregroundStyle(Color.white)
                    }
                }
                .padding(.top, 64)

                // Title row: "qTT" + "BETA" pill (exact lines 499-521)
                HStack(spacing: 8) {
                    Text("qTT")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(heroInk)
                    Text("BETA")
                        .font(.system(size: 10.5, weight: .bold))
                        .tracking(0.8)
                        .foregroundStyle(heroInk)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(Color.white.opacity(0.21))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .stroke(Color.white.opacity(0.40), lineWidth: 0.9)
                                )
                        )
                }
                .padding(.top, 10)

                Text("v\(QTTVersionString) (iOS)")
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundStyle(heroInk)
                    .padding(.top, 2)

                // Translucent pill button: ↻ Проверить обновления (exact lines 531-549)
                Button(action: onCheckUpdates) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 15, weight: .semibold))
                        Text("Проверить обновления")
                            .font(.system(size: 14.5, weight: .medium))
                    }
                    .foregroundStyle(heroInk)
                    .padding(.horizontal, 19)
                    .padding(.vertical, 10)
                    .background(
                        Capsule().fill(scheme == .dark ? Color.white.opacity(0.20) : Color.white.opacity(0.60))
                    )
                }
                .buttonStyle(.plain)
                .padding(.top, 16)
                .padding(.bottom, 44)
            }
        }
        .frame(height: 356)
    }
}

/// Pixel-exact 5-metaball scalar field from Android LavaHeader.java.
private struct LavaScalarFieldView: View {
    let dark: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate * 0.48
            if let cg = LavaFieldRenderer.render(t: t, dark: dark) {
                Image(decorative: cg, scale: 1.0)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFill()
            } else {
                Color(qttHex: dark ? "#372031" : "#FFD6E4")
            }
        }
        .clipped()
    }
}

private enum LavaFieldRenderer {
    static let width = 96
    static let height = 60
    static let centersX: [Float] = [0.02, 0.29, 0.75, 1.03, 0.53]
    static let centersY: [Float] = [0.47, 1.05, -0.06, 0.38, 0.94]
    static let mass: [Float] = [0.053, 0.067, 0.062, 0.047, 0.013]

    static func render(t: Double, dark: Bool) -> CGImage? {
        let sR: Int = dark ? 0x37 : 0xFF
        let sG: Int = dark ? 0x20 : 0xD6
        let sB: Int = dark ? 0x31 : 0xE4
        let eR: Int = dark ? 0x82 : 0xE9
        let eG: Int = dark ? 0x35 : 0x9C
        let eB: Int = dark ? 0x56 : 0xBA

        var x = [Float](repeating: 0, count: 5)
        var y = [Float](repeating: 0, count: 5)
        for k in 0..<5 {
            let kf = Double(k)
            x[k] = centersX[k] + 0.17 * Float(sin(t * (1.0 + kf * 0.11) + 2.0 * kf))
            y[k] = centersY[k] + 0.21 * Float(cos(t * (0.9 + kf * 0.09) + kf))
        }

        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        var idx = 0
        let invW = 1.0 / Float(width)
        let invH = 1.0 / Float(height)

        for row in 0..<height {
            let v = Float(row) * invH
            for col in 0..<width {
                let u = Float(col) * invW
                var density: Float = 0
                for k in 0..<5 {
                    let dx = (u - x[k]) * 1.42
                    let dy = v - y[k]
                    density += mass[k] / (0.026 + dx * dx + dy * dy)
                }
                let edge = max(0, min(1, (density - 0.72) * 12.0))
                let tone = max(0, min(255, Int(18.0 + 34.0 * v + 122.0 * edge + min(78.0, density * 36.0))))
                let inv = 255 - tone
                bytes[idx]     = UInt8((sR * inv + eR * tone) / 255)
                bytes[idx + 1] = UInt8((sG * inv + eG * tone) / 255)
                bytes[idx + 2] = UInt8((sB * inv + eB * tone) / 255)
                bytes[idx + 3] = 255
                idx += 4
            }
        }

        let cfData = Data(bytes) as CFData
        guard let provider = CGDataProvider(data: cfData) else { return nil }
        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        )
    }
}

struct ScallopedBadgeShape: Shape {
    let petals: Int
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) * 0.45
        let amp = r * 0.085
        var path = Path()
        let steps = 120
        for i in 0...steps {
            let angle = (Double(i) / Double(steps)) * 2.0 * .pi
            let radius = r + amp * CGFloat(cos(Double(petals) * angle))
            let pt = CGPoint(
                x: center.x + radius * CGFloat(cos(angle)),
                y: center.y + radius * CGFloat(sin(angle))
            )
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        return path
    }
}
