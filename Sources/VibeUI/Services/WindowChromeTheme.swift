import SwiftUI
import Foundation

struct WindowChromeTheme: Equatable, Hashable, Sendable {
    let isDark: Bool
    let backgroundHex: String
    let sidebarHex: String
    let surfaceHex: String
    let cardHex: String
    let elevatedHex: String
    let wellHex: String
    let textPrimaryHex: String
    let textSecondaryHex: String
    let borderHex: String
    let accentHex: String
    let secondaryAccentHex: String
    let onAccentHex: String
    let onSecondaryAccentHex: String
    let accentTextHex: String
    let successTextHex: String
    let warningTextHex: String
    let errorTextHex: String
    let codeBackgroundHex: String
    let codeTextHex: String
    let neumorphicHighlightHex: String
    let neumorphicShadowHex: String
    let selectedCardHex: String
    let brandIconHexes: [String]
    let brandIconForegroundHex: String

    var background: Color { ColorHexConverter.color(from: backgroundHex) }
    var sidebar: Color { ColorHexConverter.color(from: sidebarHex) }
    var surface: Color { ColorHexConverter.color(from: surfaceHex) }
    var card: Color { ColorHexConverter.color(from: cardHex) }
    var elevated: Color { ColorHexConverter.color(from: elevatedHex) }
    var well: Color { ColorHexConverter.color(from: wellHex) }
    var textPrimary: Color { ColorHexConverter.color(from: textPrimaryHex) }
    var textSecondary: Color { ColorHexConverter.color(from: textSecondaryHex) }
    var border: Color { ColorHexConverter.color(from: borderHex) }
    var accent: Color { ColorHexConverter.color(from: accentHex) }
    var secondaryAccent: Color { ColorHexConverter.color(from: secondaryAccentHex) }
    var onAccent: Color { ColorHexConverter.color(from: onAccentHex) }
    var onSecondaryAccent: Color { ColorHexConverter.color(from: onSecondaryAccentHex) }
    var accentText: Color { ColorHexConverter.color(from: accentTextHex) }
    var successText: Color { ColorHexConverter.color(from: successTextHex) }
    var warningText: Color { ColorHexConverter.color(from: warningTextHex) }
    var errorText: Color { ColorHexConverter.color(from: errorTextHex) }
    var codeBackground: Color { ColorHexConverter.color(from: codeBackgroundHex) }
    var codeText: Color { ColorHexConverter.color(from: codeTextHex) }
    var neumorphicHighlight: Color { ColorHexConverter.color(from: neumorphicHighlightHex) }
    var neumorphicShadow: Color { ColorHexConverter.color(from: neumorphicShadowHex) }
    var selectedCard: Color { ColorHexConverter.color(from: selectedCardHex) }
    var brandIconColors: [Color] { brandIconHexes.map { ColorHexConverter.color(from: $0) } }
    var brandIconForeground: Color { ColorHexConverter.color(from: brandIconForegroundHex) }

    var neumorphicHighlightOpacity: Double {
        isDark ? 0.55 : 0.70
    }

    var neumorphicInsetHighlightOpacity: Double {
        isDark ? 0.22 : 0.28
    }

    var neumorphicShadowOpacity: Double {
        isDark ? 0.80 : 0.58
    }

    private static func color(hex: String, opacity: Double) -> Color {
        let rgb = ColorHexConverter.rgb(from: hex)
        return Color(.sRGB, red: rgb.r, green: rgb.g, blue: rgb.b, opacity: opacity)
    }

    init(tokens: [ColorToken], isDark: Bool, solidBackgroundHex: String? = nil) {
        let solidHex = solidBackgroundHex.map { ColorHexConverter.normalize($0) }
        let effectiveIsDark = solidHex.map {
            Self.contrastRatio("#FFFFFF", $0) >= Self.contrastRatio("#000000", $0)
        } ?? isDark
        self.isDark = effectiveIsDark

        func hex(_ roles: [ColorToken.TokenRole]) -> String? {
            for role in roles {
                if let token = tokens.first(where: { $0.role == role }) {
                    return token.hex(forDarkMode: effectiveIsDark)
                }
            }
            return nil
        }

        let rawAccent = hex([.primary, .accent, .secondary]) ?? (effectiveIsDark ? "#0A84FF" : "#0066CC")
        let rawSecondaryAccent = hex([.secondary, .accent, .primary]) ?? rawAccent
        let rawTextPrimary = hex([.textPrimary]) ?? (effectiveIsDark ? "#F5F5F7" : "#1D1D1F")
        let paletteBackground = hex([.background, .surface]) ?? (effectiveIsDark ? "#101014" : "#F5F5F7")
        let ladder = Self.anchoredSurfaceLadder(
            backgroundHex: solidHex ?? paletteBackground,
            accentHex: rawAccent,
            isDark: effectiveIsDark
        )
        let textBackgrounds = [ladder.background, ladder.sidebar, ladder.surface, ladder.card, ladder.elevated, ladder.well]
        let accent = solidHex == nil ? rawAccent : Self.contrastAdjusted(rawAccent, against: textBackgrounds, minimumRatio: 3.0)
        let secondaryAccent = solidHex == nil ? rawSecondaryAccent : Self.contrastAdjusted(rawSecondaryAccent, against: textBackgrounds, minimumRatio: 3.0)
        let textPrimary = Self.contrastAdjusted(rawTextPrimary, against: textBackgrounds, minimumRatio: 4.5)
        let derivedTextSecondary = Self.blended(rawTextPrimary, toward: ladder.background, fraction: 0.38)
        let textSecondary = Self.contrastAdjusted(derivedTextSecondary, against: textBackgrounds, minimumRatio: 4.5)

        backgroundHex = ladder.background
        sidebarHex = ladder.sidebar
        surfaceHex = ladder.surface
        cardHex = ladder.card
        elevatedHex = ladder.elevated
        wellHex = ladder.well
        textPrimaryHex = textPrimary
        textSecondaryHex = textSecondary
        borderHex = ladder.border
        accentHex = accent
        secondaryAccentHex = secondaryAccent
        onAccentHex = Self.bestForegroundHex(on: accent)
        onSecondaryAccentHex = Self.bestForegroundHex(on: secondaryAccent)
        accentTextHex = Self.contrastAdjusted(accent, against: textBackgrounds, minimumRatio: 4.5)
        successTextHex = Self.contrastAdjusted(effectiveIsDark ? "#30D158" : "#248A3D", against: textBackgrounds, minimumRatio: 4.5)
        warningTextHex = Self.contrastAdjusted(effectiveIsDark ? "#FFD60A" : "#B25000", against: textBackgrounds, minimumRatio: 4.5)
        errorTextHex = Self.contrastAdjusted(effectiveIsDark ? "#FF453A" : "#D70015", against: textBackgrounds, minimumRatio: 4.5)
        codeBackgroundHex = "#000000"
        codeTextHex = "#F5F5F7"
        neumorphicHighlightHex = Self.neumorphicHighlightHex(elevatedHex: ladder.elevated, cardHex: ladder.card, isDark: effectiveIsDark)
        neumorphicShadowHex = Self.neumorphicShadowHex(wellHex: ladder.well, isDark: effectiveIsDark)
        selectedCardHex = Self.blended(ladder.card, toward: accent, fraction: 0.14)
        if let solidHex {
            brandIconHexes = [solidHex, solidHex]
            brandIconForegroundHex = Self.bestForegroundHex(on: solidHex)
        } else {
            brandIconHexes = [rawAccent, rawSecondaryAccent, hex([.accent, .secondary, .primary]) ?? rawAccent]
            brandIconForegroundHex = Self.bestForegroundHex(on: rawAccent)
        }
    }

    private static func neumorphicHighlightHex(elevatedHex: String, cardHex: String, isDark: Bool) -> String {
        let elevated = OKLCHConverter.oklch(from: elevatedHex)
        let card = OKLCHConverter.oklch(from: cardHex)
        let lightness = min(0.990, max(elevated.l + (isDark ? 0.055 : 0.045), card.l + 0.045))
        let chroma = min(0.030, max(elevated.c * 0.7, 0.009))
        return OKLCHConverter.hex(from: OKLCHColor(l: lightness, c: chroma, h: elevated.h))
    }

    private static func neumorphicShadowHex(wellHex: String, isDark: Bool) -> String {
        let well = OKLCHConverter.oklch(from: wellHex)
        let lightness = min(max(well.l - (isDark ? 0.10 : 0.21), isDark ? 0.055 : 0.030), max(well.l - 0.01, 0.01))
        let chroma = min(0.050, max(well.c * 1.25, 0.022))
        return OKLCHConverter.hex(from: OKLCHColor(l: lightness, c: chroma, h: well.h))
    }

    static var fallback: WindowChromeTheme {
        WindowChromeTheme(tokens: PaletteProject.defaultStudioPalette.tokens, isDark: false)
    }

    struct SurfaceLadder: Equatable, Sendable {
        let well: String
        let background: String
        let sidebar: String
        let surface: String
        let card: String
        let elevated: String
        let border: String
    }

    static func anchoredSurfaceLadder(backgroundHex: String, accentHex: String, isDark: Bool) -> SurfaceLadder {
        let base = OKLCHConverter.oklch(from: backgroundHex)
        let accent = OKLCHConverter.oklch(from: accentHex)
        let hue = base.c > 0.006 ? base.h : accent.h
        let chroma = min(0.10, max(base.c, 0.020))
        let backgroundLightness = min(0.985, max(0.14, base.l))
        let isNearPure = base.l > 0.985 || base.l < 0.14
        let background = isNearPure
            ? OKLCHConverter.hex(from: OKLCHColor(l: backgroundLightness, c: chroma, h: hue))
            : backgroundHex
        let descending = backgroundLightness > 0.93
        func step(_ offset: Double, chromaScale: Double) -> String {
            let lightness = min(0.990, max(0.020, backgroundLightness + offset))
            var stepChroma = chroma * chromaScale
            var hex = OKLCHConverter.hex(from: OKLCHColor(l: lightness, c: stepChroma, h: hue))
            var attempts = 0
            while abs(OKLCHConverter.oklch(from: hex).l - lightness) > 0.004 && attempts < 12 {
                stepChroma *= 0.78
                hex = OKLCHConverter.hex(from: OKLCHColor(l: lightness, c: stepChroma, h: hue))
                attempts += 1
            }
            return hex
        }
        let borderLightness = min(0.92, max(0.08, backgroundLightness + (isDark ? 0.19 : -0.16)))
        if descending {
            let factor = backgroundLightness > 0.96 ? 1.75 : 1.0
            return SurfaceLadder(
                well: step(-0.034 * factor, chromaScale: 1.10),
                background: background,
                sidebar: step(-0.005 * factor, chromaScale: 1.0),
                surface: step(-0.010 * factor, chromaScale: 0.95),
                card: step(-0.016 * factor, chromaScale: 0.90),
                elevated: step(-0.024 * factor, chromaScale: 0.85),
                border: OKLCHConverter.hex(from: OKLCHColor(l: borderLightness, c: min(0.018, max(0.008, chroma * 0.6)), h: hue))
            )
        }
        return SurfaceLadder(
            well: step(-0.016, chromaScale: 1.10),
            background: background,
            sidebar: step(0.007, chromaScale: 1.0),
            surface: step(0.012, chromaScale: 0.95),
            card: step(0.018, chromaScale: 0.90),
            elevated: step(0.027, chromaScale: 0.85),
            border: OKLCHConverter.hex(from: OKLCHColor(l: borderLightness, c: min(0.018, max(0.008, chroma * 0.6)), h: hue))
        )
    }

    static func contrastRatio(_ firstHex: String, _ secondHex: String) -> Double {
        let first = relativeLuminance(firstHex)
        let second = relativeLuminance(secondHex)
        let lighter = max(first, second)
        let darker = min(first, second)
        return (lighter + 0.05) / (darker + 0.05)
    }

    private static func relativeLuminance(_ hex: String) -> Double {
        let rgb = ColorHexConverter.rgb(from: hex)
        func linearized(_ component: Double) -> Double {
            component <= 0.04045 ? component / 12.92 : pow((component + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linearized(rgb.r) + 0.7152 * linearized(rgb.g) + 0.0722 * linearized(rgb.b)
    }

    private static func blended(_ hex: String, toward targetHex: String, fraction: Double) -> String {
        let source = ColorHexConverter.rgb(from: hex)
        let target = ColorHexConverter.rgb(from: targetHex)
        let clamped = min(1, max(0, fraction))
        return ColorHexConverter.hex(
            r: source.r + (target.r - source.r) * clamped,
            g: source.g + (target.g - source.g) * clamped,
            b: source.b + (target.b - source.b) * clamped
        )
    }

    private static func minimumRatio(_ hex: String, against backgrounds: [String]) -> Double {
        backgrounds.map { contrastRatio(hex, $0) }.min() ?? 21
    }

    private static func contrastAdjusted(_ hex: String, against backgrounds: [String], minimumRatio: Double) -> String {
        if Self.minimumRatio(hex, against: backgrounds) >= minimumRatio {
            return hex
        }
        let black = "#000000"
        let white = "#FFFFFF"
        let endpoint = Self.minimumRatio(black, against: backgrounds) >= Self.minimumRatio(white, against: backgrounds) ? black : white
        var step = 1
        while step <= 25 {
            let candidate = blended(hex, toward: endpoint, fraction: Double(step) / 25)
            if Self.minimumRatio(candidate, against: backgrounds) >= minimumRatio {
                return candidate
            }
            step += 1
        }
        return endpoint
    }

    private static func bestForegroundHex(on backgroundHex: String) -> String {
        contrastRatio("#000000", backgroundHex) >= contrastRatio("#FFFFFF", backgroundHex) ? "#000000" : "#FFFFFF"
    }
}
