import SwiftUI

func renewedHash(_ value: Int) -> Double {
    let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
    return raw - floor(raw)
}

func renewedColor(_ colors: [Color], _ index: Int) -> Color {
    guard !colors.isEmpty else { return .white }
    return colors[((index % colors.count) + colors.count) % colors.count]
}

struct RenewedStage: View {
    let colors: [Color]
    let background: Color
    let label: String
    let draw: (inout GraphicsContext, CGSize, Double, (Int) -> Int, (Int) -> Color, (Int) -> Double) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.previewIsPlaying) private var previewIsPlaying
    @Environment(\.previewPlaybackSpeed) private var previewPlaybackSpeed
    @State private var startDate = Date.now

    var body: some View {
        TimelineView(.animation(minimumInterval: PerformancePolicy.current.frameInterval, paused: reduceMotion || !previewIsPlaying)) { context in
            Canvas { canvas, size in
                var ctx = canvas
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                let time = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate) * previewPlaybackSpeed
                draw(&ctx, size, time, { PerformancePolicy.current.scaledCount($0) }, { renewedColor(colors, $0) }, { renewedHash($0) })
            }
        }
        .accessibilityLabel(label)
    }
}

struct RenewedTopographicContoursView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.2.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let cols = scaled(46)
            let rows = max(12, Int(Double(cols) * h / max(w, 1)))
            func heightAt(_ x: Double, _ y: Double) -> Double {
                let u = x / max(w, 1)
                let v = y / max(h, 1)
                return sin(u * 5.2 + t * 0.07) + cos(v * 4.4 - t * 0.05) + sin((u + v) * 3.1 + 1.7) + 0.6 * sin(u * 11.0 - v * 7.0 + t * 0.04)
            }
            let levels = [-2.4, -1.8, -1.2, -0.6, 0.0, 0.6, 1.2, 1.8, 2.4]
            for (levelIndex, level) in levels.enumerated() {
                var path = Path()
                for row in 0..<rows {
                    for col in 0..<cols {
                        let x0 = Double(col) * w / Double(cols)
                        let y0 = Double(row) * h / Double(rows)
                        let x1 = Double(col + 1) * w / Double(cols)
                        let y1 = Double(row + 1) * h / Double(rows)
                        let corners = [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
                        let values = corners.map { heightAt($0.0, $0.1) - level }
                        var crossings: [CGPoint] = []
                        for edge in 0..<4 {
                            let a = corners[edge]
                            let b = corners[(edge + 1) % 4]
                            let va = values[edge]
                            let vb = values[(edge + 1) % 4]
                            if (va < 0) != (vb < 0) {
                                let f = va / (va - vb)
                                crossings.append(CGPoint(x: a.0 + (b.0 - a.0) * f, y: a.1 + (b.1 - a.1) * f))
                            }
                        }
                        if crossings.count >= 2 {
                            path.move(to: crossings[0])
                            path.addLine(to: crossings[1])
                        }
                        if crossings.count == 4 {
                            path.move(to: crossings[2])
                            path.addLine(to: crossings[3])
                        }
                    }
                }
                ctx.stroke(path, with: .color(c(levelIndex).opacity(level == 0 ? 0.55 : 0.30)), style: StrokeStyle(lineWidth: level == 0 ? 1.6 : 1.0, lineCap: .round))
            }
        }
    }
}

struct RenewedVoronoiCellsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.3.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let sites = scaled(26)
            var points: [CGPoint] = []
            for i in 0..<sites {
                let drift = t * (0.012 + hash(i * 3 + 1) * 0.02)
                let px = (hash(i * 7 + 2) + 0.05 * sin(drift * 6.28 + hash(i) * 6.28)) * w
                let py = (hash(i * 11 + 5) + 0.05 * cos(drift * 6.28 + hash(i + 40) * 6.28)) * h
                points.append(CGPoint(x: px, y: py))
            }
            let step = max(7.0, w / 72.0)
            var gy = step / 2
            while gy < h {
                var gx = step / 2
                while gx < w {
                    var best = Double.greatestFiniteMagnitude
                    var second = Double.greatestFiniteMagnitude
                    var owner = 0
                    for (index, point) in points.enumerated() {
                        let dx = gx - point.x
                        let dy = gy - point.y
                        let d = dx * dx + dy * dy
                        if d < best {
                            second = best
                            best = d
                            owner = index
                        } else if d < second {
                            second = d
                        }
                    }
                    let edge = min(1.0, (sqrt(second) - sqrt(best)) / (step * 1.6))
                    let alpha = 0.10 + 0.22 * edge
                    ctx.fill(Path(CGRect(x: gx - step / 2, y: gy - step / 2, width: step + 1, height: step + 1)), with: .color(c(owner).opacity(alpha)))
                    gx += step
                }
                gy += step
            }
            for (index, point) in points.enumerated() {
                ctx.fill(Path(ellipseIn: CGRect(x: point.x - 2, y: point.y - 2, width: 4, height: 4)), with: .color(c(index).opacity(0.8)))
            }
        }
    }
}

struct RenewedSilkRibbonsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.5.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            for ribbon in 0..<3 {
                let baseY = h * (0.30 + 0.20 * Double(ribbon))
                let amp = h * (0.10 + 0.03 * Double(ribbon))
                let width = h * 0.085
                let phase = t * 0.16 + Double(ribbon) * 2.1
                let steps = 90
                var top: [CGPoint] = []
                var bottom: [CGPoint] = []
                for step in 0...steps {
                    let u = Double(step) / Double(steps)
                    let x = u * w
                    let y = baseY + sin(u * 4.6 + phase) * amp + sin(u * 9.3 - phase * 1.4) * amp * 0.28
                    let slope = cos(u * 4.6 + phase) * 0.55
                    let half = width / 2 * (0.75 + 0.25 * sin(u * 6.28 + phase))
                    top.append(CGPoint(x: x, y: y - half + slope * 6))
                    bottom.append(CGPoint(x: x, y: y + half + slope * 6))
                }
                var path = Path()
                path.move(to: top[0])
                for point in top.dropFirst() { path.addLine(to: point) }
                for point in bottom.reversed() { path.addLine(to: point) }
                path.closeSubpath()
                ctx.fill(path, with: .linearGradient(Gradient(colors: [c(ribbon).opacity(0.16), c(ribbon).opacity(0.62), c(ribbon + 1).opacity(0.20)]), startPoint: CGPoint(x: 0, y: baseY - width), endPoint: CGPoint(x: 0, y: baseY + width)))
                var edge = Path()
                edge.move(to: top[0])
                for point in top.dropFirst() { edge.addLine(to: point) }
                ctx.stroke(edge, with: .color(Color.white.opacity(0.35)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
            }
        }
    }
}

struct RenewedCanvasMeshGradientView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.7.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let controlCount = 9
            var controls: [(CGPoint, Int)] = []
            for i in 0..<controlCount {
                let col = Double(i % 3) / 2.0
                let row = Double(i / 3) / 2.0
                let px = (col + 0.13 * sin(t * 0.11 + hash(i * 3) * 6.28)) * w
                let py = (row + 0.13 * cos(t * 0.09 + hash(i * 5 + 1) * 6.28)) * h
                controls.append((CGPoint(x: px, y: py), i))
            }
            let step = max(9.0, w / 56.0)
            var gy = step / 2
            while gy < h + step {
                var gx = step / 2
                while gx < w + step {
                    var layers: [(Int, Double)] = []
                    var total = 0.0
                    for (point, index) in controls {
                        let dx = (gx - point.x) / max(w, 1)
                        let dy = (gy - point.y) / max(h, 1)
                        let weight = 1.0 / pow(dx * dx + dy * dy + 0.035, 1.35)
                        layers.append((index, weight))
                        total += weight
                    }
                    for (index, weight) in layers {
                        let alpha = min(0.85, weight / total * 1.5)
                        if alpha > 0.03 {
                            ctx.fill(Path(CGRect(x: gx - step / 2, y: gy - step / 2, width: step + 1.5, height: step + 1.5)), with: .color(c(index).opacity(alpha * 0.55)))
                        }
                    }
                    gx += step
                }
                gy += step
            }
        }
    }
}

struct RenewedGrainGradientFieldView: View {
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
                    VibeShaderLibrary.shared.renewedGrainField(
                        .boundingRect,
                        .float(reduceMotion ? Float(3.7) : VibeShaderLibrary.time(at: context.date, since: startDate)),
                        .color(background),
                        .color(renewedColor(colors, 0)),
                        .color(renewedColor(colors, 2))
                    )
                )
        }
        .accessibilityLabel("Gradiente com Grão")
    }
}

struct RenewedDotMatrixWaveView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.10.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let cols = scaled(34)
            let rows = max(10, Int(Double(cols) * h / max(w, 1)))
            let cellW = w / Double(cols)
            let cellH = h / Double(rows)
            let originX = w * (0.5 + 0.22 * sin(t * 0.07))
            let originY = h * (0.5 + 0.22 * cos(t * 0.055))
            for row in 0..<rows {
                for col in 0..<cols {
                    let x = (Double(col) + 0.5) * cellW
                    let y = (Double(row) + 0.5) * cellH
                    let dx = (x - originX) / max(w, 1)
                    let dy = (y - originY) / max(h, 1)
                    let dist = sqrt(dx * dx + dy * dy)
                    let wave = 0.5 + 0.5 * sin(dist * 22.0 - t * 0.9)
                    let radius = 0.8 + wave * min(cellW, cellH) * 0.30
                    let alpha = 0.12 + wave * 0.55
                    ctx.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), with: .color(c(col + row).opacity(alpha)))
                }
            }
        }
    }
}

struct RenewedInterferenceRingsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.11.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let sources = [CGPoint(x: w * (0.32 + 0.05 * sin(t * 0.08)), y: h * 0.42), CGPoint(x: w * (0.68 + 0.05 * cos(t * 0.06)), y: h * 0.58)]
            let maxRadius = max(w, h) * 0.85
            for (sourceIndex, source) in sources.enumerated() {
                let ringCount = scaled(26)
                for ring in 0..<ringCount {
                    let progress = (Double(ring) / Double(ringCount) + t * 0.018).truncatingRemainder(dividingBy: 1.0)
                    let radius = progress * maxRadius
                    let alpha = (1.0 - progress) * 0.34
                    if radius > 2 {
                        ctx.stroke(Path(ellipseIn: CGRect(x: source.x - radius, y: source.y - radius, width: radius * 2, height: radius * 2)), with: .color(c(sourceIndex).opacity(alpha)), style: StrokeStyle(lineWidth: 1.4))
                    }
                }
                ctx.fill(Path(ellipseIn: CGRect(x: source.x - 3, y: source.y - 3, width: 6, height: 6)), with: .color(c(sourceIndex).opacity(0.85)))
            }
        }
    }
}

struct RenewedConstellationNetworkView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.13.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let count = scaled(64)
            var points: [CGPoint] = []
            for i in 0..<count {
                let speed = 0.008 + hash(i * 3) * 0.014
                let px = (hash(i * 7 + 1) + t * speed * (hash(i + 90) - 0.5)).truncatingRemainder(dividingBy: 1.0)
                let py = (hash(i * 11 + 4) + t * speed * (hash(i + 140) - 0.5)).truncatingRemainder(dividingBy: 1.0)
                points.append(CGPoint(x: (px < 0 ? px + 1 : px) * w, y: (py < 0 ? py + 1 : py) * h))
            }
            let linkDistance = min(w, h) * 0.24
            for i in 0..<count {
                for j in (i + 1)..<count {
                    let dx = points[i].x - points[j].x
                    let dy = points[i].y - points[j].y
                    let dist = sqrt(dx * dx + dy * dy)
                    if dist < linkDistance {
                        var line = Path()
                        line.move(to: points[i])
                        line.addLine(to: points[j])
                        ctx.stroke(line, with: .color(c(i).opacity((1.0 - dist / linkDistance) * 0.35)), style: StrokeStyle(lineWidth: 1.0))
                    }
                }
            }
            for (index, point) in points.enumerated() {
                let radius = 1.6 + hash(index * 13) * 2.2
                ctx.fill(Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)), with: .color(c(index).opacity(0.85)))
            }
        }
    }
}

struct RenewedGentleRainView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.15.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let count = scaled(110)
            let slant = 0.16
            for i in 0..<count {
                let speed = 0.16 + hash(i * 3 + 1) * 0.22
                let progress = (hash(i * 7) + t * speed).truncatingRemainder(dividingBy: 1.15)
                let headY = progress * h * 1.1 - h * 0.05
                let headX = hash(i * 11 + 2) * w + headY * slant
                let length = 14 + hash(i * 13) * 30
                let alpha = 0.10 + hash(i * 17) * 0.30
                var streak = Path()
                streak.move(to: CGPoint(x: headX - length * slant, y: headY - length))
                streak.addLine(to: CGPoint(x: headX, y: headY))
                ctx.stroke(streak, with: .color(c(i).opacity(alpha)), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
                ctx.fill(Path(ellipseIn: CGRect(x: headX - 1.4, y: headY - 1.4, width: 2.8, height: 2.8)), with: .color(c(i).opacity(alpha + 0.25)))
            }
        }
    }
}

struct RenewedAmbientEqualizerView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.16.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let bars = scaled(36)
            let slot = w / Double(bars)
            let baseline = h * 0.82
            for i in 0..<bars {
                let u = Double(i) / Double(max(bars - 1, 1))
                let level = 0.34 + 0.26 * sin(t * 0.9 + u * 9.0) + 0.20 * sin(t * 1.7 - u * 17.0) + 0.12 * sin(t * 3.1 + u * 31.0)
                let barHeight = max(10.0, level * h * 0.62)
                let barWidth = slot * 0.52
                let x = Double(i) * slot + (slot - barWidth) / 2
                let rect = CGRect(x: x, y: baseline - barHeight, width: barWidth, height: barHeight)
                ctx.fill(Path(roundedRect: rect, cornerRadius: barWidth / 2), with: .linearGradient(Gradient(colors: [c(i).opacity(0.85), c(i + 1).opacity(0.35)]), startPoint: CGPoint(x: x, y: baseline - barHeight), endPoint: CGPoint(x: x, y: baseline)))
                let capY = baseline - barHeight - 10 - 4 * sin(t * 1.3 + u * 12.0)
                ctx.fill(Path(ellipseIn: CGRect(x: x + barWidth / 2 - 2, y: capY, width: 4, height: 4)), with: .color(c(i).opacity(0.7)))
            }
            var floor = Path()
            floor.move(to: CGPoint(x: 0, y: baseline + 14))
            floor.addLine(to: CGPoint(x: w, y: baseline + 14))
            ctx.stroke(floor, with: .color(Color.white.opacity(0.14)), style: StrokeStyle(lineWidth: 1.0))
        }
    }
}

struct RenewedLissajousTraceView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.17.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let radiusX = w * 0.36
            let radiusY = h * 0.34
            func pointAt(_ phase: Double) -> CGPoint {
                CGPoint(x: center.x + sin(phase * 3.0 + 1.57) * radiusX, y: center.y + sin(phase * 4.0) * radiusY)
            }
            var ghost = Path()
            for step in 0...240 {
                let point = pointAt(Double(step) / 240.0 * 6.28318)
                if step == 0 { ghost.move(to: point) } else { ghost.addLine(to: point) }
            }
            ctx.stroke(ghost, with: .color(c(1).opacity(0.16)), style: StrokeStyle(lineWidth: 1.2))
            let headPhase = t * 0.55
            let segments = scaled(90)
            for segment in 0..<segments {
                let f0 = Double(segment) / Double(segments)
                let f1 = Double(segment + 1) / Double(segments)
                var piece = Path()
                piece.move(to: pointAt(headPhase - (1.0 - f0) * 2.4))
                piece.addLine(to: pointAt(headPhase - (1.0 - f1) * 2.4))
                ctx.stroke(piece, with: .color(c(0).opacity(f1 * 0.85)), style: StrokeStyle(lineWidth: 1.0 + f1 * 2.6, lineCap: .round))
            }
            let head = pointAt(headPhase)
            ctx.fill(Path(ellipseIn: CGRect(x: head.x - 9, y: head.y - 9, width: 18, height: 18)), with: .color(c(0).opacity(0.20)))
            ctx.fill(Path(ellipseIn: CGRect(x: head.x - 3.5, y: head.y - 3.5, width: 7, height: 7)), with: .color(c(0)))
        }
    }
}

struct RenewedPhyllotaxisBloomView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.18.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let count = scaled(420)
            let center = CGPoint(x: w / 2, y: h / 2)
            let breathe = 0.92 + 0.08 * sin(t * 0.35)
            let maxRadius = min(w, h) * 0.46 * breathe
            for i in 0..<count {
                let f = Double(i) / Double(count)
                let angle = Double(i) * 2.39996 + t * 0.03
                let radius = sqrt(f) * maxRadius
                let x = center.x + cos(angle) * radius
                let y = center.y + sin(angle) * radius
                let dot = 1.2 + f * 4.6
                ctx.fill(Path(ellipseIn: CGRect(x: x - dot / 2, y: y - dot / 2, width: dot, height: dot)), with: .color(c(i / 60).opacity(0.25 + f * 0.65)))
            }
        }
    }
}

struct RenewedHoneycombPulseView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.19.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let radius = max(16.0, min(w, h) / 13.0)
            let hexW = radius * 1.732
            let hexH = radius * 1.5
            let cols = Int(w / hexW) + 2
            let rows = Int(h / hexH) + 2
            for row in 0..<rows {
                for col in 0..<cols {
                    let cx = Double(col) * hexW + (row % 2 == 0 ? 0 : hexW / 2)
                    let cy = Double(row) * hexH
                    let dx = (cx - w / 2) / max(w, 1)
                    let dy = (cy - h / 2) / max(h, 1)
                    let dist = sqrt(dx * dx + dy * dy)
                    let pulse = 0.5 + 0.5 * sin(dist * 14.0 - t * 0.8)
                    var hex = Path()
                    for corner in 0..<6 {
                        let angle = Double(corner) * 1.0472 + 0.5236
                        let point = CGPoint(x: cx + cos(angle) * (radius - 2), y: cy + sin(angle) * (radius - 2))
                        if corner == 0 { hex.move(to: point) } else { hex.addLine(to: point) }
                    }
                    hex.closeSubpath()
                    ctx.fill(hex, with: .color(c(col + row).opacity(0.05 + pulse * 0.30)))
                    ctx.stroke(hex, with: .color(c(col + row).opacity(0.10 + pulse * 0.35)), style: StrokeStyle(lineWidth: 1.0))
                }
            }
        }
    }
}

struct RenewedIsometricCubeFieldView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.21.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let cols = scaled(14)
            let rows = max(6, Int(Double(cols) * h / max(w, 1) * 0.8))
            let tileW = w / Double(cols)
            let tileH = tileW * 0.5
            for row in 0..<rows {
                for col in 0..<cols {
                    let cx = (Double(col) + 0.5) * tileW
                    let cy = (Double(row) + 0.5) * (h / Double(rows))
                    let wave = 0.5 + 0.5 * sin(Double(col) * 0.55 + Double(row) * 0.8 - t * 0.9)
                    let lift = wave * tileW * 0.85
                    let top = CGPoint(x: cx, y: cy - tileH / 2 - lift)
                    let right = CGPoint(x: cx + tileW / 2, y: cy - lift)
                    let bottom = CGPoint(x: cx, y: cy + tileH / 2 - lift)
                    let left = CGPoint(x: cx - tileW / 2, y: cy - lift)
                    let drop = lift + tileH * 0.9
                    var topFace = Path()
                    topFace.move(to: top)
                    topFace.addLine(to: right)
                    topFace.addLine(to: bottom)
                    topFace.addLine(to: left)
                    topFace.closeSubpath()
                    var leftFace = Path()
                    leftFace.move(to: left)
                    leftFace.addLine(to: bottom)
                    leftFace.addLine(to: CGPoint(x: bottom.x, y: bottom.y + drop))
                    leftFace.addLine(to: CGPoint(x: left.x, y: left.y + drop))
                    leftFace.closeSubpath()
                    var rightFace = Path()
                    rightFace.move(to: bottom)
                    rightFace.addLine(to: right)
                    rightFace.addLine(to: CGPoint(x: right.x, y: right.y + drop))
                    rightFace.addLine(to: CGPoint(x: bottom.x, y: bottom.y + drop))
                    rightFace.closeSubpath()
                    ctx.fill(leftFace, with: .color(c(col + row).opacity(0.34)))
                    ctx.fill(rightFace, with: .color(c(col + row).opacity(0.52)))
                    ctx.fill(topFace, with: .color(c(col + row).opacity(0.42 + wave * 0.45)))
                }
            }
        }
    }
}

struct RenewedDiagonalLightBandsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.22.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let diagonal = sqrt(w * w + h * h)
            let bandWidth = diagonal * 0.16
            for band in 0..<5 {
                let travel = (t * 0.014 + Double(band) * 0.22).truncatingRemainder(dividingBy: 1.3)
                let center = travel * diagonal * 1.3 - diagonal * 0.15
                let angle = 0.62
                let dirX = cos(angle)
                let dirY = sin(angle)
                let perpX = -dirY
                let perpY = dirX
                let cx = w / 2 + perpX * (center - diagonal / 2)
                let cy = h / 2 + perpY * (center - diagonal / 2)
                var path = Path()
                let corners = [(-diagonal / 2, -bandWidth / 2), (diagonal / 2, -bandWidth / 2), (diagonal / 2, bandWidth / 2), (-diagonal / 2, bandWidth / 2)]
                for (index, corner) in corners.enumerated() {
                    let point = CGPoint(x: cx + dirX * corner.0 + perpX * corner.1, y: cy + dirY * corner.0 + perpY * corner.1)
                    if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
                }
                path.closeSubpath()
                let start = CGPoint(x: cx - perpX * bandWidth / 2, y: cy - perpY * bandWidth / 2)
                let end = CGPoint(x: cx + perpX * bandWidth / 2, y: cy + perpY * bandWidth / 2)
                ctx.fill(path, with: .linearGradient(Gradient(colors: [c(band).opacity(0), c(band).opacity(0.30), c(band).opacity(0)]), startPoint: start, endPoint: end))
            }
        }
    }
}

struct RenewedPerspectiveGridFloorView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.23.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let horizon = h * 0.38
            let vanishX = w * (0.5 + 0.06 * sin(t * 0.05))
            ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: horizon)), with: .linearGradient(Gradient(colors: [c(1).opacity(0.20), c(0).opacity(0.02)]), startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: horizon)))
            let columns = scaled(17)
            for col in 0..<columns {
                let f = Double(col) / Double(columns - 1)
                let bottomX = (f - 0.5) * w * 2.6 + w / 2
                var line = Path()
                line.move(to: CGPoint(x: vanishX, y: horizon))
                line.addLine(to: CGPoint(x: bottomX, y: h))
                ctx.stroke(line, with: .color(c(col).opacity(0.32)), style: StrokeStyle(lineWidth: 1.1))
            }
            let rows = scaled(16)
            for row in 0..<rows {
                let progress = (Double(row) / Double(rows) + t * 0.045).truncatingRemainder(dividingBy: 1.0)
                let depth = progress * progress
                let y = horizon + depth * (h - horizon)
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y))
                line.addLine(to: CGPoint(x: w, y: y))
                ctx.stroke(line, with: .color(c(row).opacity(0.08 + depth * 0.45)), style: StrokeStyle(lineWidth: 0.8 + depth * 1.6))
            }
            var glow = Path()
            glow.move(to: CGPoint(x: 0, y: horizon))
            glow.addLine(to: CGPoint(x: w, y: horizon))
            ctx.stroke(glow, with: .color(c(0).opacity(0.65)), style: StrokeStyle(lineWidth: 1.6))
        }
    }
}

struct RenewedDoubleHelixNodesView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.26.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let steps = scaled(44)
            let centerY = h / 2
            let amp = h * 0.26
            for step in 0..<steps {
                let u = Double(step) / Double(steps - 1)
                let x = w * 0.06 + u * w * 0.88
                let phase = u * 12.56 + t * 0.7
                let yA = centerY + sin(phase) * amp
                let yB = centerY + sin(phase + 3.14159) * amp
                let depthA = 0.5 + 0.5 * cos(phase)
                let depthB = 0.5 + 0.5 * cos(phase + 3.14159)
                if step % 2 == 0 {
                    var rung = Path()
                    rung.move(to: CGPoint(x: x, y: yA))
                    rung.addLine(to: CGPoint(x: x, y: yB))
                    ctx.stroke(rung, with: .color(c(2).opacity(0.16 + 0.20 * abs(sin(phase)))), style: StrokeStyle(lineWidth: 1.2))
                }
                let radiusA = 2.4 + depthA * 4.4
                let radiusB = 2.4 + depthB * 4.4
                ctx.fill(Path(ellipseIn: CGRect(x: x - radiusB, y: yB - radiusB, width: radiusB * 2, height: radiusB * 2)), with: .color(c(1).opacity(0.35 + depthB * 0.6)))
                ctx.fill(Path(ellipseIn: CGRect(x: x - radiusA, y: yA - radiusA, width: radiusA * 2, height: radiusA * 2)), with: .color(c(0).opacity(0.35 + depthA * 0.6)))
            }
        }
    }
}

struct RenewedTorusKnotCurveView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.28.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let scale = min(w, h) * 0.30
            func knotPoint(_ u: Double) -> (CGPoint, Double) {
                let p = 2.0
                let q = 3.0
                let ring = 2.0 + cos(q * u + t * 0.12)
                let x3 = ring * cos(p * u)
                let y3 = ring * sin(p * u)
                let z3 = sin(q * u + t * 0.12)
                let tilt = 0.62 + 0.10 * sin(t * 0.07)
                let yTilt = y3 * cos(tilt) - z3 * sin(tilt)
                let zTilt = y3 * sin(tilt) + z3 * cos(tilt)
                return (CGPoint(x: center.x + x3 * scale * 0.52, y: center.y + yTilt * scale * 0.52), zTilt)
            }
            let segments = scaled(360)
            for segment in 0..<segments {
                let u0 = Double(segment) / Double(segments) * 6.28318
                let u1 = Double(segment + 1) / Double(segments) * 6.28318
                let a = knotPoint(u0)
                let b = knotPoint(u1)
                let depth = (a.1 + 1.6) / 3.2
                var piece = Path()
                piece.move(to: a.0)
                piece.addLine(to: b.0)
                ctx.stroke(piece, with: .color(c(segment / 90).opacity(0.30 + depth * 0.65)), style: StrokeStyle(lineWidth: 1.6 + depth * 4.2, lineCap: .round))
            }
        }
    }
}

struct RenewedSoftBokehDriftView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.29.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let count = scaled(30)
            for layer in 0..<3 {
                var layerContext = ctx
                layerContext.addFilter(.blur(radius: Double(10 - layer * 3)))
                for i in 0..<count where i % 3 == layer {
                    let speed = 0.004 + Double(layer) * 0.004
                    let px = (hash(i * 7 + 1) + t * speed * (hash(i + 60) - 0.3)).truncatingRemainder(dividingBy: 1.2)
                    let py = hash(i * 11 + 3) + 0.03 * sin(t * 0.12 + hash(i) * 6.28)
                    let radius = (0.035 + hash(i * 13) * 0.075) * min(w, h) * (0.8 + Double(layer) * 0.25)
                    let x = (px < 0 ? px + 1.2 : px) * w - w * 0.1
                    let y = py * h
                    layerContext.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), with: .color(c(i).opacity(0.10 + Double(layer) * 0.07)))
                    layerContext.stroke(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), with: .color(Color.white.opacity(0.10)), style: StrokeStyle(lineWidth: 1.4))
                }
            }
        }
    }
}
