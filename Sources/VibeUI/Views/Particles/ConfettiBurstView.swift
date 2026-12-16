import SwiftUI

struct ConfettiBurstView: View {
    var palette: ParticlePalette = .midnightMint
    var policy: PerformancePolicy = .current
    var seed: UInt64 = 42

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate = Date.now
    @State private var isAnimating = false
    @State private var burstIndex: UInt64 = 0

    private var particles: [Particle] {
        ParticleField.makeBurst(seed: seed &+ burstIndex, count: policy.scaledCount(130), colorCount: palette.colors.count)
    }

    var body: some View {
        previewContent
            .previewAutoDemo {
        burstIndex &+= 1
                startDate = .now
                isAnimating = !reduceMotion
            }
    }

    private var previewContent: some View {
        Button {
            burstIndex &+= 1
            startDate = .now
            isAnimating = !reduceMotion
        } label: {
            TimelineView(.animation(minimumInterval: policy.frameInterval, paused: !isAnimating)) { context in
                Canvas { canvas, size in
                    canvas.fill(Path(CGRect(origin: .zero, size: size)), with: .color(palette.background))
                    let elapsed = isAnimating ? context.date.timeIntervalSince(startDate) : 0
                    let origin = CGPoint(x: size.width / 2, y: size.height * 0.72)
                    for particle in particles {
                        let opacity = particle.opacity(at: elapsed)
                        guard opacity > 0 else { continue }
                        let point = particle.position(at: elapsed, origin: origin)
                        var layer = canvas
                        layer.translateBy(x: point.x, y: point.y)
                        layer.rotate(by: .radians(particle.rotation(at: elapsed)))
                        layer.scaleBy(x: 1, y: max(abs(particle.flipScaleY(at: elapsed)), 0.12))
                        let rect = CGRect(x: -particle.size / 2, y: -particle.size / 3, width: particle.size, height: particle.size * 0.66)
                        layer.fill(Path(rect), with: .color(palette.color(at: particle.colorIndex).opacity(opacity)))
                    }
                    if !isAnimating {
                        let label = Text(L10n.string("demo.confetti.tap", language: AppLanguage.detectFromSystem())).font(.headline).foregroundStyle(.white)
                        canvas.draw(label, at: CGPoint(x: size.width / 2, y: size.height / 2), anchor: .center)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(.plain)
        .task(id: startDate) {
            guard isAnimating else { return }
            try? await Task.sleep(for: .seconds(2.4))
            isAnimating = false
        }
        .accessibilityLabel(L10n.string("demo.a11y.confetti", language: AppLanguage.detectFromSystem()))
    }
}
