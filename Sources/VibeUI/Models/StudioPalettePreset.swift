import Foundation

struct StudioPalettePreset: Identifiable {
    let name: String
    let description: String
    let colors: [ColorToken.TokenRole: (light: String, dark: String)]

    var id: String { name }

    func localizedName(_ language: AppLanguage) -> String {
        guard let entry = Self.translations[name] else { return name }
        return entry[language]?.0 ?? name
    }

    func localizedDescription(_ language: AppLanguage) -> String {
        guard let entry = Self.translations[name] else { return description }
        return entry[language]?.1 ?? description
    }

    private static let translations: [String: [AppLanguage: (String, String)]] = [
        "Aurora": [.en: ("Aurora", "The studio's default palette"), .es: ("Aurora", "La paleta predeterminada del estudio")],
        "Oceano": [.en: ("Ocean", "Deep blues and sea foam"), .es: ("Océano", "Azules profundos y espuma")],
        "Pôr do Sol": [.en: ("Sunset", "Orange, coral, and gold"), .es: ("Atardecer", "Naranja, coral y dorado")],
        "Floresta": [.en: ("Forest", "Moss greens and earth"), .es: ("Bosque", "Verdes musgo y tierra")],
        "Terracota": [.en: ("Terracotta", "Clay, sand, and olive"), .es: ("Terracota", "Arcilla, arena y oliva")],
        "Menta": [.en: ("Mint", "Fresh, light, and clean"), .es: ("Menta", "Fresco, ligero y limpio")],
        "Cereja": [.en: ("Cherry", "Vivid red and rosé"), .es: ("Cereza", "Rojo vivo y rosado")],
        "Grafite": [.en: ("Graphite", "Subdued blue-gray neutrals"), .es: ("Grafito", "Neutros azulados y sobrios")],
        "Dourado": [.en: ("Gold", "Black, gold, and ivory"), .es: ("Dorado", "Negro, oro y marfil")],
        "Noite Violeta": [.en: ("Violet Night", "Deep indigo and lilac"), .es: ("Noche Violeta", "Índigo profundo y lila")],
        "Vice City": [.en: ("Vice City", "Tropical neon, coral, and turquoise"), .es: ("Vice City", "Neón tropical, coral y turquesa")],
        "Aqua Splash": [.en: ("Aqua Splash", "Petrol blue, turquoise, and sea foam"), .es: ("Aqua Splash", "Azul petróleo, turquesa y espuma de mar")],
        "Night Vice City": [.en: ("Night Vice City", "Violet night with electric neon"), .es: ("Night Vice City", "Noche violeta con neón eléctrico")],
        "Lavanda": [.en: ("Lavender", "Soft violet and cool blue"), .es: ("Lavanda", "Violeta suave y azul frío")]
    ]

    static let all: [StudioPalettePreset] = [
        StudioPalettePreset(name: "Aurora", description: "A paleta padrão do estúdio", colors: [
            .background: ("#F6F6F4", "#0E1013"), .surface: ("#FFFFFF", "#16181D"), .card: ("#FFFFFF", "#1D2026"),
            .primary: ("#D9480F", "#FF6B3D"), .secondary: ("#0B7285", "#2DD4BF"), .accent: ("#B97A06", "#FFB224"),
            .accent2: ("#1971C2", "#4DABF7"), .textPrimary: ("#16181D", "#F4F5F7"), .textSecondary: ("#5C6470", "#9BA3AF"),
            .border: ("#DFE2E6", "#2A2E36"), .success: ("#1E9E50", "#3ED97E"), .warning: ("#B45309", "#FBBF24"),
            .error: ("#DC2626", "#F87171"), .info: ("#0284C7", "#38BDF8"), .muted: ("#868E9B", "#6B7280")
        ]),
        StudioPalettePreset(name: "Oceano", description: "Azuis profundos e espuma", colors: [
            .background: ("#F2F7F9", "#0A1216"), .surface: ("#FFFFFF", "#121E24"), .card: ("#FFFFFF", "#18262E"),
            .primary: ("#0369A1", "#38BDF8"), .secondary: ("#0F766E", "#2DD4BF"), .accent: ("#B45309", "#FBBF24"),
            .accent2: ("#1D4ED8", "#60A5FA"), .textPrimary: ("#0F172A", "#F1F5F9"), .textSecondary: ("#475569", "#94A3B8"),
            .border: ("#DCE6EC", "#24333D"), .success: ("#15803D", "#4ADE80"), .warning: ("#B45309", "#FBBF24"),
            .error: ("#DC2626", "#F87171"), .info: ("#0284C7", "#38BDF8"), .muted: ("#64748B", "#64748B")
        ]),
        StudioPalettePreset(name: "Pôr do Sol", description: "Laranja, coral e dourado", colors: [
            .background: ("#FFF7ED", "#1A0F0A"), .surface: ("#FFFFFF", "#26160E"), .card: ("#FFFFFF", "#2E1B10"),
            .primary: ("#EA580C", "#FB923C"), .secondary: ("#BE123C", "#FB7185"), .accent: ("#B45309", "#FBBF24"),
            .accent2: ("#C2410C", "#FDBA74"), .textPrimary: ("#1C1917", "#FAF5F0"), .textSecondary: ("#57534E", "#A8A29E"),
            .border: ("#F0DDD0", "#3D2517"), .success: ("#15803D", "#4ADE80"), .warning: ("#B45309", "#FBBF24"),
            .error: ("#B91C1C", "#F87171"), .info: ("#0369A1", "#38BDF8"), .muted: ("#78716C", "#78716C")
        ]),
        StudioPalettePreset(name: "Floresta", description: "Verdes musgo e terra", colors: [
            .background: ("#F4F7F0", "#0D140D"), .surface: ("#FFFFFF", "#162016"), .card: ("#FFFFFF", "#1C2A1C"),
            .primary: ("#166534", "#4ADE80"), .secondary: ("#3F6212", "#A3E635"), .accent: ("#A16207", "#FACC15"),
            .accent2: ("#0F766E", "#2DD4BF"), .textPrimary: ("#14532D", "#F0FDF4"), .textSecondary: ("#3F6212", "#86A98A"),
            .border: ("#D9E4D0", "#2A3D2A"), .success: ("#15803D", "#4ADE80"), .warning: ("#B45309", "#FBBF24"),
            .error: ("#B91C1C", "#F87171"), .info: ("#0369A1", "#38BDF8"), .muted: ("#6B7C6B", "#6B7C6B")
        ]),
        StudioPalettePreset(name: "Terracota", description: "Argila, areia e oliva", colors: [
            .background: ("#FAF6F1", "#171210"), .surface: ("#FFFFFF", "#221A16"), .card: ("#FFFFFF", "#2A201B"),
            .primary: ("#9A3412", "#E07A4A"), .secondary: ("#4D5B2A", "#9AB86A"), .accent: ("#B45309", "#E8B34B"),
            .accent2: ("#7C4A2D", "#C89B7B"), .textPrimary: ("#292524", "#F5F0EB"), .textSecondary: ("#57534E", "#A8A29E"),
            .border: ("#E7DDD3", "#3A2E27"), .success: ("#3F6212", "#A3E635"), .warning: ("#92400E", "#FBBF24"),
            .error: ("#991B1B", "#F87171"), .info: ("#075985", "#38BDF8"), .muted: ("#78716C", "#78716C")
        ]),
        StudioPalettePreset(name: "Menta", description: "Fresco, leve e limpo", colors: [
            .background: ("#F0FDF9", "#081512"), .surface: ("#FFFFFF", "#10201B"), .card: ("#FFFFFF", "#162A23"),
            .primary: ("#047857", "#34D399"), .secondary: ("#0369A1", "#38BDF8"), .accent: ("#B45309", "#FBBF24"),
            .accent2: ("#0D9488", "#2DD4BF"), .textPrimary: ("#064E3B", "#ECFDF5"), .textSecondary: ("#3D6B5E", "#8FB8AB"),
            .border: ("#D1EDE3", "#234036"), .success: ("#15803D", "#4ADE80"), .warning: ("#B45309", "#FBBF24"),
            .error: ("#B91C1C", "#F87171"), .info: ("#0369A1", "#38BDF8"), .muted: ("#5F7A71", "#5F7A71")
        ]),
        StudioPalettePreset(name: "Cereja", description: "Vermelho vivo e rosé", colors: [
            .background: ("#FFF5F5", "#180A0E"), .surface: ("#FFFFFF", "#241016"), .card: ("#FFFFFF", "#2D151D"),
            .primary: ("#BE123C", "#FB7185"), .secondary: ("#7C2D52", "#E879A8"), .accent: ("#B45309", "#FBBF24"),
            .accent2: ("#9D174D", "#F472B6"), .textPrimary: ("#1F0A12", "#FFF1F2"), .textSecondary: ("#6B4A55", "#B89AA3"),
            .border: ("#F2D9DE", "#3D222C"), .success: ("#15803D", "#4ADE80"), .warning: ("#B45309", "#FBBF24"),
            .error: ("#991B1B", "#FCA5A5"), .info: ("#0369A1", "#38BDF8"), .muted: ("#8A6B74", "#8A6B74")
        ]),
        StudioPalettePreset(name: "Grafite", description: "Neutro azulado, sóbrio", colors: [
            .background: ("#F4F5F7", "#0C0E12"), .surface: ("#FFFFFF", "#14181F"), .card: ("#FFFFFF", "#1B2029"),
            .primary: ("#334155", "#94A3B8"), .secondary: ("#475569", "#CBD5E1"), .accent: ("#B45309", "#FBBF24"),
            .accent2: ("#0369A1", "#38BDF8"), .textPrimary: ("#0F172A", "#F8FAFC"), .textSecondary: ("#475569", "#94A3B8"),
            .border: ("#DDE1E7", "#2A303B"), .success: ("#15803D", "#4ADE80"), .warning: ("#B45309", "#FBBF24"),
            .error: ("#B91C1C", "#F87171"), .info: ("#0369A1", "#38BDF8"), .muted: ("#64748B", "#64748B")
        ]),
        StudioPalettePreset(name: "Dourado", description: "Preto, ouro e marfim", colors: [
            .background: ("#FBF8F1", "#100E08"), .surface: ("#FFFFFF", "#1A1710"), .card: ("#FFFFFF", "#221E14"),
            .primary: ("#92600A", "#E8B34B"), .secondary: ("#44403C", "#A8A29E"), .accent: ("#B45309", "#FBBF24"),
            .accent2: ("#78716C", "#D6D3D1"), .textPrimary: ("#1C1917", "#FAF5EB"), .textSecondary: ("#57534E", "#A8A29E"),
            .border: ("#E8DFC8", "#36301E"), .success: ("#3F6212", "#A3E635"), .warning: ("#92400E", "#FBBF24"),
            .error: ("#991B1B", "#F87171"), .info: ("#075985", "#38BDF8"), .muted: ("#78716C", "#78716C")
        ]),
        StudioPalettePreset(name: "Noite Violeta", description: "Índigo profundo e lilás", colors: [
            .background: ("#F5F3FF", "#0E0A1A"), .surface: ("#FFFFFF", "#181126"), .card: ("#FFFFFF", "#201733"),
            .primary: ("#6D28D9", "#A78BFA"), .secondary: ("#0E7490", "#22D3EE"), .accent: ("#B45309", "#FBBF24"),
            .accent2: ("#7C3AED", "#C4B5FD"), .textPrimary: ("#1E1B2E", "#F5F3FF"), .textSecondary: ("#5B5470", "#A79FC0"),
            .border: ("#E2DCF5", "#302647"), .success: ("#15803D", "#4ADE80"), .warning: ("#B45309", "#FBBF24"),
            .error: ("#B91C1C", "#F87171"), .info: ("#0369A1", "#38BDF8"), .muted: ("#6D6785", "#6D6785")
        ]),
        StudioPalettePreset(name: "Vice City", description: "Neon tropical, coral e turquesa", colors: [
            .background: ("#FFF8F5", "#171024"), .surface: ("#FFFFFF", "#211632"), .card: ("#FFFDFD", "#2B1B3D"),
            .primary: ("#C02678", "#FF4FA3"), .secondary: ("#007E87", "#31D8D0"), .accent: ("#A8490A", "#FFC857"),
            .accent2: ("#4934A5", "#9B8CFF"), .textPrimary: ("#241526", "#FFF4FA"), .textSecondary: ("#64475F", "#C2AFC5"),
            .border: ("#EAD7E5", "#493354"), .success: ("#18764A", "#56D99A"), .warning: ("#955100", "#FFD166"),
            .error: ("#B4233C", "#FF7889"), .info: ("#075D9A", "#66C8FF"), .muted: ("#806A83", "#9B87A2")
        ]),
        StudioPalettePreset(name: "Aqua Splash", description: "Azul-petróleo, turquesa e espuma do mar", colors: [
            .background: ("#CAF0F8", "#0A2535"), .surface: ("#FFFFFF", "#112C3C"), .card: ("#F2FCFE", "#173649"),
            .primary: ("#76C8C8", "#76C8C8"), .secondary: ("#48CAE4", "#48CAE4"), .accent: ("#023E8A", "#023E8A"),
            .accent2: ("#0096C7", "#0096C7"), .textPrimary: ("#082F49", "#F0FBFF"), .textSecondary: ("#31546A", "#A8CFDA"),
            .border: ("#CAF0F8", "#254B5D"), .success: ("#16834A", "#4ADE80"), .warning: ("#A65F08", "#FBBF24"),
            .error: ("#B4233C", "#F87171"), .info: ("#075D9A", "#38BDF8"), .muted: ("#557789", "#779BA8"),
            .elevatedSurface: ("#F7FDFE", "#1C4052"), .overlay: ("#0B2636", "#061B27")
        ]),
        StudioPalettePreset(name: "Night Vice City", description: "Noite violeta com neon elétrico", colors: [
            .background: ("#F4F0FF", "#090817"), .surface: ("#FFFFFF", "#111027"), .card: ("#FCFAFF", "#191634"),
            .primary: ("#6329A8", "#D76BFF"), .secondary: ("#006A82", "#35E2E6"), .accent: ("#8A4A08", "#FFC857"),
            .accent2: ("#A11F69", "#FF5BA8"), .textPrimary: ("#211631", "#F7F1FF"), .textSecondary: ("#594D68", "#B6A9CF"),
            .border: ("#DED5ED", "#342B50"), .success: ("#17683F", "#62D99A"), .warning: ("#8E4C00", "#FFD166"),
            .error: ("#A51E37", "#FF7889"), .info: ("#075A91", "#66C8FF"), .muted: ("#716680", "#9388A7")
        ]),
        StudioPalettePreset(name: "Lavanda", description: "Violeta suave e azul frio", colors: [
            .background: ("#F7F5FC", "#12101C"), .surface: ("#FFFFFF", "#1B1829"), .card: ("#FCFAFF", "#242038"),
            .primary: ("#6941A5", "#C4A5F5"), .secondary: ("#345B91", "#91B8F0"), .accent: ("#A14F73", "#F09BBC"),
            .accent2: ("#526A9A", "#A9BBED"), .textPrimary: ("#241D35", "#F5F1FC"), .textSecondary: ("#615A70", "#BBB2C9"),
            .border: ("#E2DBEE", "#39324B"), .success: ("#18764A", "#56D99A"), .warning: ("#955100", "#FFD166"),
            .error: ("#B4233C", "#FF7889"), .info: ("#075D9A", "#66C8FF"), .muted: ("#766E83", "#9E94AB")
        ])
    ]
}
