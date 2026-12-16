import SwiftUI

struct MascotBody {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var rotation: Double
    var vr: Double
}

/// Jumping Teto & Baguette mascots overlay (1-to-1 per QTT-DESIGN.md):
/// transparent background, independent bounce trajectories, never intercepts touches.
struct JumpingMascotOverlayView: View {
    @ObservedObject private var store = QTTSettingsStore.shared
    @State private var teto = MascotBody(x: 90, y: 240, vx: 135, vy: -320, rotation: 0, vr: 55)
    @State private var baguette = MascotBody(x: 260, y: 310, vx: -155, vy: -270, rotation: 18, vr: -75)
    @State private var lastTick: Date = Date()

    var body: some View {
        GeometryReader { geo in
            let showTeto = QTTPrefs.shared().bool(forKey: "mascots_teto", defaultValue: true)
            let showBaguette = QTTPrefs.shared().bool(forKey: "mascots_baguette", defaultValue: true)
            let scale = CGFloat(QTTPrefs.shared().double(forKey: "mascots_scale", defaultValue: 1.0))
            let size = max(44, min(110, 68 * scale))

            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                ZStack {
                    if showTeto {
                        mascotImage(name: "teto", fallback: "sparkles")
                            .frame(width: size, height: size)
                            .rotationEffect(.degrees(teto.rotation))
                            .position(x: teto.x, y: teto.y)
                    }
                    if showBaguette {
                        mascotImage(name: "baguette", fallback: "wand.and.stars")
                            .frame(width: size, height: size)
                            .rotationEffect(.degrees(baguette.rotation))
                            .position(x: baguette.x, y: baguette.y)
                    }
                }
                .onChange(of: timeline.date) { now in
                    let dt = min(0.05, max(0.001, now.timeIntervalSince(lastTick)))
                    lastTick = now
                    let speed = CGFloat(QTTPrefs.shared().double(forKey: "mascots_speed", defaultValue: 1.0))
                    step(&teto, dt: CGFloat(dt) * speed, bounds: geo.size, radius: size / 2)
                    step(&baguette, dt: CGFloat(dt) * speed, bounds: geo.size, radius: size / 2)
                }
            }
        }
        .background(Color.clear)
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }

    @ViewBuilder
    private func mascotImage(name: String, fallback: String) -> some View {
        if let uiImg = QTTAssets.imageNamed(name) {
            Image(uiImage: uiImg)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: fallback)
                .font(.system(size: 36))
                .foregroundStyle(QTTTheme.brandPink)
        }
    }

    private func step(_ b: inout MascotBody, dt: CGFloat, bounds: CGSize, radius: CGFloat) {
        let gravity: CGFloat = 760
        b.vy += gravity * dt
        b.x += b.vx * dt
        b.y += b.vy * dt
        b.rotation += b.vr * Double(dt)

        let minX = radius + 6
        let maxX = max(minX + 1, bounds.width - radius - 6)
        let minY = radius + 44
        let maxY = max(minY + 1, bounds.height - radius - 34)

        if b.x < minX {
            b.x = minX
            b.vx = abs(b.vx)
            b.vr = -b.vr
        } else if b.x > maxX {
            b.x = maxX
            b.vx = -abs(b.vx)
            b.vr = -b.vr
        }

        if b.y > maxY {
            b.y = maxY
            b.vy = -CGFloat.random(in: 420...640)
            b.vx += CGFloat.random(in: -35...35)
            b.vx = max(-220, min(220, b.vx))
            b.vr = Double.random(in: -110...110)
        } else if b.y < minY {
            b.y = minY
            b.vy = abs(b.vy) * 0.6
        }
    }
}
