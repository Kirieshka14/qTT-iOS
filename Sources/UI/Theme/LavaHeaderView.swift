import SwiftUI

struct LavaHeaderView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var store = QTTSettingsStore.shared
    let onCheckUpdates: () -> Void
    let onClose: () -> Void

    private var heroInk: Color {
        scheme == .dark ? Color(qttHex: "#FFEDF4") : Color(qttHex: "#542238")
    }

    var body: some View {
        ZStack(alignment: .top) {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { ctx, size in
                    let baseTop = scheme == .dark ? Color(qttHex: "#2B1020") : Color(qttHex: "#FFE1EC")
                    let baseBot = scheme == .dark ? Color(qttHex: "#150A14") : Color(qttHex: "#FFC4DA")
                    ctx.fill(
                        Path(CGRect(origin: .zero, size: size)),
                        with: .linearGradient(
                            Gradient(colors: [baseTop, baseBot]),
                            startPoint: .zero,
                            endPoint: CGPoint(x: size.width, y: size.height)
                        )
                    )

                    let accent = store.accentColor
                    let blobs: [(CGFloat, CGFloat, CGFloat, Double)] = [
                        (0.25 + 0.15 * sin(t * 0.7), 0.30 + 0.12 * cos(t * 0.5), size.width * 0.52, 0.35),
                        (0.78 + 0.14 * cos(t * 0.6), 0.25 + 0.15 * sin(t * 0.8), size.width * 0.46, 0.28),
                        (0.50 + 0.18 * sin(t * 0.4 + 1.2), 0.78 + 0.10 * cos(t * 0.7), size.width * 0.55, 0.24)
                    ]

                    for (bx, by, r, op) in blobs {
                        let center = CGPoint(x: size.width * bx, y: size.height * by)
                        let rect = CGRect(x: center.x - r / 2, y: center.y - r / 2, width: r, height: r)
                        ctx.fill(
                            Path(ellipseIn: rect),
                            with: .radialGradient(
                                Gradient(colors: [accent.opacity(op), accent.opacity(0)]),
                                center: center,
                                startRadius: 4,
                                endRadius: r / 2
                            )
                        )
                    }
                }
            }

            VStack(spacing: 0) {
                HStack {
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(heroInk)
                            .frame(width: 36, height: 36)
                            .background(
                                Circle().fill(scheme == .dark ? Color.white.opacity(0.14) : Color.white.opacity(0.55))
                            )
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 52)

                ScallopedBadgeShape(petals: 10)
                    .fill(scheme == .dark ? Color(qttHex: "#D23C76") : Color(qttHex: "#E83776"))
                    .frame(width: 112, height: 112)
                    .overlay(
                        Image(systemName: "music.note")
                            .font(.system(size: 46, weight: .bold))
                            .foregroundStyle(Color.white)
                    )
                    .shadow(color: store.accentColor.opacity(0.35), radius: 14, y: 6)

                HStack(spacing: 8) {
                    Text("qTT")
                        .font(.system(size: 25, weight: .bold))
                        .foregroundStyle(heroInk)
                    Text("BETA")
                        .font(.system(size: 10.5, weight: .bold))
                        .tracking(0.8)
                        .foregroundStyle(heroInk)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2.5)
                        .background(
                            RoundedRectangle(cornerRadius: 9)
                                .fill(Color.white.opacity(0.22))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9)
                                        .stroke(Color.white.opacity(0.4), lineWidth: 1)
                                )
                        )
                }
                .padding(.top, 10)

                Text("v\(QTTVersionString) (iOS)")
                    .font(.system(size: 13.5, weight: .regular))
                    .foregroundStyle(heroInk.opacity(0.85))
                    .padding(.top, 2)

                Button(action: onCheckUpdates) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 15, weight: .semibold))
                        Text("Проверить обновления")
                            .font(.system(size: 14.5, weight: .medium))
                    }
                    .foregroundStyle(heroInk)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        Capsule().fill(scheme == .dark ? Color.white.opacity(0.20) : Color.white.opacity(0.65))
                    )
                }
                .padding(.top, 14)
                .padding(.bottom, 42)
            }
        }
        .frame(height: 348)
    }
}

struct ScallopedBadgeShape: Shape {
    let petals: Int
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) * 0.45
        let amp = r * 0.09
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
