import Foundation

enum RenewedAnimationExports {
    static func snippet(for id: Int, colorsLiteral: String) -> String? {
        switch id {
        case 2:
            return #"""
            import SwiftUI

            struct TopographicContoursBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 3:
            return #"""
            import SwiftUI

            struct VoronoiCellsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 5:
            return #"""
            import SwiftUI

            struct SilkRibbonsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 7:
            return #"""
            import SwiftUI

            struct CanvasMeshGradientBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 8:
            return #"""
            import SwiftUI

            // Add the Metal function below to a .metal file in your target, then use this view.
            /*
            [[ stitchable ]] half4 renewedGrainField(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
                float2 uv = (position - bounds.xy) / bounds.zw;
                float drift = sin(uv.x * 2.2 + time * 0.07) * 0.5 + cos(uv.y * 1.8 - time * 0.05) * 0.5;
                float mixAB = smoothstep(-0.9, 0.9, drift + (uv.x - uv.y) * 0.7);
                float glow = smoothstep(0.85, 0.0, distance(uv, float2(0.72 + 0.06 * sin(time * 0.09), 0.28)));
                half4 result = mix(colorA, colorB, half(mixAB));
                result = mix(result, colorC, half(glow * 0.45));
                float grain = fract(sin(dot(position + fract(time) * 17.0, float2(12.9898, 78.233))) * 43758.5453);
                result.rgb += half3((grain - 0.5) * 0.045);
                return half4(result.rgb * color.a, color.a);
            }
            */
            struct GrainGradientFieldBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Rectangle()
                            .fill(.white)
                            .colorEffect(
                                ShaderLibrary.default.renewedGrainField(
                                    .boundingRect,
                                    .float(reduceMotion ? Float(3.7) : Float(context.date.timeIntervalSince(startDate).truncatingRemainder(dividingBy: 3600))),
                                    .color(paletteColors.last ?? Color.black),
                                    .color(paletteColors.first ?? Color.white),
                                    .color(paletteColors.dropFirst(2).first ?? paletteColors.first ?? Color.white)
                                )
                            )
                    }
                }
            }
            """#
        case 10:
            return #"""
            import SwiftUI

            struct DotMatrixWaveBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 11:
            return #"""
            import SwiftUI

            struct InterferenceRingsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 13:
            return #"""
            import SwiftUI

            struct ConstellationNetworkBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 15:
            return #"""
            import SwiftUI

            struct GentleRainBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 16:
            return #"""
            import SwiftUI

            struct AmbientEqualizerBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 17:
            return #"""
            import SwiftUI

            struct LissajousTraceBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 18:
            return #"""
            import SwiftUI

            struct PhyllotaxisBloomBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 19:
            return #"""
            import SwiftUI

            struct HoneycombPulseBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 21:
            return #"""
            import SwiftUI

            struct IsometricCubeFieldBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 22:
            return #"""
            import SwiftUI

            struct DiagonalLightBandsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 23:
            return #"""
            import SwiftUI

            struct PerspectiveGridFloorBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 26:
            return #"""
            import SwiftUI

            struct DoubleHelixNodesBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 28:
            return #"""
            import SwiftUI

            struct TorusKnotCurveBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 29:
            return #"""
            import SwiftUI

            struct SoftBokehDriftBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 30:
            return #"""
            import SwiftUI

            struct ColumnSkylineBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 31:
            return #"""
            import SwiftUI

            struct RadialWaveformBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 33:
            return #"""
            import SwiftUI

            struct DawnHorizonGlowBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 34:
            return #"""
            import SwiftUI

            struct MountainRidgesBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 35:
            return #"""
            import SwiftUI

            struct ArmillaryRingsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 36:
            return #"""
            import SwiftUI

            // Add the Metal function below to a .metal file in your target, then use this view.
            /*
            static float2 renewedCausticHash(float2 point) {
                return fract(sin(float2(dot(point, float2(127.1, 311.7)), dot(point, float2(269.5, 183.3)))) * 43758.5453);
            }
            [[ stitchable ]] half4 renewedOceanCaustics(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
                float2 uv = (position - bounds.xy) / bounds.zw;
                uv.x *= bounds.z / max(bounds.w, 1.0);
                float2 scaled = uv * 7.0;
                float2 cell = floor(scaled);
                float2 local = fract(scaled);
                float nearest = 8.0;
                float second = 8.0;
                for (int y = -1; y <= 1; y++) {
                    for (int x = -1; x <= 1; x++) {
                        float2 neighbor = float2(float(x), float(y));
                        float2 seed = renewedCausticHash(cell + neighbor);
                        seed = 0.5 + 0.42 * sin(time * 0.45 + 6.28318 * seed);
                        float dist = length(neighbor + seed - local);
                        if (dist < nearest) {
                            second = nearest;
                            nearest = dist;
                        } else if (dist < second) {
                            second = dist;
                        }
                    }
                }
                float edge = smoothstep(0.16, 0.0, second - nearest);
                float depth = smoothstep(1.1, 0.1, nearest);
                half4 result = mix(colorA, colorB, half(depth * 0.75));
                result.rgb += colorC.rgb * half(edge * 0.55);
                return half4(result.rgb * color.a, color.a);
            }
            */
            struct OceanCausticsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Rectangle()
                            .fill(.white)
                            .colorEffect(
                                ShaderLibrary.default.renewedOceanCaustics(
                                    .boundingRect,
                                    .float(reduceMotion ? Float(3.7) : Float(context.date.timeIntervalSince(startDate).truncatingRemainder(dividingBy: 3600))),
                                    .color(paletteColors.last ?? Color.black),
                                    .color(paletteColors.first ?? Color.white),
                                    .color(paletteColors.dropFirst(2).first ?? paletteColors.first ?? Color.white)
                                )
                            )
                    }
                }
            }
            """#
        case 37:
            return #"""
            import SwiftUI

            struct PrismBeamsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 38:
            return #"""
            import SwiftUI

            struct StarfieldParallaxBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 39:
            return #"""
            import SwiftUI

            struct ClockTickRingBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 40:
            return #"""
            import SwiftUI

            struct OilWaterRingsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 41:
            return #"""
            import SwiftUI

            struct RiverDeltaBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 42:
            return #"""
            import SwiftUI

            struct MoireGratingsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 43:
            return #"""
            import SwiftUI

            struct KaleidoscopeMandalaBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 44:
            return #"""
            import SwiftUI

            struct IsometricTileRippleBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 45:
            return #"""
            import SwiftUI

            struct LowPolyFacetsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 46:
            return #"""
            import SwiftUI

            struct DipoleFieldLinesBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 47:
            return #"""
            import SwiftUI

            struct UnderwaterLightRaysBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 48:
            return #"""
            import SwiftUI

            struct StainedGlassPanelsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 49:
            return #"""
            import SwiftUI

            struct DataStreamColumnsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 50:
            return #"""
            import SwiftUI

            struct EclipseCoronaBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 51:
            return #"""
            import SwiftUI

            struct WovenThreadsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 52:
            return #"""
            import SwiftUI

            struct StandingWaveStringsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 53:
            return #"""
            import SwiftUI

            struct NodeGraphPulseBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 54:
            return #"""
            import SwiftUI

            struct FoldingPanelsBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 55:
            return #"""
            import SwiftUI

            struct SymbolFieldDriftBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 56:
            return #"""
            import SwiftUI

            struct LiquidPillMorphBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 57:
            return #"""
            import SwiftUI

            struct ShapeMorphSequenceBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 58:
            return #"""
            import SwiftUI

            struct LayeredGlassPanesBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 59:
            return #"""
            import SwiftUI

            struct AccordionFoldStripBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 60:
            return #"""
            import SwiftUI

            struct ZoomTunnelFramesBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 61:
            return #"""
            import SwiftUI

            struct TravelingWaveBaselineBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 62:
            return #"""
            import SwiftUI

            // Add the Metal function below to a .metal file in your target, then use this view.
            /*
            static float renewedAuroraHash(float2 point) {
                return fract(sin(dot(point, float2(127.1, 311.7))) * 43758.5453);
            }
            [[ stitchable ]] half4 renewedNorthernLights(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
                float2 uv = (position - bounds.xy) / bounds.zw;
                float curtain = sin(uv.x * 5.0 + time * 0.10 + sin(uv.x * 11.0 - time * 0.07) * 1.3);
                float bandCenter = 0.30 + 0.13 * curtain;
                float band = smoothstep(0.34, 0.0, abs(uv.y - bandCenter));
                float rays = 0.55 + 0.45 * sin(uv.x * 160.0 + sin(uv.x * 23.0 + time * 0.16) * 6.0);
                float fade = smoothstep(0.95, 0.25, uv.y);
                half4 result = colorA;
                result = mix(result, colorB, half(band * rays * fade * 0.85));
                result = mix(result, colorC, half(band * smoothstep(0.10, 0.0, abs(uv.y - bandCenter + 0.10)) * 0.55));
                float2 starCell = floor(position / 3.0);
                float star = step(0.9985, renewedAuroraHash(starCell)) * smoothstep(0.7, 0.1, uv.y);
                result.rgb += half3(star * 0.8);
                return half4(result.rgb * color.a, color.a);
            }
            */
            struct NorthernLightsRaysBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Rectangle()
                            .fill(.white)
                            .colorEffect(
                                ShaderLibrary.default.renewedNorthernLights(
                                    .boundingRect,
                                    .float(reduceMotion ? Float(3.7) : Float(context.date.timeIntervalSince(startDate).truncatingRemainder(dividingBy: 3600))),
                                    .color(paletteColors.last ?? Color.black),
                                    .color(paletteColors.first ?? Color.white),
                                    .color(paletteColors.dropFirst(2).first ?? paletteColors.first ?? Color.white)
                                )
                            )
                    }
                }
            }
            """#
        case 65:
            return #"""
            import SwiftUI

            // Add the Metal function below to a .metal file in your target, then use this view.
            /*
            [[ stitchable ]] half4 renewedWaterSurface(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
                float2 uv = (position - bounds.xy) / bounds.zw;
                uv.x *= bounds.z / max(bounds.w, 1.0);
                float2 warped = uv + 0.08 * float2(sin(uv.y * 6.0 + time * 0.35), cos(uv.x * 5.0 - time * 0.28));
                float waveA = sin((warped.x + warped.y) * 22.0 - time * 0.8);
                float waveB = sin(length(warped - float2(0.35, 0.4)) * 34.0 - time * 0.6);
                float web = pow(clamp(1.0 - abs(waveA * waveB), 0.0, 1.0), 6.0);
                float depth = smoothstep(0.0, 1.0, uv.y);
                half4 result = mix(colorA, colorB, half(depth * 0.8));
                result.rgb += colorC.rgb * half(web * 0.6);
                return half4(result.rgb * color.a, color.a);
            }
            */
            struct WaterSurfaceLightBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Rectangle()
                            .fill(.white)
                            .colorEffect(
                                ShaderLibrary.default.renewedWaterSurface(
                                    .boundingRect,
                                    .float(reduceMotion ? Float(3.7) : Float(context.date.timeIntervalSince(startDate).truncatingRemainder(dividingBy: 3600))),
                                    .color(paletteColors.last ?? Color.black),
                                    .color(paletteColors.first ?? Color.white),
                                    .color(paletteColors.dropFirst(2).first ?? paletteColors.first ?? Color.white)
                                )
                            )
                    }
                }
            }
            """#
        case 66:
            return #"""
            import SwiftUI

            struct SpringGridWarpBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        case 67:
            return #"""
            import SwiftUI

            // Add the Metal function below to a .metal file in your target, then use this view.
            /*
            [[ stitchable ]] half4 renewedThinFilm(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
                float2 uv = (position - bounds.xy) / bounds.zw;
                float thickness = 0.5 + 0.5 * sin(uv.x * 4.0 + uv.y * 3.0 + time * 0.12 + sin(uv.y * 7.0 - time * 0.08) * 1.6);
                float band = sin(thickness * 18.85);
                half4 result = mix(colorA, colorB, half(smoothstep(-1.0, 1.0, band)));
                result = mix(result, colorC, half(smoothstep(0.55, 1.0, sin(thickness * 12.56 + 2.1)) * 0.5));
                float sheen = smoothstep(0.75, 0.0, distance(uv, float2(0.30, 0.22)));
                result.rgb += half3(sheen * 0.10);
                return half4(result.rgb * color.a, color.a);
            }
            */
            struct ThinFilmIridescenceBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Rectangle()
                            .fill(.white)
                            .colorEffect(
                                ShaderLibrary.default.renewedThinFilm(
                                    .boundingRect,
                                    .float(reduceMotion ? Float(3.7) : Float(context.date.timeIntervalSince(startDate).truncatingRemainder(dividingBy: 3600))),
                                    .color(paletteColors.last ?? Color.black),
                                    .color(paletteColors.first ?? Color.white),
                                    .color(paletteColors.dropFirst(2).first ?? paletteColors.first ?? Color.white)
                                )
                            )
                    }
                }
            }
            """#
        case 70:
            return #"""
            import SwiftUI

            struct SparkBurstCelebrationBackground: View {
                let paletteColors: [Color] = [\#(colorsLiteral)]

                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var startDate = Date.now

                var body: some View {
                    TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                        Canvas { canvas, size in
                            var ctx = canvas
                            let colors = paletteColors
                            let background = paletteColors.last ?? Color.black
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
                            let t = reduceMotion ? 3.7 : context.date.timeIntervalSince(startDate)
                            let scaled: (Int) -> Int = { $0 }
                            func c(_ index: Int) -> Color {
                                colors.isEmpty ? Color.white : colors[((index % colors.count) + colors.count) % colors.count]
                            }
                            func hash(_ value: Int) -> Double {
                                let raw = sin(Double(value) * 127.1 + 311.7) * 43758.5453
                                return raw - floor(raw)
                            }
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
            }
            """#
        default:
            return nil
        }
    }
}
