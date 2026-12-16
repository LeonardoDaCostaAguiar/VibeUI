import XCTest
@testable import VibeUI

final class PresetPalettesTests: XCTestCase {
    private func luminance(_ hex: String) -> Double {
        let rgb = ColorHexConverter.rgb(from: hex)
        func linear(_ component: Double) -> Double {
            component <= 0.03928 ? component / 12.92 : pow((component + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(rgb.r) + 0.7152 * linear(rgb.g) + 0.0722 * linear(rgb.b)
    }

    private func contrast(_ foreground: String, _ background: String) -> Double {
        let first = luminance(foreground)
        let second = luminance(background)
        return (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    func testCatalogHasTwentyEightCompletePalettesInTwoCollections() {
        XCTAssertEqual(PresetPalettes.all.count, 28)
        XCTAssertEqual(PresetPalettes.renewed.count, 14)
        XCTAssertEqual(PresetPalettes.classic.count, 14)
        XCTAssertEqual(Set(PresetPalettes.all.map(\.id)).count, 28)
        XCTAssertEqual(Set(PresetPalettes.renewed.map(\.title)).count, 14)
        XCTAssertEqual(Set(PresetPalettes.classic.map(\.title)).count, 14)
        XCTAssertTrue(PresetPalettes.renewed.allSatisfy { $0.collection == .renewed })
        XCTAssertTrue(PresetPalettes.classic.allSatisfy { $0.collection == .classic })
        XCTAssertEqual(PresetPalettes.palettes(in: .renewed).count, 14)
        XCTAssertEqual(PresetPalettes.palettes(in: .classic).count, 14)
        XCTAssertNotNil(PresetPalettes.palette(id: "vice-city"))
        XCTAssertNotNil(PresetPalettes.palette(id: "vice-city-night"))
        XCTAssertNil(PresetPalettes.palette(id: "classica-vice-city"))
        XCTAssertEqual(Set(PresetPalettes.all.map(\.title)).count, 28)
        XCTAssertNotNil(PresetPalettes.palette(id: "classica-aqua-splash"))
        for preset in PresetPalettes.all {
            XCTAssertEqual(preset.project.tokens.count, 6, preset.title)
            XCTAssertEqual(Set(preset.project.tokens.map(\.role)), Set(ColorToken.TokenRole.allCases), preset.title)
            for token in preset.project.tokens {
                XCTAssertTrue(token.lightHex.hasPrefix("#") && token.lightHex.count == 7, preset.title)
                XCTAssertTrue(token.darkHex.hasPrefix("#") && token.darkHex.count == 7, preset.title)
            }
        }
    }

    func testEveryPaletteMeetsContrastFloorsInBothThemes() throws {
        for preset in PresetPalettes.all {
            let tokens = Dictionary(uniqueKeysWithValues: preset.project.tokens.map { ($0.role, $0) })
            for isDark in [false, true] {
                func hex(_ role: ColorToken.TokenRole) throws -> String {
                    try XCTUnwrap(tokens[role]).hex(forDarkMode: isDark)
                }
                let theme = isDark ? "dark" : "light"
                for surface in [ColorToken.TokenRole.background, .surface] {
                    XCTAssertGreaterThanOrEqual(contrast(try hex(.textPrimary), try hex(surface)), 7, "\(preset.title) \(theme) textPrimary")
                }
                for role in [ColorToken.TokenRole.primary, .secondary, .accent] {
                    for surface in [ColorToken.TokenRole.background, .surface] {
                        XCTAssertGreaterThanOrEqual(contrast(try hex(role), try hex(surface)), 4.5, "\(preset.title) \(theme) \(role.rawValue)")
                    }
                }
                let derived = DerivedExportColors.all(project: preset.project)
                for (onName, role) in [("onPrimary", ColorToken.TokenRole.primary), ("onSecondary", .secondary), ("onAccent", .accent)] {
                    let onColor = try XCTUnwrap(derived.first { $0.name == onName }, "\(preset.title) \(onName)")
                    let onHex = isDark ? onColor.darkHex : onColor.lightHex
                    XCTAssertGreaterThanOrEqual(contrast(onHex, try hex(role)), 4.5, "\(preset.title) \(theme) \(onName)")
                }
            }
        }
    }

    func testAllPalettesMeetSeparationFloorAndSurfaceLightnessCapInBothThemes() throws {
        for preset in PresetPalettes.all {
            let tokens = Dictionary(uniqueKeysWithValues: preset.project.tokens.map { ($0.role, $0) })
            for isDark in [false, true] {
                let theme = isDark ? "dark" : "light"
                let background = try XCTUnwrap(tokens[.background]).hex(forDarkMode: isDark)
                let surface = try XCTUnwrap(tokens[.surface]).hex(forDarkMode: isDark)
                XCTAssertGreaterThanOrEqual(contrast(surface, background), 1.25, "\(preset.title) \(theme) surface/background")
                XCTAssertLessThanOrEqual(OKLCHConverter.oklch(from: surface).l, 0.992, "\(preset.title) \(theme) surface quase-branca \(surface)")
                let text = try XCTUnwrap(tokens[.textPrimary]).hex(forDarkMode: isDark)
                XCTAssertGreaterThanOrEqual(min(contrast(text, background), contrast(text, surface)), 7, "\(preset.title) \(theme) textPrimary")
                for role in [ColorToken.TokenRole.primary, .secondary, .accent] {
                    let brand = try XCTUnwrap(tokens[role]).hex(forDarkMode: isDark)
                    XCTAssertGreaterThanOrEqual(min(contrast(brand, background), contrast(brand, surface)), 4.5, "\(preset.title) \(theme) \(role.rawValue)")
                }
            }
        }
    }

    func testClassicPalettesKeepOriginalNamesAndDeclaredAdjustments() {
        XCTAssertEqual(
            PresetPalettes.classic.map(\.title),
            ["Aurora", "Oceano", "Pôr do Sol", "Floresta", "Terracota", "Menta", "Cereja", "Grafite", "Dourado", "Noite Violeta", "Mono Violeta", "Aqua Splash", "Night Vice City", "Lavanda"]
        )
        XCTAssertEqual(StudioPalettePreset.all.count, 13)
        for classic in StudioPalettePreset.all {
            XCTAssertEqual(Set(classic.colors.keys), Set(ClassicTokenRole.allCases), classic.name)
        }
        XCTAssertFalse(StudioPalettePreset.adjustments.isEmpty)
        for adjustment in StudioPalettePreset.adjustments {
            let preset = PresetPalettes.palette(id: adjustment.paletteID)
            XCTAssertNotNil(preset, adjustment.paletteID)
            let token = preset?.project.tokens.first { $0.role == adjustment.role }
            XCTAssertEqual(token?.hex(forDarkMode: adjustment.isDark), adjustment.mappedHex, "\(adjustment.paletteName) \(adjustment.role.rawValue)")
            if let original = adjustment.originalHex {
                XCTAssertNotEqual(original, adjustment.mappedHex, "\(adjustment.paletteName) \(adjustment.role.rawValue)")
            }
        }
    }

    func testDescriptionsAreLocalizedInAllLanguages() {
        for preset in PresetPalettes.all {
            for language in AppLanguage.allCases {
                XCTAssertNotEqual(preset.localizedDescription(language: language), preset.descriptionKey, preset.title)
            }
        }
    }

    func testEveryPaletteExportsFaithfully() {
        for preset in PresetPalettes.all {
            let snippet = CodeExportGenerator.generateSwiftUIPaletteSnippet(project: preset.project)
            XCTAssertTrue(snippet.contains(preset.title), preset.title)
            XCTAssertEqual(snippet.components(separatedBy: "static let").count - 1, 16, preset.title)
        }
    }

    func testNoPureOrNearPureBlackOrWhiteInAnyPaletteInEitherMode() {
        for preset in PresetPalettes.all {
            for token in preset.project.tokens {
                for (mode, hex) in [("light", token.lightHex), ("dark", token.darkHex)] {
                    XCTAssertNotEqual(hex, "#FFFFFF", "\(preset.title) \(token.name) \(mode)")
                    XCTAssertNotEqual(hex, "#000000", "\(preset.title) \(token.name) \(mode)")
                    let lightness = OKLCHConverter.oklch(from: hex).l
                    XCTAssertLessThanOrEqual(lightness, 0.997, "\(preset.title) \(token.name) \(mode) quase-branco L=\(lightness)")
                    XCTAssertGreaterThanOrEqual(lightness, 0.10, "\(preset.title) \(token.name) \(mode) quase-preto L=\(lightness)")
                    XCTAssertLessThanOrEqual(lightness, 0.992, "\(preset.title) \(token.name) \(mode) quase-branco L=\(lightness)")
                }
            }
        }
        XCTAssertNotNil(PresetPalettes.palette(id: "acesso-total"), "Acesso Total keeps maximum contrast without pure black or white")
        for token in PaletteProject.defaultStudioPalette.tokens {
            for (mode, hex) in [("light", token.lightHex), ("dark", token.darkHex)] {
                XCTAssertNotEqual(hex, "#FFFFFF", "default \(token.name) \(mode)")
                XCTAssertNotEqual(hex, "#000000", "default \(token.name) \(mode)")
                let lightness = OKLCHConverter.oklch(from: hex).l
                XCTAssertTrue((0.10...0.997).contains(lightness), "default \(token.name) \(mode) quase-puro L=\(lightness)")
            }
        }
    }

    func testRenewedLightSurfacesAreNeverPureWhite() {
        for preset in PresetPalettes.renewed {
            for token in preset.project.tokens where token.role == .surface || token.role == .background {
                XCTAssertNotEqual(token.lightHex, "#FFFFFF", "\(preset.title) \(token.name)")
                XCTAssertLessThanOrEqual(OKLCHConverter.oklch(from: token.lightHex).l, 0.992, "\(preset.title) \(token.name) \(token.lightHex) quase-branco")
            }
            let tokens = Dictionary(uniqueKeysWithValues: preset.project.tokens.map { ($0.role, $0) })
            for isDark in [false, true] {
                let background = tokens[.background]?.hex(forDarkMode: isDark) ?? "#000000"
                let surface = tokens[.surface]?.hex(forDarkMode: isDark) ?? "#000000"
                XCTAssertGreaterThanOrEqual(contrast(surface, background), 1.25, "\(preset.title) \(isDark ? "dark" : "light") renovada surface/background")
                XCTAssertLessThanOrEqual(OKLCHConverter.oklch(from: surface).l, 0.992, "\(preset.title) \(isDark ? "dark" : "light") renovada surface quase-branca \(surface)")
            }
        }
    }

    func testNoiteVioletaFinalTokensForPageSync() throws {
        let preset = try XCTUnwrap(PresetPalettes.palette(id: "classica-noite-violeta"))
        let tokens = Dictionary(uniqueKeysWithValues: preset.project.tokens.map { ($0.role, $0) })
        let expected: [ColorToken.TokenRole: (String, String)] = [
            .background: ("#E9E0FF", "#1B1035"),
            .surface: ("#D0C7E6", "#2F254C"),
            .primary: ("#4C1D95", "#A78BFA"),
            .secondary: ("#3730A3", "#A5B4FC"),
            .accent: ("#92199E", "#F0ABFC"),
            .textPrimary: ("#1B1035", "#F1EAFF")
        ]
        for (role, pair) in expected {
            let token = try XCTUnwrap(tokens[role])
            XCTAssertEqual(token.lightHex, pair.0, "Noite Violeta \(role.rawValue) light")
            XCTAssertEqual(token.darkHex, pair.1, "Noite Violeta \(role.rawValue) dark")
        }
    }
}
