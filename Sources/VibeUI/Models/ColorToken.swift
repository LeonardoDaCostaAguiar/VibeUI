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
        case background = "Background"
        case surface = "Surface"
        case textPrimary = "Text Primary"

        var id: String { rawValue }

        var category: TokenCategory {
            switch self {
            case .primary, .secondary, .accent:
                return .brand
            case .background, .surface:
                return .surface
            case .textPrimary:
                return .typography
            }
        }

        var canonicalName: String {
            switch self {
            case .primary: return "brandPrimary"
            case .secondary: return "brandSecondary"
            case .accent: return "brandAccent"
            case .background: return "canvasBackground"
            case .surface: return "baseSurface"
            case .textPrimary: return "textPrimary"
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
            case .background: return "role.background"
            case .surface: return "role.surface"
            case .textPrimary: return "role.textPrimary"
            }
        }

        static func migrated(fromLegacyRawValue rawValue: String) -> TokenRole? {
            switch rawValue {
            case "Primary": return .primary
            case "Secondary": return .secondary
            case "Accent", "Accent 2": return .accent
            case "Background", "Overlay": return .background
            case "Surface", "Elevated Surface", "Card", "Border": return .surface
            case "Text Primary", "Text Secondary", "Muted": return .textPrimary
            case "Success", "Warning", "Error", "Info": return .accent
            default: return nil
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

    @available(*, deprecated, message: "Use darkHex, or hex(forDarkMode:) to make the variant explicit.")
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

    func localizedDisplayName(_ language: AppLanguage) -> String {
        let builtInNames: Set<String> = [
            "brandPrimary", "brandSecondary", "brandAccent",
            "canvasBackground", "baseSurface", "textPrimary"
        ]
        if builtInNames.contains(name) || name.hasPrefix("token_") {
            return role.localizedName(language)
        }
        return name
    }

    var lightColor: Color { ColorHexConverter.color(from: lightHex) }
    var darkColor: Color { ColorHexConverter.color(from: darkHex) }

    @available(*, deprecated, message: "Use darkColor, or color(forDarkMode:) to make the variant explicit.")
    var color: Color { darkColor }

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case lightHex
        case darkHex
        case role
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        lightHex = ColorHexConverter.normalize(try container.decode(String.self, forKey: .lightHex))
        darkHex = ColorHexConverter.normalize(try container.decode(String.self, forKey: .darkHex))
        let rawRole = try container.decode(String.self, forKey: .role)
        guard let decodedRole = TokenRole.migrated(fromLegacyRawValue: rawRole) else {
            throw DecodingError.dataCorruptedError(
                forKey: .role,
                in: container,
                debugDescription: "Unknown token role: \(rawRole)"
            )
        }
        role = decodedRole
    }

    var lightOklch: OKLCHColor { OKLCHConverter.oklch(from: lightHex) }
    var darkOklch: OKLCHColor { OKLCHConverter.oklch(from: darkHex) }

    var darkRgb: (r: Double, g: Double, b: Double) {
        ColorHexConverter.rgb(from: darkHex)
    }

    @available(*, deprecated, message: "Use darkRgb to make the variant explicit.")
    var rgb: (r: Double, g: Double, b: Double) {
        darkRgb
    }

    var lightRgb: (r: Double, g: Double, b: Double) {
        ColorHexConverter.rgb(from: lightHex)
    }

    var darkLab: (l: Double, a: Double, b: Double) {
        let c = darkRgb
        return CIELABConverter.rgbToLab(r: c.r, g: c.g, b: c.b)
    }
}

enum TokenCategory: String, CaseIterable, Identifiable {
    case brand
    case surface
    case typography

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
    var solidBackgroundExplicitlyChosen: Bool
    var customBackgroundHex: String
    var revision: Int

    init(
        id: UUID = UUID(),
        title: String,
        tokens: [ColorToken],
        useSolidBackground: Bool = false,
        solidBackgroundExplicitlyChosen: Bool = false,
        customBackgroundHex: String = "#0F1117",
        revision: Int = 1
    ) {
        self.id = id
        self.title = title
        self.tokens = Self.normalizedTokens(tokens)
        self.solidBackgroundExplicitlyChosen = solidBackgroundExplicitlyChosen
        self.useSolidBackground = solidBackgroundExplicitlyChosen && useSolidBackground
        self.customBackgroundHex = ColorHexConverter.normalize(customBackgroundHex)
        self.revision = revision
    }

    static func normalizedTokens(_ tokens: [ColorToken]) -> [ColorToken] {
        let legacyBuiltInNames: Set<String> = [
            "elevatedSurface", "cardSurface", "scrimOverlay",
            "textSecondary", "hairlineBorder", "semanticSuccess",
            "semanticWarning", "semanticError", "semanticInfo"
        ]
        var byRole: [ColorToken.TokenRole: ColorToken] = [:]
        for token in tokens where byRole[token.role] == nil {
            var kept = token
            if legacyBuiltInNames.contains(kept.name) {
                kept.name = kept.role.canonicalName
            }
            byRole[token.role] = kept
        }
        return ColorToken.TokenRole.allCases.map { role in
            if let token = byRole[role] {
                return token
            }
            return defaultToken(for: role)
        }
    }

    private static func defaultToken(for role: ColorToken.TokenRole) -> ColorToken {
        switch role {
        case .primary:
            return ColorToken(name: "brandPrimary", lightHex: "#1D4ED8", darkHex: "#7FB0FF", role: .primary)
        case .secondary:
            return ColorToken(name: "brandSecondary", lightHex: "#0E7490", darkHex: "#38BDF8", role: .secondary)
        case .accent:
            return ColorToken(name: "brandAccent", lightHex: "#9A3412", darkHex: "#FBBF24", role: .accent)
        case .background:
            return ColorToken(name: "canvasBackground", lightHex: "#EDF1F7", darkHex: "#0B1220", role: .background)
        case .surface:
            return ColorToken(name: "baseSurface", lightHex: "#F7F9FC", darkHex: "#131C2E", role: .surface)
        case .textPrimary:
            return ColorToken(name: "textPrimary", lightHex: "#101828", darkHex: "#EEF2F7", role: .textPrimary)
        }
    }

    var stateSignature: String {
        let tokenDigest = tokens.map { "\($0.id.uuidString):\($0.name):\($0.role.rawValue):\($0.lightHex):\($0.darkHex)" }.joined(separator: "|")
        return "\(id.uuidString)-\(revision)-\(useSolidBackground)-\(solidBackgroundExplicitlyChosen)-\(customBackgroundHex)-\(tokenDigest)"
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case tokens
        case useSolidBackground
        case solidBackgroundExplicitlyChosen
        case customBackgroundHex
        case revision
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        tokens = Self.normalizedTokens(try container.decode([ColorToken].self, forKey: .tokens))
        solidBackgroundExplicitlyChosen = try container.decodeIfPresent(Bool.self, forKey: .solidBackgroundExplicitlyChosen) ?? false
        let storedSolidBackground = try container.decodeIfPresent(Bool.self, forKey: .useSolidBackground) ?? false
        useSolidBackground = solidBackgroundExplicitlyChosen && storedSolidBackground
        customBackgroundHex = ColorHexConverter.normalize(
            try container.decodeIfPresent(String.self, forKey: .customBackgroundHex) ?? "#0F1117"
        )
        revision = try container.decodeIfPresent(Int.self, forKey: .revision) ?? 1
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(Self.normalizedTokens(tokens), forKey: .tokens)
        try container.encode(useSolidBackground, forKey: .useSolidBackground)
        try container.encode(solidBackgroundExplicitlyChosen, forKey: .solidBackgroundExplicitlyChosen)
        try container.encode(customBackgroundHex, forKey: .customBackgroundHex)
        try container.encode(revision, forKey: .revision)
    }

    static var defaultStudioPalette: PaletteProject {
        PaletteProject(
            title: "OKLCH Adaptive Design System",
            tokens: ColorToken.TokenRole.allCases.map { defaultToken(for: $0) }
        )
    }
}
