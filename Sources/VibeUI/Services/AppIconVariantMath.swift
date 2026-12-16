import Foundation

struct IconPixel: Equatable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double

    init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    var luminance: Double {
        0.2126 * red + 0.7152 * green + 0.0722 * blue
    }

    func distance(to other: IconPixel) -> Double {
        let dr = red - other.red
        let dg = green - other.green
        let db = blue - other.blue
        return (dr * dr + dg * dg + db * db).squareRoot() / 3.0.squareRoot()
    }
}

enum IconVariantMath {
    enum Parameters {
        static let borderFraction = 0.06
        static let maskInnerDistance = 0.08
        static let maskOuterDistance = 0.30
        static let floodDistance = 0.20
        static let enclosedInnerDistance = 0.03
        static let enclosedOuterDistance = 0.12
        static let darkBackgroundLightness = 0.06
        static let darkBackgroundMinSaturation = 0.30
        static let darkBackgroundMaxSaturation = 0.45
        static let alreadyDarkBackgroundLuminance = 0.12
        static let symbolSaturationBoost = 1.18
        static let tintedBackgroundValue = 0.05
        static let tintedSymbolFloor = 0.52
    }

    struct Analysis {
        let background: IconPixel
        let backgroundLuminance: Double
        let symbolLuminance: Double
        let symbolIsDarker: Bool
        let dominant: IconPixel
        let symbolWeights: [Double]
    }

    static func analyze(pixels: [IconPixel], width: Int, height: Int) -> Analysis {
        let background = borderMedian(pixels: pixels, width: width, height: height)
        let distances = pixels.map { $0.distance(to: background) }
        let flooded = floodFromBorders(
            distances: distances,
            alphas: pixels.map(\.alpha),
            width: width,
            height: height
        )
        var weights = [Double](repeating: 0, count: pixels.count)
        for index in pixels.indices {
            let weight: Double
            if flooded[index] {
                weight = smoothstep(
                    distances[index],
                    from: Parameters.maskInnerDistance,
                    to: Parameters.maskOuterDistance
                )
            } else {
                weight = smoothstep(
                    distances[index],
                    from: Parameters.enclosedInnerDistance,
                    to: Parameters.enclosedOuterDistance
                )
            }
            weights[index] = weight * min(max(pixels[index].alpha, 0), 1)
        }
        var weightSum = 0.0
        var luminanceSum = 0.0
        var dominantWeight = 0.0
        var dominantRed = 0.0
        var dominantGreen = 0.0
        var dominantBlue = 0.0
        for index in pixels.indices {
            let pixel = pixels[index]
            let weight = weights[index]
            weightSum += weight
            luminanceSum += pixel.luminance * weight
            let saturation = max(pixel.red, pixel.green, pixel.blue)
                - min(pixel.red, pixel.green, pixel.blue)
            let dominantContribution = saturation * weight
            dominantWeight += dominantContribution
            dominantRed += pixel.red * dominantContribution
            dominantGreen += pixel.green * dominantContribution
            dominantBlue += pixel.blue * dominantContribution
        }
        let symbolLuminance = weightSum > 0
            ? luminanceSum / weightSum
            : pixels.reduce(0) { $0 + $1.luminance } / Double(max(pixels.count, 1))
        let dominant = dominantWeight > 0
            ? IconPixel(
                red: dominantRed / dominantWeight,
                green: dominantGreen / dominantWeight,
                blue: dominantBlue / dominantWeight
            )
            : background
        return Analysis(
            background: background,
            backgroundLuminance: background.luminance,
            symbolLuminance: symbolLuminance,
            symbolIsDarker: symbolLuminance < background.luminance,
            dominant: dominant,
            symbolWeights: weights
        )
    }

    static func darkPixels(pixels: [IconPixel], analysis: Analysis) -> [IconPixel] {
        let background = darkBackgroundColor(analysis: analysis)
        return pixels.enumerated().map { index, pixel in
            let symbol = darkSymbolColor(pixel, symbolIsDarker: analysis.symbolIsDarker)
            let weight = analysis.symbolWeights[index]
            return IconPixel(
                red: background.red * (1 - weight) + symbol.red * weight,
                green: background.green * (1 - weight) + symbol.green * weight,
                blue: background.blue * (1 - weight) + symbol.blue * weight,
                alpha: pixel.alpha
            )
        }
    }

    static func tintedPixels(pixels: [IconPixel], analysis: Analysis) -> [IconPixel] {
        pixels.enumerated().map { index, pixel in
            let mapped = tintedSymbolValue(
                luminance: pixel.luminance,
                symbolIsDarker: analysis.symbolIsDarker
            )
            let weight = analysis.symbolWeights[index]
            let value = Parameters.tintedBackgroundValue * (1 - weight) + mapped * weight
            return IconPixel(red: value, green: value, blue: value, alpha: pixel.alpha)
        }
    }

    static func darkBackgroundColor(analysis: Analysis) -> IconPixel {
        if analysis.backgroundLuminance < Parameters.alreadyDarkBackgroundLuminance {
            return IconPixel(
                red: analysis.background.red * 0.92,
                green: analysis.background.green * 0.92,
                blue: analysis.background.blue * 0.92
            )
        }
        let hsl = hslComponents(of: analysis.dominant)
        let saturation = min(
            max(hsl.saturation, Parameters.darkBackgroundMinSaturation),
            Parameters.darkBackgroundMaxSaturation
        )
        return pixel(
            hue: hsl.hue,
            saturation: saturation,
            lightness: Parameters.darkBackgroundLightness
        )
    }

    static func darkSymbolColor(_ pixel: IconPixel, symbolIsDarker: Bool) -> IconPixel {
        let value = max(pixel.red, pixel.green, pixel.blue)
        let minimum = min(pixel.red, pixel.green, pixel.blue)
        let saturation = value > 0.000001 ? (value - minimum) / value : 0
        let boostedSaturation = min(saturation * Parameters.symbolSaturationBoost, 1)
        let mappedValue = symbolIsDarker
            ? piecewise(value, points: [(0, 0.62), (0.3, 0.80), (0.6, 0.93), (1, 1)])
            : piecewise(value, points: [(0, 0.35), (0.3, 0.58), (0.6, 0.82), (1, 1)])
        let lightness = mappedValue * (1 - boostedSaturation / 2)
        let denominator = max(min(lightness, 1 - lightness), 0.000001)
        let hslSaturation = lightness > 0.000001
            ? min(max((mappedValue - lightness) / denominator, 0), 1)
            : 0
        return self.pixel(
            hue: hslComponents(of: pixel).hue,
            saturation: hslSaturation,
            lightness: lightness
        )
    }

    static func tintedSymbolValue(luminance: Double, symbolIsDarker: Bool) -> Double {
        let floor = Parameters.tintedSymbolFloor
        let directed = symbolIsDarker ? 1 - luminance : luminance
        let mapped = floor + (1 - floor) * min(max(directed, 0), 1)
        return piecewise(mapped, points: [(0, 0), (0.25, 0.20), (0.5, 0.5), (0.75, 0.82), (1, 1)])
    }

    static func smoothstep(_ value: Double, from lower: Double, to upper: Double) -> Double {
        let t = min(max((value - lower) / (upper - lower), 0), 1)
        return t * t * (3 - 2 * t)
    }

    static func piecewise(_ value: Double, points: [(Double, Double)]) -> Double {
        guard let first = points.first, let last = points.last else { return value }
        if value <= first.0 { return first.1 }
        if value >= last.0 { return last.1 }
        for index in 1..<points.count where value <= points[index].0 {
            let start = points[index - 1]
            let end = points[index]
            let t = (value - start.0) / (end.0 - start.0)
            return start.1 + (end.1 - start.1) * t
        }
        return last.1
    }

    static func hslComponents(
        of pixel: IconPixel
    ) -> (hue: Double, saturation: Double, lightness: Double) {
        let maximum = max(pixel.red, pixel.green, pixel.blue)
        let minimum = min(pixel.red, pixel.green, pixel.blue)
        let lightness = (maximum + minimum) / 2
        let difference = maximum - minimum
        guard difference > 0.000001 else {
            return (0, 0, lightness)
        }
        let saturation = lightness > 0.5
            ? difference / max(2 - maximum - minimum, 0.000001)
            : difference / max(maximum + minimum, 0.000001)
        var hue: Double
        if maximum == pixel.red {
            hue = ((pixel.green - pixel.blue) / difference).truncatingRemainder(dividingBy: 6)
            if hue < 0 { hue += 6 }
        } else if maximum == pixel.green {
            hue = (pixel.blue - pixel.red) / difference + 2
        } else {
            hue = (pixel.red - pixel.green) / difference + 4
        }
        return (hue / 6, min(max(saturation, 0), 1), lightness)
    }

    static func pixel(hue: Double, saturation: Double, lightness: Double) -> IconPixel {
        let chroma = (1 - abs(2 * lightness - 1)) * saturation
        let x = chroma * (1 - abs((hue * 6).truncatingRemainder(dividingBy: 2) - 1))
        let match = lightness - chroma / 2
        let components: (Double, Double, Double)
        switch hue {
        case ..<(1.0 / 6):
            components = (chroma, x, 0)
        case ..<(2.0 / 6):
            components = (x, chroma, 0)
        case ..<(3.0 / 6):
            components = (0, chroma, x)
        case ..<(4.0 / 6):
            components = (0, x, chroma)
        case ..<(5.0 / 6):
            components = (x, 0, chroma)
        default:
            components = (chroma, 0, x)
        }
        return IconPixel(
            red: components.0 + match,
            green: components.1 + match,
            blue: components.2 + match
        )
    }

    private static func borderMedian(
        pixels: [IconPixel],
        width: Int,
        height: Int
    ) -> IconPixel {
        let border = max(2, Int(Double(min(width, height)) * Parameters.borderFraction))
        var reds: [Double] = []
        var greens: [Double] = []
        var blues: [Double] = []
        for y in 0..<height {
            for x in 0..<width where x < border || y < border || x >= width - border || y >= height - border {
                let pixel = pixels[y * width + x]
                guard pixel.alpha > 0.5 else { continue }
                reds.append(pixel.red)
                greens.append(pixel.green)
                blues.append(pixel.blue)
            }
        }
        guard !reds.isEmpty else {
            return IconPixel(red: 0, green: 0, blue: 0)
        }
        return IconPixel(
            red: median(reds),
            green: median(greens),
            blue: median(blues)
        )
    }

    private static func median(_ values: [Double]) -> Double {
        let sorted = values.sorted()
        let middle = sorted.count / 2
        if sorted.count % 2 == 0 {
            return (sorted[middle - 1] + sorted[middle]) / 2
        }
        return sorted[middle]
    }

    private static func floodFromBorders(
        distances: [Double],
        alphas: [Double],
        width: Int,
        height: Int
    ) -> [Bool] {
        var flooded = [Bool](repeating: false, count: distances.count)
        var queue: [Int] = []
        queue.reserveCapacity(distances.count / 4)
        func enqueue(_ index: Int) {
            guard !flooded[index],
                  distances[index] < Parameters.floodDistance || alphas[index] < 0.5 else {
                return
            }
            flooded[index] = true
            queue.append(index)
        }
        for x in 0..<width {
            enqueue(x)
            enqueue((height - 1) * width + x)
        }
        for y in 0..<height {
            enqueue(y * width)
            enqueue(y * width + width - 1)
        }
        var head = 0
        while head < queue.count {
            let index = queue[head]
            head += 1
            let x = index % width
            let y = index / width
            if x > 0 { enqueue(index - 1) }
            if x < width - 1 { enqueue(index + 1) }
            if y > 0 { enqueue(index - width) }
            if y < height - 1 { enqueue(index + width) }
        }
        return flooded
    }
}

struct AppIconExportEntry: Equatable {
    let idiom: String
    let sizePoints: Double
    let scale: Int

    var pixelSize: Int {
        Int((sizePoints * Double(scale)).rounded())
    }

    var sizeLabel: String {
        if sizePoints == sizePoints.rounded() {
            return "\(Int(sizePoints))x\(Int(sizePoints))"
        }
        return "\(sizePoints)x\(sizePoints)"
    }

    var filename: String {
        scale == 1 ? "icon-\(sizeLabel).png" : "icon-\(sizeLabel)@\(scale)x.png"
    }
}

enum AppIconExportPlatform: String, CaseIterable {
    case macOS
    case iOS

    var displayName: String {
        rawValue
    }

    var entries: [AppIconExportEntry] {
        switch self {
        case .macOS:
            return [16.0, 32.0, 128.0, 256.0, 512.0].flatMap { size in
                [1, 2].map { scale in
                    AppIconExportEntry(idiom: "mac", sizePoints: size, scale: scale)
                }
            }
        case .iOS:
            let iphone: [(Double, Int)] = [(20, 2), (20, 3), (29, 2), (29, 3), (40, 2), (40, 3), (60, 2), (60, 3)]
            let ipad: [(Double, Int)] = [(20, 1), (20, 2), (29, 1), (29, 2), (40, 1), (40, 2), (76, 1), (76, 2), (83.5, 2)]
            return iphone.map { AppIconExportEntry(idiom: "iphone", sizePoints: $0.0, scale: $0.1) }
                + ipad.map { AppIconExportEntry(idiom: "ipad", sizePoints: $0.0, scale: $0.1) }
                + [AppIconExportEntry(idiom: "ios-marketing", sizePoints: 1024, scale: 1)]
        }
    }

    var includesAppearanceVariants: Bool {
        self == .iOS
    }

    var contentsJSON: String {
        var lines: [String] = []
        for entry in entries {
            lines.append(
                "    {\"filename\" : \"\(entry.filename)\", \"idiom\" : \"\(entry.idiom)\", \"scale\" : \"\(entry.scale)x\", \"size\" : \"\(entry.sizeLabel)\"}"
            )
            if includesAppearanceVariants {
                for appearance in ["dark", "tinted"] {
                    lines.append(
                        "    {\"appearances\" : [{\"appearance\" : \"luminosity\", \"value\" : \"\(appearance)\"}], \"filename\" : \"\(appearance)-\(entry.filename)\", \"idiom\" : \"\(entry.idiom)\", \"scale\" : \"\(entry.scale)x\", \"size\" : \"\(entry.sizeLabel)\"}"
                    )
                }
            }
        }
        let images = lines.joined(separator: ",\n")
        return "{\n  \"images\" : [\n\(images)\n  ],\n  \"info\" : {\"author\" : \"VibeUI\", \"version\" : 1}\n}\n"
    }
}

enum AppIconZipArchive {
    static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFF_FFFF
        for byte in data {
            crc ^= UInt32(byte)
            for _ in 0..<8 {
                crc = (crc & 1) == 1 ? (crc >> 1) ^ 0xEDB8_8320 : crc >> 1
            }
        }
        return crc ^ 0xFFFF_FFFF
    }

    static func data(entries: [(name: String, data: Data)]) -> Data {
        var archive = Data()
        var central = Data()
        for entry in entries {
            let nameBytes = [UInt8](entry.name.utf8)
            let crc = crc32(entry.data)
            let offset = UInt32(archive.count)
            archive.appendUInt32(0x0403_4B50)
            archive.appendUInt16(20)
            archive.appendUInt16(0x0800)
            archive.appendUInt16(0)
            archive.appendUInt16(0)
            archive.appendUInt16(0x21)
            archive.appendUInt32(crc)
            archive.appendUInt32(UInt32(entry.data.count))
            archive.appendUInt32(UInt32(entry.data.count))
            archive.appendUInt16(UInt16(nameBytes.count))
            archive.appendUInt16(0)
            archive.append(contentsOf: nameBytes)
            archive.append(entry.data)

            central.appendUInt32(0x0201_4B50)
            central.appendUInt16(20)
            central.appendUInt16(20)
            central.appendUInt16(0x0800)
            central.appendUInt16(0)
            central.appendUInt16(0)
            central.appendUInt16(0x21)
            central.appendUInt32(crc)
            central.appendUInt32(UInt32(entry.data.count))
            central.appendUInt32(UInt32(entry.data.count))
            central.appendUInt16(UInt16(nameBytes.count))
            central.appendUInt16(0)
            central.appendUInt16(0)
            central.appendUInt16(0)
            central.appendUInt16(0)
            central.appendUInt32(0)
            central.appendUInt32(offset)
            central.append(contentsOf: nameBytes)
        }
        let centralOffset = UInt32(archive.count)
        archive.append(central)
        archive.appendUInt32(0x0605_4B50)
        archive.appendUInt16(0)
        archive.appendUInt16(0)
        archive.appendUInt16(UInt16(entries.count))
        archive.appendUInt16(UInt16(entries.count))
        archive.appendUInt32(UInt32(central.count))
        archive.appendUInt32(centralOffset)
        archive.appendUInt16(0)
        return archive
    }
}

private extension Data {
    mutating func appendUInt16(_ value: UInt16) {
        append(UInt8(value & 0xFF))
        append(UInt8((value >> 8) & 0xFF))
    }

    mutating func appendUInt32(_ value: UInt32) {
        append(UInt8(value & 0xFF))
        append(UInt8((value >> 8) & 0xFF))
        append(UInt8((value >> 16) & 0xFF))
        append(UInt8((value >> 24) & 0xFF))
    }
}
