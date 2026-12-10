import Foundation

struct ColorMeasurements: Equatable {
    let hex: String
    let red: Int
    let green: Int
    let blue: Int
    let cyan: Double
    let magenta: Double
    let yellow: Double
    let key: Double
    let hue: Double
    let hslSaturation: Double
    let lightness: Double
    let hsvSaturation: Double
    let value: Double

    init(hex: String) {
        let normalizedHex = ColorHexConverter.normalize(hex)
        let rgb = ColorHexConverter.rgb(from: normalizedHex)
        let maximum = max(rgb.r, rgb.g, rgb.b)
        let minimum = min(rgb.r, rgb.g, rgb.b)
        let delta = maximum - minimum
        let key = 1 - maximum
        let lightness = (maximum + minimum) / 2

        self.hex = normalizedHex
        red = Int((rgb.r * 255).rounded())
        green = Int((rgb.g * 255).rounded())
        blue = Int((rgb.b * 255).rounded())
        self.key = key * 100
        if maximum == 0 {
            cyan = 0
            magenta = 0
            yellow = 0
        } else {
            let denominator = 1 - key
            cyan = ((1 - rgb.r - key) / denominator) * 100
            magenta = ((1 - rgb.g - key) / denominator) * 100
            yellow = ((1 - rgb.b - key) / denominator) * 100
        }

        if delta == 0 {
            hue = 0
            hslSaturation = 0
            hsvSaturation = 0
        } else {
            let rawHue: Double
            if maximum == rgb.r {
                rawHue = 60 * (((rgb.g - rgb.b) / delta).truncatingRemainder(dividingBy: 6))
            } else if maximum == rgb.g {
                rawHue = 60 * ((rgb.b - rgb.r) / delta + 2)
            } else {
                rawHue = 60 * ((rgb.r - rgb.g) / delta + 4)
            }
            hue = rawHue < 0 ? rawHue + 360 : rawHue
            hslSaturation = delta / (1 - abs(2 * lightness - 1)) * 100
            hsvSaturation = maximum == 0 ? 0 : delta / maximum * 100
        }

        self.lightness = lightness * 100
        value = maximum * 100
    }
}

enum MeasuredColorPaletteGenerator {
    static func makePreset(from hex: String) -> StudioPalettePreset {
        let normalizedHex = ColorHexConverter.normalize(hex)
        let rgb = ColorHexConverter.rgb(from: normalizedHex)
        let hsl = hslComponents(red: rgb.r, green: rgb.g, blue: rgb.b)
        let neutralSaturation = min(hsl.saturation * 0.12, 0.08)

        let lightColors: [ColorToken.TokenRole: String] = [
            .background: makeHex(hue: hsl.hue, saturation: neutralSaturation, lightness: 0.975),
            .surface: makeHex(hue: hsl.hue, saturation: neutralSaturation, lightness: 0.945),
            .card: makeHex(hue: hsl.hue, saturation: neutralSaturation, lightness: 0.96),
            .primary: normalizedHex,
            .secondary: makeHex(hue: hsl.hue + 32, saturation: max(hsl.saturation, 0.38), lightness: 0.57),
            .accent: makeHex(hue: hsl.hue + 180, saturation: max(hsl.saturation, 0.48), lightness: 0.43),
            .accent2: makeHex(hue: hsl.hue + 212, saturation: max(hsl.saturation, 0.46), lightness: 0.52),
            .textPrimary: makeHex(hue: hsl.hue, saturation: neutralSaturation, lightness: 0.16),
            .textSecondary: makeHex(hue: hsl.hue, saturation: neutralSaturation, lightness: 0.38),
            .border: makeHex(hue: hsl.hue, saturation: neutralSaturation, lightness: 0.84),
            .success: "#16834A",
            .warning: "#A65F08",
            .error: "#B4233C",
            .info: "#075D9A",
            .muted: makeHex(hue: hsl.hue, saturation: neutralSaturation, lightness: 0.55),
            .elevatedSurface: makeHex(hue: hsl.hue, saturation: neutralSaturation, lightness: 0.99),
            .overlay: makeHex(hue: hsl.hue, saturation: neutralSaturation, lightness: 0.20)
        ]

        var colors: [ColorToken.TokenRole: (light: String, dark: String)] = [:]
        for role in ColorToken.TokenRole.allCases {
            guard let lightHex = lightColors[role] else { continue }
            colors[role] = (
                light: lightHex,
                dark: OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: lightHex, role: role)
            )
        }

        return StudioPalettePreset(
            name: "Captured \(normalizedHex)",
            description: "Palette generated from a measured color",
            colors: colors
        )
    }

    private static func hslComponents(red: Double, green: Double, blue: Double) -> (hue: Double, saturation: Double, lightness: Double) {
        let maximum = max(red, green, blue)
        let minimum = min(red, green, blue)
        let delta = maximum - minimum
        let lightness = (maximum + minimum) / 2
        guard delta > 0 else { return (0, 0, lightness) }

        let hue: Double
        if maximum == red {
            hue = 60 * (((green - blue) / delta).truncatingRemainder(dividingBy: 6))
        } else if maximum == green {
            hue = 60 * ((blue - red) / delta + 2)
        } else {
            hue = 60 * ((red - green) / delta + 4)
        }

        return (
            hue < 0 ? hue + 360 : hue,
            delta / (1 - abs(2 * lightness - 1)),
            lightness
        )
    }

    private static func makeHex(hue: Double, saturation: Double, lightness: Double) -> String {
        let normalizedHue = ((hue.truncatingRemainder(dividingBy: 360)) + 360).truncatingRemainder(dividingBy: 360)
        let chroma = (1 - abs(2 * lightness - 1)) * saturation
        let hueSection = normalizedHue / 60
        let secondary = chroma * (1 - abs(hueSection.truncatingRemainder(dividingBy: 2) - 1))
        let components: (Double, Double, Double)

        switch hueSection {
        case 0..<1: components = (chroma, secondary, 0)
        case 1..<2: components = (secondary, chroma, 0)
        case 2..<3: components = (0, chroma, secondary)
        case 3..<4: components = (0, secondary, chroma)
        case 4..<5: components = (secondary, 0, chroma)
        default: components = (chroma, 0, secondary)
        }

        let offset = lightness - chroma / 2
        return ColorHexConverter.hex(
            r: components.0 + offset,
            g: components.1 + offset,
            b: components.2 + offset
        )
    }
}
