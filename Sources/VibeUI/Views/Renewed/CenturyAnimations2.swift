import SwiftUI

struct CenturyCandlestickMarketView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.87.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let count = scaled(24)
            let marginX = w * 0.05
            let slot = (w - marginX * 2) / Double(count)
            let top = h * 0.14
            let bottom = h * 0.86
            for grid in 0...4 {
                let y = top + (bottom - top) * Double(grid) / 4.0
                var line = Path()
                line.move(to: CGPoint(x: marginX, y: y))
                line.addLine(to: CGPoint(x: w - marginX, y: y))
                ctx.stroke(line, with: .color(c(0).opacity(0.14)), style: StrokeStyle(lineWidth: 1.0, dash: [4, 6]))
            }
            let shift = (t * 0.35).truncatingRemainder(dividingBy: 1.0)
            let baseIndex = Int(t * 0.35)
            func priceAt(_ index: Int) -> Double {
                let x = Double(index)
                return 0.52 + 0.20 * sin(x * 0.32) + 0.10 * sin(x * 0.83 + 1.4) + 0.10 * (hash(index * 17 + 5) - 0.5)
            }
            var closes: [CGPoint] = []
            for slotIndex in 0...count {
                let index = baseIndex + slotIndex
                let open = priceAt(index)
                let close = priceAt(index + 1)
                let high = max(open, close) + 0.03 + 0.05 * hash(index * 23 + 1)
                let low = min(open, close) - 0.03 - 0.05 * hash(index * 29 + 7)
                let x = marginX + (Double(slotIndex) - shift + 0.5) * slot
                func yFor(_ price: Double) -> Double {
                    return bottom - price * (bottom - top)
                }
                let up = close >= open
                let tone = up ? 1 : 3
                var wick = Path()
                wick.move(to: CGPoint(x: x, y: yFor(high)))
                wick.addLine(to: CGPoint(x: x, y: yFor(low)))
                ctx.stroke(wick, with: .color(c(tone).opacity(0.75)), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                let bodyTop = yFor(max(open, close))
                let bodyHeight = max(4.0, abs(yFor(open) - yFor(close)))
                let bodyRect = CGRect(x: x - slot * 0.30, y: bodyTop, width: slot * 0.60, height: bodyHeight)
                ctx.fill(Path(roundedRect: bodyRect, cornerRadius: 2), with: .color(c(tone).opacity(0.92)))
                closes.append(CGPoint(x: x, y: yFor(close)))
            }
            var trend = Path()
            for (index, point) in closes.enumerated() {
                if index == 0 { trend.move(to: point) } else { trend.addLine(to: point) }
            }
            ctx.stroke(trend, with: .color(Color.white.opacity(0.45)), style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
            if let last = closes.last {
                let pulse = 0.5 + 0.5 * sin(t * 2.2)
                ctx.fill(Path(ellipseIn: CGRect(x: last.x - 5 - pulse * 3, y: last.y - 5 - pulse * 3, width: 10 + pulse * 6, height: 10 + pulse * 6)), with: .color(c(2).opacity(0.35)))
                ctx.fill(Path(ellipseIn: CGRect(x: last.x - 3.5, y: last.y - 3.5, width: 7, height: 7)), with: .color(Color.white.opacity(0.95)))
            }
        }
    }
}

struct CenturyGaussianClusterFieldView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.88.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            var axisX = Path()
            axisX.move(to: CGPoint(x: w * 0.07, y: h * 0.88))
            axisX.addLine(to: CGPoint(x: w * 0.95, y: h * 0.88))
            ctx.stroke(axisX, with: .color(c(0).opacity(0.40)), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
            var axisY = Path()
            axisY.move(to: CGPoint(x: w * 0.07, y: h * 0.88))
            axisY.addLine(to: CGPoint(x: w * 0.07, y: h * 0.10))
            ctx.stroke(axisY, with: .color(c(0).opacity(0.40)), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
            for grid in 1...4 {
                let y = h * 0.88 - Double(grid) * h * 0.17
                var line = Path()
                line.move(to: CGPoint(x: w * 0.07, y: y))
                line.addLine(to: CGPoint(x: w * 0.95, y: y))
                ctx.stroke(line, with: .color(c(0).opacity(0.10)), style: StrokeStyle(lineWidth: 1.0))
            }
            let centers: [(Double, Double, Double)] = [(0.30, 0.34, 0.085), (0.62, 0.26, 0.065), (0.48, 0.64, 0.10), (0.80, 0.58, 0.075)]
            let perCluster = scaled(46)
            for (cluster, center) in centers.enumerated() {
                let breathe = 1.0 + 0.10 * sin(t * 0.45 + Double(cluster) * 1.6)
                let spread = center.2 * min(w, h) * breathe
                let cx = center.0 * w + sin(t * 0.11 + Double(cluster) * 2.0) * w * 0.012
                let cy = center.1 * h + cos(t * 0.09 + Double(cluster) * 1.7) * h * 0.014
                for point in 0..<perCluster {
                    let seed = cluster * 1000 + point * 17
                    let u1 = max(0.001, hash(seed + 1))
                    let u2 = hash(seed + 2)
                    let radius = sqrt(-2.0 * log(u1)) * spread * 0.55
                    let angle = u2 * Double.pi * 2
                    let x = cx + cos(angle) * radius
                    let y = cy + sin(angle) * radius * 0.82
                    let density = exp(-radius * radius / (spread * spread))
                    let dotR = 1.6 + 2.2 * density
                    ctx.fill(Path(ellipseIn: CGRect(x: x - dotR, y: y - dotR, width: dotR * 2, height: dotR * 2)), with: .color(c(cluster).opacity(0.25 + 0.65 * density)))
                }
                ctx.stroke(Path(ellipseIn: CGRect(x: cx - spread, y: cy - spread * 0.82, width: spread * 2, height: spread * 1.64)), with: .color(c(cluster).opacity(0.35)), style: StrokeStyle(lineWidth: 1.3, dash: [5, 6], dashPhase: t * 8))
                ctx.fill(Path(ellipseIn: CGRect(x: cx - 4, y: cy - 4, width: 8, height: 8)), with: .color(Color.white.opacity(0.95)))
                ctx.stroke(Path(ellipseIn: CGRect(x: cx - 4, y: cy - 4, width: 8, height: 8)), with: .color(c(cluster).opacity(0.95)), style: StrokeStyle(lineWidth: 2.0))
            }
        }
    }
}

struct CenturyBellCurveDistributionView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.89.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let baseline = h * 0.84
            let topLimit = h * 0.16
            for grid in 0...3 {
                let y = baseline - (baseline - topLimit) * Double(grid) / 3.0
                var line = Path()
                line.move(to: CGPoint(x: w * 0.06, y: y))
                line.addLine(to: CGPoint(x: w * 0.96, y: y))
                ctx.stroke(line, with: .color(c(0).opacity(0.12)), style: StrokeStyle(lineWidth: 1.0))
            }
            for curve in 0..<3 {
                let mean = 0.34 + 0.17 * Double(curve) + 0.045 * sin(t * 0.22 + Double(curve) * 2.1)
                let sigma = 0.075 + 0.022 * Double(curve) + 0.014 * sin(t * 0.17 + Double(curve) * 1.3)
                let peak = (baseline - topLimit) * (0.92 - 0.16 * Double(curve))
                func curveY(_ u: Double) -> Double {
                    let distance = (u - mean) / sigma
                    return baseline - peak * exp(-0.5 * distance * distance)
                }
                var filled = Path()
                filled.move(to: CGPoint(x: w * 0.05, y: baseline))
                for step in 0...110 {
                    let u = 0.05 + Double(step) / 110.0 * 0.92
                    filled.addLine(to: CGPoint(x: u * w, y: curveY(u)))
                }
                filled.addLine(to: CGPoint(x: w * 0.97, y: baseline))
                filled.closeSubpath()
                ctx.fill(filled, with: .linearGradient(Gradient(colors: [c(curve).opacity(0.42), c(curve).opacity(0.05)]), startPoint: CGPoint(x: 0, y: topLimit), endPoint: CGPoint(x: 0, y: baseline)))
                var outline = Path()
                for step in 0...110 {
                    let u = 0.05 + Double(step) / 110.0 * 0.92
                    let point = CGPoint(x: u * w, y: curveY(u))
                    if step == 0 { outline.move(to: point) } else { outline.addLine(to: point) }
                }
                ctx.stroke(outline, with: .color(c(curve).opacity(0.90)), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
                var meanLine = Path()
                meanLine.move(to: CGPoint(x: mean * w, y: baseline))
                meanLine.addLine(to: CGPoint(x: mean * w, y: curveY(mean)))
                ctx.stroke(meanLine, with: .color(c(curve).opacity(0.65)), style: StrokeStyle(lineWidth: 1.6, dash: [5, 5], dashPhase: -t * 10))
                ctx.fill(Path(ellipseIn: CGRect(x: mean * w - 4.5, y: curveY(mean) - 4.5, width: 9, height: 9)), with: .color(Color.white.opacity(0.95)))
                for side in [-1.0, 1.0] {
                    let u = mean + side * sigma
                    var sigmaTick = Path()
                    sigmaTick.move(to: CGPoint(x: u * w, y: baseline - 7))
                    sigmaTick.addLine(to: CGPoint(x: u * w, y: baseline + 7))
                    ctx.stroke(sigmaTick, with: .color(c(curve).opacity(0.70)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
                }
            }
            var axis = Path()
            axis.move(to: CGPoint(x: w * 0.05, y: baseline))
            axis.addLine(to: CGPoint(x: w * 0.97, y: baseline))
            ctx.stroke(axis, with: .color(c(0).opacity(0.55)), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
        }
    }
}

struct CenturyNeuralLayerActivationsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.90.title", language: AppLanguage.detectFromSystem())) { [background] ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let layers = [4, 6, 6, 3]
            var positions: [[CGPoint]] = []
            for (layer, count) in layers.enumerated() {
                let x = w * (0.16 + 0.225 * Double(layer))
                var column: [CGPoint] = []
                for node in 0..<count {
                    let f = count == 1 ? 0.5 : Double(node) / Double(count - 1)
                    column.append(CGPoint(x: x, y: h * (0.20 + 0.60 * f)))
                }
                positions.append(column)
            }
            let wave = (t * 0.16).truncatingRemainder(dividingBy: 1.35) * 3.6 - 0.3
            for layer in 0..<(layers.count - 1) {
                let boost = exp(-pow(Double(layer) + 0.5 - wave, 2) / 0.35)
                for source in positions[layer] {
                    for target in positions[layer + 1] {
                        var edge = Path()
                        edge.move(to: source)
                        edge.addLine(to: target)
                        ctx.stroke(edge, with: .color(c(layer).opacity(0.07 + 0.38 * boost)), style: StrokeStyle(lineWidth: 1.0 + 1.3 * boost))
                    }
                }
                for source in positions[layer] {
                    for target in positions[layer + 1] {
                        let travel = min(1.0, max(0.0, wave - Double(layer)))
                        if travel > 0.02 && travel < 0.98 {
                            let point = CGPoint(x: source.x + (target.x - source.x) * travel, y: source.y + (target.y - source.y) * travel)
                            ctx.fill(Path(ellipseIn: CGRect(x: point.x - 2.4, y: point.y - 2.4, width: 4.8, height: 4.8)), with: .color(c(layer + 1).opacity(0.85 * boost)))
                        }
                    }
                }
            }
            for (layer, column) in positions.enumerated() {
                let activation = exp(-pow(Double(layer) - wave, 2) / 0.30)
                for (node, point) in column.enumerated() {
                    let shimmer = 0.5 + 0.5 * sin(t * 1.1 + Double(layer * 7 + node * 3))
                    let radius = min(w, h) * (0.026 + 0.010 * activation)
                    ctx.fill(Path(ellipseIn: CGRect(x: point.x - radius * 1.9, y: point.y - radius * 1.9, width: radius * 3.8, height: radius * 3.8)), with: .radialGradient(Gradient(colors: [c(layer).opacity(0.45 * activation + 0.08), c(layer).opacity(0)]), center: point, startRadius: 0, endRadius: radius * 1.9))
                    ctx.fill(Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)), with: .color(background))
                    ctx.stroke(Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)), with: .color(c(layer).opacity(0.55 + 0.40 * activation)), style: StrokeStyle(lineWidth: 2.2))
                    let coreR = radius * (0.30 + 0.45 * activation * shimmer)
                    ctx.fill(Path(ellipseIn: CGRect(x: point.x - coreR, y: point.y - coreR, width: coreR * 2, height: coreR * 2)), with: .color(c(layer).opacity(0.35 + 0.60 * activation)))
                }
            }
        }
    }
}

struct CenturySnowflakeCrystalView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.91.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let maxR = min(w, h) * 0.42
            let growth = 0.62 + 0.38 * (0.5 + 0.5 * sin(t * 0.28 + 0.8))
            let rotation = t * 0.03
            func armPoint(_ angle: Double, _ distance: Double, _ sideOffset: Double) -> CGPoint {
                let perpendicular = angle + Double.pi / 2
                return CGPoint(x: center.x + cos(angle) * distance + cos(perpendicular) * sideOffset, y: center.y + sin(angle) * distance + sin(perpendicular) * sideOffset)
            }
            for arm in 0..<6 {
                let angle = rotation + Double(arm) * Double.pi / 3
                var main = Path()
                main.move(to: center)
                main.addLine(to: armPoint(angle, maxR * growth, 0))
                ctx.stroke(main, with: .color(c(1).opacity(0.90)), style: StrokeStyle(lineWidth: 3.4, lineCap: .round))
                for branch in 1...5 {
                    let f = Double(branch) / 6.0
                    let branchGrowth = min(1.0, max(0.0, (growth - f * 0.55) / 0.45))
                    if branchGrowth > 0.03 {
                        let baseDistance = maxR * f * growth
                        let branchLength = maxR * 0.34 * (1.0 - f * 0.72) * branchGrowth
                        for side in [-1.0, 1.0] {
                            let branchAngle = angle + side * Double.pi / 3
                            let start = armPoint(angle, baseDistance, 0)
                            let end = CGPoint(x: start.x + cos(branchAngle) * branchLength, y: start.y + sin(branchAngle) * branchLength)
                            var limb = Path()
                            limb.move(to: start)
                            limb.addLine(to: end)
                            ctx.stroke(limb, with: .color(c(2).opacity(0.78)), style: StrokeStyle(lineWidth: 2.6 - f * 1.1, lineCap: .round))
                            for sub in 1...2 {
                                let subF = Double(sub) / 3.0
                                let subStart = CGPoint(x: start.x + (end.x - start.x) * subF, y: start.y + (end.y - start.y) * subF)
                                let subAngle = branchAngle + side * Double.pi / 3
                                let subLength = branchLength * 0.34 * (1.0 - subF * 0.4)
                                var twig = Path()
                                twig.move(to: subStart)
                                twig.addLine(to: CGPoint(x: subStart.x + cos(subAngle) * subLength, y: subStart.y + sin(subAngle) * subLength))
                                ctx.stroke(twig, with: .color(c(0).opacity(0.62)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                            }
                            ctx.fill(Path(ellipseIn: CGRect(x: end.x - 2.6, y: end.y - 2.6, width: 5.2, height: 5.2)), with: .color(Color.white.opacity(0.85)))
                        }
                    }
                }
                let tip = armPoint(angle, maxR * growth, 0)
                ctx.fill(Path(ellipseIn: CGRect(x: tip.x - 4, y: tip.y - 4, width: 8, height: 8)), with: .color(Color.white.opacity(0.95)))
            }
            var hexagon = Path()
            for step in 0...6 {
                let angle = rotation + Double(step) * Double.pi / 3 + Double.pi / 6
                let point = CGPoint(x: center.x + cos(angle) * maxR * 0.10, y: center.y + sin(angle) * maxR * 0.10)
                if step == 0 { hexagon.move(to: point) } else { hexagon.addLine(to: point) }
            }
            hexagon.closeSubpath()
            ctx.fill(hexagon, with: .color(c(1).opacity(0.35)))
            ctx.stroke(hexagon, with: .color(Color.white.opacity(0.85)), style: StrokeStyle(lineWidth: 2.0, lineJoin: .round))
            for flake in 0..<scaled(26) {
                let fall = (hash(flake * 7 + 3) + t * (0.018 + 0.02 * hash(flake * 3))).truncatingRemainder(dividingBy: 1.0)
                let x = hash(flake * 13 + 1) * w + sin(t * 0.5 + Double(flake)) * 8
                let y = fall * h
                ctx.fill(Path(ellipseIn: CGRect(x: x - 1.8, y: y - 1.8, width: 3.6, height: 3.6)), with: .color(Color.white.opacity(0.35)))
            }
        }
    }
}

struct CenturyLightningDischargeView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.92.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let cycleLength = 4.6
            let cycleTime = t + 1.8
            let cycle = Int(cycleTime / cycleLength)
            let phase = (cycleTime / cycleLength).truncatingRemainder(dividingBy: 1.0)
            let flash = exp(-phase * 5.5) + 0.35 * exp(-pow(phase - 0.16, 2) / 0.002)
            let boltAlpha = min(1.0, flash)
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color.white.opacity(0.10 * boltAlpha)))
            for cloud in 0..<7 {
                let cx = w * (0.08 + 0.14 * Double(cloud)) + sin(t * 0.07 + Double(cloud) * 1.8) * w * 0.012
                let cy = h * (0.10 + 0.035 * hash(cloud * 7 + 2))
                let rx = w * (0.13 + 0.05 * hash(cloud * 11 + 4))
                let ry = h * 0.075
                ctx.fill(Path(ellipseIn: CGRect(x: cx - rx, y: cy - ry, width: rx * 2, height: ry * 2)), with: .color(c(3).opacity(0.30 + 0.18 * boltAlpha)))
            }
            func boltPoints(_ seed: Int, _ start: CGPoint, _ end: CGPoint, _ segments: Int, _ jitter: Double) -> [CGPoint] {
                var points: [CGPoint] = []
                for step in 0...segments {
                    let f = Double(step) / Double(segments)
                    let sway = step == 0 || step == segments ? 0.0 : (hash(seed * 101 + step * 17) - 0.5) * jitter * sin(f * Double.pi)
                    points.append(CGPoint(x: start.x + (end.x - start.x) * f + sway, y: start.y + (end.y - start.y) * f))
                }
                return points
            }
            let strikeX = w * (0.34 + 0.32 * hash(cycle * 13 + 5))
            let main = boltPoints(cycle, CGPoint(x: strikeX, y: h * 0.14), CGPoint(x: strikeX + w * 0.06, y: h * 0.88), 14, w * 0.10)
            func strokeBolt(_ points: [CGPoint], _ width: Double, _ alpha: Double, _ tone: Int) {
                var path = Path()
                for (index, point) in points.enumerated() {
                    if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
                }
                ctx.stroke(path, with: .color(c(tone).opacity(alpha)), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            }
            strokeBolt(main, 13, 0.20 * boltAlpha, 1)
            strokeBolt(main, 5.5, 0.55 * boltAlpha, 2)
            for branch in 0..<3 {
                let originIndex = 4 + branch * 4
                let origin = main[originIndex]
                let direction = branch % 2 == 0 ? 1.0 : -1.0
                let end = CGPoint(x: origin.x + direction * w * (0.16 + 0.07 * hash(cycle * 7 + branch * 3)), y: origin.y + h * (0.16 + 0.05 * hash(cycle * 11 + branch)))
                let branchPoints = boltPoints(cycle * 3 + branch + 40, origin, end, 7, w * 0.05)
                strokeBolt(branchPoints, 7, 0.16 * boltAlpha, 1)
                strokeBolt(branchPoints, 2.6, 0.60 * boltAlpha, 2)
            }
            var core = Path()
            for (index, point) in main.enumerated() {
                if index == 0 { core.move(to: point) } else { core.addLine(to: point) }
            }
            ctx.stroke(core, with: .color(Color.white.opacity(0.95 * boltAlpha)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
            var ground = Path()
            ground.move(to: CGPoint(x: 0, y: h))
            for step in 0...50 {
                let u = Double(step) / 50.0
                let y = h * 0.90 + sin(u * 4.0 + 0.7) * h * 0.020
                ground.addLine(to: CGPoint(x: u * w, y: y))
            }
            ground.addLine(to: CGPoint(x: w, y: h))
            ground.closeSubpath()
            ctx.fill(ground, with: .color(c(3).opacity(0.42)))
            let impact = main[main.count - 1]
            ctx.fill(Path(ellipseIn: CGRect(x: impact.x - 34, y: impact.y - 12, width: 68, height: 24)), with: .radialGradient(Gradient(colors: [c(1).opacity(0.55 * boltAlpha), c(1).opacity(0)]), center: impact, startRadius: 0, endRadius: 34))
        }
    }
}

struct CenturyCurlingOceanWaveView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.93.title", language: AppLanguage.detectFromSystem())) { [background] ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            for layer in 0..<3 {
                let baseY = h * (0.80 + 0.06 * Double(layer))
                var swell = Path()
                swell.move(to: CGPoint(x: 0, y: h))
                for step in 0...60 {
                    let u = Double(step) / 60.0
                    let y = baseY + sin(u * 6.0 - t * (0.5 + 0.12 * Double(layer)) + Double(layer) * 2.0) * h * 0.014
                    swell.addLine(to: CGPoint(x: u * w, y: y))
                }
                swell.addLine(to: CGPoint(x: w, y: h))
                swell.closeSubpath()
                ctx.fill(swell, with: .color(c(layer).opacity(0.16 + 0.08 * Double(layer))))
            }
            let sway = sin(t * 0.35) * w * 0.012
            var wave = Path()
            wave.move(to: CGPoint(x: -w * 0.05, y: h))
            wave.addLine(to: CGPoint(x: -w * 0.05, y: h * 0.62))
            wave.addCurve(to: CGPoint(x: w * 0.30 + sway, y: h * 0.30), control1: CGPoint(x: w * 0.10, y: h * 0.44), control2: CGPoint(x: w * 0.18, y: h * 0.32))
            wave.addCurve(to: CGPoint(x: w * 0.62 + sway, y: h * 0.24), control1: CGPoint(x: w * 0.42 + sway, y: h * 0.22), control2: CGPoint(x: w * 0.54 + sway, y: h * 0.22))
            wave.addCurve(to: CGPoint(x: w * 0.78 + sway, y: h * 0.44), control1: CGPoint(x: w * 0.72 + sway, y: h * 0.26), control2: CGPoint(x: w * 0.80 + sway, y: h * 0.34))
            wave.addCurve(to: CGPoint(x: w * 0.64 + sway, y: h * 0.56), control1: CGPoint(x: w * 0.74 + sway, y: h * 0.52), control2: CGPoint(x: w * 0.68 + sway, y: h * 0.54))
            wave.addCurve(to: CGPoint(x: w * 0.72 + sway, y: h * 0.68), control1: CGPoint(x: w * 0.62 + sway, y: h * 0.60), control2: CGPoint(x: w * 0.68 + sway, y: h * 0.62))
            wave.addLine(to: CGPoint(x: w * 1.05, y: h * 0.74))
            wave.addLine(to: CGPoint(x: w * 1.05, y: h))
            wave.closeSubpath()
            ctx.fill(wave, with: .linearGradient(Gradient(colors: [c(1).opacity(0.88), c(2).opacity(0.72), c(3).opacity(0.90)]), startPoint: CGPoint(x: 0, y: h * 0.20), endPoint: CGPoint(x: 0, y: h)))
            let barrelCenter = CGPoint(x: w * 0.60 + sway, y: h * 0.47)
            let barrelR = min(w, h) * 0.135
            ctx.fill(Path(ellipseIn: CGRect(x: barrelCenter.x - barrelR, y: barrelCenter.y - barrelR, width: barrelR * 2, height: barrelR * 2)), with: .color(background.opacity(0.92)))
            ctx.stroke(Path(ellipseIn: CGRect(x: barrelCenter.x - barrelR, y: barrelCenter.y - barrelR, width: barrelR * 2, height: barrelR * 2)), with: .color(Color.white.opacity(0.55)), style: StrokeStyle(lineWidth: 3.0))
            for foam in 0..<scaled(64) {
                let f = Double(foam) / 64.0
                let angle = -2.4 + f * 3.4
                let radius = barrelR * (1.02 + 0.16 * hash(foam * 7 + 2)) + sin(t * 1.3 + Double(foam)) * 2.0
                let x = barrelCenter.x + cos(angle) * radius * 1.25
                let y = barrelCenter.y + sin(angle) * radius
                let dotR = 2.0 + 4.5 * hash(foam * 11 + 5)
                ctx.fill(Path(ellipseIn: CGRect(x: x - dotR, y: y - dotR, width: dotR * 2, height: dotR * 2)), with: .color(Color.white.opacity(0.55 + 0.40 * hash(foam * 3))))
            }
            for spray in 0..<scaled(36) {
                let cycle = (hash(spray * 13 + 4) + t * 0.22).truncatingRemainder(dividingBy: 1.0)
                let x = w * 0.74 + sway + cycle * w * 0.16 + (hash(spray * 7) - 0.5) * w * 0.05
                let y = h * 0.30 - sin(cycle * Double.pi) * h * 0.10 + cycle * h * 0.22
                let dotR = 1.4 + 2.6 * (1.0 - cycle)
                ctx.fill(Path(ellipseIn: CGRect(x: x - dotR, y: y - dotR, width: dotR * 2, height: dotR * 2)), with: .color(Color.white.opacity(0.75 * (1.0 - cycle))))
            }
            for streak in 0..<5 {
                var line = Path()
                let yBase = h * (0.58 + 0.07 * Double(streak))
                for step in 0...40 {
                    let u = Double(step) / 40.0
                    let x = u * w * 0.55
                    let y = yBase + sin(u * 5.0 - t * 0.8 + Double(streak) * 1.4) * h * 0.008
                    if step == 0 { line.move(to: CGPoint(x: x, y: y)) } else { line.addLine(to: CGPoint(x: x, y: y)) }
                }
                ctx.stroke(line, with: .color(Color.white.opacity(0.20)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
            }
        }
    }
}

struct CenturyDesertDuneRidgesView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.94.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let sun = CGPoint(x: w * 0.78, y: h * 0.22)
            ctx.fill(Path(ellipseIn: CGRect(x: sun.x - min(w, h) * 0.16, y: sun.y - min(w, h) * 0.16, width: min(w, h) * 0.32, height: min(w, h) * 0.32)), with: .radialGradient(Gradient(colors: [c(1).opacity(0.55), c(1).opacity(0)]), center: sun, startRadius: 0, endRadius: min(w, h) * 0.16))
            ctx.fill(Path(ellipseIn: CGRect(x: sun.x - min(w, h) * 0.045, y: sun.y - min(w, h) * 0.045, width: min(w, h) * 0.09, height: min(w, h) * 0.09)), with: .color(c(1).opacity(0.95)))
            for layer in 0..<4 {
                let baseY = h * (0.46 + 0.13 * Double(layer))
                let amp = h * (0.10 - 0.012 * Double(layer))
                let drift = t * (0.008 + 0.006 * Double(layer))
                func ridgeY(_ u: Double) -> Double {
                    let wave = sin((u + drift) * 4.2 + Double(layer) * 2.3) + 0.55 * sin((u + drift) * 8.6 + Double(layer) * 4.1)
                    return baseY - amp * (0.55 + 0.45 * wave / 1.55)
                }
                var dune = Path()
                dune.move(to: CGPoint(x: 0, y: h))
                for step in 0...80 {
                    let u = Double(step) / 80.0
                    dune.addLine(to: CGPoint(x: u * w, y: ridgeY(u)))
                }
                dune.addLine(to: CGPoint(x: w, y: h))
                dune.closeSubpath()
                ctx.fill(dune, with: .linearGradient(Gradient(colors: [c(layer).opacity(0.50 + 0.11 * Double(layer)), c(layer + 1).opacity(0.78 + 0.06 * Double(layer))]), startPoint: CGPoint(x: 0, y: baseY - amp), endPoint: CGPoint(x: 0, y: h)))
                var shadow = Path()
                shadow.move(to: CGPoint(x: 0, y: h))
                for step in 0...80 {
                    let u = Double(step) / 80.0
                    let slope = ridgeY(min(1.0, u + 0.012)) - ridgeY(u)
                    let depth = max(0.0, slope) * 2.6
                    shadow.addLine(to: CGPoint(x: u * w, y: ridgeY(u) + depth + h * 0.012))
                }
                shadow.addLine(to: CGPoint(x: w, y: h))
                shadow.closeSubpath()
                ctx.fill(shadow, with: .color(c(3).opacity(0.10 + 0.04 * Double(layer))))
                var crest = Path()
                for step in 0...80 {
                    let u = Double(step) / 80.0
                    let point = CGPoint(x: u * w, y: ridgeY(u))
                    if step == 0 { crest.move(to: point) } else { crest.addLine(to: point) }
                }
                ctx.stroke(crest, with: .color(Color.white.opacity(0.38 - 0.05 * Double(layer))), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
                for streak in 0..<9 {
                    let u = (hash(layer * 41 + streak * 13) + t * 0.016).truncatingRemainder(dividingBy: 1.0)
                    let x = u * w
                    let y = ridgeY(u) - 3 - hash(streak * 7 + layer) * 7
                    var sand = Path()
                    sand.move(to: CGPoint(x: x, y: y))
                    sand.addLine(to: CGPoint(x: x + w * 0.035, y: y - 2.5))
                    ctx.stroke(sand, with: .color(Color.white.opacity(0.30)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                }
            }
        }
    }
}

struct CenturyBambooGroveSwayView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.95.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let stalks = 11
            for stalk in 0..<stalks {
                let depth = hash(stalk * 17 + 3)
                let baseX = w * (0.04 + 0.92 * Double(stalk) / Double(max(1, stalks - 1))) + (hash(stalk * 7) - 0.5) * w * 0.03
                let width = min(w, h) * (0.016 + 0.020 * depth)
                let topY = h * (0.02 + 0.16 * (1.0 - depth))
                let sway = sin(t * (0.45 + 0.20 * depth) + Double(stalk) * 1.37) * w * (0.012 + 0.014 * depth)
                func stalkX(_ f: Double) -> Double {
                    return baseX + sway * f * f
                }
                var culm = Path()
                for step in 0...24 {
                    let f = Double(step) / 24.0
                    let y = h - (h - topY) * f
                    let point = CGPoint(x: stalkX(f) - width / 2, y: y)
                    if step == 0 { culm.move(to: point) } else { culm.addLine(to: point) }
                }
                for step in stride(from: 24, through: 0, by: -1) {
                    let f = Double(step) / 24.0
                    let y = h - (h - topY) * f
                    culm.addLine(to: CGPoint(x: stalkX(f) + width / 2, y: y))
                }
                culm.closeSubpath()
                ctx.fill(culm, with: .linearGradient(Gradient(colors: [c(stalk).opacity(0.35 + 0.45 * depth), c(stalk + 1).opacity(0.55 + 0.40 * depth), c(stalk).opacity(0.30 + 0.40 * depth)]), startPoint: CGPoint(x: baseX - width / 2, y: 0), endPoint: CGPoint(x: baseX + width / 2, y: 0)))
                let segments = 6
                for segment in 1..<segments {
                    let f = Double(segment) / Double(segments)
                    let y = h - (h - topY) * f
                    var node = Path()
                    node.move(to: CGPoint(x: stalkX(f) - width / 2 - 1.5, y: y))
                    node.addLine(to: CGPoint(x: stalkX(f) + width / 2 + 1.5, y: y))
                    ctx.stroke(node, with: .color(Color.white.opacity(0.35 + 0.30 * depth)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                    if segment >= 3 {
                        for leaf in 0..<3 {
                            let side = leaf % 2 == 0 ? 1.0 : -1.0
                            let flutter = sin(t * 1.6 + Double(stalk * 5 + segment * 3 + leaf)) * 0.16
                            let angle = side * (0.65 + 0.18 * Double(leaf)) + flutter
                            let length = min(w, h) * (0.075 + 0.05 * depth) * (1.0 - 0.14 * Double(leaf))
                            let origin = CGPoint(x: stalkX(f), y: y)
                            let tip = CGPoint(x: origin.x + sin(angle) * length * side, y: origin.y - cos(angle) * length * 0.55 + length * 0.28)
                            let mid = CGPoint(x: origin.x + (tip.x - origin.x) * 0.5, y: origin.y + (tip.y - origin.y) * 0.5 - length * 0.16)
                            var leafPath = Path()
                            leafPath.move(to: origin)
                            leafPath.addQuadCurve(to: tip, control: CGPoint(x: mid.x, y: mid.y - width * 0.5))
                            leafPath.addQuadCurve(to: origin, control: CGPoint(x: mid.x, y: mid.y + width * 0.5))
                            leafPath.closeSubpath()
                            ctx.fill(leafPath, with: .color(c(stalk + leaf).opacity(0.35 + 0.45 * depth)))
                        }
                    }
                }
            }
            ctx.fill(Path(CGRect(x: 0, y: h * 0.86, width: w, height: h * 0.14)), with: .linearGradient(Gradient(colors: [Color.white.opacity(0), Color.white.opacity(0.14)]), startPoint: CGPoint(x: 0, y: h * 0.86), endPoint: CGPoint(x: 0, y: h)))
        }
    }
}

struct CenturyCherryBlossomPetalsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.96.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            for branch in 0..<3 {
                var limb = Path()
                let startY = h * (0.02 + 0.07 * Double(branch))
                limb.move(to: CGPoint(x: branch % 2 == 0 ? -w * 0.03 : w * 1.03, y: startY))
                limb.addQuadCurve(to: CGPoint(x: branch % 2 == 0 ? w * 0.34 : w * 0.66, y: startY + h * 0.13), control: CGPoint(x: w * 0.5, y: startY - h * 0.03))
                ctx.stroke(limb, with: .color(c(3).opacity(0.55)), style: StrokeStyle(lineWidth: 5.0 - Double(branch), lineCap: .round))
                for blossom in 0..<16 {
                    let f = hash(branch * 61 + blossom * 7)
                    let x = branch % 2 == 0 ? f * w * 0.38 : w - f * w * 0.38
                    let y = startY + f * h * 0.13 + (hash(blossom * 13 + branch) - 0.5) * h * 0.05
                    let radius = 4.0 + 6.0 * hash(blossom * 17 + branch * 3)
                    for petal in 0..<5 {
                        let angle = Double(petal) / 5.0 * Double.pi * 2 + hash(blossom) * 3.0
                        let px = x + cos(angle) * radius * 0.62
                        let py = y + sin(angle) * radius * 0.62
                        ctx.fill(Path(ellipseIn: CGRect(x: px - radius * 0.55, y: py - radius * 0.55, width: radius * 1.1, height: radius * 1.1)), with: .color(c(blossom + branch).opacity(0.55)))
                    }
                    ctx.fill(Path(ellipseIn: CGRect(x: x - 2.2, y: y - 2.2, width: 4.4, height: 4.4)), with: .color(Color.white.opacity(0.85)))
                }
            }
            let petals = scaled(44)
            for petal in 0..<petals {
                let depth = hash(petal * 19 + 4)
                let fall = (hash(petal * 7 + 1) + t * (0.020 + 0.028 * depth)).truncatingRemainder(dividingBy: 1.12)
                let y = fall * h - h * 0.06
                let x = hash(petal * 13 + 6) * w + sin(t * (0.5 + depth * 0.5) + Double(petal) * 1.7) * w * 0.025
                let size = min(w, h) * (0.016 + 0.024 * depth)
                let rotation = t * (0.6 + depth) + hash(petal * 3) * 6.28
                let tumble = cos(rotation * 1.7)
                func petalPoint(_ localX: Double, _ localY: Double) -> CGPoint {
                    let scaledX = localX * tumble
                    let rx = scaledX * cos(rotation) - localY * sin(rotation)
                    let ry = scaledX * sin(rotation) + localY * cos(rotation)
                    return CGPoint(x: x + rx * size, y: y + ry * size)
                }
                var shape = Path()
                shape.move(to: petalPoint(0, -1))
                shape.addQuadCurve(to: petalPoint(0.72, 0.25), control: petalPoint(0.78, -0.55))
                shape.addQuadCurve(to: petalPoint(0.16, 1), control: petalPoint(0.55, 0.85))
                shape.addLine(to: petalPoint(0, 0.82))
                shape.addLine(to: petalPoint(-0.16, 1))
                shape.addQuadCurve(to: petalPoint(-0.72, 0.25), control: petalPoint(-0.55, 0.85))
                shape.addQuadCurve(to: petalPoint(0, -1), control: petalPoint(-0.78, -0.55))
                shape.closeSubpath()
                ctx.fill(shape, with: .color(c(petal).opacity(0.45 + 0.50 * depth)))
                var vein = Path()
                vein.move(to: petalPoint(0, -0.85))
                vein.addLine(to: petalPoint(0, 0.78))
                ctx.stroke(vein, with: .color(Color.white.opacity(0.35)), style: StrokeStyle(lineWidth: 1.1, lineCap: .round))
            }
        }
    }
}

struct CenturyPaperPlaneFlightView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.97.title", language: AppLanguage.detectFromSystem())) { [background] ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            func routePoint(_ f: Double) -> CGPoint {
                let angle = f * Double.pi * 2
                let x = 0.5 + 0.38 * sin(angle)
                let y = 0.52 + 0.30 * sin(angle) * cos(angle) * 1.55
                return CGPoint(x: x * w, y: y * h)
            }
            for cloud in 0..<5 {
                let cx = w * (0.14 + 0.19 * Double(cloud)) + sin(t * 0.08 + Double(cloud) * 2.0) * w * 0.015
                let cy = h * (0.16 + 0.62 * hash(cloud * 11 + 3))
                let scale = min(w, h) * (0.05 + 0.03 * hash(cloud * 7))
                for puff in 0..<4 {
                    let px = cx + (Double(puff) - 1.5) * scale * 0.85
                    let py = cy + (puff % 2 == 0 ? scale * 0.18 : -scale * 0.10)
                    let radius = scale * (0.62 + 0.16 * hash(cloud * 13 + puff))
                    ctx.fill(Path(ellipseIn: CGRect(x: px - radius, y: py - radius * 0.72, width: radius * 2, height: radius * 1.44)), with: .color(Color.white.opacity(0.13)))
                }
            }
            var route = Path()
            for step in 0...160 {
                let point = routePoint(Double(step) / 160.0)
                if step == 0 { route.move(to: point) } else { route.addLine(to: point) }
            }
            route.closeSubpath()
            ctx.stroke(route, with: .color(c(0).opacity(0.45)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round, dash: [7, 9], dashPhase: -t * 22))
            let headF = (t * 0.045 + 0.22).truncatingRemainder(dividingBy: 1.0)
            for segment in 0..<18 {
                let f0 = headF - Double(18 - segment) * 0.006
                var piece = Path()
                for step in 0...6 {
                    let point = routePoint(f0 + Double(step) * 0.001)
                    if step == 0 { piece.move(to: point) } else { piece.addLine(to: point) }
                }
                ctx.stroke(piece, with: .color(c(1).opacity(0.10 + 0.80 * Double(segment) / 18.0)), style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
            }
            let head = routePoint(headF)
            let ahead = routePoint(headF + 0.004)
            let heading = atan2(ahead.y - head.y, ahead.x - head.x)
            let planeSize = min(w, h) * 0.075
            func planePoint(_ localX: Double, _ localY: Double) -> CGPoint {
                let rx = localX * cos(heading) - localY * sin(heading)
                let ry = localX * sin(heading) + localY * cos(heading)
                return CGPoint(x: head.x + rx * planeSize, y: head.y + ry * planeSize)
            }
            var wingTop = Path()
            wingTop.move(to: planePoint(1, 0))
            wingTop.addLine(to: planePoint(-0.85, -0.72))
            wingTop.addLine(to: planePoint(-0.35, 0))
            wingTop.closeSubpath()
            ctx.fill(wingTop, with: .color(Color.white.opacity(0.96)))
            var wingBottom = Path()
            wingBottom.move(to: planePoint(1, 0))
            wingBottom.addLine(to: planePoint(-0.35, 0))
            wingBottom.addLine(to: planePoint(-0.85, 0.72))
            wingBottom.closeSubpath()
            ctx.fill(wingBottom, with: .color(c(2).opacity(0.88)))
            var fold = Path()
            fold.move(to: planePoint(1, 0))
            fold.addLine(to: planePoint(-0.35, 0))
            fold.addLine(to: planePoint(-0.62, 0.30))
            ctx.stroke(fold, with: .color(c(3).opacity(0.55)), style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
            let start = routePoint(0)
            ctx.fill(Path(ellipseIn: CGRect(x: start.x - 5, y: start.y - 5, width: 10, height: 10)), with: .color(background))
            ctx.stroke(Path(ellipseIn: CGRect(x: start.x - 5, y: start.y - 5, width: 10, height: 10)), with: .color(c(1).opacity(0.9)), style: StrokeStyle(lineWidth: 2.4))
        }
    }
}

struct CenturyHotAirBalloonsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.98.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            for layer in 0..<3 {
                let baseY = h * (0.86 + 0.05 * Double(layer))
                var hill = Path()
                hill.move(to: CGPoint(x: 0, y: h))
                for step in 0...60 {
                    let u = Double(step) / 60.0
                    let y = baseY + sin(u * 4.0 + Double(layer) * 2.2) * h * 0.025
                    hill.addLine(to: CGPoint(x: u * w, y: y))
                }
                hill.addLine(to: CGPoint(x: w, y: h))
                hill.closeSubpath()
                ctx.fill(hill, with: .color(c(layer).opacity(0.16 + 0.08 * Double(layer))))
            }
            let balloons = 8
            for balloon in 0..<balloons {
                let depth = 0.35 + 0.65 * hash(balloon * 17 + 2)
                let rise = (hash(balloon * 7 + 5) + t * (0.010 + 0.014 * depth)).truncatingRemainder(dividingBy: 1.25)
                let cy = h * (1.08 - rise)
                let cx = w * (0.10 + 0.80 * hash(balloon * 13 + 8)) + sin(t * 0.30 + Double(balloon) * 1.9) * w * 0.018
                let radiusX = min(w, h) * 0.085 * depth
                let radiusY = radiusX * 1.14
                let alpha = 0.45 + 0.55 * depth
                for bandIndex in -3...3 {
                    let f = Double(bandIndex) / 3.0
                    var gore = Path()
                    for step in 0...24 {
                        let v = Double(step) / 24.0
                        let angle = -Double.pi / 2 + v * Double.pi
                        let halfWidth = radiusX * cos(angle * 0.92)
                        let x = cx + f * halfWidth
                        let y = cy + sin(angle) * radiusY
                        if step == 0 { gore.move(to: CGPoint(x: x, y: y)) } else { gore.addLine(to: CGPoint(x: x, y: y)) }
                    }
                    ctx.stroke(gore, with: .color(c(balloon + bandIndex + 3).opacity(alpha * 0.85)), style: StrokeStyle(lineWidth: radiusX * 0.30, lineCap: .round))
                }
                ctx.stroke(Path(ellipseIn: CGRect(x: cx - radiusX, y: cy - radiusY, width: radiusX * 2, height: radiusY * 2)), with: .color(Color.white.opacity(0.35 * alpha)), style: StrokeStyle(lineWidth: 1.6))
                let basketY = cy + radiusY + radiusY * 0.34
                for side in [-1.0, 1.0] {
                    var rope = Path()
                    rope.move(to: CGPoint(x: cx + side * radiusX * 0.42, y: cy + radiusY * 0.82))
                    rope.addLine(to: CGPoint(x: cx + side * radiusX * 0.30, y: basketY))
                    ctx.stroke(rope, with: .color(c(3).opacity(alpha)), style: StrokeStyle(lineWidth: 1.6))
                }
                let basketRect = CGRect(x: cx - radiusX * 0.34, y: basketY, width: radiusX * 0.68, height: radiusY * 0.34)
                ctx.fill(Path(roundedRect: basketRect, cornerRadius: 2.5), with: .color(c(balloon + 2).opacity(alpha)))
                var weave = Path()
                weave.move(to: CGPoint(x: basketRect.minX, y: basketRect.midY))
                weave.addLine(to: CGPoint(x: basketRect.maxX, y: basketRect.midY))
                ctx.stroke(weave, with: .color(Color.white.opacity(0.40 * alpha)), style: StrokeStyle(lineWidth: 1.4))
                ctx.fill(Path(ellipseIn: CGRect(x: cx - 3.5, y: basketY - 8, width: 7, height: 9)), with: .radialGradient(Gradient(colors: [c(1).opacity(0.85 * alpha), c(1).opacity(0)]), center: CGPoint(x: cx, y: basketY - 4), startRadius: 0, endRadius: 6))
            }
        }
    }
}

struct CenturySatelliteOrbitPassView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.99.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            for star in 0..<scaled(70) {
                let x = hash(star * 11 + 3) * w
                let y = hash(star * 19 + 7) * h * 0.72
                let twinkle = 0.20 + 0.65 * (0.5 + 0.5 * sin(t * 0.8 + hash(star * 5) * 6.28))
                ctx.fill(Path(ellipseIn: CGRect(x: x - 1.2, y: y - 1.2, width: 2.4, height: 2.4)), with: .color(Color.white.opacity(twinkle * 0.7)))
            }
            let planetCenter = CGPoint(x: w / 2, y: h * 1.72)
            let planetR = min(w, h) * 1.05
            ctx.fill(Path(ellipseIn: CGRect(x: planetCenter.x - planetR * 1.06, y: planetCenter.y - planetR * 1.06, width: planetR * 2.12, height: planetR * 2.12)), with: .radialGradient(Gradient(colors: [c(1).opacity(0), c(1).opacity(0.35), c(1).opacity(0)]), center: planetCenter, startRadius: planetR * 0.96, endRadius: planetR * 1.06))
            ctx.fill(Path(ellipseIn: CGRect(x: planetCenter.x - planetR, y: planetCenter.y - planetR, width: planetR * 2, height: planetR * 2)), with: .linearGradient(Gradient(colors: [c(1).opacity(0.85), c(2).opacity(0.70), c(3).opacity(0.95)]), startPoint: CGPoint(x: 0, y: h * 0.62), endPoint: CGPoint(x: 0, y: h)))
            for continent in 0..<6 {
                let cx = w * (0.12 + 0.15 * Double(continent)) + (hash(continent * 7) - 0.5) * w * 0.05
                let cy = h * (0.80 + 0.10 * hash(continent * 13 + 2))
                let rx = w * (0.07 + 0.05 * hash(continent * 17))
                ctx.fill(Path(ellipseIn: CGRect(x: cx - rx, y: cy - rx * 0.36, width: rx * 2, height: rx * 0.72)), with: .color(c(continent).opacity(0.35)))
            }
            ctx.stroke(Path(ellipseIn: CGRect(x: planetCenter.x - planetR, y: planetCenter.y - planetR, width: planetR * 2, height: planetR * 2)), with: .color(Color.white.opacity(0.45)), style: StrokeStyle(lineWidth: 2.0))
            let orbitCenter = CGPoint(x: w / 2, y: h * 0.98)
            let orbitRx = w * 0.46
            let orbitRy = h * 0.62
            var orbit = Path()
            for step in 0...120 {
                let angle = Double(step) / 120.0 * Double.pi * 2
                let point = CGPoint(x: orbitCenter.x + cos(angle) * orbitRx, y: orbitCenter.y + sin(angle) * orbitRy)
                if step == 0 { orbit.move(to: point) } else { orbit.addLine(to: point) }
            }
            orbit.closeSubpath()
            ctx.stroke(orbit, with: .color(c(0).opacity(0.45)), style: StrokeStyle(lineWidth: 1.8, dash: [8, 9], dashPhase: -t * 16))
            let angle = -2.45 + (t * 0.055).truncatingRemainder(dividingBy: 1.0) * 3.1
            let satellite = CGPoint(x: orbitCenter.x + cos(angle) * orbitRx, y: orbitCenter.y + sin(angle) * orbitRy)
            let tangent = atan2(cos(angle) * orbitRy, -sin(angle) * orbitRx)
            let unit = min(w, h) * 0.052
            func satPoint(_ localX: Double, _ localY: Double) -> CGPoint {
                let rx = localX * cos(tangent) - localY * sin(tangent)
                let ry = localX * sin(tangent) + localY * cos(tangent)
                return CGPoint(x: satellite.x + rx * unit, y: satellite.y + ry * unit)
            }
            func satRect(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ tone: Int, _ alpha: Double) {
                var rect = Path()
                rect.move(to: satPoint(x0, y0))
                rect.addLine(to: satPoint(x1, y0))
                rect.addLine(to: satPoint(x1, y1))
                rect.addLine(to: satPoint(x0, y1))
                rect.closeSubpath()
                ctx.fill(rect, with: .color(c(tone).opacity(alpha)))
                ctx.stroke(rect, with: .color(Color.white.opacity(0.45)), style: StrokeStyle(lineWidth: 1.2))
            }
            satRect(-2.5, -0.42, -0.75, 0.42, 0, 0.92)
            satRect(0.75, -0.42, 2.5, 0.42, 0, 0.92)
            for cellLine in 1...3 {
                let offset = -2.5 + Double(cellLine) * 0.44
                var line = Path()
                line.move(to: satPoint(offset, -0.42))
                line.addLine(to: satPoint(offset, 0.42))
                ctx.stroke(line, with: .color(Color.white.opacity(0.40)), style: StrokeStyle(lineWidth: 1.0))
                var line2 = Path()
                line2.move(to: satPoint(-offset, -0.42))
                line2.addLine(to: satPoint(-offset, 0.42))
                ctx.stroke(line2, with: .color(Color.white.opacity(0.40)), style: StrokeStyle(lineWidth: 1.0))
            }
            satRect(-0.62, -0.55, 0.62, 0.55, 2, 0.98)
            let dish = satPoint(0, 0.95)
            ctx.fill(Path(ellipseIn: CGRect(x: dish.x - unit * 0.34, y: dish.y - unit * 0.20, width: unit * 0.68, height: unit * 0.40)), with: .color(Color.white.opacity(0.92)))
            let groundStation = CGPoint(x: w * 0.52, y: h * 0.78)
            for pulse in 0..<3 {
                let f = (t * 0.45 + Double(pulse) / 3.0).truncatingRemainder(dividingBy: 1.0)
                let point = CGPoint(x: satellite.x + (groundStation.x - satellite.x) * f, y: satellite.y + (groundStation.y - satellite.y) * f)
                let radius = 3.0 + 9.0 * f
                ctx.stroke(Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)), with: .color(c(1).opacity(0.65 * (1.0 - f))), style: StrokeStyle(lineWidth: 1.8))
            }
            var beam = Path()
            beam.move(to: satellite)
            beam.addLine(to: groundStation)
            ctx.stroke(beam, with: .color(c(1).opacity(0.30)), style: StrokeStyle(lineWidth: 1.4, dash: [4, 7], dashPhase: -t * 26))
            ctx.fill(Path(ellipseIn: CGRect(x: groundStation.x - 5, y: groundStation.y - 5, width: 10, height: 10)), with: .color(Color.white.opacity(0.95)))
            ctx.stroke(Path(ellipseIn: CGRect(x: groundStation.x - 9, y: groundStation.y - 9, width: 18, height: 18)), with: .color(c(1).opacity(0.80)), style: StrokeStyle(lineWidth: 2.0))
        }
    }
}

struct CenturyMilestoneTimelineView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.100.title", language: AppLanguage.detectFromSystem())) { [background] ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            func pathPoint(_ f: Double) -> CGPoint {
                let x = w * (0.08 + 0.84 * f)
                let y = h * (0.54 + 0.13 * sin(f * Double.pi * 2.2 - 0.6))
                return CGPoint(x: x, y: y)
            }
            var track = Path()
            for step in 0...140 {
                let point = pathPoint(Double(step) / 140.0)
                if step == 0 { track.move(to: point) } else { track.addLine(to: point) }
            }
            ctx.stroke(track, with: .color(c(0).opacity(0.30)), style: StrokeStyle(lineWidth: 7.0, lineCap: .round))
            ctx.stroke(track, with: .color(Color.white.opacity(0.20)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round, dash: [2, 10], dashPhase: -t * 14))
            let progress = (t * 0.065 + 0.28).truncatingRemainder(dividingBy: 1.18)
            let clamped = min(1.0, progress)
            var filled = Path()
            let filledSteps = max(2, Int(clamped * 140.0))
            for step in 0...filledSteps {
                let point = pathPoint(Double(step) / 140.0)
                if step == 0 { filled.move(to: point) } else { filled.addLine(to: point) }
            }
            ctx.stroke(filled, with: .color(c(1).opacity(0.92)), style: StrokeStyle(lineWidth: 7.0, lineCap: .round))
            let milestones = [0.04, 0.27, 0.50, 0.73, 0.96]
            for (index, milestone) in milestones.enumerated() {
                let point = pathPoint(milestone)
                let done = clamped >= milestone
                let radius = min(w, h) * 0.045
                let bob = done ? sin(t * 1.4 + Double(index) * 1.2) * 2.0 : 0.0
                let center = CGPoint(x: point.x, y: point.y + bob)
                ctx.fill(Path(ellipseIn: CGRect(x: center.x - radius * 1.7, y: center.y - radius * 1.7, width: radius * 3.4, height: radius * 3.4)), with: .radialGradient(Gradient(colors: [c(index).opacity(done ? 0.45 : 0.10), c(index).opacity(0)]), center: center, startRadius: 0, endRadius: radius * 1.7))
                ctx.fill(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)), with: .color(done ? c(index).opacity(0.96) : background))
                ctx.stroke(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)), with: .color(c(index).opacity(done ? 0.96 : 0.55)), style: StrokeStyle(lineWidth: 2.6))
                if done {
                    var check = Path()
                    check.move(to: CGPoint(x: center.x - radius * 0.48, y: center.y + radius * 0.02))
                    check.addLine(to: CGPoint(x: center.x - radius * 0.14, y: center.y + radius * 0.40))
                    check.addLine(to: CGPoint(x: center.x + radius * 0.52, y: center.y - radius * 0.42))
                    ctx.stroke(check, with: .color(Color.white.opacity(0.98)), style: StrokeStyle(lineWidth: radius * 0.20, lineCap: .round, lineJoin: .round))
                } else {
                    ctx.fill(Path(ellipseIn: CGRect(x: center.x - radius * 0.20, y: center.y - radius * 0.20, width: radius * 0.40, height: radius * 0.40)), with: .color(c(index).opacity(0.65)))
                }
                var stem = Path()
                stem.move(to: CGPoint(x: center.x, y: center.y + radius + 6))
                stem.addLine(to: CGPoint(x: center.x, y: center.y + radius + min(w, h) * 0.055))
                ctx.stroke(stem, with: .color(c(index).opacity(0.45)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
                let cardW = min(w, h) * 0.11
                let cardRect = CGRect(x: center.x - cardW / 2, y: center.y + radius + min(w, h) * 0.060, width: cardW, height: min(w, h) * 0.052)
                ctx.fill(Path(roundedRect: cardRect, cornerRadius: 5), with: .color(c(index).opacity(done ? 0.38 : 0.14)))
                var cardLine = Path()
                cardLine.move(to: CGPoint(x: cardRect.minX + 8, y: cardRect.midY))
                cardLine.addLine(to: CGPoint(x: cardRect.minX + 8 + (cardW - 16) * (done ? 1.0 : 0.45), y: cardRect.midY))
                ctx.stroke(cardLine, with: .color(Color.white.opacity(done ? 0.85 : 0.40)), style: StrokeStyle(lineWidth: 3.0, lineCap: .round))
            }
            let head = pathPoint(clamped)
            ctx.fill(Path(ellipseIn: CGRect(x: head.x - 6, y: head.y - 6, width: 12, height: 12)), with: .color(Color.white.opacity(0.98)))
            ctx.stroke(Path(ellipseIn: CGRect(x: head.x - 6, y: head.y - 6, width: 12, height: 12)), with: .color(c(1).opacity(0.95)), style: StrokeStyle(lineWidth: 2.6))
            let finish = pathPoint(0.96)
            let flagTop = CGPoint(x: finish.x, y: finish.y - min(w, h) * 0.20)
            var pole = Path()
            pole.move(to: CGPoint(x: finish.x, y: finish.y - min(w, h) * 0.045))
            pole.addLine(to: flagTop)
            ctx.stroke(pole, with: .color(Color.white.opacity(0.85)), style: StrokeStyle(lineWidth: 3.0, lineCap: .round))
            let waveFlag = sin(t * 3.2) * min(w, h) * 0.012
            var flag = Path()
            flag.move(to: flagTop)
            flag.addQuadCurve(to: CGPoint(x: finish.x + min(w, h) * 0.11, y: flagTop.y + min(w, h) * 0.035 + waveFlag), control: CGPoint(x: finish.x + min(w, h) * 0.055, y: flagTop.y - min(w, h) * 0.010 + waveFlag))
            flag.addQuadCurve(to: CGPoint(x: finish.x, y: flagTop.y + min(w, h) * 0.075), control: CGPoint(x: finish.x + min(w, h) * 0.055, y: flagTop.y + min(w, h) * 0.060 + waveFlag))
            flag.closeSubpath()
            ctx.fill(flag, with: .color(c(2).opacity(0.95)))
            if progress > 1.0 {
                let burst = (progress - 1.0) / 0.18
                for spark in 0..<scaled(30) {
                    let angle = hash(spark * 7 + 2) * Double.pi * 2
                    let distance = burst * min(w, h) * (0.10 + 0.16 * hash(spark * 13))
                    let x = finish.x + cos(angle) * distance
                    let y = finish.y - min(w, h) * 0.10 + sin(angle) * distance + burst * burst * min(w, h) * 0.06
                    let dotR = 2.0 + 2.6 * hash(spark * 3)
                    ctx.fill(Path(ellipseIn: CGRect(x: x - dotR, y: y - dotR, width: dotR * 2, height: dotR * 2)), with: .color(c(spark).opacity(0.90 * (1.0 - burst))))
                }
            }
        }
    }
}
