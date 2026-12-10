import SwiftUI
import Foundation

enum ColorHexConverter {
    static let fallbackHex = "#2563EB"

    static func normalize(_ hex: String) -> String {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted).uppercased()
        let hexChars = CharacterSet(charactersIn: "0123456789ABCDEF")
        guard !cleaned.isEmpty, cleaned.unicodeScalars.allSatisfy({ hexChars.contains($0) }) else {
            return fallbackHex
        }
        switch cleaned.count {
        case 6:
            return "#\(cleaned)"
        case 8:
            return "#\(cleaned.prefix(6))"
        case 3, 4:
            let rgb = cleaned.prefix(3)
            let expanded = rgb.map { "\($0)\($0)" }.joined()
            return "#\(expanded)"
        default:
            return fallbackHex
        }
    }

    static func rgb(from hex: String) -> (r: Double, g: Double, b: Double) {
        let cleaned = normalize(hex).dropFirst()
        guard let int = UInt32(cleaned, radix: 16) else {
            let fallback = rgb(from: fallbackHex)
            return fallback
        }
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        return (r, g, b)
    }

    static func hex(r: Double, g: Double, b: Double) -> String {
        guard r.isFinite, g.isFinite, b.isFinite else { return fallbackHex }
        let ri = Int(max(0, min(255, round(r * 255))))
        let gi = Int(max(0, min(255, round(g * 255))))
        let bi = Int(max(0, min(255, round(b * 255))))
        return String(format: "#%02X%02X%02X", ri, gi, bi)
    }

    static func color(from hex: String) -> Color {
        let c = rgb(from: hex)
        return Color(.sRGB, red: c.r, green: c.g, blue: c.b, opacity: 1.0)
    }
}

struct OKLCHColor: Hashable, Codable {
    var l: Double
    var c: Double
    var h: Double

    var formatted: String {
        String(format: "oklch(%.1f%% %.3f %.0f°)", l * 100.0, c, h)
    }
}

enum OKLCHConverter {
    static func srgbToLinear(_ v: Double) -> Double {
        v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
    }

    static func linearToSrgb(_ v: Double) -> Double {
        let clamped = max(0.0, min(1.0, v))
        return clamped <= 0.0031308 ? 12.92 * clamped : 1.055 * pow(clamped, 1.0 / 2.4) - 0.055
    }

    static func rgbToOklch(r: Double, g: Double, b: Double) -> OKLCHColor {
        let lr = srgbToLinear(r)
        let lg = srgbToLinear(g)
        let lb = srgbToLinear(b)

        let l = 0.4122214708 * lr + 0.5363325363 * lg + 0.0514459929 * lb
        let m = 0.2119034982 * lr + 0.6806995451 * lg + 0.1073969566 * lb
        let s = 0.0883024619 * lr + 0.2817188376 * lg + 0.6299787005 * lb

        let l_ = cbrt(max(0.0, l))
        let m_ = cbrt(max(0.0, m))
        let s_ = cbrt(max(0.0, s))

        let L = 0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_
        let a = 1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_
        let bVal = 0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_

        let C = hypot(a, bVal)
        var H = atan2(bVal, a) * 180.0 / .pi
        if H < 0 { H += 360.0 }
        if C < 0.0001 { H = 0.0 }

        return OKLCHColor(l: max(0.0, min(1.0, L)), c: max(0.0, C), h: H)
    }

    static func oklchToRgb(_ oklch: OKLCHColor) -> (r: Double, g: Double, b: Double) {
        let rad = oklch.h * .pi / 180.0
        let a = oklch.c * cos(rad)
        let b = oklch.c * sin(rad)

        let l_ = oklch.l + 0.3963377774 * a + 0.2158037573 * b
        let m_ = oklch.l - 0.1055613458 * a - 0.0638541728 * b
        let s_ = oklch.l - 0.0894841775 * a - 1.2914855480 * b

        let l = l_ * l_ * l_
        let m = m_ * m_ * m_
        let s = s_ * s_ * s_

        let lr = +4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
        let lg = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
        let lb = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s

        return (linearToSrgb(lr), linearToSrgb(lg), linearToSrgb(lb))
    }

    static func hex(from oklch: OKLCHColor) -> String {
        let rgb = oklchToRgb(oklch)
        return ColorHexConverter.hex(r: rgb.r, g: rgb.g, b: rgb.b)
    }

    static func oklch(from hex: String) -> OKLCHColor {
        let c = ColorHexConverter.rgb(from: hex)
        return rgbToOklch(r: c.r, g: c.g, b: c.b)
    }
}

enum OKLCHThemeSynthesizer {
    static func synthesizeDarkHex(fromLightHex lightHex: String, role: ColorToken.TokenRole) -> String {
        let base = OKLCHConverter.oklch(from: lightHex)
        var targetL = base.l
        var targetC = base.c

        switch role {
        case .background:
            targetL = max(0.11, min(0.16, 0.13 + (base.l - 0.95) * 0.12))
            targetC = min(base.c * 0.85, 0.028)
        case .surface:
            targetL = max(0.16, min(0.22, 0.18 + (base.l - 0.92) * 0.12))
            targetC = min(base.c * 0.90, 0.036)
        case .elevatedSurface:
            targetL = max(0.21, min(0.27, 0.23 + (base.l - 0.88) * 0.12))
            targetC = min(base.c * 0.92, 0.042)
        case .card:
            targetL = max(0.19, min(0.25, 0.21 + (base.l - 0.90) * 0.12))
            targetC = min(base.c * 0.90, 0.038)
        case .overlay:
            targetL = 0.10
            targetC = min(base.c * 0.70, 0.020)
        case .primary, .secondary, .accent, .accent2:
            if base.l < 0.62 {
                targetL = min(0.76, max(0.64, base.l + 0.16))
            } else {
                targetL = min(0.78, base.l + 0.05)
            }
            targetC = min(0.24, base.c * 0.92)
        case .textPrimary:
            targetL = base.l < 0.5 ? 0.95 : max(0.92, base.l)
            targetC = min(base.c * 0.5, 0.015)
        case .textSecondary, .muted:
            targetL = base.l < 0.6 ? 0.74 : max(0.70, base.l)
            targetC = min(base.c * 0.65, 0.025)
        case .border:
            targetL = base.l > 0.6 ? 0.34 : max(0.30, base.l + 0.08)
            targetC = min(base.c * 0.8, 0.030)
        case .success, .warning, .error, .info:
            targetL = min(0.76, max(0.66, base.l + 0.12))
            targetC = min(0.21, base.c * 0.90)
        }

        return OKLCHConverter.hex(from: OKLCHColor(l: targetL, c: targetC, h: base.h))
    }

    static func synthesizeLightHex(fromDarkHex darkHex: String, role: ColorToken.TokenRole) -> String {
        let base = OKLCHConverter.oklch(from: darkHex)
        var targetL = base.l
        var targetC = base.c

        switch role {
        case .background:
            targetL = 0.975
            targetC = min(base.c * 0.45, 0.014)
        case .surface:
            targetL = 0.945
            targetC = min(base.c * 0.55, 0.018)
        case .elevatedSurface:
            targetL = 0.990
            targetC = min(base.c * 0.40, 0.012)
        case .card:
            targetL = 0.960
            targetC = min(base.c * 0.50, 0.016)
        case .overlay:
            targetL = 0.22
            targetC = min(base.c * 0.50, 0.018)
        case .primary, .secondary, .accent, .accent2:
            if base.l > 0.62 {
                targetL = max(0.46, min(0.56, base.l - 0.15))
            } else {
                targetL = max(0.45, base.l)
            }
            targetC = min(0.26, base.c * 1.06)
        case .textPrimary:
            targetL = 0.18
            targetC = min(base.c * 0.6, 0.020)
        case .textSecondary, .muted:
            targetL = 0.44
            targetC = min(base.c * 0.7, 0.028)
        case .border:
            targetL = 0.84
            targetC = min(base.c * 0.6, 0.022)
        case .success, .warning, .error, .info:
            targetL = max(0.48, min(0.58, base.l - 0.12))
            targetC = min(0.22, base.c * 1.04)
        }

        return OKLCHConverter.hex(from: OKLCHColor(l: targetL, c: targetC, h: base.h))
    }

    static func enforceWCAGContrast(
        foregroundHex: String,
        againstBackgroundHex bgHex: String,
        minimumRatio: Double = 4.5,
        preferLighter: Bool
    ) -> String {
        let original = OKLCHConverter.oklch(from: foregroundHex)
        if WCAGAuditor.contrastRatio(hex1: foregroundHex, hex2: bgHex) >= minimumRatio {
            return foregroundHex
        }

        var bestHex = foregroundHex
        var bestRatio = WCAGAuditor.contrastRatio(hex1: foregroundHex, hex2: bgHex)

        for lighterFirst in [preferLighter, !preferLighter] {
            var current = original
            for _ in 0..<32 {
                if lighterFirst {
                    current.l = min(0.99, current.l + 0.03)
                } else {
                    current.l = max(0.08, current.l - 0.03)
                }
                current.c = max(0.0, current.c * 0.97)

                let candidate = OKLCHConverter.hex(from: current)
                let ratio = WCAGAuditor.contrastRatio(hex1: candidate, hex2: bgHex)
                if ratio > bestRatio {
                    bestRatio = ratio
                    bestHex = candidate
                }
                if ratio >= minimumRatio {
                    return candidate
                }
                if current.l >= 0.99 || current.l <= 0.08 {
                    break
                }
            }
        }

        return bestHex
    }
}

enum CIELABConverter {
    static func rgbToLab(r: Double, g: Double, b: Double) -> (l: Double, a: Double, b: Double) {
        func pivot(_ n: Double) -> Double {
            n > 0.04045 ? pow((n + 0.055) / 1.055, 2.4) : n / 12.92
        }
        let rl = pivot(r) * 100.0
        let gl = pivot(g) * 100.0
        let bl = pivot(b) * 100.0

        let x = rl * 0.4124564 + gl * 0.3575761 + bl * 0.1804375
        let y = rl * 0.2126729 + gl * 0.7151522 + bl * 0.0721750
        let z = rl * 0.0193339 + gl * 0.1191920 + bl * 0.9503041

        func labPivot(_ t: Double) -> Double {
            t > 0.008856 ? pow(t, 1.0 / 3.0) : (7.787 * t) + (16.0 / 116.0)
        }

        let fx = labPivot(x / 95.047)
        let fy = labPivot(y / 100.000)
        let fz = labPivot(z / 108.883)

        let l = (116.0 * fy) - 16.0
        let a = 500.0 * (fx - fy)
        let bVal = 200.0 * (fy - fz)
        return (l, a, bVal)
    }

    static func labToRgb(l: Double, a: Double, b: Double) -> (r: Double, g: Double, b: Double) {
        let fy = (l + 16.0) / 116.0
        let fx = a / 500.0 + fy
        let fz = fy - b / 200.0

        func invPivot(_ t: Double) -> Double {
            let t3 = pow(t, 3.0)
            return t3 > 0.008856 ? t3 : (t - 16.0 / 116.0) / 7.787
        }

        let x = 95.047 * invPivot(fx) / 100.0
        let y = 100.000 * invPivot(fy) / 100.0
        let z = 108.883 * invPivot(fz) / 100.0

        var r = x *  3.2404542 + y * -1.5371385 + z * -0.4985314
        var g = x * -0.9692660 + y *  1.8760108 + z *  0.0415560
        var bl = x *  0.0556434 + y * -0.2040259 + z *  1.0572252

        func gamma(_ u: Double) -> Double {
            let clamped = max(0.0, min(1.0, u))
            return clamped > 0.0031308 ? 1.055 * pow(clamped, 1.0 / 2.4) - 0.055 : 12.92 * clamped
        }

        r = gamma(r)
        g = gamma(g)
        bl = gamma(bl)
        return (r, g, bl)
    }

    static func deltaE(_ c1: (l: Double, a: Double, b: Double), _ c2: (l: Double, a: Double, b: Double)) -> Double {
        let dl = c1.l - c2.l
        let da = c1.a - c2.a
        let db = c1.b - c2.b
        return sqrt(dl * dl + da * da + db * db)
    }
}

enum WCAGAuditor {
    static func relativeLuminance(hex: String) -> Double {
        let rgb = ColorHexConverter.rgb(from: hex)
        func adjust(_ channel: Double) -> Double {
            channel <= 0.03928 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * adjust(rgb.r) + 0.7152 * adjust(rgb.g) + 0.0722 * adjust(rgb.b)
    }

    static func contrastRatio(hex1: String, hex2: String) -> Double {
        let l1 = relativeLuminance(hex: hex1)
        let l2 = relativeLuminance(hex: hex2)
        let lighter = max(l1, l2)
        let darker = min(l1, l2)
        return (lighter + 0.05) / (darker + 0.05)
    }
}
