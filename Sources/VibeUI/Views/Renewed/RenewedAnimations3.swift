import SwiftUI

struct RenewedDataStreamColumnsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.49.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let columns = scaled(30)
            let slot = w / Double(columns)
            for col in 0..<columns {
                let speed = 0.05 + hash(col * 3 + 1) * 0.10
                let dashes = 7
                for dash in 0..<dashes {
                    let progress = (hash(col * 7 + dash * 13) + t * speed).truncatingRemainder(dividingBy: 1.15)
                    let y = progress * h * 1.1 - h * 0.05
                    let length = 12 + hash(col * 11 + dash * 5) * 30
                    let dashWidth = min(7.0, slot * 0.34)
                    let x = Double(col) * slot + (slot - dashWidth) / 2
                    let head = dash == 0
                    let rect = CGRect(x: x, y: y, width: dashWidth, height: length)
                    ctx.fill(Path(roundedRect: rect, cornerRadius: dashWidth / 2), with: .color(c(col + dash).opacity(head ? 0.85 : 0.16 + hash(col + dash * 3) * 0.30)))
                }
            }
        }
    }
}

struct RenewedEclipseCoronaView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.50.title", language: AppLanguage.detectFromSystem())) { [background] ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h * 0.46)
            let discRadius = min(w, h) * 0.19
            var glowContext = ctx
            glowContext.addFilter(.blur(radius: 30))
            glowContext.fill(Path(ellipseIn: CGRect(x: center.x - discRadius * 1.9, y: center.y - discRadius * 1.9, width: discRadius * 3.8, height: discRadius * 3.8)), with: .color(c(0).opacity(0.42)))
            let rays = scaled(150)
            for i in 0..<rays {
                let angle = Double(i) / Double(rays) * 6.28318
                let flicker = 0.55 + 0.45 * sin(t * 0.5 + hash(i * 3) * 6.28)
                let length = discRadius * (0.35 + hash(i * 7) * 1.15) * flicker
                let start = CGPoint(x: center.x + cos(angle) * discRadius * 1.02, y: center.y + sin(angle) * discRadius * 1.02)
                let end = CGPoint(x: center.x + cos(angle) * (discRadius + length), y: center.y + sin(angle) * (discRadius + length))
                var ray = Path()
                ray.move(to: start)
                ray.addLine(to: end)
                ctx.stroke(ray, with: .color(c(i / 38).opacity(0.16 + flicker * 0.40)), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - discRadius, y: center.y - discRadius, width: discRadius * 2, height: discRadius * 2)), with: .color(background))
            ctx.stroke(Path(ellipseIn: CGRect(x: center.x - discRadius, y: center.y - discRadius, width: discRadius * 2, height: discRadius * 2)), with: .color(c(2).opacity(0.85)), style: StrokeStyle(lineWidth: 2.0))
        }
    }
}

struct RenewedWovenThreadsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.51.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let horizontals = scaled(22)
            for i in 0..<horizontals {
                let baseY = Double(i) / Double(horizontals - 1) * h
                var thread = Path()
                let steps = 80
                for step in 0...steps {
                    let u = Double(step) / Double(steps)
                    let y = baseY + sin(u * 12.56 + t * 0.35 + Double(i) * 0.9) * 5.0
                    let point = CGPoint(x: u * w, y: y)
                    if step == 0 { thread.move(to: point) } else { thread.addLine(to: point) }
                }
                ctx.stroke(thread, with: .color(c(i).opacity(0.40)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            }
            let verticals = scaled(30)
            for i in 0..<verticals {
                let baseX = Double(i) / Double(verticals - 1) * w
                var thread = Path()
                let steps = 60
                for step in 0...steps {
                    let u = Double(step) / Double(steps)
                    let x = baseX + cos(u * 12.56 - t * 0.28 + Double(i) * 0.7) * 5.0
                    let point = CGPoint(x: x, y: u * h)
                    if step == 0 { thread.move(to: point) } else { thread.addLine(to: point) }
                }
                ctx.stroke(thread, with: .color(c(i + 1).opacity(0.30)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            }
        }
    }
}

struct RenewedStandingWaveStringsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.52.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let strings = scaled(9)
            for i in 0..<strings {
                let baseY = h * (0.14 + 0.72 * Double(i) / Double(strings - 1))
                let harmonics = Double(i % 4 + 1)
                let amp = h * 0.035 * (0.6 + hash(i * 3) * 0.7)
                var string = Path()
                let steps = 120
                for step in 0...steps {
                    let u = Double(step) / Double(steps)
                    let envelope = sin(u * 3.14159 * harmonics)
                    let y = baseY + envelope * amp * sin(t * (1.6 + Double(i) * 0.22))
                    let point = CGPoint(x: u * w, y: y)
                    if step == 0 { string.move(to: point) } else { string.addLine(to: point) }
                }
                ctx.stroke(string, with: .color(c(i).opacity(0.72)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
                for node in 0...Int(harmonics) {
                    let x = Double(node) / harmonics * w
                    ctx.fill(Path(ellipseIn: CGRect(x: x - 2.6, y: baseY - 2.6, width: 5.2, height: 5.2)), with: .color(Color.white.opacity(0.55)))
                }
            }
        }
    }
}

struct RenewedNodeGraphPulseView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.53.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let nodeCount = scaled(18)
            var nodes: [CGPoint] = []
            for i in 0..<nodeCount {
                let angle = Double(i) / Double(nodeCount) * 6.28318
                let ringRadius = (i % 3 == 0 ? 0.16 : (i % 3 == 1 ? 0.30 : 0.42)) * min(w, h)
                let cx = w / 2 + cos(angle + Double(i % 3) * 0.4) * ringRadius * 1.25
                let cy = h / 2 + sin(angle + Double(i % 3) * 0.4) * ringRadius
                nodes.append(CGPoint(x: cx, y: cy))
            }
            var edges: [(Int, Int)] = []
            for i in 0..<nodeCount {
                edges.append((i, (i + 1) % nodeCount))
                if i % 2 == 0 {
                    edges.append((i, (i + 5) % nodeCount))
                }
                if i % 3 == 0 {
                    edges.append((i, (i + 9) % nodeCount))
                }
            }
            for (index, edge) in edges.enumerated() {
                var line = Path()
                line.move(to: nodes[edge.0])
                line.addLine(to: nodes[edge.1])
                ctx.stroke(line, with: .color(c(index).opacity(0.22)), style: StrokeStyle(lineWidth: 1.2))
                let travel = (t * 0.14 + hash(index * 7)).truncatingRemainder(dividingBy: 1.0)
                let pulse = CGPoint(x: nodes[edge.0].x + (nodes[edge.1].x - nodes[edge.0].x) * travel, y: nodes[edge.0].y + (nodes[edge.1].y - nodes[edge.0].y) * travel)
                let fade = sin(travel * 3.14159)
                ctx.fill(Path(ellipseIn: CGRect(x: pulse.x - 3, y: pulse.y - 3, width: 6, height: 6)), with: .color(c(index).opacity(fade * 0.9)))
            }
            for (index, node) in nodes.enumerated() {
                let radius = index % 3 == 0 ? 6.0 : 4.2
                ctx.fill(Path(ellipseIn: CGRect(x: node.x - radius, y: node.y - radius, width: radius * 2, height: radius * 2)), with: .color(c(index).opacity(0.92)))
                ctx.stroke(Path(ellipseIn: CGRect(x: node.x - radius - 4, y: node.y - radius - 4, width: (radius + 4) * 2, height: (radius + 4) * 2)), with: .color(c(index).opacity(0.30)), style: StrokeStyle(lineWidth: 1.2))
            }
        }
    }
}

struct RenewedFoldingPanelsView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.54.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let panels = scaled(9)
            let panelWidth = w / Double(panels)
            for i in 0..<panels {
                let phase = t * 0.55 - Double(i) * 0.42
                let turn = cos(phase)
                let visibleWidth = panelWidth * (0.18 + 0.82 * abs(turn))
                let cx = (Double(i) + 0.5) * panelWidth
                let topY = h * 0.16 + (1.0 - abs(turn)) * h * 0.05
                let bottomY = h * 0.84 - (1.0 - abs(turn)) * h * 0.05
                var panel = Path()
                panel.move(to: CGPoint(x: cx - visibleWidth / 2, y: topY))
                panel.addLine(to: CGPoint(x: cx + visibleWidth / 2, y: topY + (turn > 0 ? 10 : -10)))
                panel.addLine(to: CGPoint(x: cx + visibleWidth / 2, y: bottomY + (turn > 0 ? -10 : 10)))
                panel.addLine(to: CGPoint(x: cx - visibleWidth / 2, y: bottomY))
                panel.closeSubpath()
                let shade = 0.25 + abs(turn) * 0.55
                ctx.fill(panel, with: .linearGradient(Gradient(colors: [c(i).opacity(shade), c(i + 1).opacity(shade * 0.55)]), startPoint: CGPoint(x: cx - visibleWidth / 2, y: topY), endPoint: CGPoint(x: cx + visibleWidth / 2, y: bottomY)))
                ctx.stroke(panel, with: .color(Color.white.opacity(0.22)), style: StrokeStyle(lineWidth: 1.2, lineJoin: .round))
            }
        }
    }
}

struct RenewedSymbolFieldDriftView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.55.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let symbols = ["star.fill", "heart.fill", "bolt.fill", "leaf.fill", "moon.fill", "sparkles", "music.note", "camera.fill", "bell.fill", "bookmark.fill", "flame.fill", "drop.fill"]
            let cols = scaled(9)
            let rows = max(5, Int(Double(cols) * h / max(w, 1)))
            for row in 0..<rows {
                for col in 0..<cols {
                    let index = row * cols + col
                    let x = (Double(col) + 0.5) / Double(cols) * w + sin(t * 0.22 + Double(index) * 1.3) * 7
                    let y = (Double(row) + 0.5) / Double(rows) * h + cos(t * 0.18 + Double(index) * 0.9) * 7
                    let wave = 0.5 + 0.5 * sin(t * 0.6 - Double(col + row) * 0.55)
                    var image = ctx.resolve(Image(systemName: symbols[index % symbols.count]))
                    image.shading = .color(c(index).opacity(0.14 + wave * 0.5))
                    ctx.draw(image, at: CGPoint(x: x, y: y))
                }
            }
        }
    }
}

struct RenewedLiquidPillMorphView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.56.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let radiusX = w * 0.30
            let radiusY = h * 0.24
            let points = 8
            var anchors: [CGPoint] = []
            for i in 0..<points {
                let angle = Double(i) / Double(points) * 6.28318
                let wobble = 1.0 + 0.13 * sin(t * 0.7 + Double(i) * 2.4) + 0.07 * cos(t * 1.1 - Double(i) * 1.3)
                anchors.append(CGPoint(x: center.x + cos(angle) * radiusX * wobble, y: center.y + sin(angle) * radiusY * wobble))
            }
            var blob = Path()
            blob.move(to: CGPoint(x: (anchors[points - 1].x + anchors[0].x) / 2, y: (anchors[points - 1].y + anchors[0].y) / 2))
            for i in 0..<points {
                let next = anchors[(i + 1) % points]
                let mid = CGPoint(x: (anchors[i].x + next.x) / 2, y: (anchors[i].y + next.y) / 2)
                blob.addQuadCurve(to: mid, control: anchors[i])
            }
            blob.closeSubpath()
            ctx.fill(blob, with: .linearGradient(Gradient(colors: [c(0).opacity(0.85), c(1).opacity(0.55), c(2).opacity(0.75)]), startPoint: CGPoint(x: center.x - radiusX, y: center.y - radiusY), endPoint: CGPoint(x: center.x + radiusX, y: center.y + radiusY)))
            ctx.stroke(blob, with: .color(Color.white.opacity(0.35)), style: StrokeStyle(lineWidth: 1.6))
            let highlight = CGPoint(x: center.x - radiusX * 0.35 + sin(t * 0.4) * 12, y: center.y - radiusY * 0.42)
            var shineContext = ctx
            shineContext.addFilter(.blur(radius: 12))
            shineContext.fill(Path(ellipseIn: CGRect(x: highlight.x - radiusX * 0.34, y: highlight.y - radiusY * 0.20, width: radiusX * 0.68, height: radiusY * 0.40)), with: .color(Color.white.opacity(0.38)))
        }
    }
}

struct RenewedShapeMorphSequenceView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.57.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let radius = min(w, h) * 0.30
            let vertices = 72
            let cycle = (t * 0.14).truncatingRemainder(dividingBy: 3.0)
            let stage = Int(cycle)
            let local = cycle - Double(stage)
            let eased = local * local * (3.0 - 2.0 * local)
            func shapeRadius(_ angle: Double, _ shape: Int) -> Double {
                switch shape % 3 {
                case 0:
                    return radius
                case 1:
                    let sector = abs(cos(angle)) > abs(sin(angle)) ? abs(cos(angle)) : abs(sin(angle))
                    return radius * 0.82 / max(sector, 0.2)
                default:
                    let folded = (angle + 1.5708).truncatingRemainder(dividingBy: 2.0944)
                    return radius * 0.62 / max(cos(folded - 1.0472), 0.2)
                }
            }
            var path = Path()
            for vertex in 0...vertices {
                let angle = Double(vertex) / Double(vertices) * 6.28318 + t * 0.06
                let r0 = shapeRadius(angle, stage)
                let r1 = shapeRadius(angle, stage + 1)
                let r = r0 + (r1 - r0) * eased
                let point = CGPoint(x: center.x + cos(angle) * r, y: center.y + sin(angle) * r)
                if vertex == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            path.closeSubpath()
            ctx.fill(path, with: .linearGradient(Gradient(colors: [c(stage).opacity(0.80), c(stage + 1).opacity(0.55)]), startPoint: CGPoint(x: center.x - radius, y: center.y - radius), endPoint: CGPoint(x: center.x + radius, y: center.y + radius)))
            ctx.stroke(path, with: .color(Color.white.opacity(0.40)), style: StrokeStyle(lineWidth: 1.8, lineJoin: .round))
            for dot in 0..<3 {
                let x = center.x + Double(dot - 1) * 26
                let active = dot == stage
                ctx.fill(Path(ellipseIn: CGRect(x: x - (active ? 5 : 3), y: center.y + radius + 34, width: active ? 10 : 6, height: active ? 10 : 6)), with: .color(c(dot).opacity(active ? 0.95 : 0.35)))
            }
        }
    }
}

struct RenewedLayeredGlassPanesView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.58.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let panes = scaled(6)
            for i in 0..<panes {
                let travel = sin(t * 0.14 + Double(i) * 1.05) * w * 0.035
                let paneWidth = w * 0.30
                let x = Double(i) / Double(panes - 1) * w * 0.86 - w * 0.08 + travel
                let slant = h * 0.16
                var pane = Path()
                pane.move(to: CGPoint(x: x + slant, y: -h * 0.05))
                pane.addLine(to: CGPoint(x: x + slant + paneWidth, y: -h * 0.05))
                pane.addLine(to: CGPoint(x: x + paneWidth, y: h * 1.05))
                pane.addLine(to: CGPoint(x: x, y: h * 1.05))
                pane.closeSubpath()
                ctx.fill(pane, with: .linearGradient(Gradient(colors: [c(i).opacity(0.05), c(i).opacity(0.30), c(i).opacity(0.07)]), startPoint: CGPoint(x: x, y: 0), endPoint: CGPoint(x: x + paneWidth + slant, y: h)))
                var edge = Path()
                edge.move(to: CGPoint(x: x + slant, y: -h * 0.05))
                edge.addLine(to: CGPoint(x: x, y: h * 1.05))
                ctx.stroke(edge, with: .color(Color.white.opacity(0.42)), style: StrokeStyle(lineWidth: 1.6))
            }
        }
    }
}

struct RenewedAccordionFoldStripView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.59.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let folds = scaled(12)
            let stripTop = h * 0.30
            let stripBottom = h * 0.70
            let foldWidth = w / Double(folds)
            for i in 0..<folds {
                let x0 = Double(i) * foldWidth
                let x1 = Double(i + 1) * foldWidth
                let phase = sin(t * 0.5 - Double(i) * 0.55)
                let inset = foldWidth * 0.16 * (0.5 + 0.5 * phase)
                var face = Path()
                if i % 2 == 0 {
                    face.move(to: CGPoint(x: x0, y: stripTop + inset * 0.4))
                    face.addLine(to: CGPoint(x: x1, y: stripTop))
                    face.addLine(to: CGPoint(x: x1, y: stripBottom))
                    face.addLine(to: CGPoint(x: x0, y: stripBottom - inset * 0.4))
                } else {
                    face.move(to: CGPoint(x: x0, y: stripTop))
                    face.addLine(to: CGPoint(x: x1, y: stripTop + inset * 0.4))
                    face.addLine(to: CGPoint(x: x1, y: stripBottom - inset * 0.4))
                    face.addLine(to: CGPoint(x: x0, y: stripBottom))
                }
                face.closeSubpath()
                let shade = i % 2 == 0 ? 0.62 : 0.30
                ctx.fill(face, with: .color(c(i / 3).opacity(shade * (0.75 + 0.25 * phase))))
                var crease = Path()
                crease.move(to: CGPoint(x: x1, y: stripTop))
                crease.addLine(to: CGPoint(x: x1, y: stripBottom))
                ctx.stroke(crease, with: .color(Color.white.opacity(0.20)), style: StrokeStyle(lineWidth: 1.2))
            }
        }
    }
}

struct RenewedZoomTunnelFramesView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.60.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let frames = scaled(9)
            for i in 0..<frames {
                let progress = (Double(i) / Double(frames) + t * 0.055).truncatingRemainder(dividingBy: 1.0)
                let eased = progress * progress
                let frameW = eased * w * 1.25
                let frameH = eased * h * 1.25
                let alpha = sin(progress * 3.14159) * 0.62
                let rect = CGRect(x: center.x - frameW / 2, y: center.y - frameH / 2, width: frameW, height: frameH)
                ctx.stroke(Path(roundedRect: rect, cornerRadius: 18 + eased * 42), with: .color(c(i).opacity(alpha)), style: StrokeStyle(lineWidth: 1.4 + eased * 2.6))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - 4, y: center.y - 4, width: 8, height: 8)), with: .color(c(0).opacity(0.9)))
        }
    }
}

struct RenewedTravelingWaveBaselineView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.61.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let baseY = h * 0.58
            let amp = h * 0.13
            func waveY(_ x: Double) -> Double {
                baseY + sin(x / max(w, 1) * 9.42 - t * 1.15) * amp + sin(x / max(w, 1) * 21.0 - t * 1.9) * amp * 0.22
            }
            var fillPath = Path()
            fillPath.move(to: CGPoint(x: 0, y: h))
            let steps = 120
            for step in 0...steps {
                let x = Double(step) / Double(steps) * w
                fillPath.addLine(to: CGPoint(x: x, y: waveY(x)))
            }
            fillPath.addLine(to: CGPoint(x: w, y: h))
            fillPath.closeSubpath()
            ctx.fill(fillPath, with: .linearGradient(Gradient(colors: [c(0).opacity(0.42), c(1).opacity(0.05)]), startPoint: CGPoint(x: 0, y: baseY - amp), endPoint: CGPoint(x: 0, y: h)))
            var crest = Path()
            for step in 0...steps {
                let x = Double(step) / Double(steps) * w
                let point = CGPoint(x: x, y: waveY(x))
                if step == 0 { crest.move(to: point) } else { crest.addLine(to: point) }
            }
            ctx.stroke(crest, with: .color(c(0).opacity(0.85)), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
            let dotX = (t * 0.07).truncatingRemainder(dividingBy: 1.0) * w
            for trail in 0..<14 {
                let tx = dotX - Double(trail) * 9
                if tx > 0 {
                    let radius = 5.0 - Double(trail) * 0.3
                    ctx.fill(Path(ellipseIn: CGRect(x: tx - radius, y: waveY(tx) - radius, width: radius * 2, height: radius * 2)), with: .color(c(2).opacity(0.75 - Double(trail) * 0.05)))
                }
            }
        }
    }
}

struct RenewedNorthernLightsRaysView: View {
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
                    VibeShaderLibrary.shared.renewedNorthernLights(
                        .boundingRect,
                        .float(reduceMotion ? Float(3.7) : VibeShaderLibrary.time(at: context.date, since: startDate)),
                        .color(background),
                        .color(renewedColor(colors, 0)),
                        .color(renewedColor(colors, 2))
                    )
                )
        }
        .accessibilityLabel("Raios da Aurora Boreal")
    }
}

struct RenewedWaterSurfaceLightView: View {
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
                    VibeShaderLibrary.shared.renewedWaterSurface(
                        .boundingRect,
                        .float(reduceMotion ? Float(3.7) : VibeShaderLibrary.time(at: context.date, since: startDate)),
                        .color(background),
                        .color(renewedColor(colors, 0)),
                        .color(renewedColor(colors, 2))
                    )
                )
        }
        .accessibilityLabel("Luz na Superficie da Água")
    }
}

struct RenewedSpringGridWarpView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.66.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let focus = CGPoint(x: w * (0.5 + 0.26 * cos(t * 0.22)), y: h * (0.5 + 0.26 * sin(t * 0.17)))
            let strength = min(w, h) * 0.10
            func warp(_ point: CGPoint) -> CGPoint {
                let dx = point.x - focus.x
                let dy = point.y - focus.y
                let dist = sqrt(dx * dx + dy * dy)
                let falloff = exp(-dist * dist / (2.0 * strength * strength * 4.0))
                let push = falloff * strength * 0.9
                let safeDist = max(dist, 1.0)
                return CGPoint(x: point.x + dx / safeDist * push, y: point.y + dy / safeDist * push)
            }
            let cols = scaled(24)
            let rows = max(12, Int(Double(cols) * h / max(w, 1)))
            for col in 0...cols {
                var line = Path()
                let steps = 48
                for step in 0...steps {
                    let point = warp(CGPoint(x: Double(col) / Double(cols) * w, y: Double(step) / Double(steps) * h))
                    if step == 0 { line.move(to: point) } else { line.addLine(to: point) }
                }
                ctx.stroke(line, with: .color(c(col).opacity(0.34)), style: StrokeStyle(lineWidth: 1.2))
            }
            for row in 0...rows {
                var line = Path()
                let steps = 48
                for step in 0...steps {
                    let point = warp(CGPoint(x: Double(step) / Double(steps) * w, y: Double(row) / Double(rows) * h))
                    if step == 0 { line.move(to: point) } else { line.addLine(to: point) }
                }
                ctx.stroke(line, with: .color(c(row + 1).opacity(0.28)), style: StrokeStyle(lineWidth: 1.2))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: focus.x - 5, y: focus.y - 5, width: 10, height: 10)), with: .color(c(0).opacity(0.9)))
            ctx.stroke(Path(ellipseIn: CGRect(x: focus.x - 16, y: focus.y - 16, width: 32, height: 32)), with: .color(c(0).opacity(0.45)), style: StrokeStyle(lineWidth: 1.4))
        }
    }
}

struct RenewedThinFilmIridescenceView: View {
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
                    VibeShaderLibrary.shared.renewedThinFilm(
                        .boundingRect,
                        .float(reduceMotion ? Float(3.7) : VibeShaderLibrary.time(at: context.date, since: startDate)),
                        .color(background),
                        .color(renewedColor(colors, 0)),
                        .color(renewedColor(colors, 2))
                    )
                )
        }
        .accessibilityLabel("Iridescencia de Filme Fino")
    }
}

struct RenewedSparkBurstCelebrationView: View {
    let colors: [Color]
    let background: Color

    init(colors: [Color], background: Color) {
        self.colors = colors
        self.background = background
    }

    var body: some View {
        RenewedStage(colors: colors, background: background, label: L10n.string("animations.preset.70.title", language: AppLanguage.detectFromSystem())) { ctx, size, t, scaled, c, hash in
            let w = size.width
            let h = size.height
            let bursts = 3
            let sparksPerBurst = scaled(46)
            for burst in 0..<bursts {
                let cycle = 3.6
                let local = (t + Double(burst) * 1.2).truncatingRemainder(dividingBy: cycle)
                let progress = local / cycle
                if progress > 0.62 {
                    continue
                }
                let origin = CGPoint(x: w * (0.28 + 0.22 * Double(burst)), y: h * (0.62 - 0.10 * Double(burst % 2)))
                let life = progress / 0.62
                for spark in 0..<sparksPerBurst {
                    let angle = hash(burst * 100 + spark * 7) * 6.28318
                    let speed = (0.20 + hash(burst * 50 + spark * 11) * 0.30) * min(w, h)
                    let travel = life * 1.5
                    let gravity = life * life * h * 0.30
                    let head = CGPoint(x: origin.x + cos(angle) * speed * travel, y: origin.y + sin(angle) * speed * travel + gravity)
                    let tail = CGPoint(x: head.x - cos(angle) * speed * 0.045, y: head.y - sin(angle) * speed * 0.045 - life * 8)
                    var streak = Path()
                    streak.move(to: tail)
                    streak.addLine(to: head)
                    let alpha = (1.0 - life) * 0.9
                    ctx.stroke(streak, with: .color(c(spark + burst).opacity(alpha)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
                    ctx.fill(Path(ellipseIn: CGRect(x: head.x - 1.8, y: head.y - 1.8, width: 3.6, height: 3.6)), with: .color(Color.white.opacity(alpha * 0.85)))
                }
            }
        }
    }
}
