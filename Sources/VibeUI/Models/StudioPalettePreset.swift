import Foundation

enum ClassicTokenRole: String, CaseIterable {
    case primary
    case secondary
    case accent
    case background
    case surface
    case textPrimary
}

struct ClassicPaletteAdjustment: Equatable {
    enum Reason: String {
        case contrastFloor
        case surfaceTint
        case surfaceSeparation
    }

    let paletteID: String
    let paletteName: String
    let role: ColorToken.TokenRole
    let isDark: Bool
    let originalHex: String?
    let mappedHex: String
    let reason: Reason
}

struct StudioPalettePreset: Identifiable {
    let id: String
    let name: String
    let descriptions: [AppLanguage: String]
    let colors: [ClassicTokenRole: (light: String, dark: String)]

    static let all: [StudioPalettePreset] = [
        StudioPalettePreset(
            id: "classica-aurora",
            name: "Aurora",
            descriptions: [.ptBR: "A paleta padrão do estúdio", .en: "The studio's default palette", .es: "La paleta predeterminada del estudio"],
            colors: [
                .background: ("#F6F6F4", "#0E1013"), .surface: ("#FFFFFF", "#16181D"), .primary: ("#D9480F", "#FF6B3D"), .secondary: ("#0B7285", "#2DD4BF"), .accent: ("#7C3AED", "#C4B5FD"),
                .textPrimary: ("#16181D", "#F4F5F7"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-oceano",
            name: "Oceano",
            descriptions: [.ptBR: "Azuis profundos e espuma", .en: "Deep blues and sea foam", .es: "Azules profundos y espuma"],
            colors: [
                .background: ("#E0F2FE", "#051826"), .surface: ("#FFFFFF", "#0B2438"), .primary: ("#1D4ED8", "#93C5FD"), .secondary: ("#0F766E", "#5EEAD4"), .accent: ("#B45309", "#FCD34D"),
                .textPrimary: ("#0A2540", "#EAF6FD"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-por-do-sol",
            name: "Pôr do Sol",
            descriptions: [.ptBR: "Laranja, coral e dourado", .en: "Orange, coral, and gold", .es: "Naranja, coral y dorado"],
            colors: [
                .background: ("#FFF3E4", "#1D0D12"), .surface: ("#FFFFFF", "#2A1218"), .primary: ("#DC2626", "#FCA5A5"), .secondary: ("#DB2777", "#F9A8D4"), .accent: ("#9333EA", "#D8B4FE"),
                .textPrimary: ("#2A1208", "#FFF4E8"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-floresta",
            name: "Floresta",
            descriptions: [.ptBR: "Verdes musgo e terra", .en: "Moss greens and earth", .es: "Verdes musgo y tierra"],
            colors: [
                .background: ("#F1F6EC", "#0B140C"), .surface: ("#FFFFFF", "#142114"), .primary: ("#14532D", "#4ADE80"), .secondary: ("#3F6212", "#A3E635"), .accent: ("#854D0E", "#FDE68A"),
                .textPrimary: ("#122B18", "#EFFAF0"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-terracota",
            name: "Terracota",
            descriptions: [.ptBR: "Argila, areia e oliva", .en: "Clay, sand, and olive", .es: "Arcilla, arena y oliva"],
            colors: [
                .background: ("#FAF1EC", "#1C100D"), .surface: ("#FFFFFF", "#291712"), .primary: ("#8A3324", "#E88A6A"), .secondary: ("#2F5D62", "#8FC1C9"), .accent: ("#7E2A3C", "#E8A0B0"),
                .textPrimary: ("#2E1A14", "#FAEFE9"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-menta",
            name: "Menta",
            descriptions: [.ptBR: "Fresco, leve e limpo", .en: "Fresh, light, and clean", .es: "Fresco, ligero y limpio"],
            colors: [
                .background: ("#ECFDF5", "#061712"), .surface: ("#FFFFFF", "#0D211A"), .primary: ("#059669", "#6EE7B7"), .secondary: ("#0284C7", "#7DD3FC"), .accent: ("#4D7C0F", "#BEF264"),
                .textPrimary: ("#06392B", "#E6FFF5"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-cereja",
            name: "Cereja",
            descriptions: [.ptBR: "Vermelho vivo e rosé", .en: "Vivid red and rosé", .es: "Rojo vivo y rosado"],
            colors: [
                .background: ("#FFF1F3", "#1A070D"), .surface: ("#FFFFFF", "#280D15"), .primary: ("#9F1239", "#FB7185"), .secondary: ("#701A3A", "#F472B6"), .accent: ("#166534", "#86EFAC"),
                .textPrimary: ("#2B0A14", "#FFF0F3"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-grafite",
            name: "Grafite",
            descriptions: [.ptBR: "Neutro azulado, sóbrio", .en: "Subdued blue-gray neutrals", .es: "Neutros azulados y sobrios"],
            colors: [
                .background: ("#F0F0F0", "#0C0C0D"), .surface: ("#FFFFFF", "#171719"), .primary: ("#27272A", "#E4E4E7"), .secondary: ("#52525B", "#A1A1AA"), .accent: ("#C2410C", "#FB923C"),
                .textPrimary: ("#141416", "#F7F7F8"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-dourado",
            name: "Dourado",
            descriptions: [.ptBR: "Preto, ouro e marfim", .en: "Black, gold, and ivory", .es: "Negro, oro y marfil"],
            colors: [
                .background: ("#FBF6E9", "#120E05"), .surface: ("#FFFFFF", "#1E180B"), .primary: ("#856404", "#F5C542"), .secondary: ("#292524", "#D6D3CD"), .accent: ("#7F1D1D", "#FCA5A5"),
                .textPrimary: ("#211A08", "#FBF3DC"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-noite-violeta",
            name: "Noite Violeta",
            descriptions: [.ptBR: "Índigo profundo e lilás", .en: "Deep indigo and lilac", .es: "Índigo profundo y lila"],
            colors: [
                .background: ("#E9E0FF", "#1B1035"), .surface: ("#FFFFFF", "#170E33"), .primary: ("#4C1D95", "#A78BFA"), .secondary: ("#3730A3", "#A5B4FC"), .accent: ("#A21CAF", "#F0ABFC"),
                .textPrimary: ("#1B1035", "#F1EAFF"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-aqua-splash",
            name: "Aqua Splash",
            descriptions: [.ptBR: "Azul-petróleo, turquesa e espuma do mar", .en: "Petrol blue, turquoise, and sea foam", .es: "Azul petróleo, turquesa y espuma de mar"],
            colors: [
                .background: ("#D9F2F7", "#06202E"), .surface: ("#FFFFFF", "#0C2E3F"), .primary: ("#0E7490", "#67E8F9"), .secondary: ("#0369A1", "#7DD3FC"), .accent: ("#9A3412", "#FDBA74"),
                .textPrimary: ("#062A3A", "#EAF9FD"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-night-vice-city",
            name: "Night Vice City",
            descriptions: [.ptBR: "Noite violeta com neon elétrico", .en: "Violet night with electric neon", .es: "Noche violeta con neón eléctrico"],
            colors: [
                .background: ("#F3E8FF", "#200A38"), .surface: ("#FFFFFF", "#1E0A33"), .primary: ("#7C3AED", "#D8B4FE"), .secondary: ("#A21CAF", "#F0ABFC"), .accent: ("#0891B2", "#67E8F9"),
                .textPrimary: ("#240038", "#FFF1DC"),
            ]
        ),
        StudioPalettePreset(
            id: "classica-lavanda",
            name: "Lavanda",
            descriptions: [.ptBR: "Violeta suave e azul frio", .en: "Soft violet and cool blue", .es: "Violeta suave y azul frío"],
            colors: [
                .background: ("#F8F5FF", "#14101F"), .surface: ("#FFFFFF", "#1E1930"), .primary: ("#7C5CBF", "#CDB4F6"), .secondary: ("#5B7DB1", "#A9C6F5"), .accent: ("#C2607E", "#F6B8CC"),
                .textPrimary: ("#2A2140", "#F6F1FF"),
            ]
        )
    ]

    private static let mapped: [(preset: PresetPalette, adjustments: [ClassicPaletteAdjustment])] = {
        all.enumerated().map { index, classic in
            classic.mappedPreset(index: index)
        }
    }()

    static var classicPresetPalettes: [PresetPalette] {
        mapped.map(\.preset)
    }

    static var adjustments: [ClassicPaletteAdjustment] {
        mapped.flatMap(\.adjustments)
    }

    private func rawHex(_ role: ClassicTokenRole, isDark: Bool) -> String? {
        guard let pair = colors[role] else { return nil }
        return isDark ? pair.dark : pair.light
    }

    private func mappedPreset(index: Int) -> (preset: PresetPalette, adjustments: [ClassicPaletteAdjustment]) {
        var adjustments: [ClassicPaletteAdjustment] = []
        var lightHexes: [ColorToken.TokenRole: String] = [:]
        var darkHexes: [ColorToken.TokenRole: String] = [:]
        for isDark in [false, true] {
            let mapped = mappedHexes(isDark: isDark)
            adjustments.append(contentsOf: mapped.adjustments)
            if isDark {
                darkHexes = mapped.hexes
            } else {
                lightHexes = mapped.hexes
            }
        }
        let tokenSpecs: [(name: String, role: ColorToken.TokenRole)] = [
            ("brandPrimary", .primary),
            ("brandSecondary", .secondary),
            ("brandAccent", .accent),
            ("canvasBackground", .background),
            ("baseSurface", .surface),
            ("textPrimary", .textPrimary)
        ]
        let tokens = tokenSpecs.map { spec in
            ColorToken(
                name: spec.name,
                lightHex: lightHexes[spec.role] ?? "#808080",
                darkHex: darkHexes[spec.role] ?? "#808080",
                role: spec.role
            )
        }
        let preset = PresetPalette(
            id: id,
            project: PaletteProject(
                id: presetPaletteUUID(UInt8(101 + index)),
                title: name,
                tokens: tokens,
                customBackgroundHex: darkHexes[.background] ?? "#0F1117"
            ),
            collection: .classic,
            storedDescriptions: descriptions
        )
        return (preset, adjustments)
    }

    private func mappedHexes(isDark: Bool) -> (hexes: [ColorToken.TokenRole: String], adjustments: [ClassicPaletteAdjustment]) {
        var adjustments: [ClassicPaletteAdjustment] = []
        func record(_ role: ColorToken.TokenRole, original: String?, mapped: String, reason: ClassicPaletteAdjustment.Reason) {
            adjustments.append(ClassicPaletteAdjustment(
                paletteID: id,
                paletteName: name,
                role: role,
                isDark: isDark,
                originalHex: original,
                mappedHex: mapped,
                reason: reason
            ))
        }
        let background = rawHex(.background, isDark: isDark) ?? "#808080"
        var hexes: [ColorToken.TokenRole: String] = [.background: background]

        let rawSurface = rawHex(.surface, isDark: isDark) ?? background
        let tintedSurface = rawSurface == "#FFFFFF" || rawSurface == "#000000"
            ? Self.blended(rawSurface, toward: background, fraction: 0.30)
            : rawSurface
        let separatedSurface = Self.surfaceSeparated(tintedSurface, from: background, isDark: isDark, minimumRatio: 1.27)
        hexes[.surface] = separatedSurface
        if separatedSurface != rawSurface {
            record(.surface, original: rawSurface, mapped: separatedSurface, reason: .surfaceSeparation)
        }
        let surfaces = [background, hexes[.surface] ?? background]

        for (classicRole, role) in [(ClassicTokenRole.primary, ColorToken.TokenRole.primary), (ClassicTokenRole.secondary, ColorToken.TokenRole.secondary), (ClassicTokenRole.accent, ColorToken.TokenRole.accent)] {
            let raw = rawHex(classicRole, isDark: isDark) ?? background
            let worstSurface = surfaces.min { WCAGAuditor.contrastRatio(hex1: raw, hex2: $0) < WCAGAuditor.contrastRatio(hex1: raw, hex2: $1) } ?? background
            let adjusted = Self.contrastAdjusted(raw, against: worstSurface, minimumRatio: 4.53)
            hexes[role] = adjusted
            if adjusted != raw {
                record(role, original: raw, mapped: adjusted, reason: .contrastFloor)
            }
        }

        let rawText = rawHex(.textPrimary, isDark: isDark) ?? background
        let worstTextSurface = surfaces.min { WCAGAuditor.contrastRatio(hex1: rawText, hex2: $0) < WCAGAuditor.contrastRatio(hex1: rawText, hex2: $1) } ?? background
        let adjustedText = Self.contrastAdjusted(rawText, against: worstTextSurface, minimumRatio: 7.03)
        hexes[.textPrimary] = adjustedText
        if adjustedText != rawText {
            record(.textPrimary, original: rawText, mapped: adjustedText, reason: .contrastFloor)
        }

        return (hexes, adjustments)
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

    private static func surfaceSeparated(_ hex: String, from backgroundHex: String, isDark: Bool, minimumRatio: Double) -> String {
        if WCAGAuditor.contrastRatio(hex1: hex, hex2: backgroundHex) >= minimumRatio {
            return hex
        }
        let surface = OKLCHConverter.oklch(from: hex)
        let background = OKLCHConverter.oklch(from: backgroundHex)
        let hue = background.c > 0.008 ? background.h : surface.h
        let chroma = max(surface.c, min(background.c, 0.045))
        var lightness = surface.l
        var candidate = OKLCHConverter.hex(from: OKLCHColor(l: lightness, c: chroma, h: hue))
        for _ in 0..<200 {
            if WCAGAuditor.contrastRatio(hex1: candidate, hex2: backgroundHex) >= minimumRatio {
                return candidate
            }
            lightness = min(0.992, max(0.03, lightness + (isDark ? 0.005 : -0.005)))
            candidate = OKLCHConverter.hex(from: OKLCHColor(l: lightness, c: chroma, h: hue))
        }
        return candidate
    }

    private static func contrastAdjusted(_ hex: String, against backgroundHex: String, minimumRatio: Double) -> String {
        if WCAGAuditor.contrastRatio(hex1: hex, hex2: backgroundHex) >= minimumRatio {
            return hex
        }
        let endpoint = WCAGAuditor.contrastRatio(hex1: "#000000", hex2: backgroundHex) >= WCAGAuditor.contrastRatio(hex1: "#FFFFFF", hex2: backgroundHex) ? "#000000" : "#FFFFFF"
        for step in 1...200 {
            let candidate = blended(hex, toward: endpoint, fraction: Double(step) / 200)
            if WCAGAuditor.contrastRatio(hex1: candidate, hex2: backgroundHex) >= minimumRatio {
                return candidate
            }
        }
        return endpoint
    }

}
