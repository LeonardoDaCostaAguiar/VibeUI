import SwiftUI

struct RenewedColumnSkylineView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.30.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let columns = scaled(42)
            let slot = w / Double(columns)
            let baseline = h * 0.94
            for i in 0..<columns {
                let u = Double(i) / Double(columns)
                let noise = 0.42 + 0.24 * sin(u * 11.0 + t * 0.22) + 0.18 * sin(u * 23.0 - t * 0.15) + 0.10 * sin(u * 47.0 + t * 0.3)
                let barHeight = max(14.0, noise * h * 0.78)
                let barWidth = slot * 0.62
                let x = Double(i) * slot + (slot - barWidth) / 2
                let rect = CGRect(x: x, y: baseline - barHeight, width: barWidth, height: barHeight)
                ctx.fill(Path(roundedRect: rect, cornerRadius: min(6, barWidth / 2)), with: .linearGradient(Gradient(colors: [c(i).opacity(0.80), c(i).opacity(0.16)]), startPoint: CGPoint(x: x, y: baseline - barHeight), endPoint: CGPoint(x: x, y: baseline)))
            }
        }
    }
}

struct RenewedRadialWaveformView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.31.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let inner = min(w, h) * 0.20
            let bars = scaled(96)
            for i in 0..<bars {
                let angle = Double(i) / Double(bars) * 6.28318
                let level = 0.42 + 0.28 * sin(t * 1.1 + Double(i) * 0.42) + 0.20 * sin(t * 2.0 - Double(i) * 0.9)
                let length = max(6.0, level * min(w, h) * 0.24)
                let start = CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner)
                let end = CGPoint(x: center.x + cos(angle) * (inner + length), y: center.y + sin(angle) * (inner + length))
                var bar = Path()
                bar.move(to: start)
                bar.addLine(to: end)
                ctx.stroke(bar, with: .color(c(i / 24).opacity(0.35 + level * 0.55)), style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
            }
            ctx.stroke(Path(ellipseIn: CGRect(x: center.x - inner * 0.82, y: center.y - inner * 0.82, width: inner * 1.64, height: inner * 1.64)), with: .color(c(0).opacity(0.35)), style: StrokeStyle(lineWidth: 1.4))
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - 5, y: center.y - 5, width: 10, height: 10)), with: .color(c(0).opacity(0.9)))
        }
    }
}

struct RenewedDawnHorizonGlowView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.33.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let cycle = (t * 0.008).truncatingRemainder(dividingBy: 1.0)
            let sunX = w * (0.24 + cycle * 0.52)
            let sunY = h * (0.66 - sin(cycle * 3.14159) * 0.34)
            let sunRadius = min(w, h) * 0.085
            ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .linearGradient(Gradient(colors: [c(1).opacity(0.26), c(0).opacity(0.05)]), startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: h * 0.7)))
            var glowContext = ctx
            glowContext.addFilter(.blur(radius: 26))
            glowContext.fill(Path(ellipseIn: CGRect(x: sunX - sunRadius * 2.2, y: sunY - sunRadius * 2.2, width: sunRadius * 4.4, height: sunRadius * 4.4)), with: .color(c(2).opacity(0.55)))
            ctx.fill(Path(ellipseIn: CGRect(x: sunX - sunRadius, y: sunY - sunRadius, width: sunRadius * 2, height: sunRadius * 2)), with: .color(c(2).opacity(0.92)))
            for layer in 0..<4 {
                let baseY = h * (0.62 + Double(layer) * 0.10)
                var ridge = Path()
                ridge.move(to: CGPoint(x: 0, y: h))
                let steps = 60
                for step in 0...steps {
                    let u = Double(step) / Double(steps)
                    let y = baseY + sin(u * (5.0 + Double(layer) * 2.0) + Double(layer) * 1.9 + t * 0.02) * h * 0.022
                    ridge.addLine(to: CGPoint(x: u * w, y: y))
                }
                ridge.addLine(to: CGPoint(x: w, y: h))
                ridge.closeSubpath()
                ctx.fill(ridge, with: .color(c(layer).opacity(0.14 + Double(layer) * 0.15)))
            }
        }
    }
}

struct RenewedMountainRidgesView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.34.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            func ridgeHeight(_ u: Double, _ seed: Double) -> Double {
                var value = 0.0
                var amp = 0.5
                var freq = 3.0
                for octave in 0..<4 {
                    value += amp * (0.5 + 0.5 * sin(u * freq * 6.28 + seed + Double(octave) * 2.39))
                    amp *= 0.55
                    freq *= 2.1
                }
                return value
            }
            for layer in 0..<5 {
                let drift = t * (0.002 + Double(layer) * 0.0016)
                let baseY = h * (0.40 + Double(layer) * 0.13)
                let amp = h * (0.16 - Double(layer) * 0.012)
                var ridge = Path()
                ridge.move(to: CGPoint(x: 0, y: h))
                let steps = 110
                var peaks: [CGPoint] = []
                for step in 0...steps {
                    let u = Double(step) / Double(steps)
                    let height = ridgeHeight(u + drift, Double(layer) * 7.3)
                    let y = baseY - height * amp
                    ridge.addLine(to: CGPoint(x: u * w, y: y))
                    if height > 0.86 && step % 9 == 0 {
                        peaks.append(CGPoint(x: u * w, y: y))
                    }
                }
                ridge.addLine(to: CGPoint(x: w, y: h))
                ridge.closeSubpath()
                ctx.fill(ridge, with: .color(c(layer).opacity(0.13 + Double(layer) * 0.16)))
                for peak in peaks {
                    var cap = Path()
                    cap.move(to: CGPoint(x: peak.x - 9, y: peak.y + 8))
                    cap.addLine(to: peak)
                    cap.addLine(to: CGPoint(x: peak.x + 9, y: peak.y + 8))
                    cap.addLine(to: CGPoint(x: peak.x + 3, y: peak.y + 5))
                    cap.addLine(to: CGPoint(x: peak.x - 3, y: peak.y + 6))
                    cap.closeSubpath()
                    ctx.fill(cap, with: .color(Color.white.opacity(0.55 - Double(layer) * 0.07)))
                }
            }
        }
    }
}

struct RenewedArmillaryRingsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.35.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let radius = min(w, h) * 0.34
            for ring in 0..<3 {
                let tilt = 0.35 + Double(ring) * 0.55
                let spin = t * (0.10 + Double(ring) * 0.05) + Double(ring) * 2.1
                var path = Path()
                let steps = 140
                for step in 0...steps {
                    let u = Double(step) / Double(steps) * 6.28318
                    let x3 = cos(u) * radius
                    let y3 = sin(u) * radius * cos(tilt)
                    let rotatedX = x3 * cos(spin) - y3 * sin(spin)
                    let rotatedY = x3 * sin(spin) + y3 * cos(spin)
                    let point = CGPoint(x: center.x + rotatedX, y: center.y + rotatedY * 0.92)
                    if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
                }
                ctx.stroke(path, with: .color(c(ring).opacity(0.62)), style: StrokeStyle(lineWidth: 1.8))
                let markerU = t * (0.35 + Double(ring) * 0.12) + Double(ring) * 2.1
                let mx = cos(markerU) * radius
                let my = sin(markerU) * radius * cos(tilt)
                let marker = CGPoint(x: center.x + mx * cos(spin) - my * sin(spin), y: center.y + (mx * sin(spin) + my * cos(spin)) * 0.92)
                ctx.fill(Path(ellipseIn: CGRect(x: marker.x - 4, y: marker.y - 4, width: 8, height: 8)), with: .color(c(ring)))
            }
            var axis = Path()
            axis.move(to: CGPoint(x: center.x - radius * 0.4, y: center.y + radius * 1.15))
            axis.addLine(to: CGPoint(x: center.x + radius * 0.4, y: center.y - radius * 1.15))
            ctx.stroke(axis, with: .color(Color.white.opacity(0.28)), style: StrokeStyle(lineWidth: 1.2, dash: [4, 5]))
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - 6, y: center.y - 6, width: 12, height: 12)), with: .color(c(0).opacity(0.9)))
        }
    }
}

struct RenewedOceanCausticsView: View {
    let colors: [Color]
    let background: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.previewIsPlaying) private var previewIsPlaying
    @State private var startDate = Date.now

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: PerformancePolicy.current.frameInterval, paused: reduceMotion || !previewIsPlaying)) { context in
            Rectangle()
                .fill(.white)
                .colorEffect(
                    VibeShaderLibrary.shared.renewedOceanCaustics(
                        .boundingRect,
                        .float(reduceMotion ? Float(3.7) : VibeShaderLibrary.time(at: context.date, since: startDate)),
                        .color(background),
                        .color(renewedColor(colors, 0)),
                        .color(renewedColor(colors, 2))
                    )
                )
        }
        .accessibilityLabel("Cáusticas do Oceano")
    }
}

struct RenewedPrismBeamsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.37.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let prismCenter = CGPoint(x: w * 0.42, y: h * 0.52)
            let prismSize = min(w, h) * 0.17
            let sway = sin(t * 0.18) * 0.03
            let apex = CGPoint(x: prismCenter.x, y: prismCenter.y - prismSize)
            let baseLeft = CGPoint(x: prismCenter.x - prismSize * 0.95, y: prismCenter.y + prismSize * 0.75)
            let baseRight = CGPoint(x: prismCenter.x + prismSize * 0.95, y: prismCenter.y + prismSize * 0.75)
            var incoming = Path()
            incoming.move(to: CGPoint(x: 0, y: h * (0.30 + sway)))
            incoming.addLine(to: CGPoint(x: prismCenter.x - prismSize * 0.45, y: prismCenter.y - prismSize * 0.1))
            incoming.addLine(to: CGPoint(x: prismCenter.x - prismSize * 0.45, y: prismCenter.y + prismSize * 0.28))
            incoming.addLine(to: CGPoint(x: 0, y: h * (0.40 + sway)))
            incoming.closeSubpath()
            ctx.fill(incoming, with: .color(Color.white.opacity(0.20)))
            for beam in 0..<6 {
                let spread = Double(beam) / 5.0
                let targetY = h * (0.24 + spread * 0.52) + sin(t * 0.18 + spread * 2.0) * 4
                var fan = Path()
                fan.move(to: CGPoint(x: prismCenter.x + prismSize * 0.35, y: prismCenter.y))
                fan.addLine(to: CGPoint(x: w, y: targetY - h * 0.035))
                fan.addLine(to: CGPoint(x: w, y: targetY + h * 0.035))
                fan.closeSubpath()
                ctx.fill(fan, with: .linearGradient(Gradient(colors: [c(beam).opacity(0.42), c(beam).opacity(0.03)]), startPoint: prismCenter, endPoint: CGPoint(x: w, y: targetY)))
            }
            var prism = Path()
            prism.move(to: apex)
            prism.addLine(to: baseRight)
            prism.addLine(to: baseLeft)
            prism.closeSubpath()
            ctx.fill(prism, with: .color(Color.white.opacity(0.14)))
            ctx.stroke(prism, with: .color(Color.white.opacity(0.55)), style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
            var inner = Path()
            inner.move(to: CGPoint(x: prismCenter.x - prismSize * 0.45, y: prismCenter.y + prismSize * 0.1))
            inner.addLine(to: CGPoint(x: prismCenter.x + prismSize * 0.35, y: prismCenter.y))
            ctx.stroke(inner, with: .color(Color.white.opacity(0.7)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
        }
    }
}

struct RenewedStarfieldParallaxView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.38.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let count = scaled(190)
            for i in 0..<count {
                let layer = i % 3
                let drift = t * (0.0015 + Double(layer) * 0.0016)
                let px = (hash(i * 7 + 1) - drift).truncatingRemainder(dividingBy: 1.0)
                let x = (px < 0 ? px + 1 : px) * w
                let y = hash(i * 11 + 4) * h
                let twinkle = 0.45 + 0.55 * (0.5 + 0.5 * sin(t * (0.6 + hash(i * 3)) + hash(i) * 6.28))
                let radius = 0.7 + Double(layer) * 0.7 + hash(i * 13) * 0.8
                ctx.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), with: .color(c(i).opacity(twinkle * (0.35 + Double(layer) * 0.25))))
                if layer == 2 && hash(i * 17) > 0.72 {
                    let arm = radius * 4.5 * twinkle
                    var sparkle = Path()
                    sparkle.move(to: CGPoint(x: x - arm, y: y))
                    sparkle.addLine(to: CGPoint(x: x + arm, y: y))
                    sparkle.move(to: CGPoint(x: x, y: y - arm))
                    sparkle.addLine(to: CGPoint(x: x, y: y + arm))
                    ctx.stroke(sparkle, with: .color(c(i).opacity(twinkle * 0.5)), style: StrokeStyle(lineWidth: 1.0, lineCap: .round))
                }
            }
        }
    }
}

struct RenewedClockTickRingView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.39.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let radius = min(w, h) * 0.36
            let progress = (t / 60.0).truncatingRemainder(dividingBy: 1.0)
            for tick in 0..<60 {
                let angle = Double(tick) / 60.0 * 6.28318 - 1.5708
                let major = tick % 5 == 0
                let inner = radius - (major ? 20 : 11)
                let passed = Double(tick) / 60.0 <= progress
                var line = Path()
                line.move(to: CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner))
                line.addLine(to: CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius))
                ctx.stroke(line, with: .color(c(major ? 0 : 1).opacity(passed ? 0.9 : 0.28)), style: StrokeStyle(lineWidth: major ? 3.0 : 1.6, lineCap: .round))
            }
            var arc = Path()
            arc.addArc(center: center, radius: radius + 16, startAngle: .degrees(-90), endAngle: .degrees(-90 + progress * 360), clockwise: false)
            ctx.stroke(arc, with: .color(c(0).opacity(0.75)), style: StrokeStyle(lineWidth: 4.0, lineCap: .round))
            let handAngle = progress * 6.28318 - 1.5708
            var hand = Path()
            hand.move(to: center)
            hand.addLine(to: CGPoint(x: center.x + cos(handAngle) * radius * 0.78, y: center.y + sin(handAngle) * radius * 0.78))
            ctx.stroke(hand, with: .color(c(2).opacity(0.9)), style: StrokeStyle(lineWidth: 3.0, lineCap: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - 5, y: center.y - 5, width: 10, height: 10)), with: .color(c(2)))
        }
    }
}

struct RenewedOilWaterRingsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.40.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let drops = scaled(16)
            for i in 0..<drops {
                let cycle = 5.0 + hash(i * 3) * 4.0
                let progress = ((t + hash(i * 7) * cycle) / cycle).truncatingRemainder(dividingBy: 1.0)
                let cx = (0.08 + hash(i * 11 + 1) * 0.84) * w
                let cy = (0.10 + hash(i * 13 + 2) * 0.80) * h
                let maxRadius = min(w, h) * (0.10 + hash(i * 17) * 0.13)
                for ring in 0..<3 {
                    let ringProgress = progress - Double(ring) * 0.13
                    if ringProgress > 0 && ringProgress < 1 {
                        let radius = ringProgress * maxRadius
                        let alpha = (1.0 - ringProgress) * 0.5
                        ctx.stroke(Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius * 0.72, width: radius * 2, height: radius * 1.44)), with: .color(c(i + ring).opacity(alpha)), style: StrokeStyle(lineWidth: 1.5))
                    }
                }
                let coreAlpha = progress < 0.12 ? progress / 0.12 : max(0.0, 1.0 - progress)
                ctx.fill(Path(ellipseIn: CGRect(x: cx - 2.6, y: cy - 2.6, width: 5.2, height: 5.2)), with: .color(c(i).opacity(coreAlpha * 0.85)))
            }
        }
    }
}

struct RenewedRiverDeltaView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.41.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            func branch(_ ctx: inout GraphicsContext, from start: CGPoint, angle: Double, length: Double, width: Double, depth: Int, seed: Int) {
                let sway = sin(t * 0.25 + Double(seed) * 1.7) * 0.05
                let end = CGPoint(x: start.x + cos(angle + sway) * length, y: start.y + sin(angle + sway) * length)
                let mid = CGPoint(x: (start.x + end.x) / 2 + cos(angle + 1.5708) * length * 0.08 * sin(Double(seed) * 2.3), y: (start.y + end.y) / 2 + sin(angle + 1.5708) * length * 0.08 * sin(Double(seed) * 2.3))
                var path = Path()
                path.move(to: start)
                path.addQuadCurve(to: end, control: mid)
                ctx.stroke(path, with: .color(c(depth).opacity(0.28 + Double(depth) * 0.13)), style: StrokeStyle(lineWidth: width, lineCap: .round))
                if depth <= 0 {
                    ctx.fill(Path(ellipseIn: CGRect(x: end.x - 2, y: end.y - 2, width: 4, height: 4)), with: .color(c(seed).opacity(0.7)))
                    return
                }
                let spread = 0.34 + hash(seed * 3 + depth) * 0.30
                branch(&ctx, from: end, angle: angle - spread, length: length * 0.74, width: max(0.8, width * 0.68), depth: depth - 1, seed: seed * 2 + 1)
                branch(&ctx, from: end, angle: angle + spread * 0.85, length: length * 0.78, width: max(0.8, width * 0.68), depth: depth - 1, seed: seed * 2 + 2)
            }
            branch(&ctx, from: CGPoint(x: w * 0.5, y: h * 1.02), angle: -1.5708, length: h * 0.30, width: 9, depth: 6, seed: 3)
        }
    }
}

struct RenewedMoireGratingsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.42.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let diagonal = sqrt(w * w + h * h)
            let spacing = max(9.0, min(w, h) / 34.0)
            for grating in 0..<2 {
                let angle = (grating == 0 ? 0.10 : -0.10) + sin(t * 0.045 + Double(grating) * 2.0) * 0.045
                let dirX = cos(angle)
                let dirY = sin(angle)
                let perpX = -dirY
                let perpY = dirX
                let lines = Int(diagonal / spacing) + 2
                for line in 0..<lines {
                    let offset = Double(line) * spacing - diagonal / 2
                    let cx = w / 2 + perpX * offset
                    let cy = h / 2 + perpY * offset
                    var path = Path()
                    path.move(to: CGPoint(x: cx - dirX * diagonal / 2, y: cy - dirY * diagonal / 2))
                    path.addLine(to: CGPoint(x: cx + dirX * diagonal / 2, y: cy + dirY * diagonal / 2))
                    ctx.stroke(path, with: .color(c(grating).opacity(grating == 0 ? 0.34 : 0.26)), style: StrokeStyle(lineWidth: 1.3))
                }
            }
        }
    }
}

struct RenewedKaleidoscopeMandalaView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.43.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let radius = min(w, h) * 0.42
            let sectors = 12
            let spin = t * 0.045
            for sector in 0..<sectors {
                for mirror in 0..<2 {
                    let sign = mirror == 0 ? 1.0 : -1.0
                    let baseAngle = spin + Double(sector) / Double(sectors) * 6.28318
                    func place(_ radial: Double, _ angular: Double) -> CGPoint {
                        let angle = baseAngle + sign * angular
                        return CGPoint(x: center.x + cos(angle) * radial, y: center.y + sin(angle) * radial)
                    }
                    var petal = Path()
                    petal.move(to: place(radius * 0.16, 0))
                    petal.addQuadCurve(to: place(radius * 0.96, 0), control: place(radius * 0.58, 0.24))
                    petal.addQuadCurve(to: place(radius * 0.16, 0), control: place(radius * 0.58, -0.24))
                    petal.closeSubpath()
                    ctx.fill(petal, with: .color(c(sector).opacity(0.20)))
                    ctx.stroke(petal, with: .color(c(sector).opacity(0.55)), style: StrokeStyle(lineWidth: 1.4))
                    let bead = place(radius * (0.68 + 0.10 * sin(t * 0.4 + Double(sector))), 0.13)
                    ctx.fill(Path(ellipseIn: CGRect(x: bead.x - 3.4, y: bead.y - 3.4, width: 6.8, height: 6.8)), with: .color(c(sector + 1).opacity(0.85)))
                    var arc = Path()
                    arc.move(to: place(radius * 0.34, -0.20))
                    arc.addQuadCurve(to: place(radius * 0.34, 0.20), control: place(radius * 0.46, 0))
                    ctx.stroke(arc, with: .color(c(sector + 2).opacity(0.6)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                }
            }
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - 7, y: center.y - 7, width: 14, height: 14)), with: .color(c(0).opacity(0.9)))
        }
    }
}

struct RenewedIsometricTileRippleView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.44.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let cols = scaled(16)
            let tileW = w / Double(cols)
            let tileH = tileW * 0.5
            let rows = Int(h / tileH) + 2
            for row in 0..<rows {
                for col in 0..<cols {
                    let cx = (Double(col) + (row % 2 == 0 ? 0.5 : 1.0)) * tileW
                    let cy = Double(row) * tileH
                    let dx = (cx - w / 2) / max(w, 1)
                    let dy = (cy - h / 2) / max(h, 1)
                    let dist = sqrt(dx * dx + dy * dy)
                    let ripple = 0.5 + 0.5 * sin(dist * 16.0 - t * 1.1)
                    let lift = ripple * tileH * 0.55
                    let shrink = 0.86 + ripple * 0.12
                    var tile = Path()
                    tile.move(to: CGPoint(x: cx, y: cy - tileH / 2 * shrink - lift))
                    tile.addLine(to: CGPoint(x: cx + tileW / 2 * shrink, y: cy - lift))
                    tile.addLine(to: CGPoint(x: cx, y: cy + tileH / 2 * shrink - lift))
                    tile.addLine(to: CGPoint(x: cx - tileW / 2 * shrink, y: cy - lift))
                    tile.closeSubpath()
                    ctx.fill(tile, with: .color(c(col + row).opacity(0.10 + ripple * 0.55)))
                    ctx.stroke(tile, with: .color(Color.white.opacity(0.08 + ripple * 0.18)), style: StrokeStyle(lineWidth: 1.0))
                }
            }
        }
    }
}

struct RenewedLowPolyFacetsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.45.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let cols = scaled(11)
            let rows = max(6, Int(Double(cols) * h / max(w, 1)))
            func vertex(_ col: Int, _ row: Int) -> CGPoint {
                let baseX = Double(col) * w / Double(cols)
                let baseY = Double(row) * h / Double(rows)
                let jitterX = col == 0 || col == cols ? 0 : (hash(col * 31 + row * 7) - 0.5) * w / Double(cols) * 0.7
                let jitterY = row == 0 || row == rows ? 0 : (hash(col * 17 + row * 41) - 0.5) * h / Double(rows) * 0.7
                return CGPoint(x: baseX + jitterX, y: baseY + jitterY)
            }
            for row in 0..<rows {
                for col in 0..<cols {
                    let a = vertex(col, row)
                    let b = vertex(col + 1, row)
                    let cPoint = vertex(col, row + 1)
                    let d = vertex(col + 1, row + 1)
                    let triangles = [(a, b, d), (a, d, cPoint)]
                    for (index, triangle) in triangles.enumerated() {
                        var path = Path()
                        path.move(to: triangle.0)
                        path.addLine(to: triangle.1)
                        path.addLine(to: triangle.2)
                        path.closeSubpath()
                        let shade = 0.5 + 0.5 * sin(t * 0.22 + Double(col) * 0.7 + Double(row) * 1.1 + Double(index) * 2.4)
                        ctx.fill(path, with: .color(c(col + row + index).opacity(0.12 + shade * 0.42)))
                        ctx.stroke(path, with: .color(Color.white.opacity(0.07)), style: StrokeStyle(lineWidth: 0.8))
                    }
                }
            }
        }
    }
}

struct RenewedDipoleFieldLinesView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.46.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let poleA = CGPoint(x: w * 0.38, y: h * 0.5)
            let poleB = CGPoint(x: w * 0.62, y: h * 0.5)
            func fieldAt(_ point: CGPoint) -> CGPoint {
                var fx = 0.0
                var fy = 0.0
                for (pole, charge) in [(poleA, 1.0), (poleB, -1.0)] {
                    let dx = point.x - pole.x
                    let dy = point.y - pole.y
                    let distSq = max(dx * dx + dy * dy, 60.0)
                    let dist = sqrt(distSq)
                    let strength = charge / distSq
                    fx += dx / dist * strength
                    fy += dy / dist * strength
                }
                let magnitude = max(sqrt(fx * fx + fy * fy), 0.0000001)
                return CGPoint(x: fx / magnitude, y: fy / magnitude)
            }
            let lineCount = scaled(26)
            for line in 0..<lineCount {
                let angle = Double(line) / Double(lineCount) * 6.28318
                var point = CGPoint(x: poleA.x + cos(angle) * 16, y: poleA.y + sin(angle) * 16)
                var path = Path()
                path.move(to: point)
                for _ in 0..<220 {
                    let direction = fieldAt(point)
                    point = CGPoint(x: point.x + direction.x * 5.5, y: point.y + direction.y * 5.5)
                    path.addLine(to: point)
                    let dxB = point.x - poleB.x
                    let dyB = point.y - poleB.y
                    if dxB * dxB + dyB * dyB < 220 {
                        break
                    }
                    if point.x < -30 || point.x > w + 30 || point.y < -30 || point.y > h + 30 {
                        break
                    }
                }
                ctx.stroke(path, with: .color(c(line).opacity(0.42)), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
            }
            for (index, pole) in [poleA, poleB].enumerated() {
                let pulse = 11 + 2.5 * sin(t * 1.4 + Double(index) * 3.14)
                ctx.fill(Path(ellipseIn: CGRect(x: pole.x - pulse, y: pole.y - pulse, width: pulse * 2, height: pulse * 2)), with: .color(c(index).opacity(0.22)))
                ctx.fill(Path(ellipseIn: CGRect(x: pole.x - 6, y: pole.y - 6, width: 12, height: 12)), with: .color(c(index)))
            }
        }
    }
}

struct RenewedUnderwaterLightRaysView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.47.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .linearGradient(Gradient(colors: [c(0).opacity(0.30), c(1).opacity(0.04)]), startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: h)))
            let rays = scaled(9)
            for i in 0..<rays {
                let topX = (Double(i) + 0.5) / Double(rays) * w
                let topWidth = w * (0.018 + hash(i * 3) * 0.030)
                let sway = sin(t * 0.16 + Double(i) * 1.37) * w * 0.045
                let bottomX = topX + w * 0.10 + sway
                let bottomWidth = topWidth * 3.2
                var shaft = Path()
                shaft.move(to: CGPoint(x: topX - topWidth, y: -4))
                shaft.addLine(to: CGPoint(x: topX + topWidth, y: -4))
                shaft.addLine(to: CGPoint(x: bottomX + bottomWidth, y: h))
                shaft.addLine(to: CGPoint(x: bottomX - bottomWidth, y: h))
                shaft.closeSubpath()
                ctx.fill(shaft, with: .linearGradient(Gradient(colors: [c(i).opacity(0.34), c(i).opacity(0.0)]), startPoint: CGPoint(x: topX, y: 0), endPoint: CGPoint(x: bottomX, y: h)))
            }
            for i in 0..<scaled(46) {
                let rise = (hash(i * 7) + t * 0.008 * (0.5 + hash(i * 3))).truncatingRemainder(dividingBy: 1.0)
                let x = hash(i * 11 + 1) * w + sin(t * 0.3 + Double(i)) * 6
                let y = (1.0 - rise) * h
                let radius = 1.0 + hash(i * 13) * 2.4
                ctx.stroke(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), with: .color(Color.white.opacity(0.28)), style: StrokeStyle(lineWidth: 1.0))
            }
        }
    }
}

struct RenewedStainedGlassPanelsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.48.title", language: AppLanguage.detectFromSystem())) { [background] ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            func subdivide(_ ctx: inout GraphicsContext, _ rect: CGRect, depth: Int, seed: Int) {
                let glow = 0.5 + 0.5 * sin(t * 0.24 + Double(seed) * 1.31)
                if depth <= 0 || rect.width < 46 || rect.height < 46 {
                    ctx.fill(Path(rect), with: .color(c(seed).opacity(0.16 + glow * 0.40)))
                    ctx.stroke(Path(rect), with: .color(background.opacity(0.85)), style: StrokeStyle(lineWidth: 3.0))
                    return
                }
                let vertical = rect.width > rect.height
                let ratio = 0.34 + hash(seed * 7 + depth) * 0.32
                if vertical {
                    let cut = rect.width * ratio
                    subdivide(&ctx, CGRect(x: rect.minX, y: rect.minY, width: cut, height: rect.height), depth: depth - 1, seed: seed * 2 + 1)
                    subdivide(&ctx, CGRect(x: rect.minX + cut, y: rect.minY, width: rect.width - cut, height: rect.height), depth: depth - 1, seed: seed * 2 + 2)
                } else {
                    let cut = rect.height * ratio
                    subdivide(&ctx, CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: cut), depth: depth - 1, seed: seed * 2 + 3)
                    subdivide(&ctx, CGRect(x: rect.minX, y: rect.minY + cut, width: rect.width, height: rect.height - cut), depth: depth - 1, seed: seed * 2 + 4)
                }
            }
            subdivide(&ctx, CGRect(x: 0, y: 0, width: w, height: h), depth: 5, seed: 5)
        }
    }
}
