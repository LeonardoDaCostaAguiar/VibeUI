import Foundation
import CoreGraphics
import AppKit

enum KMeansLabExtractor {
    struct LabPoint {
        var l: Double
        var a: Double
        var b: Double
    }

    static func dominantColorHexes(from imageData: Data, count: Int = 6) -> [String]? {
        guard let pixels = sampleRGBPixels(from: imageData, maxDimension: 120), pixels.count >= 3 else {
            return nil
        }
        let points = pixels.map { rgb -> LabPoint in
            let lab = CIELABConverter.rgbToLab(r: rgb.0, g: rgb.1, b: rgb.2)
            return LabPoint(l: lab.l, a: lab.a, b: lab.b)
        }
        let centroids = runKMeansPlusPlus(points: points, k: min(max(1, count), points.count), maxIterations: 24)
        var seen = Set<String>()
        var hexes: [String] = []
        for centroid in centroids.sorted(by: { hypot($0.a, $0.b) > hypot($1.a, $1.b) }) {
            let rgb = CIELABConverter.labToRgb(l: centroid.l, a: centroid.a, b: centroid.b)
            let hex = ColorHexConverter.hex(r: rgb.r, g: rgb.g, b: rgb.b)
            if seen.insert(hex).inserted { hexes.append(hex) }
        }
        return hexes.isEmpty ? nil : hexes
    }

    static func extractPalette(from imageData: Data, k: Int = 6) -> [ColorToken]? {
        guard let pixels = sampleRGBPixels(from: imageData, maxDimension: 120), pixels.count >= 3 else {
            return nil
        }

        let labPoints = pixels.map { rgb -> LabPoint in
            let lab = CIELABConverter.rgbToLab(r: rgb.0, g: rgb.1, b: rgb.2)
            return LabPoint(l: lab.l, a: lab.a, b: lab.b)
        }

        let centroids = runKMeansPlusPlus(points: labPoints, k: min(max(3, k), labPoints.count), maxIterations: 24)
        guard centroids.count >= 3 else { return nil }
        let sortedByChroma = centroids.sorted { hypot($0.a, $0.b) > hypot($1.a, $1.b) }
        guard sortedByChroma.count >= 3 else { return nil }

        func hexFromCentroid(_ c: LabPoint) -> String {
            let rgb = CIELABConverter.labToRgb(l: c.l, a: c.a, b: c.b)
            return ColorHexConverter.hex(r: rgb.r, g: rgb.g, b: rgb.b)
        }

        let primarySeed = hexFromCentroid(sortedByChroma[0])
        let secondarySeed = hexFromCentroid(sortedByChroma[min(1, sortedByChroma.count - 1)])
        let accentSeed = hexFromCentroid(sortedByChroma[min(2, sortedByChroma.count - 1)])

        let brandOklch = OKLCHConverter.oklch(from: primarySeed)
        let brandHue = brandOklch.h
        let subtleChroma = min(0.022, max(0.006, brandOklch.c * 0.14))

        let lightPrimary = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: OKLCHThemeSynthesizer.synthesizeLightHex(fromDarkHex: primarySeed, role: .primary),
            againstBackgroundHex: "#F8FAFC",
            minimumRatio: 4.5,
            preferLighter: false
        )
        let darkPrimary = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: lightPrimary, role: .primary),
            againstBackgroundHex: "#0B0E14",
            minimumRatio: 4.5,
            preferLighter: true
        )

        let lightSecondary = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: OKLCHThemeSynthesizer.synthesizeLightHex(fromDarkHex: secondarySeed, role: .secondary),
            againstBackgroundHex: "#F8FAFC",
            minimumRatio: 3.2,
            preferLighter: false
        )
        let darkSecondary = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: lightSecondary, role: .secondary),
            againstBackgroundHex: "#0B0E14",
            minimumRatio: 4.5,
            preferLighter: true
        )

        let lightAccent = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: OKLCHThemeSynthesizer.synthesizeLightHex(fromDarkHex: accentSeed, role: .accent),
            againstBackgroundHex: "#F8FAFC",
            minimumRatio: 3.1,
            preferLighter: false
        )
        let darkAccent = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: lightAccent, role: .accent),
            againstBackgroundHex: "#0B0E14",
            minimumRatio: 4.5,
            preferLighter: true
        )

        let bgLight = OKLCHConverter.hex(from: OKLCHColor(l: 0.975, c: subtleChroma * 0.5, h: brandHue))
        let bgDark = OKLCHConverter.hex(from: OKLCHColor(l: 0.125, c: subtleChroma * 0.9, h: brandHue))

        let surfLight = OKLCHConverter.hex(from: OKLCHColor(l: 0.945, c: subtleChroma * 0.7, h: brandHue))
        let surfDark = OKLCHConverter.hex(from: OKLCHColor(l: 0.175, c: subtleChroma * 1.1, h: brandHue))

        let elevLight = OKLCHConverter.hex(from: OKLCHColor(l: 0.992, c: subtleChroma * 0.35, h: brandHue))
        let elevDark = OKLCHConverter.hex(from: OKLCHColor(l: 0.225, c: subtleChroma * 1.25, h: brandHue))

        let cardLight = OKLCHConverter.hex(from: OKLCHColor(l: 0.962, c: subtleChroma * 0.6, h: brandHue))
        let cardDark = OKLCHConverter.hex(from: OKLCHColor(l: 0.200, c: subtleChroma * 1.15, h: brandHue))

        let overlayLight = OKLCHConverter.hex(from: OKLCHColor(l: 0.200, c: subtleChroma * 0.8, h: brandHue))
        let overlayDark = OKLCHConverter.hex(from: OKLCHColor(l: 0.080, c: subtleChroma * 0.7, h: brandHue))

        let textPriLight = OKLCHConverter.hex(from: OKLCHColor(l: 0.175, c: subtleChroma * 0.8, h: brandHue))
        let textPriDark = OKLCHConverter.hex(from: OKLCHColor(l: 0.945, c: subtleChroma * 0.45, h: brandHue))

        let textSecLight = OKLCHConverter.hex(from: OKLCHColor(l: 0.440, c: subtleChroma * 1.0, h: brandHue))
        let textSecDark = OKLCHConverter.hex(from: OKLCHColor(l: 0.735, c: subtleChroma * 0.75, h: brandHue))

        let borderLight = OKLCHConverter.hex(from: OKLCHColor(l: 0.845, c: subtleChroma * 0.9, h: brandHue))
        let borderDark = OKLCHConverter.hex(from: OKLCHColor(l: 0.330, c: subtleChroma * 1.0, h: brandHue))

        return [
            ColorToken(name: "brandPrimary", lightHex: lightPrimary, darkHex: darkPrimary, role: .primary),
            ColorToken(name: "brandSecondary", lightHex: lightSecondary, darkHex: darkSecondary, role: .secondary),
            ColorToken(name: "brandAccent", lightHex: lightAccent, darkHex: darkAccent, role: .accent),

            ColorToken(name: "canvasBackground", lightHex: bgLight, darkHex: bgDark, role: .background),
            ColorToken(name: "baseSurface", lightHex: surfLight, darkHex: surfDark, role: .surface),
            ColorToken(name: "elevatedSurface", lightHex: elevLight, darkHex: elevDark, role: .elevatedSurface),
            ColorToken(name: "cardSurface", lightHex: cardLight, darkHex: cardDark, role: .card),
            ColorToken(name: "scrimOverlay", lightHex: overlayLight, darkHex: overlayDark, role: .overlay),

            ColorToken(name: "textPrimary", lightHex: textPriLight, darkHex: textPriDark, role: .textPrimary),
            ColorToken(name: "textSecondary", lightHex: textSecLight, darkHex: textSecDark, role: .textSecondary),
            ColorToken(name: "hairlineBorder", lightHex: borderLight, darkHex: borderDark, role: .border),

            ColorToken(name: "semanticSuccess", lightHex: "#15803D", darkHex: "#4ADE80", role: .success),
            ColorToken(name: "semanticWarning", lightHex: "#B45309", darkHex: "#FACC15", role: .warning),
            ColorToken(name: "semanticError", lightHex: "#B91C1C", darkHex: "#F87171", role: .error),
            ColorToken(name: "semanticInfo", lightHex: "#0369A1", darkHex: "#38BDF8", role: .info)
        ]
    }

    static func runKMeansPlusPlus(points: [LabPoint], k: Int, maxIterations: Int) -> [LabPoint] {
        guard k > 0, !points.isEmpty else { return [] }
        var centroids: [LabPoint] = [points[points.count / 2]]

        while centroids.count < k {
            var distances = [Double](repeating: 0.0, count: points.count)
            var totalDistance = 0.0

            for (i, point) in points.enumerated() {
                let minDist = centroids.map { c in
                    let dl = point.l - c.l
                    let da = point.a - c.a
                    let db = point.b - c.b
                    return dl * dl + da * da + db * db
                }.min() ?? 0.0
                distances[i] = minDist
                totalDistance += minDist
            }

            if totalDistance <= 0 {
                centroids.append(points[centroids.count % points.count])
                continue
            }

            let target = totalDistance * 0.61803398875
            var cumulative = 0.0
            var selected = points[0]
            for (i, d) in distances.enumerated() {
                cumulative += d
                if cumulative >= target {
                    selected = points[i]
                    break
                }
            }
            centroids.append(selected)
        }

        for _ in 0..<maxIterations {
            var clusters = Array(repeating: [LabPoint](), count: centroids.count)
            for point in points {
                var bestIdx = 0
                var bestDist = Double.greatestFiniteMagnitude
                for (cIdx, c) in centroids.enumerated() {
                    let dl = point.l - c.l
                    let da = point.a - c.a
                    let db = point.b - c.b
                    let dist = dl * dl + da * da + db * db
                    if dist < bestDist {
                        bestDist = dist
                        bestIdx = cIdx
                    }
                }
                clusters[bestIdx].append(point)
            }

            var maxShift = 0.0
            for cIdx in clusters.indices {
                let cluster = clusters[cIdx]
                guard !cluster.isEmpty else { continue }
                let count = Double(cluster.count)
                let newL = cluster.reduce(0.0) { $0 + $1.l } / count
                let newA = cluster.reduce(0.0) { $0 + $1.a } / count
                let newB = cluster.reduce(0.0) { $0 + $1.b } / count
                let shift = hypot(newL - centroids[cIdx].l, hypot(newA - centroids[cIdx].a, newB - centroids[cIdx].b))
                maxShift = max(maxShift, shift)
                centroids[cIdx] = LabPoint(l: newL, a: newA, b: newB)
            }

            if maxShift < 0.05 {
                break
            }
        }

        return centroids
    }

    private static func sampleRGBPixels(from data: Data, maxDimension: Int) -> [(Double, Double, Double)]? {
        guard let nsImage = NSImage(data: data),
              let cgImage = nsImage.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }

        let aspect = Double(cgImage.width) / max(1.0, Double(cgImage.height))
        let width: Int
        let height: Int
        if cgImage.width >= cgImage.height {
            width = min(cgImage.width, maxDimension)
            height = max(1, Int(round(Double(width) / aspect)))
        } else {
            height = min(cgImage.height, maxDimension)
            width = max(1, Int(round(Double(height) * aspect)))
        }
        guard width > 0, height > 0 else { return nil }

        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        var rawData = [UInt8](repeating: 0, count: height * bytesPerRow)

        guard let context = CGContext(
            data: &rawData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        ) else { return nil }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        var samples: [(Double, Double, Double)] = []
        samples.reserveCapacity(width * height)

        for y in 0..<height {
            for x in 0..<width {
                let offset = y * bytesPerRow + x * bytesPerPixel
                let alpha = Double(rawData[offset + 3]) / 255.0
                guard alpha > 0.1 else { continue }
                let r = min(1.0, (Double(rawData[offset]) / 255.0) / alpha)
                let g = min(1.0, (Double(rawData[offset + 1]) / 255.0) / alpha)
                let b = min(1.0, (Double(rawData[offset + 2]) / 255.0) / alpha)
                samples.append((r, g, b))
            }
        }
        return samples
    }
}
