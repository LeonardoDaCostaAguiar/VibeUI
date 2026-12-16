import SwiftUI

struct SnowfallView: View {
    var palette: ParticlePalette = .midnightMint
    var policy: PerformancePolicy = .current

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.previewIsPlaying) private var previewIsPlaying
    @State private var startDate = Date.now

    private var particles: [AmbientParticle] {
        ParticleField.makeAmbient(seed: 99, count: policy.scaledCount(160), colorCount: 1)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: policy.frameInterval, paused: reduceMotion || !previewIsPlaying)) { context in
            Canvas { canvas, size in
                canvas.fill(Path(CGRect(origin: .zero, size: size)), with: .color(palette.background))
                let time = reduceMotion ? 0 : context.date.timeIntervalSince(startDate)
                for particle in particles {
                    let point = particle.snowPosition(at: time, size: size)
                    let radius = particle.size * 0.7
                    let rect = CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)
                    canvas.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.55 + particle.size * 0.07)))
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .accessibilityLabel(L10n.string("demo.a11y.snowfall", language: AppLanguage.detectFromSystem()))
    }
}
