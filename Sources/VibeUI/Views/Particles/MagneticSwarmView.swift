import SwiftUI

struct MagneticSwarmView: View {
    var palette: ParticlePalette = .midnightMint
    var policy: PerformancePolicy = .current

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.previewIsPlaying) private var previewIsPlaying
    @State private var startDate = Date.now
    @State private var pointer: CGPoint? = nil

    private var particles: [AmbientParticle] {
        ParticleField.makeAmbient(seed: 555, count: policy.scaledCount(80), colorCount: palette.colors.count)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: policy.frameInterval, paused: reduceMotion || !previewIsPlaying)) { context in
            Canvas { canvas, size in
                canvas.fill(Path(CGRect(origin: .zero, size: size)), with: .color(palette.background))
                let time = reduceMotion ? 0 : context.date.timeIntervalSince(startDate)
                let target = pointer ?? CGPoint(x: size.width / 2, y: size.height / 2)
                for particle in particles {
                    let orbit = particle.fireflyPosition(at: time, size: size)
                    let distance = hypot(target.x - orbit.x, target.y - orbit.y)
                    let attraction = pointer == nil || reduceMotion ? 0 : 0.55 * exp(-distance / 180)
                    let point = CGPoint(
                        x: orbit.x + (target.x - orbit.x) * attraction,
                        y: orbit.y + (target.y - orbit.y) * attraction
                    )
                    let radius = particle.size * 0.65
                    let rect = CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)
                    canvas.fill(Path(ellipseIn: rect), with: .color(palette.color(at: particle.colorIndex).opacity(0.9)))
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .onContinuousHover { phase in
            switch phase {
            case .active(let location):
                pointer = location
            case .ended:
                pointer = nil
            }
        }
        .accessibilityLabel(L10n.string("demo.a11y.magnetic", language: AppLanguage.detectFromSystem()))
    }
}
