import SwiftUI

struct CenturyTruchetArcTilesView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.73.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let cols = 10
            let tile = w / Double(cols)
            let rows = max(4, Int(h / tile) + 1)
            for row in 0..<rows {
                for col in 0..<cols {
                    let x = Double(col) * tile
                    let y = Double(row) * tile
                    let index = row * cols + col
                    if (row + col) % 2 == 0 {
                        ctx.fill(Path(CGRect(x: x, y: y, width: tile, height: tile)), with: .color(c(index).opacity(0.05)))
                    }
                    let r = tile / 2
                    var arcs = Path()
                    if hash(index * 7 + 3) < 0.5 {
                        arcs.addArc(center: CGPoint(x: x, y: y), radius: r, startAngle: Angle(radians: 0), endAngle: Angle(radians: Double.pi / 2), clockwise: false)
                        arcs.move(to: CGPoint(x: x + tile - r, y: y + tile))
                        arcs.addArc(center: CGPoint(x: x + tile, y: y + tile), radius: r, startAngle: Angle(radians: Double.pi), endAngle: Angle(radians: Double.pi * 1.5), clockwise: false)
                    } else {
                        arcs.move(to: CGPoint(x: x + tile, y: y + r))
                        arcs.addArc(center: CGPoint(x: x + tile, y: y), radius: r, startAngle: Angle(radians: Double.pi / 2), endAngle: Angle(radians: Double.pi), clockwise: false)
                        arcs.move(to: CGPoint(x: x, y: y + tile - r))
                        arcs.addArc(center: CGPoint(x: x, y: y + tile), radius: r, startAngle: Angle(radians: Double.pi * 1.5), endAngle: Angle(radians: Double.pi * 2), clockwise: false)
                    }
                    let pulse = 0.42 + 0.20 * sin(t * 0.35 + hash(index * 3) * 6.28)
                    ctx.stroke(arcs, with: .color(c(index).opacity(pulse)), style: StrokeStyle(lineWidth: tile * 0.17, lineCap: .round))
                    ctx.stroke(arcs, with: .color(Color.white.opacity(0.30)), style: StrokeStyle(lineWidth: max(1.2, tile * 0.035), lineCap: .round, dash: [tile * 0.16, tile * 0.30], dashPhase: -t * tile * 0.55))
                }
            }
        }
    }
}

struct CenturyFibonacciSpiralView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.74.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let unit = min(w, h) / 22.0
            var minX = 0.0
            var minY = 0.0
            var maxX = 1.0
            var maxY = 1.0
            var squares: [(Double, Double, Double)] = [(0, 0, 1)]
            let sizes = [1.0, 2.0, 3.0, 5.0, 8.0, 13.0]
            for (step, s) in sizes.enumerated() {
                var sx = 0.0
                var sy = 0.0
                switch step % 4 {
                case 0:
                    sx = maxX
                    sy = minY
                    maxX += s
                case 1:
                    sx = minX
                    sy = maxY
                    maxY += s
                case 2:
                    sx = minX - s
                    sy = minY
                    minX -= s
                default:
                    sx = minX
                    sy = minY - s
                    minY -= s
                }
                squares.append((sx, sy, s))
            }
            let originX = w / 2 - (minX + maxX) / 2 * unit
            let originY = h / 2 - (minY + maxY) / 2 * unit
            for (index, square) in squares.enumerated() {
                let rect = CGRect(x: originX + square.0 * unit, y: originY + square.1 * unit, width: square.2 * unit, height: square.2 * unit)
                ctx.fill(Path(rect), with: .color(c(index).opacity(0.07 + 0.03 * Double(index % 3))))
                ctx.stroke(Path(rect), with: .color(c(index).opacity(0.38)), style: StrokeStyle(lineWidth: 1.1))
            }
            let center = CGPoint(x: originX + 0.5 * unit, y: originY + 0.5 * unit)
            let growth = log(1.6180339887) / (Double.pi / 2)
            func spiralPoint(_ theta: Double) -> CGPoint {
                let r = unit * 0.55 * exp(growth * theta)
                return CGPoint(x: center.x + r * cos(theta + 0.6), y: center.y + r * sin(theta + 0.6))
            }
            var full = Path()
            for step in 0...220 {
                let theta = Double(step) / 220.0 * Double.pi * 4.6
                let point = spiralPoint(theta)
                if step == 0 { full.move(to: point) } else { full.addLine(to: point) }
            }
            ctx.stroke(full, with: .color(c(1).opacity(0.28)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
            let headTheta = (0.18 + (t * 0.045).truncatingRemainder(dividingBy: 1.0)) * Double.pi * 4.6
            var trail = Path()
            for step in 0...90 {
                let theta = max(0.0, headTheta - Double(90 - step) / 90.0 * 2.6)
                let point = spiralPoint(theta)
                if step == 0 { trail.move(to: point) } else { trail.addLine(to: point) }
            }
            ctx.stroke(trail, with: .color(c(2).opacity(0.85)), style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
            let head = spiralPoint(headTheta)
            ctx.fill(Path(ellipseIn: CGRect(x: head.x - 14, y: head.y - 14, width: 28, height: 28)), with: .radialGradient(Gradient(colors: [c(2).opacity(0.55), c(2).opacity(0)]), center: head, startRadius: 0, endRadius: 14))
            ctx.fill(Path(ellipseIn: CGRect(x: head.x - 4, y: head.y - 4, width: 8, height: 8)), with: .color(Color.white.opacity(0.95)))
        }
    }
}

struct CenturyCircuitTracePulsesView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.75.title", language: AppLanguage.detectFromSystem())) { [background] ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let dotStep = max(18.0, w / Double(scaled(34)))
            var gy = dotStep / 2
            while gy < h {
                var gx = dotStep / 2
                while gx < w {
                    ctx.fill(Path(ellipseIn: CGRect(x: gx - 1.1, y: gy - 1.1, width: 2.2, height: 2.2)), with: .color(c(0).opacity(0.13)))
                    gx += dotStep
                }
                gy += dotStep
            }
            let traces: [[(Double, Double)]] = [
                [(0.02, 0.18), (0.30, 0.18), (0.30, 0.42), (0.62, 0.42), (0.62, 0.24), (0.98, 0.24)],
                [(0.02, 0.72), (0.22, 0.72), (0.22, 0.52), (0.48, 0.52), (0.48, 0.80), (0.98, 0.80)],
                [(0.12, 0.98), (0.12, 0.60), (0.38, 0.60), (0.38, 0.32), (0.74, 0.32), (0.74, 0.02)],
                [(0.86, 0.98), (0.86, 0.58), (0.58, 0.58), (0.58, 0.88), (0.30, 0.88)],
                [(0.02, 0.38), (0.16, 0.38), (0.16, 0.90), (0.44, 0.90)],
                [(0.98, 0.46), (0.80, 0.46), (0.80, 0.66), (0.66, 0.66)]
            ]
            func pointAlong(_ trace: [(Double, Double)], _ fraction: Double) -> CGPoint {
                var lengths: [Double] = []
                var total = 0.0
                for i in 1..<trace.count {
                    let dx = (trace[i].0 - trace[i - 1].0) * w
                    let dy = (trace[i].1 - trace[i - 1].1) * h
                    let length = sqrt(dx * dx + dy * dy)
                    lengths.append(length)
                    total += length
                }
                var remaining = fraction * total
                for i in 1..<trace.count {
                    if remaining <= lengths[i - 1] || i == trace.count - 1 {
                        let f = lengths[i - 1] > 0 ? min(1.0, remaining / lengths[i - 1]) : 0
                        return CGPoint(x: (trace[i - 1].0 + (trace[i].0 - trace[i - 1].0) * f) * w, y: (trace[i - 1].1 + (trace[i].1 - trace[i - 1].1) * f) * h)
                    }
                    remaining -= lengths[i - 1]
                }
                return CGPoint(x: trace[trace.count - 1].0 * w, y: trace[trace.count - 1].1 * h)
            }
            for (index, trace) in traces.enumerated() {
                var path = Path()
                for (step, point) in trace.enumerated() {
                    let cg = CGPoint(x: point.0 * w, y: point.1 * h)
                    if step == 0 { path.move(to: cg) } else { path.addLine(to: cg) }
                }
                ctx.stroke(path, with: .color(c(index).opacity(0.20)), style: StrokeStyle(lineWidth: 5.0, lineCap: .round, lineJoin: .round))
                ctx.stroke(path, with: .color(c(index).opacity(0.62)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round, lineJoin: .round))
                for point in trace {
                    let cg = CGPoint(x: point.0 * w, y: point.1 * h)
                    ctx.fill(Path(ellipseIn: CGRect(x: cg.x - 4.5, y: cg.y - 4.5, width: 9, height: 9)), with: .color(background))
                    ctx.stroke(Path(ellipseIn: CGRect(x: cg.x - 4.5, y: cg.y - 4.5, width: 9, height: 9)), with: .color(c(index).opacity(0.85)), style: StrokeStyle(lineWidth: 2.0))
                }
                for pulseIndex in 0..<2 {
                    let fraction = (t * (0.055 + 0.012 * Double(index)) + hash(index * 9 + pulseIndex * 4)).truncatingRemainder(dividingBy: 1.0)
                    let head = pointAlong(trace, fraction)
                    ctx.fill(Path(ellipseIn: CGRect(x: head.x - 11, y: head.y - 11, width: 22, height: 22)), with: .radialGradient(Gradient(colors: [c(index).opacity(0.60), c(index).opacity(0)]), center: head, startRadius: 0, endRadius: 11))
                    ctx.fill(Path(ellipseIn: CGRect(x: head.x - 3, y: head.y - 3, width: 6, height: 6)), with: .color(Color.white.opacity(0.95)))
                }
            }
        }
    }
}

struct CenturySankeyFlowBandsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.76.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let sourceX = w * 0.10
            let targetX = w * 0.88
            let barWidth = max(10.0, w * 0.018)
            let weights = [0.34, 0.27, 0.22, 0.17]
            let targetCenters = [0.20, 0.42, 0.63, 0.83]
            let totalHeight = h * 0.62
            var sourceCursor = h * 0.19
            func cubic(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint, _ f: Double) -> CGPoint {
                let u = 1 - f
                let a = u * u * u
                let b = 3 * u * u * f
                let cc = 3 * u * f * f
                let d = f * f * f
                return CGPoint(x: a * p0.x + b * p1.x + cc * p2.x + d * p3.x, y: a * p0.y + b * p1.y + cc * p2.y + d * p3.y)
            }
            for index in 0..<4 {
                let breathe = 1.0 + 0.05 * sin(t * 0.4 + Double(index) * 1.7)
                let bandHeight = totalHeight * weights[index] * breathe
                let sourceTop = sourceCursor
                let sourceBottom = sourceCursor + bandHeight
                sourceCursor = sourceBottom + h * 0.012
                let targetTop = targetCenters[index] * h - bandHeight / 2
                let targetBottom = targetTop + bandHeight
                let bend = (targetX - sourceX) * 0.42
                var band = Path()
                band.move(to: CGPoint(x: sourceX + barWidth, y: sourceTop))
                band.addCurve(to: CGPoint(x: targetX, y: targetTop), control1: CGPoint(x: sourceX + barWidth + bend, y: sourceTop), control2: CGPoint(x: targetX - bend, y: targetTop))
                band.addLine(to: CGPoint(x: targetX, y: targetBottom))
                band.addCurve(to: CGPoint(x: sourceX + barWidth, y: sourceBottom), control1: CGPoint(x: targetX - bend, y: targetBottom), control2: CGPoint(x: sourceX + barWidth + bend, y: sourceBottom))
                band.closeSubpath()
                ctx.fill(band, with: .linearGradient(Gradient(colors: [c(index).opacity(0.55), c(index + 1).opacity(0.30)]), startPoint: CGPoint(x: sourceX, y: 0), endPoint: CGPoint(x: targetX, y: 0)))
                let top0 = CGPoint(x: sourceX + barWidth, y: sourceTop)
                let top1 = CGPoint(x: sourceX + barWidth + bend, y: sourceTop)
                let top2 = CGPoint(x: targetX - bend, y: targetTop)
                let top3 = CGPoint(x: targetX, y: targetTop)
                let bot0 = CGPoint(x: sourceX + barWidth, y: sourceBottom)
                let bot1 = CGPoint(x: sourceX + barWidth + bend, y: sourceBottom)
                let bot2 = CGPoint(x: targetX - bend, y: targetBottom)
                let bot3 = CGPoint(x: targetX, y: targetBottom)
                for dot in 0..<7 {
                    let f = (t * 0.07 + Double(dot) / 7.0 + hash(index * 13 + dot) * 0.05).truncatingRemainder(dividingBy: 1.0)
                    let top = cubic(top0, top1, top2, top3, f)
                    let bottom = cubic(bot0, bot1, bot2, bot3, f)
                    let lane = 0.25 + 0.5 * hash(dot * 7 + index * 31)
                    let point = CGPoint(x: top.x, y: top.y + (bottom.y - top.y) * lane)
                    ctx.fill(Path(ellipseIn: CGRect(x: point.x - 2.6, y: point.y - 2.6, width: 5.2, height: 5.2)), with: .color(Color.white.opacity(0.55 * sin(f * Double.pi))))
                }
                let targetRect = CGRect(x: targetX, y: targetTop, width: barWidth, height: bandHeight)
                ctx.fill(Path(roundedRect: targetRect, cornerRadius: 3), with: .color(c(index).opacity(0.90)))
            }
            let sourceRect = CGRect(x: sourceX, y: h * 0.19, width: barWidth, height: sourceCursor - h * 0.19)
            ctx.fill(Path(roundedRect: sourceRect, cornerRadius: 3), with: .color(c(0).opacity(0.95)))
        }
    }
}

struct CenturyChladniPlateView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.77.title", language: AppLanguage.detectFromSystem())) { [background] ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let side = min(w, h) * 0.86
            let plate = CGRect(x: (w - side) / 2, y: (h - side) / 2, width: side, height: side)
            ctx.fill(Path(roundedRect: plate, cornerRadius: side * 0.04), with: .color(c(0).opacity(0.06)))
            ctx.stroke(Path(roundedRect: plate, cornerRadius: side * 0.04), with: .color(c(0).opacity(0.35)), style: StrokeStyle(lineWidth: 1.4))
            let modeM = 3.0 + 1.6 * sin(t * 0.07)
            let modeN = 2.0 + 1.6 * cos(t * 0.053)
            let cols = scaled(96)
            let cell = side / Double(cols)
            for row in 0..<cols {
                for col in 0..<cols {
                    let u = (Double(col) + 0.5) / Double(cols) * 2 - 1
                    let v = (Double(row) + 0.5) / Double(cols) * 2 - 1
                    let field = cos(modeM * Double.pi * u) * cos(modeN * Double.pi * v) - cos(modeN * Double.pi * u) * cos(modeM * Double.pi * v)
                    let closeness = 1.0 - min(1.0, abs(field) / 0.16)
                    if closeness > 0.05 {
                        let jitterX = (hash(row * 131 + col * 7) - 0.5) * cell * 0.8
                        let jitterY = (hash(row * 57 + col * 13) - 0.5) * cell * 0.8
                        let x = plate.minX + (Double(col) + 0.5) * cell + jitterX
                        let y = plate.minY + (Double(row) + 0.5) * cell + jitterY
                        let radius = 0.7 + closeness * cell * 0.34
                        let tone = field >= 0 ? 1 : 2
                        ctx.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), with: .color(c(tone).opacity(0.18 + 0.72 * closeness)))
                    }
                }
            }
            let hub = CGPoint(x: w / 2, y: h / 2)
            ctx.fill(Path(ellipseIn: CGRect(x: hub.x - 5, y: hub.y - 5, width: 10, height: 10)), with: .color(background))
            ctx.stroke(Path(ellipseIn: CGRect(x: hub.x - 5, y: hub.y - 5, width: 10, height: 10)), with: .color(c(1).opacity(0.8)), style: StrokeStyle(lineWidth: 1.6))
        }
    }
}

struct CenturyHypotrochoidGearView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.78.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let ringR = min(w, h) * 0.40
            let gearR = ringR * 0.6
            let penD = gearR * 0.82
            func curvePoint(_ theta: Double) -> CGPoint {
                let ratio = (ringR - gearR) / gearR
                let x = (ringR - gearR) * cos(theta) + penD * cos(ratio * theta)
                let y = (ringR - gearR) * sin(theta) - penD * sin(ratio * theta)
                return CGPoint(x: center.x + x, y: center.y + y)
            }
            ctx.stroke(Path(ellipseIn: CGRect(x: center.x - ringR, y: center.y - ringR, width: ringR * 2, height: ringR * 2)), with: .color(c(0).opacity(0.30)), style: StrokeStyle(lineWidth: 1.4, dash: [3, 6]))
            for tooth in 0..<40 {
                let angle = Double(tooth) / 40.0 * Double.pi * 2
                let inner = CGPoint(x: center.x + cos(angle) * (ringR - 5), y: center.y + sin(angle) * (ringR - 5))
                let outer = CGPoint(x: center.x + cos(angle) * (ringR + 2), y: center.y + sin(angle) * (ringR + 2))
                var tick = Path()
                tick.move(to: inner)
                tick.addLine(to: outer)
                ctx.stroke(tick, with: .color(c(0).opacity(0.35)), style: StrokeStyle(lineWidth: 1.4))
            }
            var full = Path()
            for step in 0...360 {
                let theta = Double(step) / 360.0 * Double.pi * 6
                let point = curvePoint(theta)
                if step == 0 { full.move(to: point) } else { full.addLine(to: point) }
            }
            ctx.stroke(full, with: .color(c(1).opacity(0.30)), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
            let headTheta = t * 0.45
            for segment in 0..<26 {
                let start = headTheta - Double(26 - segment) * 0.09
                var piece = Path()
                for step in 0...8 {
                    let point = curvePoint(start + Double(step) * 0.01125)
                    if step == 0 { piece.move(to: point) } else { piece.addLine(to: point) }
                }
                ctx.stroke(piece, with: .color(c(2).opacity(0.10 + 0.85 * Double(segment) / 26.0)), style: StrokeStyle(lineWidth: 3.0, lineCap: .round))
            }
            let gearCenter = CGPoint(x: center.x + (ringR - gearR) * cos(headTheta), y: center.y + (ringR - gearR) * sin(headTheta))
            ctx.stroke(Path(ellipseIn: CGRect(x: gearCenter.x - gearR, y: gearCenter.y - gearR, width: gearR * 2, height: gearR * 2)), with: .color(c(3).opacity(0.45)), style: StrokeStyle(lineWidth: 1.4))
            let pen = curvePoint(headTheta)
            var arm = Path()
            arm.move(to: gearCenter)
            arm.addLine(to: pen)
            ctx.stroke(arm, with: .color(c(3).opacity(0.55)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: pen.x - 4, y: pen.y - 4, width: 8, height: 8)), with: .color(Color.white.opacity(0.95)))
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - 3, y: center.y - 3, width: 6, height: 6)), with: .color(c(0).opacity(0.8)))
        }
    }
}

struct CenturySunburstArcChartView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.79.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let base = min(w, h)
            let rings: [(Double, Double, Int, Double)] = [(0.16, 0.055, 5, 0.030), (0.245, 0.055, 9, -0.021), (0.33, 0.055, 14, 0.014)]
            for (ringIndex, ring) in rings.enumerated() {
                let radius = base * ring.0
                let thickness = base * ring.1
                var weights: [Double] = []
                var weightTotal = 0.0
                for segment in 0..<ring.2 {
                    let weight = 0.55 + hash(ringIndex * 97 + segment * 13)
                    weights.append(weight)
                    weightTotal += weight
                }
                var cursor = t * ring.3 + Double(ringIndex) * 0.7
                for segment in 0..<ring.2 {
                    let sweep = weights[segment] / weightTotal * Double.pi * 2
                    let gap = 0.035
                    var arc = Path()
                    arc.addArc(center: center, radius: radius, startAngle: Angle(radians: cursor + gap), endAngle: Angle(radians: cursor + sweep - gap), clockwise: false)
                    let alpha = 0.38 + 0.45 * hash(segment * 7 + ringIndex * 41)
                    ctx.stroke(arc, with: .color(c(segment + ringIndex * 2).opacity(alpha)), style: StrokeStyle(lineWidth: thickness, lineCap: .butt))
                    cursor += sweep
                }
            }
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - base * 0.085, y: center.y - base * 0.085, width: base * 0.17, height: base * 0.17)), with: .color(c(0).opacity(0.16)))
            ctx.stroke(Path(ellipseIn: CGRect(x: center.x - base * 0.085, y: center.y - base * 0.085, width: base * 0.17, height: base * 0.17)), with: .color(c(1).opacity(0.55)), style: StrokeStyle(lineWidth: 1.6))
            let pulse = 0.5 + 0.5 * sin(t * 0.8)
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - 4 - pulse * 2, y: center.y - 4 - pulse * 2, width: 8 + pulse * 4, height: 8 + pulse * 4)), with: .color(c(2).opacity(0.85)))
        }
    }
}

struct CenturyCityBlockGridView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.80.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let avenuesX = [0.14, 0.34, 0.54, 0.74, 0.90]
            let avenuesY = [0.20, 0.44, 0.68, 0.88]
            let road = max(14.0, min(w, h) * 0.045)
            for (index, fx) in avenuesX.enumerated() {
                ctx.fill(Path(CGRect(x: fx * w - road / 2, y: 0, width: road, height: h)), with: .color(c(index).opacity(0.10)))
            }
            for (index, fy) in avenuesY.enumerated() {
                ctx.fill(Path(CGRect(x: 0, y: fy * h - road / 2, width: w, height: road)), with: .color(c(index + 2).opacity(0.10)))
            }
            let edgesX = [0.0] + avenuesX + [1.0]
            let edgesY = [0.0] + avenuesY + [1.0]
            for row in 0..<(edgesY.count - 1) {
                for col in 0..<(edgesX.count - 1) {
                    let x0 = edgesX[col] * w + (col == 0 ? 6 : road / 2 + 5)
                    let x1 = edgesX[col + 1] * w - (col == edgesX.count - 2 ? 6 : road / 2 + 5)
                    let y0 = edgesY[row] * h + (row == 0 ? 6 : road / 2 + 5)
                    let y1 = edgesY[row + 1] * h - (row == edgesY.count - 2 ? 6 : road / 2 + 5)
                    if x1 > x0 + 8 && y1 > y0 + 8 {
                        let rect = CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
                        ctx.fill(Path(roundedRect: rect, cornerRadius: 5), with: .color(c(row * 3 + col).opacity(0.08 + 0.10 * hash(row * 31 + col * 7))))
                        ctx.stroke(Path(roundedRect: rect, cornerRadius: 5), with: .color(c(row + col).opacity(0.22)), style: StrokeStyle(lineWidth: 1.0))
                    }
                }
            }
            for (index, fx) in avenuesX.enumerated() {
                var centerLine = Path()
                centerLine.move(to: CGPoint(x: fx * w, y: 0))
                centerLine.addLine(to: CGPoint(x: fx * w, y: h))
                ctx.stroke(centerLine, with: .color(Color.white.opacity(0.18)), style: StrokeStyle(lineWidth: 1.2, dash: [8, 10], dashPhase: t * 14))
                for car in 0..<4 {
                    let direction = car % 2 == 0 ? 1.0 : -1.0
                    let speed = 0.045 + 0.03 * hash(index * 17 + car * 5)
                    var f = (hash(index * 23 + car * 11) + t * speed * direction).truncatingRemainder(dividingBy: 1.0)
                    if f < 0 { f += 1 }
                    let lane = direction > 0 ? road * 0.22 : -road * 0.22
                    let carRect = CGRect(x: fx * w + lane - 3.2, y: f * h - 6, width: 6.4, height: 12)
                    ctx.fill(Path(roundedRect: carRect, cornerRadius: 2.5), with: .color(c(index + car).opacity(0.92)))
                    let lightY = direction > 0 ? f * h + 7 : f * h - 7
                    ctx.fill(Path(ellipseIn: CGRect(x: fx * w + lane - 4.5, y: lightY - 4.5, width: 9, height: 9)), with: .radialGradient(Gradient(colors: [Color.white.opacity(0.65), Color.white.opacity(0)]), center: CGPoint(x: fx * w + lane, y: lightY), startRadius: 0, endRadius: 4.5))
                }
            }
            for (index, fy) in avenuesY.enumerated() {
                for car in 0..<3 {
                    let direction = car % 2 == 0 ? 1.0 : -1.0
                    let speed = 0.04 + 0.028 * hash(index * 29 + car * 3)
                    var f = (hash(index * 19 + car * 7) + t * speed * direction).truncatingRemainder(dividingBy: 1.0)
                    if f < 0 { f += 1 }
                    let lane = direction > 0 ? -road * 0.22 : road * 0.22
                    let carRect = CGRect(x: f * w - 6, y: fy * h + lane - 3.2, width: 12, height: 6.4)
                    ctx.fill(Path(roundedRect: carRect, cornerRadius: 2.5), with: .color(c(index + car + 1).opacity(0.92)))
                }
            }
        }
    }
}

struct CenturyTransitRouteLinesView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.81.title", language: AppLanguage.detectFromSystem())) { [background] ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let routes: [[(Double, Double)]] = [
                [(0.04, 0.78), (0.24, 0.62), (0.42, 0.62), (0.58, 0.44), (0.78, 0.44), (0.96, 0.26)],
                [(0.06, 0.16), (0.28, 0.16), (0.44, 0.34), (0.44, 0.58), (0.62, 0.74), (0.94, 0.74)],
                [(0.16, 0.96), (0.16, 0.70), (0.34, 0.50), (0.60, 0.50), (0.82, 0.30), (0.82, 0.06)],
                [(0.04, 0.40), (0.30, 0.40), (0.52, 0.24), (0.74, 0.24), (0.96, 0.52)]
            ]
            func routePoint(_ route: [(Double, Double)], _ fraction: Double) -> CGPoint {
                var lengths: [Double] = []
                var total = 0.0
                for i in 1..<route.count {
                    let dx = (route[i].0 - route[i - 1].0) * w
                    let dy = (route[i].1 - route[i - 1].1) * h
                    let length = sqrt(dx * dx + dy * dy)
                    lengths.append(length)
                    total += length
                }
                var remaining = fraction * total
                for i in 1..<route.count {
                    if remaining <= lengths[i - 1] || i == route.count - 1 {
                        let f = lengths[i - 1] > 0 ? min(1.0, remaining / lengths[i - 1]) : 0
                        return CGPoint(x: (route[i - 1].0 + (route[i].0 - route[i - 1].0) * f) * w, y: (route[i - 1].1 + (route[i].1 - route[i - 1].1) * f) * h)
                    }
                    remaining -= lengths[i - 1]
                }
                return CGPoint(x: route[route.count - 1].0 * w, y: route[route.count - 1].1 * h)
            }
            for (index, route) in routes.enumerated() {
                var path = Path()
                for (step, point) in route.enumerated() {
                    let cg = CGPoint(x: point.0 * w, y: point.1 * h)
                    if step == 0 { path.move(to: cg) } else { path.addLine(to: cg) }
                }
                ctx.stroke(path, with: .color(c(index).opacity(0.85)), style: StrokeStyle(lineWidth: 7.0, lineCap: .round, lineJoin: .round))
                ctx.stroke(path, with: .color(Color.white.opacity(0.35)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round, dash: [2, 9], dashPhase: -t * 18))
                for (step, point) in route.enumerated() {
                    let cg = CGPoint(x: point.0 * w, y: point.1 * h)
                    let radius = step == 0 || step == route.count - 1 ? 7.0 : 5.0
                    ctx.fill(Path(ellipseIn: CGRect(x: cg.x - radius, y: cg.y - radius, width: radius * 2, height: radius * 2)), with: .color(background))
                    ctx.stroke(Path(ellipseIn: CGRect(x: cg.x - radius, y: cg.y - radius, width: radius * 2, height: radius * 2)), with: .color(c(index).opacity(0.95)), style: StrokeStyle(lineWidth: 2.6))
                }
                for train in 0..<2 {
                    let raw = t * (0.045 + 0.01 * Double(index)) + Double(train) * 0.5 + hash(index * 7)
                    let cycle = raw.truncatingRemainder(dividingBy: 2.0)
                    let fraction = cycle < 1 ? cycle : 2 - cycle
                    let head = routePoint(route, fraction)
                    ctx.fill(Path(ellipseIn: CGRect(x: head.x - 13, y: head.y - 13, width: 26, height: 26)), with: .radialGradient(Gradient(colors: [c(index).opacity(0.55), c(index).opacity(0)]), center: head, startRadius: 0, endRadius: 13))
                    ctx.fill(Path(ellipseIn: CGRect(x: head.x - 5, y: head.y - 5, width: 10, height: 10)), with: .color(Color.white.opacity(0.98)))
                    ctx.stroke(Path(ellipseIn: CGRect(x: head.x - 5, y: head.y - 5, width: 10, height: 10)), with: .color(c(index).opacity(0.95)), style: StrokeStyle(lineWidth: 2.2))
                }
            }
        }
    }
}

struct CenturyLighthouseBeamView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.82.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            for star in 0..<scaled(46) {
                let x = hash(star * 7 + 1) * w
                let y = hash(star * 13 + 4) * h * 0.52
                let twinkle = 0.25 + 0.55 * (0.5 + 0.5 * sin(t * 0.9 + hash(star * 3) * 6.28))
                ctx.fill(Path(ellipseIn: CGRect(x: x - 1.3, y: y - 1.3, width: 2.6, height: 2.6)), with: .color(Color.white.opacity(twinkle * 0.7)))
            }
            let lamp = CGPoint(x: w * 0.72, y: h * 0.34)
            let beamAngle = t * 0.22
            for side in 0..<2 {
                let angle = beamAngle + Double(side) * Double.pi
                let reach = max(w, h) * 0.85
                let spread = 0.16
                var wedge = Path()
                wedge.move(to: lamp)
                wedge.addLine(to: CGPoint(x: lamp.x + cos(angle - spread) * reach, y: lamp.y + sin(angle - spread) * reach))
                wedge.addLine(to: CGPoint(x: lamp.x + cos(angle + spread) * reach, y: lamp.y + sin(angle + spread) * reach))
                wedge.closeSubpath()
                let tip = CGPoint(x: lamp.x + cos(angle) * reach, y: lamp.y + sin(angle) * reach)
                ctx.fill(wedge, with: .linearGradient(Gradient(colors: [c(1).opacity(0.42), c(1).opacity(0)]), startPoint: lamp, endPoint: tip))
            }
            for layer in 0..<4 {
                let baseY = h * (0.74 + 0.065 * Double(layer))
                var sea = Path()
                sea.move(to: CGPoint(x: 0, y: h))
                for step in 0...60 {
                    let u = Double(step) / 60.0
                    let y = baseY + sin(u * 7.0 + t * (0.35 + 0.08 * Double(layer)) + Double(layer) * 1.9) * h * 0.012
                    sea.addLine(to: CGPoint(x: u * w, y: y))
                }
                sea.addLine(to: CGPoint(x: w, y: h))
                sea.closeSubpath()
                ctx.fill(sea, with: .color(c(layer).opacity(0.14 + 0.07 * Double(layer))))
                var crest = Path()
                for step in 0...60 {
                    let u = Double(step) / 60.0
                    let y = baseY + sin(u * 7.0 + t * (0.35 + 0.08 * Double(layer)) + Double(layer) * 1.9) * h * 0.012
                    if step == 0 { crest.move(to: CGPoint(x: u * w, y: y)) } else { crest.addLine(to: CGPoint(x: u * w, y: y)) }
                }
                ctx.stroke(crest, with: .color(Color.white.opacity(0.16 + 0.05 * Double(layer))), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
            }
            var rock = Path()
            rock.move(to: CGPoint(x: w * 0.58, y: h * 0.80))
            rock.addLine(to: CGPoint(x: w * 0.66, y: h * 0.68))
            rock.addLine(to: CGPoint(x: w * 0.78, y: h * 0.68))
            rock.addLine(to: CGPoint(x: w * 0.88, y: h * 0.82))
            rock.addLine(to: CGPoint(x: w * 0.88, y: h))
            rock.addLine(to: CGPoint(x: w * 0.58, y: h))
            rock.closeSubpath()
            ctx.fill(rock, with: .color(c(3).opacity(0.35)))
            let towerTop = h * 0.38
            let towerBottom = h * 0.69
            for bandIndex in 0..<5 {
                let f0 = Double(bandIndex) / 5.0
                let f1 = Double(bandIndex + 1) / 5.0
                let y0 = towerTop + (towerBottom - towerTop) * f0
                let y1 = towerTop + (towerBottom - towerTop) * f1
                let half0 = w * (0.020 + 0.016 * f0)
                let half1 = w * (0.020 + 0.016 * f1)
                var band = Path()
                band.move(to: CGPoint(x: lamp.x - half0, y: y0))
                band.addLine(to: CGPoint(x: lamp.x + half0, y: y0))
                band.addLine(to: CGPoint(x: lamp.x + half1, y: y1))
                band.addLine(to: CGPoint(x: lamp.x - half1, y: y1))
                band.closeSubpath()
                ctx.fill(band, with: .color(bandIndex % 2 == 0 ? c(2).opacity(0.92) : Color.white.opacity(0.88)))
            }
            ctx.fill(Path(roundedRect: CGRect(x: lamp.x - w * 0.026, y: lamp.y - h * 0.030, width: w * 0.052, height: h * 0.062), cornerRadius: 3), with: .color(c(3).opacity(0.95)))
            var roof = Path()
            roof.move(to: CGPoint(x: lamp.x - w * 0.034, y: lamp.y - h * 0.030))
            roof.addLine(to: CGPoint(x: lamp.x, y: lamp.y - h * 0.085))
            roof.addLine(to: CGPoint(x: lamp.x + w * 0.034, y: lamp.y - h * 0.030))
            roof.closeSubpath()
            ctx.fill(roof, with: .color(c(3).opacity(0.95)))
            ctx.fill(Path(ellipseIn: CGRect(x: lamp.x - 26, y: lamp.y - 26, width: 52, height: 52)), with: .radialGradient(Gradient(colors: [c(1).opacity(0.75), c(1).opacity(0)]), center: lamp, startRadius: 0, endRadius: 26))
            ctx.fill(Path(ellipseIn: CGRect(x: lamp.x - 5, y: lamp.y - 5, width: 10, height: 10)), with: .color(Color.white.opacity(0.98)))
        }
    }
}

struct CenturyMoonPhaseCycleView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.83.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            for star in 0..<scaled(60) {
                let x = hash(star * 11 + 2) * w
                let y = hash(star * 17 + 6) * h * 0.80
                let twinkle = 0.20 + 0.60 * (0.5 + 0.5 * sin(t * 0.7 + hash(star * 5) * 6.28))
                ctx.fill(Path(ellipseIn: CGRect(x: x - 1.2, y: y - 1.2, width: 2.4, height: 2.4)), with: .color(Color.white.opacity(twinkle * 0.65)))
            }
            let center = CGPoint(x: w / 2, y: h * 0.46)
            let radius = min(w, h) * 0.30
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - radius * 1.7, y: center.y - radius * 1.7, width: radius * 3.4, height: radius * 3.4)), with: .radialGradient(Gradient(colors: [c(1).opacity(0.30), c(1).opacity(0)]), center: center, startRadius: radius * 0.7, endRadius: radius * 1.7))
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)), with: .color(c(0).opacity(0.16)))
            let phase = (t * 0.028 + 0.30).truncatingRemainder(dividingBy: 1.0)
            let mirror = phase < 0.5 ? 1.0 : -1.0
            let q = phase < 0.5 ? phase : 1.0 - phase
            let k = cos(q * Double.pi * 2)
            var lit = Path()
            for step in 0...48 {
                let theta = -Double.pi / 2 + Double(step) / 48.0 * Double.pi
                let point = CGPoint(x: center.x + mirror * radius * cos(theta), y: center.y + radius * sin(theta))
                if step == 0 { lit.move(to: point) } else { lit.addLine(to: point) }
            }
            for step in 0...48 {
                let theta = Double.pi / 2 - Double(step) / 48.0 * Double.pi
                let point = CGPoint(x: center.x + mirror * k * radius * cos(theta), y: center.y + radius * sin(theta))
                lit.addLine(to: point)
            }
            lit.closeSubpath()
            ctx.fill(lit, with: .linearGradient(Gradient(colors: [Color.white.opacity(0.96), c(1).opacity(0.88)]), startPoint: CGPoint(x: center.x - radius, y: center.y - radius), endPoint: CGPoint(x: center.x + radius, y: center.y + radius)))
            let craters: [(Double, Double, Double)] = [(-0.34, -0.22, 0.13), (0.18, -0.42, 0.09), (0.38, 0.16, 0.16), (-0.10, 0.34, 0.11), (0.05, 0.02, 0.07), (-0.48, 0.28, 0.08)]
            for crater in craters {
                let cx = center.x + crater.0 * radius
                let cy = center.y + crater.1 * radius
                let cr = crater.2 * radius
                ctx.fill(Path(ellipseIn: CGRect(x: cx - cr, y: cy - cr, width: cr * 2, height: cr * 2)), with: .color(c(3).opacity(0.14)))
                ctx.stroke(Path(ellipseIn: CGRect(x: cx - cr, y: cy - cr, width: cr * 2, height: cr * 2)), with: .color(c(3).opacity(0.10)), style: StrokeStyle(lineWidth: 1.0))
            }
            ctx.stroke(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)), with: .color(Color.white.opacity(0.28)), style: StrokeStyle(lineWidth: 1.2))
            for tick in 0..<8 {
                let angle = Double(tick) / 8.0 * Double.pi * 2 - Double.pi / 2
                let orbitR = radius * 1.28
                let point = CGPoint(x: center.x + cos(angle) * orbitR, y: center.y + sin(angle) * orbitR)
                let active = abs(Double(tick) / 8.0 - phase) < 0.07 || abs(Double(tick) / 8.0 - phase) > 0.93
                let dotR = active ? 5.0 : 2.6
                ctx.fill(Path(ellipseIn: CGRect(x: point.x - dotR, y: point.y - dotR, width: dotR * 2, height: dotR * 2)), with: .color(c(2).opacity(active ? 0.95 : 0.35)))
            }
            var horizon = Path()
            horizon.move(to: CGPoint(x: 0, y: h))
            for step in 0...60 {
                let u = Double(step) / 60.0
                let y = h * 0.90 + sin(u * 5.0 + 1.2) * h * 0.018
                horizon.addLine(to: CGPoint(x: u * w, y: y))
            }
            horizon.addLine(to: CGPoint(x: w, y: h))
            horizon.closeSubpath()
            ctx.fill(horizon, with: .color(c(3).opacity(0.30)))
        }
    }
}

struct CenturyOrreryPlanetOrbitsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.84.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let base = min(w, h)
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - base * 0.11, y: center.y - base * 0.11, width: base * 0.22, height: base * 0.22)), with: .radialGradient(Gradient(colors: [c(1).opacity(0.65), c(1).opacity(0)]), center: center, startRadius: 0, endRadius: base * 0.11))
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - base * 0.032, y: center.y - base * 0.032, width: base * 0.064, height: base * 0.064)), with: .color(c(1).opacity(0.98)))
            for planet in 0..<5 {
                let rx = base * (0.13 + 0.075 * Double(planet))
                let ry = rx * 0.78
                var orbit = Path()
                for step in 0...90 {
                    let angle = Double(step) / 90.0 * Double.pi * 2
                    let point = CGPoint(x: center.x + cos(angle) * rx, y: center.y + sin(angle) * ry)
                    if step == 0 { orbit.move(to: point) } else { orbit.addLine(to: point) }
                }
                orbit.closeSubpath()
                ctx.stroke(orbit, with: .color(c(planet).opacity(0.30)), style: StrokeStyle(lineWidth: 1.2))
                let speed = 0.55 / pow(rx / base * 6.0, 1.5)
                let angle = hash(planet * 13 + 4) * 6.28 + t * speed
                var trail = Path()
                for step in 0...24 {
                    let a = angle - Double(24 - step) * 0.035
                    let point = CGPoint(x: center.x + cos(a) * rx, y: center.y + sin(a) * ry)
                    if step == 0 { trail.move(to: point) } else { trail.addLine(to: point) }
                }
                ctx.stroke(trail, with: .color(c(planet).opacity(0.55)), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
                let position = CGPoint(x: center.x + cos(angle) * rx, y: center.y + sin(angle) * ry)
                let planetR = base * (0.016 + 0.006 * hash(planet * 7 + 2))
                ctx.fill(Path(ellipseIn: CGRect(x: position.x - planetR, y: position.y - planetR, width: planetR * 2, height: planetR * 2)), with: .color(c(planet).opacity(0.96)))
                ctx.fill(Path(ellipseIn: CGRect(x: position.x - planetR * 0.45, y: position.y - planetR * 0.55, width: planetR * 0.7, height: planetR * 0.7)), with: .color(Color.white.opacity(0.55)))
                if planet == 3 {
                    let moonAngle = t * 1.4
                    let moon = CGPoint(x: position.x + cos(moonAngle) * planetR * 2.4, y: position.y + sin(moonAngle) * planetR * 1.9)
                    var moonOrbit = Path()
                    for step in 0...40 {
                        let a = Double(step) / 40.0 * Double.pi * 2
                        let point = CGPoint(x: position.x + cos(a) * planetR * 2.4, y: position.y + sin(a) * planetR * 1.9)
                        if step == 0 { moonOrbit.move(to: point) } else { moonOrbit.addLine(to: point) }
                    }
                    moonOrbit.closeSubpath()
                    ctx.stroke(moonOrbit, with: .color(Color.white.opacity(0.25)), style: StrokeStyle(lineWidth: 1.0))
                    ctx.fill(Path(ellipseIn: CGRect(x: moon.x - 3, y: moon.y - 3, width: 6, height: 6)), with: .color(Color.white.opacity(0.92)))
                }
                if planet == 4 {
                    var ring = Path()
                    for step in 0...50 {
                        let a = Double(step) / 50.0 * Double.pi * 2
                        let point = CGPoint(x: position.x + cos(a) * planetR * 2.1, y: position.y + sin(a) * planetR * 0.62)
                        if step == 0 { ring.move(to: point) } else { ring.addLine(to: point) }
                    }
                    ring.closeSubpath()
                    ctx.stroke(ring, with: .color(c(planet).opacity(0.70)), style: StrokeStyle(lineWidth: 2.4))
                }
            }
        }
    }
}

struct CenturySpectrogramWaterfallView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.85.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let cols = scaled(38)
            let rows = 18
            let marginX = w * 0.06
            let marginY = h * 0.10
            let cellW = (w - marginX * 2) / Double(cols)
            let cellH = (h - marginY * 2) / Double(rows)
            let scroll = t * 2.2
            for col in 0..<cols {
                let timeIndex = Double(col) + scroll
                let fundamental = 0.30 + 0.16 * sin(timeIndex * 0.16)
                for row in 0..<rows {
                    let freq = Double(row) / Double(rows - 1)
                    var value = 0.0
                    for harmonic in 1...4 {
                        let centerFreq = fundamental * Double(harmonic)
                        if centerFreq < 1.05 {
                            let distance = (freq - centerFreq) / (0.045 + 0.012 * Double(harmonic))
                            value += exp(-distance * distance) / Double(harmonic)
                        }
                    }
                    value += 0.10 * hash(Int(timeIndex) * 71 + row * 13)
                    let level = min(1.0, value)
                    if level > 0.04 {
                        let x = marginX + Double(col) * cellW
                        let y = marginY + (1.0 - freq) * (h - marginY * 2) - cellH / 2
                        let inset = 1.0 + (1.0 - level) * cellW * 0.22
                        let rect = CGRect(x: x + inset, y: y + 1, width: max(2.0, cellW - inset * 2), height: max(2.0, cellH - 2))
                        let tone = level > 0.62 ? 2 : (level > 0.32 ? 1 : 0)
                        ctx.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(c(tone).opacity(0.10 + 0.85 * level)))
                    }
                }
            }
            var axis = Path()
            axis.move(to: CGPoint(x: marginX, y: h - marginY + 8))
            axis.addLine(to: CGPoint(x: w - marginX, y: h - marginY + 8))
            ctx.stroke(axis, with: .color(c(0).opacity(0.45)), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
            for tick in 0...10 {
                let x = marginX + Double(tick) / 10.0 * (w - marginX * 2)
                var mark = Path()
                mark.move(to: CGPoint(x: x, y: h - marginY + 8))
                mark.addLine(to: CGPoint(x: x, y: h - marginY + 14))
                ctx.stroke(mark, with: .color(c(0).opacity(0.45)), style: StrokeStyle(lineWidth: 1.4))
            }
            let playheadX = w - marginX - cellW * 1.5
            var playhead = Path()
            playhead.move(to: CGPoint(x: playheadX, y: marginY - 6))
            playhead.addLine(to: CGPoint(x: playheadX, y: h - marginY + 6))
            ctx.stroke(playhead, with: .color(Color.white.opacity(0.55)), style: StrokeStyle(lineWidth: 1.6, dash: [5, 5]))
        }
    }
}

struct CenturyActivityHeatmapGridView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.86.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let cols = scaled(30)
            let rows = 7
            let gap = max(3.0, w * 0.006)
            let cell = min((w * 0.88 - gap * Double(cols - 1)) / Double(cols), (h * 0.52 - gap * Double(rows - 1)) / Double(rows))
            let gridW = cell * Double(cols) + gap * Double(cols - 1)
            let gridH = cell * Double(rows) + gap * Double(rows - 1)
            let originX = (w - gridW) / 2
            let originY = (h - gridH) / 2
            let sweep = (t * 0.055).truncatingRemainder(dividingBy: 1.25) * Double(cols)
            for col in 0..<cols {
                for row in 0..<rows {
                    let weekdayBoost = row == 0 || row == 6 ? 0.35 : 1.0
                    let season = 0.55 + 0.45 * sin(Double(col) * 0.42 + Double(row) * 0.3)
                    var value = hash(col * 37 + row * 11) * season * weekdayBoost
                    let sweepDistance = (Double(col) - sweep) / 2.4
                    value += 0.45 * exp(-sweepDistance * sweepDistance)
                    let level = min(1.0, value)
                    let x = originX + Double(col) * (cell + gap)
                    let y = originY + Double(row) * (cell + gap)
                    let rect = CGRect(x: x, y: y, width: cell, height: cell)
                    let tone = level > 0.72 ? 2 : (level > 0.45 ? 1 : 0)
                    ctx.fill(Path(roundedRect: rect, cornerRadius: cell * 0.24), with: .color(c(tone).opacity(0.08 + 0.88 * level)))
                }
            }
            let todayCol = cols - 3
            let todayRow = 3
            let todayRect = CGRect(x: originX + Double(todayCol) * (cell + gap) - 2.5, y: originY + Double(todayRow) * (cell + gap) - 2.5, width: cell + 5, height: cell + 5)
            let ringPulse = 0.55 + 0.35 * sin(t * 1.6)
            ctx.stroke(Path(roundedRect: todayRect, cornerRadius: cell * 0.32), with: .color(Color.white.opacity(ringPulse)), style: StrokeStyle(lineWidth: 2.0))
            for month in 1..<7 {
                let x = originX + Double(month * cols / 7) * (cell + gap) - gap / 2
                var divider = Path()
                divider.move(to: CGPoint(x: x, y: originY - 10))
                divider.addLine(to: CGPoint(x: x, y: originY + gridH + 10))
                ctx.stroke(divider, with: .color(c(0).opacity(0.18)), style: StrokeStyle(lineWidth: 1.0, dash: [3, 5]))
            }
        }
    }
}
