import SwiftUI

struct ColorToken: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var lightHex: String
    var darkHex: String
    var role: TokenRole

    enum TokenRole: String, CaseIterable, Codable, Identifiable {
        case primary = "Primary"
        case secondary = "Secondary"
        case accent = "Accent"
        case accent2 = "Accent 2"
        case background = "Background"
        case surface = "Surface"
        case elevatedSurface = "Elevated Surface"
        case card = "Card"
        case overlay = "Overlay"
        case textPrimary = "Text Primary"
        case textSecondary = "Text Secondary"
        case muted = "Muted"
        case border = "Border"
        case success = "Success"
        case warning = "Warning"
        case error = "Error"
        case info = "Info"

        var id: String { rawValue }

        var category: TokenCategory {
            switch self {
            case .primary, .secondary, .accent, .accent2:
                return .brand
            case .background, .surface, .elevatedSurface, .card, .overlay:
                return .surface
            case .textPrimary, .textSecondary, .border, .muted:
                return .typography
            case .success, .warning, .error, .info:
                return .semantic
            }
        }

        func localizedName(_ language: AppLanguage) -> String {
            L10n.string(localizationKey, language: language)
        }

        private var localizationKey: String {
            switch self {
            case .primary: return "role.primary"
            case .secondary: return "role.secondary"
            case .accent: return "role.accent"
            case .accent2: return "role.accent2"
            case .background: return "role.background"
            case .surface: return "role.surface"
            case .elevatedSurface: return "role.elevatedSurface"
            case .card: return "role.card"
            case .overlay: return "role.overlay"
            case .textPrimary: return "role.textPrimary"
            case .textSecondary: return "role.textSecondary"
            case .muted: return "role.muted"
            case .border: return "role.border"
            case .success: return "role.success"
            case .warning: return "role.warning"
            case .error: return "role.error"
            case .info: return "role.info"
            }
        }

        var isSurfaceRole: Bool {
            switch self {
            case .background, .surface, .elevatedSurface, .card, .overlay:
                return true
            default:
                return false
            }
        }
    }

    init(
        id: UUID = UUID(),
        name: String,
        lightHex: String,
        darkHex: String? = nil,
        role: TokenRole
    ) {
        self.id = id
        self.name = name
        let normalizedLight = ColorHexConverter.normalize(lightHex)
        self.lightHex = normalizedLight
        if let dark = darkHex {
            self.darkHex = ColorHexConverter.normalize(dark)
        } else {
            self.darkHex = OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: normalizedLight, role: role)
        }
        self.role = role
    }

    var hex: String {
        get { darkHex }
        set { darkHex = ColorHexConverter.normalize(newValue) }
    }

    func hex(forDarkMode isDark: Bool) -> String {
        isDark ? darkHex : lightHex
    }

    func color(forDarkMode isDark: Bool) -> Color {
        ColorHexConverter.color(from: hex(forDarkMode: isDark))
    }

    var lightColor: Color { ColorHexConverter.color(from: lightHex) }
    var darkColor: Color { ColorHexConverter.color(from: darkHex) }
    var color: Color { darkColor }

    var lightOklch: OKLCHColor { OKLCHConverter.oklch(from: lightHex) }
    var darkOklch: OKLCHColor { OKLCHConverter.oklch(from: darkHex) }

    var rgb: (r: Double, g: Double, b: Double) {
        ColorHexConverter.rgb(from: darkHex)
    }

    var lightRgb: (r: Double, g: Double, b: Double) {
        ColorHexConverter.rgb(from: lightHex)
    }

    var lab: (l: Double, a: Double, b: Double) {
        let c = rgb
        return CIELABConverter.rgbToLab(r: c.r, g: c.g, b: c.b)
    }
}

enum TokenCategory: String, CaseIterable, Identifiable {
    case brand
    case surface
    case typography
    case semantic

    var id: String { rawValue }

    func localizedTitle(_ language: AppLanguage) -> String {
        L10n.string("role.category.\(rawValue)", language: language)
    }
}

enum TokenCategoryFilter: String, CaseIterable, Identifiable {
    case all
    case brand
    case surface
    case typography
    case semantic

    var id: String { rawValue }

    var category: TokenCategory? {
        TokenCategory(rawValue: rawValue)
    }

    func localizedTitle(_ language: AppLanguage) -> String {
        if let category {
            return category.localizedTitle(language)
        }
        return L10n.string("palette.cat.all", language: language)
    }

    func matches(_ role: ColorToken.TokenRole) -> Bool {
        guard let category else { return true }
        return role.category == category
    }
}

struct PaletteProject: Identifiable, Hashable, Codable {
    let id: UUID
    var title: String
    var tokens: [ColorToken]
    var useSolidBackground: Bool
    var customBackgroundHex: String
    var revision: Int

    init(
        id: UUID = UUID(),
        title: String,
        tokens: [ColorToken],
        useSolidBackground: Bool = false,
        customBackgroundHex: String = "#0F1117",
        revision: Int = 1
    ) {
        self.id = id
        self.title = title
        self.tokens = tokens
        self.useSolidBackground = useSolidBackground
        self.customBackgroundHex = customBackgroundHex
        self.revision = revision
    }

    var stateSignature: String {
        let tokenDigest = tokens.map { "\($0.id.uuidString):\($0.role.rawValue):\($0.lightHex):\($0.darkHex)" }.joined(separator: "|")
        return "\(id.uuidString)-\(revision)-\(useSolidBackground)-\(customBackgroundHex)-\(tokenDigest)"
    }

    static var defaultStudioPalette: PaletteProject {
        PaletteProject(
            title: "Aurora Studio",
            tokens: [
                ColorToken(name: "Background", lightHex: "#F6F6F4", darkHex: "#0E1013", role: .background),
                ColorToken(name: "Surface", lightHex: "#FFFFFF", darkHex: "#16181D", role: .surface),
                ColorToken(name: "Card", lightHex: "#FFFFFF", darkHex: "#1D2026", role: .card),
                ColorToken(name: "Primária", lightHex: "#D9480F", darkHex: "#FF6B3D", role: .primary),
                ColorToken(name: "Secundária", lightHex: "#0B7285", darkHex: "#2DD4BF", role: .secondary),
                ColorToken(name: "Acento", lightHex: "#B97A06", darkHex: "#FFB224", role: .accent),
                ColorToken(name: "Acento 2", lightHex: "#1971C2", darkHex: "#4DABF7", role: .accent2),
                ColorToken(name: "Texto Primário", lightHex: "#16181D", darkHex: "#F4F5F7", role: .textPrimary),
                ColorToken(name: "Texto Secundário", lightHex: "#5C6470", darkHex: "#9BA3AF", role: .textSecondary),
                ColorToken(name: "Borda", lightHex: "#DFE2E6", darkHex: "#2A2E36", role: .border),
                ColorToken(name: "Sucesso", lightHex: "#1E9E50", darkHex: "#3ED97E", role: .success),
                ColorToken(name: "Aviso", lightHex: "#B45309", darkHex: "#FBBF24", role: .warning),
                ColorToken(name: "Erro", lightHex: "#DC2626", darkHex: "#F87171", role: .error),
                ColorToken(name: "Info", lightHex: "#0284C7", darkHex: "#38BDF8", role: .info),
                ColorToken(name: "Muted", lightHex: "#868E9B", darkHex: "#6B7280", role: .muted)
            ]
        )
    }
}


struct ExtractedImageColor: Identifiable, Hashable {
    let number: Int
    let hex: String

    var id: Int { number }
}
