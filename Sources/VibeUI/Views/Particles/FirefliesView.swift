import SwiftUI

struct FirefliesView: View {
    var palette: ParticlePalette = .midnightMint
    var policy: PerformancePolicy = .current

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.previewIsPlaying) private var previewIsPlaying
    @State private var startDate = Date.now

    private var particles: [AmbientParticle] {
        ParticleField.makeAmbient(seed: 7, count: policy.scaledCount(70), colorCount: palette.colors.count)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: policy.frameInterval, paused: reduceMotion || !previewIsPlaying)) { context in
            Canvas { canvas, size in
                canvas.fill(Path(CGRect(origin: .zero, size: size)), with: .color(palette.background))
                let time = reduceMotion ? 0 : context.date.timeIntervalSince(startDate)
                for particle in particles {
                    let point = particle.fireflyPosition(at: time, size: size)
                    let opacity = particle.fireflyOpacity(at: time)
                    let color = palette.color(at: particle.colorIndex)
                    let glowRect = CGRect(x: point.x - particle.size * 3, y: point.y - particle.size * 3, width: particle.size * 6, height: particle.size * 6)
                    canvas.fill(Path(ellipseIn: glowRect), with: .color(color.opacity(opacity * 0.16)))
                    let coreRect = CGRect(x: point.x - particle.size / 2, y: point.y - particle.size / 2, width: particle.size, height: particle.size)
                    canvas.fill(Path(ellipseIn: coreRect), with: .color(color.opacity(opacity)))
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .accessibilityLabel(L10n.string("demo.a11y.fireflies", language: AppLanguage.detectFromSystem()))
    }
}
