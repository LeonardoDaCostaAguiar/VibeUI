import SwiftUI
#if os(macOS)
import AppKit
#endif


@MainActor
extension StudioViewModel {
    func synthesizeDarkFromLight() {
        mutateProject { state in
            var tokens = state.tokens
            for i in tokens.indices {
                tokens[i].darkHex = OKLCHThemeSynthesizer.synthesizeDarkHex(
                    fromLightHex: tokens[i].lightHex,
                    role: tokens[i].role
                )
            }
            let backgroundHex = tokens.first(where: { $0.role == .background })?.darkHex ?? "#0B1220"
            for i in tokens.indices where Self.contrastEnforcedForegroundRoles.contains(tokens[i].role) {
                tokens[i].darkHex = OKLCHThemeSynthesizer.enforceWCAGContrast(
                    foregroundHex: tokens[i].darkHex,
                    againstBackgroundHex: backgroundHex,
                    minimumRatio: 4.5,
                    preferLighter: true
                )
            }
            state.tokens = tokens
        }
        forceDarkAppearance = true
        iphoneDarkWallpaper = true
        refreshBrandColors()
        showToast(L10n.string("palette.generate_dark", language: language))
    }

    func synthesizeLightFromDark() {
        mutateProject { state in
            var tokens = state.tokens
            for i in tokens.indices {
                tokens[i].lightHex = OKLCHThemeSynthesizer.synthesizeLightHex(
                    fromDarkHex: tokens[i].darkHex,
                    role: tokens[i].role
                )
            }
            let backgroundHex = tokens.first(where: { $0.role == .background })?.lightHex ?? "#EDF1F7"
            for i in tokens.indices where Self.contrastEnforcedForegroundRoles.contains(tokens[i].role) {
                tokens[i].lightHex = OKLCHThemeSynthesizer.enforceWCAGContrast(
                    foregroundHex: tokens[i].lightHex,
                    againstBackgroundHex: backgroundHex,
                    minimumRatio: 4.5,
                    preferLighter: false
                )
            }
            state.tokens = tokens
        }
        forceDarkAppearance = false
        iphoneDarkWallpaper = false
        refreshBrandColors()
        showToast(L10n.string("palette.generate_light", language: language))
    }

    private func refreshBrandColors() {
        if let primary = project.tokens.first(where: { $0.role == .primary }) {
            primaryColor = primary.color(forDarkMode: forceDarkAppearance)
        }
        if let secondary = project.tokens.first(where: { $0.role == .secondary }) {
            secondaryColor = secondary.color(forDarkMode: forceDarkAppearance)
        }
    }

    func synthesizeDarkFromLight(for tokenID: UUID) {
        guard let i = project.tokens.firstIndex(where: { $0.id == tokenID }) else { return }
        let token = project.tokens[i]
        project.tokens[i].darkHex = OKLCHThemeSynthesizer.synthesizeDarkHex(
            fromLightHex: token.lightHex,
            role: token.role
        )
        bumpProject()
    }

    func applyPresetPalette(_ preset: PresetPalette) {
        mutateProject { state in
            state.title = preset.title
            state.tokens = preset.project.tokens
            state.useSolidBackground = false
            state.solidBackgroundExplicitlyChosen = false
            state.customBackgroundHex = preset.project.customBackgroundHex
        }
        selectedTokenID = project.tokens.first?.id
        if let primary = project.tokens.first(where: { $0.role == .primary }) {
            primaryColor = primary.lightColor
        }
        if let secondary = project.tokens.first(where: { $0.role == .secondary }) {
            secondaryColor = secondary.lightColor
        }
    }

    func applyPresetPalette(title: String, seedHex: String, secondaryHex: String, accentHex: String) {
        primaryColor = ColorHexConverter.color(from: seedHex)
        secondaryColor = ColorHexConverter.color(from: secondaryHex)

        mutateProject { state in
            state.title = title
            if let index = state.tokens.firstIndex(where: { $0.role == .primary }) {
                state.tokens[index].lightHex = seedHex
            }
            if let index = state.tokens.firstIndex(where: { $0.role == .secondary }) {
                state.tokens[index].lightHex = secondaryHex
            }
            if let index = state.tokens.firstIndex(where: { $0.role == .accent }) {
                state.tokens[index].lightHex = accentHex
            }
            for index in state.tokens.indices {
                state.tokens[index].darkHex = OKLCHThemeSynthesizer.synthesizeDarkHex(
                    fromLightHex: state.tokens[index].lightHex,
                    role: state.tokens[index].role
                )
            }
        }
    }

    func resetDefaultPalette() {
        let fallback = PaletteProject.defaultStudioPalette
        mutateProject { state in
            state.title = fallback.title
            state.useSolidBackground = false
            state.solidBackgroundExplicitlyChosen = false
            state.customBackgroundHex = "#1E293B"
            state.tokens = fallback.tokens
        }
        selectedTokenID = project.tokens.first?.id
        if let primary = project.tokens.first(where: { $0.role == .primary }) {
            primaryColor = primary.lightColor
        }
        if let secondary = project.tokens.first(where: { $0.role == .secondary }) {
            secondaryColor = secondary.lightColor
        }
    }

    func addToken() {
        let presentRoles = Set(project.tokens.map(\.role))
        guard let missingRole = ColorToken.TokenRole.allCases.first(where: { !presentRoles.contains($0) }) else { return }
        let fallback = PaletteProject.defaultStudioPalette.tokens.first(where: { $0.role == missingRole })
        let newToken = ColorToken(
            name: missingRole.canonicalName,
            lightHex: fallback?.lightHex ?? "#3872EB",
            darkHex: fallback?.darkHex ?? "#5B8DEF",
            role: missingRole
        )
        project.tokens = PaletteProject.normalizedTokens(project.tokens + [newToken])
        selectedTokenID = newToken.id
        bumpProject()
    }

    func updateTokenName(_ id: UUID, newName: String) {
        guard let idx = project.tokens.firstIndex(where: { $0.id == id }) else { return }
        project.tokens[idx].name = newName
        bumpProject()
    }

    func updateTokenRole(_ id: UUID, newRole: ColorToken.TokenRole) {
        guard let idx = project.tokens.firstIndex(where: { $0.id == id }) else { return }
        let previousRole = project.tokens[idx].role
        guard previousRole != newRole else { return }
        if let otherIdx = project.tokens.firstIndex(where: { $0.role == newRole }) {
            project.tokens[otherIdx].role = previousRole
        }
        project.tokens[idx].role = newRole
        project.tokens = PaletteProject.normalizedTokens(project.tokens)
        bumpProject()
    }

    func removeToken(_ id: UUID) {
        guard project.tokens.count > ColorToken.TokenRole.allCases.count else { return }
        project.tokens.removeAll { $0.id == id }
        project.tokens = PaletteProject.normalizedTokens(project.tokens)
        if selectedTokenID == id {
            selectedTokenID = project.tokens.first?.id
        }
        bumpProject()
    }

    func updateTokenColor(_ id: UUID, color: Color, isDark: Bool) {
        guard let idx = project.tokens.firstIndex(where: { $0.id == id }) else { return }
        #if os(macOS)
        guard let ns = NSColor(color).usingColorSpace(.sRGB) else { return }
        let hex = ColorHexConverter.hex(
            r: Double(ns.redComponent),
            g: Double(ns.greenComponent),
            b: Double(ns.blueComponent)
        )
        if isDark {
            project.tokens[idx].darkHex = hex
        } else {
            project.tokens[idx].lightHex = hex
            if project.tokens[idx].role == .primary {
                primaryColor = color
            } else if project.tokens[idx].role == .secondary {
                secondaryColor = color
            }
        }
        bumpProject()
        #endif
    }
}
