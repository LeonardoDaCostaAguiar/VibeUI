import SwiftUI

struct FlowFieldView: View {
    var palette: ParticlePalette = .midnightMint
    var policy: PerformancePolicy = .current

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.previewIsPlaying) private var previewIsPlaying
    @State private var startDate = Date.now

    private var particles: [AmbientParticle] {
        ParticleField.makeAmbient(seed: 2026, count: policy.scaledCount(90), colorCount: palette.colors.count)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: policy.frameInterval, paused: reduceMotion || !previewIsPlaying)) { context in
            Canvas { canvas, size in
                canvas.fill(Path(CGRect(origin: .zero, size: size)), with: .color(palette.background))
                let time = reduceMotion ? 0 : context.date.timeIntervalSince(startDate)
                for particle in particles {
                    let base = CGPoint(x: particle.baseX * size.width, y: particle.baseY * size.height)
                    var trail = Path()
                    for step in 0...6 {
                        let point = ParticleField.flowPosition(base: base, at: time - Double(step) * 0.09)
                        if step == 0 {
                            trail.move(to: point)
                        } else {
                            trail.addLine(to: point)
                        }
                    }
                    canvas.stroke(trail, with: .color(palette.color(at: particle.colorIndex).opacity(0.75)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .accessibilityLabel(L10n.string("demo.a11y.flow_field", language: AppLanguage.detectFromSystem()))
    }
}
