import SwiftUI

struct AppColorPalette {
    let background: Color
    let surface: Color
    let textPrimary: Color
    let primary: Color
    let accentWarm: Color
    let accentCool: Color
}

func generateAppPalette(
    baseHue: Double,
    saturation: Double = 0.75,
    brightness: Double = 0.85,
    isDarkMode: Bool = false
) -> AppColorPalette {
    let saturation = max(0.0, min(1.0, saturation))
    let brightness = max(0.0, min(1.0, brightness))

    func normalizeHue(_ degrees: Double) -> Double {
        let mod = degrees.truncatingRemainder(dividingBy: 360)
        return (mod < 0 ? mod + 360 : mod) / 360.0
    }

    let primary = Color(
        hue: normalizeHue(baseHue),
        saturation: saturation,
        brightness: brightness
    )

    let accentWarm = Color(
        hue: normalizeHue(baseHue + 150),
        saturation: min(saturation * 1.1, 0.90),
        brightness: min(brightness * 1.05, 0.95)
    )

    let accentCool = Color(
        hue: normalizeHue(baseHue + 210),
        saturation: min(saturation * 0.95, 0.85),
        brightness: brightness
    )

    let neutralHue = normalizeHue(baseHue)

    let background: Color
    let surface: Color
    let textPrimary: Color

    if isDarkMode {
        background = Color(hue: neutralHue, saturation: 0.08, brightness: 0.10)
        surface = Color(hue: neutralHue, saturation: 0.10, brightness: 0.16)
        textPrimary = Color(hue: neutralHue, saturation: 0.02, brightness: 0.96)
    } else {
        background = Color(hue: neutralHue, saturation: 0.03, brightness: 0.98)
        surface = Color(hue: neutralHue, saturation: 0.05, brightness: 1.0)
        textPrimary = Color(hue: neutralHue, saturation: 0.15, brightness: 0.12)
    }

    return AppColorPalette(
        background: background,
        surface: surface,
        textPrimary: textPrimary,
        primary: primary,
        accentWarm: accentWarm,
        accentCool: accentCool
    )
}
