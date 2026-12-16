import Foundation

enum PaletteCollection: String, CaseIterable, Identifiable, Hashable {
    case renewed
    case classic

    var id: String { rawValue }

    func localizedTitle(language: AppLanguage) -> String {
        switch (self, language) {
        case (.renewed, .ptBR): return "Novas"
        case (.renewed, .en): return "New"
        case (.renewed, .es): return "Nuevas"
        case (.classic, .ptBR): return "Clássicas"
        case (.classic, .en): return "Classic"
        case (.classic, .es): return "Clásicas"
        }
    }
}

struct PresetPalette: Identifiable, Hashable {
    let id: String
    let project: PaletteProject
    var collection: PaletteCollection = .renewed
    var storedDescriptions: [AppLanguage: String]? = nil
    var title: String { project.title }
    var descriptionKey: String { "palette.preset.\(id).description" }
    func localizedDescription(language: AppLanguage) -> String {
        if let stored = storedDescriptions?[language] {
            return stored
        }
        return L10n.string(descriptionKey, language: language)
    }
}

func presetPaletteUUID(_ suffix: UInt8) -> UUID {
    UUID(uuid: (0, 0, 0, 0, 0, 0, 0x40, 0, 0x80, 0, 0, 0, 0, 0, 0, suffix))
}

enum PresetPalettes {
    static let renewed: [PresetPalette] = [
        PresetPalette(
            id: "vice-city",
            project: PaletteProject(
                id: presetPaletteUUID(1),
                title: "Vice City",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#A4136B", darkHex: "#FF7AB0", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#01616A", darkHex: "#35E2E6", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#9F330F", darkHex: "#FFA948", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#F5D9BE", darkHex: "#1E002E", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#FFF8EE", darkHex: "#361A4D", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#240038", darkHex: "#FFF1DC", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "vice-city-night",
            project: PaletteProject(
                id: presetPaletteUUID(15),
                title: "Vice City Night",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#5B21B6", darkHex: "#C77DFF", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#015E74", darkHex: "#35E2E6", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#A01E68", darkHex: "#FA64A8", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#DFD6F9", darkHex: "#0C0D1B", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#F8F5FF", darkHex: "#24253B", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#171233", darkHex: "#FFF1DC", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "ameixa-tinta",
            project: PaletteProject(
                id: presetPaletteUUID(2),
                title: "Ameixa & Tinta",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#7C2D4E", darkHex: "#E79BC0", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#1E3A5F", darkHex: "#8FB4E8", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#A2451E", darkHex: "#F09A6B", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#EFD7E2", darkHex: "#1E0F18", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#FDF7FA", darkHex: "#392430", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#2E1F16", darkHex: "#FBF0E4", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "mata-atlantica",
            project: PaletteProject(
                id: presetPaletteUUID(3),
                title: "Mata Atlântica",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#17603A", darkHex: "#A9D95C", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#7A4A21", darkHex: "#E0AA6E", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#A21C6B", darkHex: "#F08AC2", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#D8E1D0", darkHex: "#0C1F16", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#F8FAF5", darkHex: "#1D3426", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#14261B", darkHex: "#EEF7EE", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "mare-profunda",
            project: PaletteProject(
                id: presetPaletteUUID(4),
                title: "Maré Profunda",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#0A4D8C", darkHex: "#4FB3F5", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#166C6C", darkHex: "#2FE0C8", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#B63023", darkHex: "#FF8A66", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#D3E0E9", darkHex: "#071626", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#F8FAFB", darkHex: "#172C43", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#0E2233", darkHex: "#EDF6FD", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "canyon-dusk",
            project: PaletteProject(
                id: presetPaletteUUID(5),
                title: "Canyon Dusk",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#A84109", darkHex: "#FF9A5C", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#9E3B4F", darkHex: "#F08AA5", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#3D4E9E", darkHex: "#9AA8FF", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#EDDBC8", darkHex: "#20100B", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#FBF9F5", darkHex: "#3A251C", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#2E1A10", darkHex: "#FFF1E6", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "golden-noir",
            project: PaletteProject(
                id: presetPaletteUUID(7),
                title: "Golden Noir",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#7A5A00", darkHex: "#E3B341", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#5C5546", darkHex: "#D8CFB8", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#0F6655", darkHex: "#5FD6BE", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#E5DDCE", darkHex: "#14110D", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#FAF9F5", darkHex: "#2C2823", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#1F1B16", darkHex: "#FAF3E6", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "ardosia-prime",
            project: PaletteProject(
                id: presetPaletteUUID(8),
                title: "Ardósia Prime",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#2E3A47", darkHex: "#C7D2DE", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#4A6076", darkHex: "#93AEC9", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#0E6655", darkHex: "#45D6C0", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#D5DAE5", darkHex: "#101418", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#F2F5F8", darkHex: "#252B32", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#161B22", darkHex: "#F2F5F8", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "cofre-azul",
            project: PaletteProject(
                id: presetPaletteUUID(9),
                title: "Cofre Azul",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#0B3D91", darkHex: "#7FB0FF", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#3D4FA3", darkHex: "#A5B4FF", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#785A11", darkHex: "#E8C268", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#D4DAE5", darkHex: "#07101F", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#EFF5FE", darkHex: "#19283F", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#0C1B2E", darkHex: "#EDF3FC", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "clinica-serena",
            project: PaletteProject(
                id: presetPaletteUUID(10),
                title: "Clínica Serena",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#0A6455", darkHex: "#4FD1B5", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#45664A", darkHex: "#A8C3A0", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#9F4226", darkHex: "#F0A488", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#D0DCD5", darkHex: "#0A1712", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#EDF7F1", darkHex: "#1C2E26", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#14261E", darkHex: "#EDF6F0", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "tinta-papel",
            project: PaletteProject(
                id: presetPaletteUUID(11),
                title: "Tinta & Papel",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#21344A", darkHex: "#B9C6D6", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#7E2A3C", darkHex: "#E8A0B0", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#785A11", darkHex: "#E3C078", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#E0D9CA", darkHex: "#16130F", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#FCF4E4", darkHex: "#2E2922", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#211C15", darkHex: "#F5EFE3", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "acesso-total",
            project: PaletteProject(
                id: presetPaletteUUID(12),
                title: "Acesso Total",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#2B1B9E", darkHex: "#B3A6FF", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#7A1450", darkHex: "#FF9EC6", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#00594F", darkHex: "#5FE3C8", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#D9D9D7", darkHex: "#0A0A0C", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#F4F4F2", darkHex: "#242429", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#0A0A0C", darkHex: "#F7F7F5", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "terra-firme",
            project: PaletteProject(
                id: presetPaletteUUID(13),
                title: "Terra Firme",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#9A3B1C", darkHex: "#F09A72", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#4F6128", darkHex: "#B5C98A", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#7F5606", darkHex: "#F0D060", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#E2D7C8", darkHex: "#1A110B", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#FFF2E3", darkHex: "#35261E", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#2A1B12", darkHex: "#F8EFE4", role: .textPrimary)
                ]
            )
        ),
        PresetPalette(
            id: "prata-glacial",
            project: PaletteProject(
                id: presetPaletteUUID(14),
                title: "Prata Glacial",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#1D5A7A", darkHex: "#7FD4E0", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#426374", darkHex: "#B9C9D6", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#57419E", darkHex: "#B3A6FF", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#CFDCE2", darkHex: "#0A1218", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#EEF6FA", darkHex: "#1D2A34", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#12222E", darkHex: "#EEF5FA", role: .textPrimary)
                ]
            )
        )
    ]

    static let monoVioletaClassic: PresetPalette =
        PresetPalette(
            id: "mono-violeta",
            project: PaletteProject(
                id: presetPaletteUUID(6),
                title: "Mono Violeta",
                tokens: [
                    ColorToken(name: "brandPrimary", lightHex: "#6D28D9", darkHex: "#B79CFF", role: .primary),
                    ColorToken(name: "brandSecondary", lightHex: "#86198F", darkHex: "#F0A6FF", role: .secondary),
                    ColorToken(name: "brandAccent", lightHex: "#4338CA", darkHex: "#8EA2FF", role: .accent),
                    ColorToken(name: "canvasBackground", lightHex: "#F6F2FC", darkHex: "#150E26", role: .background),
                    ColorToken(name: "baseSurface", lightHex: "#DBD7E1", darkHex: "#2C2345", role: .surface),
                    ColorToken(name: "textPrimary", lightHex: "#221133", darkHex: "#F5F0FF", role: .textPrimary)
                ]
            ),
            collection: .classic
        )

    static var classic: [PresetPalette] {
        var palettes = StudioPalettePreset.classicPresetPalettes
        palettes.insert(monoVioletaClassic, at: 10)
        return palettes
    }

    static var all: [PresetPalette] {
        renewed + classic
    }

    static func palettes(in collection: PaletteCollection) -> [PresetPalette] {
        switch collection {
        case .renewed: return renewed
        case .classic: return classic
        }
    }

    static func palette(id: String) -> PresetPalette? {
        all.first { $0.id == id }
    }
}
