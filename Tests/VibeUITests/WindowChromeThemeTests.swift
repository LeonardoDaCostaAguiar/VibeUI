import XCTest
@testable import VibeUI

final class WindowChromeThemeTests: XCTestCase {
    private func deltaE(_ firstHex: String, _ secondHex: String) -> Double {
        let first = OKLCHConverter.oklch(from: firstHex)
        let second = OKLCHConverter.oklch(from: secondHex)
        let firstA = first.c * cos(first.h * .pi / 180)
        let firstB = first.c * sin(first.h * .pi / 180)
        let secondA = second.c * cos(second.h * .pi / 180)
        let secondB = second.c * sin(second.h * .pi / 180)
        return 100 * (pow(first.l - second.l, 2) + pow(firstA - secondA, 2) + pow(firstB - secondB, 2)).squareRoot()
    }

    func testEveryPaletteDerivesTintedSeparatedLadderInBothThemes() {
        let projects = PresetPalettes.all.map { ($0.id, $0.project) } + [("default", PaletteProject.defaultStudioPalette)]
        for (id, project) in projects {
            for isDark in [false, true] {
                let theme = WindowChromeTheme(tokens: project.tokens, isDark: isDark)
                let mode = isDark ? "dark" : "light"
                let steps: [(String, String)] = [
                    ("well", theme.wellHex),
                    ("background", theme.backgroundHex),
                    ("sidebar", theme.sidebarHex),
                    ("surface", theme.surfaceHex),
                    ("card", theme.cardHex),
                    ("elevated", theme.elevatedHex)
                ]
                for (name, hex) in steps {
                    let color = OKLCHConverter.oklch(from: hex)
                    XCTAssertNotEqual(hex, "#FFFFFF", "\(id) \(mode) \(name)")
                    XCTAssertNotEqual(hex, "#000000", "\(id) \(mode) \(name)")
                    if name == "background" {
                        let paletteHex = project.tokens.first { $0.role == .background }?.hex(forDarkMode: isDark)
                        XCTAssertEqual(hex, paletteHex, "\(id) \(mode) window background follows palette")
                    } else {
                        XCTAssertGreaterThanOrEqual(color.c, 0.008, "\(id) \(mode) \(name) chroma \(color.c)")
                    }
                    XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.textPrimaryHex, hex), 4.5, "\(id) \(mode) \(name)")
                    XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.textSecondaryHex, hex), 4.5, "\(id) \(mode) \(name)")
                }
                let lightnesses = steps.map { OKLCHConverter.oklch(from: $0.1).l }
                for index in 1..<steps.count {
                    XCTAssertTrue((0.0015...0.065).contains(abs(lightnesses[index] - lightnesses[index - 1])), "\(id) \(mode) \(steps[index].0) delta \(lightnesses[index] - lightnesses[index - 1])")
                }
                let direction = lightnesses[2] > lightnesses[1] ? 1.0 : -1.0
                XCTAssertLessThan(lightnesses[0], lightnesses[1], "\(id) \(mode) well abaixo do fundo")
                for index in 2..<steps.count {
                    XCTAssertGreaterThan((lightnesses[index] - lightnesses[index - 1]) * direction, 0, "\(id) \(mode) \(steps[index].0) direcao assinada delta \(lightnesses[index] - lightnesses[index - 1])")
                    XCTAssertGreaterThanOrEqual(deltaE(steps[index].1, steps[index - 1].1), 0.25, "\(id) \(mode) \(steps[index].0) degrau mensuravel DeltaE")
                }
                XCTAssertGreaterThan((lightnesses[5] - lightnesses[1]) * direction, 0, "\(id) \(mode) elevated na direcao da escada")
                XCTAssertNotEqual(theme.neumorphicHighlightHex, "#FFFFFF", "\(id) \(mode) highlight")
                XCTAssertNotEqual(theme.neumorphicShadowHex, "#000000", "\(id) \(mode) shadow")
                XCTAssertGreaterThanOrEqual(OKLCHConverter.oklch(from: theme.neumorphicHighlightHex).l - OKLCHConverter.oklch(from: theme.cardHex).l, isDark ? 0.02 : 0.025, "\(id) \(mode) highlight separation")
                XCTAssertGreaterThanOrEqual(OKLCHConverter.oklch(from: theme.backgroundHex).l - OKLCHConverter.oklch(from: theme.neumorphicShadowHex).l, isDark ? 0.09 : 0.16, "\(id) \(mode) shadow separation")
                XCTAssertGreaterThanOrEqual(OKLCHConverter.oklch(from: theme.neumorphicHighlightHex).c, 0.005, "\(id) \(mode) highlight chroma")
                XCTAssertGreaterThanOrEqual(OKLCHConverter.oklch(from: theme.neumorphicShadowHex).c, 0.015, "\(id) \(mode) shadow chroma")
                XCTAssertLessThanOrEqual(OKLCHConverter.oklch(from: theme.borderHex).c, 0.021, "\(id) \(mode) border chroma")
                XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.borderHex, theme.backgroundHex), 1.5, "\(id) \(mode) border")
                XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.borderHex, theme.cardHex), 1.4, "\(id) \(mode) border card")
            }
        }
    }

    func testSwitchingPaletteChangesWindowPerceptiblyByDeltaE() {
        for isDark in [false, true] {
            let mode = isDark ? "dark" : "light"
            let themes = PresetPalettes.all.map { WindowChromeTheme(tokens: $0.project.tokens, isDark: isDark) }
            for firstIndex in themes.indices {
                for secondIndex in themes.indices where secondIndex > firstIndex {
                    let first = themes[firstIndex]
                    let second = themes[secondIndex]
                    let parts = [
                        deltaE(first.backgroundHex, second.backgroundHex),
                        deltaE(first.sidebarHex, second.sidebarHex),
                        deltaE(first.surfaceHex, second.surfaceHex),
                        deltaE(first.cardHex, second.cardHex),
                        deltaE(first.elevatedHex, second.elevatedHex),
                        deltaE(first.accentHex, second.accentHex),
                        deltaE(first.secondaryAccentHex, second.secondaryAccentHex),
                        deltaE(first.textPrimaryHex, second.textPrimaryHex)
                    ]
                    let rmsDelta = (parts.map { $0 * $0 }.reduce(0, +) / Double(parts.count)).squareRoot()
                    XCTAssertGreaterThanOrEqual(rmsDelta, 2.3, "DeltaE RMS fundo/escada/accent/secundario/texto >= 2.3, o JND: \(mode) \(PresetPalettes.all[firstIndex].id) x \(PresetPalettes.all[secondIndex].id) \(rmsDelta)")
                }
            }
        }
    }

    func testSolidBackgroundAutoCalculatesReadableTextAndIconColors() {
        let tokens = PaletteProject.defaultStudioPalette.tokens
        let solids = ["#FF0000", "#00FF00", "#0000FF", "#FFFF00", "#FF00FF", "#00FFFF", "#808080", "#F5C518", "#123456", "#9A3B1C", "#4F6128", "#FFFFFF", "#000000"]
        for hex in solids {
            for isDark in [false, true] {
                let theme = WindowChromeTheme(tokens: tokens, isDark: isDark, solidBackgroundHex: hex)
                let surfaces = [theme.backgroundHex, theme.sidebarHex, theme.surfaceHex, theme.cardHex, theme.elevatedHex, theme.wellHex]
                for surface in surfaces {
                    XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.textPrimaryHex, surface), 4.5, "\(hex) dark=\(isDark) texto primario sobre \(surface)")
                    XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.textSecondaryHex, surface), 4.5, "\(hex) dark=\(isDark) texto secundario sobre \(surface)")
                    XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.accentTextHex, surface), 4.5, "\(hex) dark=\(isDark) texto accent sobre \(surface)")
                    XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.accentHex, surface), 3.0, "\(hex) dark=\(isDark) icone accent sobre \(surface)")
                    XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.secondaryAccentHex, surface), 3.0, "\(hex) dark=\(isDark) icone secundario sobre \(surface)")
                }
                XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.onAccentHex, theme.accentHex), 4.5, "\(hex) dark=\(isDark) texto sobre accent")
                XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.onSecondaryAccentHex, theme.secondaryAccentHex), 4.5, "\(hex) dark=\(isDark) texto sobre secundario")
            }
            let lightRequest = WindowChromeTheme(tokens: tokens, isDark: false, solidBackgroundHex: hex)
            let darkRequest = WindowChromeTheme(tokens: tokens, isDark: true, solidBackgroundHex: hex)
            XCTAssertEqual(lightRequest.isDark, darkRequest.isDark, "\(hex) modo efetivo segue a luminancia do solido, nao o pedido")
            XCTAssertEqual(lightRequest.textPrimaryHex, darkRequest.textPrimaryHex, "\(hex) texto automatico igual nos dois pedidos")
        }
    }

    func testBrandIconTakesSolidColorAndReturnsToPaletteGradient() {
        let tokens = PaletteProject.defaultStudioPalette.tokens
        for isDark in [false, true] {
            let paletteTheme = WindowChromeTheme(tokens: tokens, isDark: isDark)
            XCTAssertEqual(paletteTheme.brandIconHexes.count, 3, "sem solido o icone mantem o gradiente da paleta")
            XCTAssertGreaterThan(Set(paletteTheme.brandIconHexes).count, 1, "gradiente da paleta tem mais de uma cor")
            for hex in ["#FF0000", "#123456", "#F5C518", "#808080", "#FFFFFF", "#000000"] {
                let solidTheme = WindowChromeTheme(tokens: tokens, isDark: isDark, solidBackgroundHex: hex)
                XCTAssertEqual(solidTheme.brandIconHexes, [hex, hex], "com solido o icone assume a cor selecionada, sem gradiente")
                XCTAssertGreaterThanOrEqual(
                    WindowChromeTheme.contrastRatio(solidTheme.brandIconForegroundHex, hex),
                    4.5,
                    "glifo do icone legivel sobre \(hex) dark=\(isDark)"
                )
            }
        }
    }

    func testSolidNearPureBackgroundsAreClampedFarFromPure() {
        let tokens = PaletteProject.defaultStudioPalette.tokens
        let nearWhite = ["#FFFFFF", "#FEFEFE", "#FDFDFD", "#FFFEFE", "#FEFDFE"]
        let nearBlack = ["#000000", "#010101", "#020202", "#030303", "#010000", "#000101"]
        for (hexes, pure) in [(nearWhite, "#FFFFFF"), (nearBlack, "#000000")] {
            for hex in hexes {
                for isDark in [false, true] {
                    let mode = isDark ? "dark" : "light"
                    let theme = WindowChromeTheme(tokens: tokens, isDark: isDark, solidBackgroundHex: hex)
                    XCTAssertNotEqual(theme.backgroundHex, hex, "fundo solido quase-puro \(hex) \(mode) nao pode passar direto")
                    XCTAssertNotEqual(theme.backgroundHex, pure, "fundo solido quase-puro \(hex) \(mode) nao pode virar puro")
                    XCTAssertGreaterThanOrEqual(deltaE(theme.backgroundHex, pure), 1.5, "fundo solido \(hex) \(mode) longe do puro por DeltaE: \(theme.backgroundHex)")
                    let lightness = OKLCHConverter.oklch(from: theme.backgroundHex).l
                    XCTAssertLessThanOrEqual(lightness, 0.99, "fundo solido \(hex) \(mode) L=\(lightness)")
                    XCTAssertGreaterThanOrEqual(lightness, 0.10, "fundo solido \(hex) \(mode) L=\(lightness)")
                    XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.textPrimaryHex, theme.backgroundHex), 4.5, "fundo solido \(hex) \(mode) texto legivel")
                }
            }
        }
        for hex in ["#FF0000", "#123456", "#F5C518", "#F8F8F8", "#101010"] {
            for isDark in [false, true] {
                let theme = WindowChromeTheme(tokens: tokens, isDark: isDark, solidBackgroundHex: hex)
                XCTAssertEqual(theme.backgroundHex, hex, "fundo solido nao quase-puro \(hex) dark=\(isDark) fica exato")
            }
        }
    }

    func testCodeBlocksAreSolidBlackWithReadableSyntaxInEveryTheme() {
        let projects = PresetPalettes.all.map { ($0.id, $0.project) } + [("default", PaletteProject.defaultStudioPalette)]
        for (id, project) in projects {
            for isDark in [false, true] {
                for solid in [nil, "#FFCC00", "#123456"] as [String?] {
                    let theme = WindowChromeTheme(tokens: project.tokens, isDark: isDark, solidBackgroundHex: solid)
                    XCTAssertEqual(theme.codeBackgroundHex, SwiftSyntaxHighlighter.backgroundHex, id)
                    XCTAssertEqual(theme.codeTextHex, SwiftSyntaxHighlighter.baseHex, id)
                    XCTAssertGreaterThanOrEqual(
                        WindowChromeTheme.contrastRatio(theme.codeTextHex, theme.codeBackgroundHex),
                        4.5,
                        id
                    )
                }
            }
        }
        for hex in SwiftSyntaxHighlighter.allForegroundHexes {
            XCTAssertGreaterThanOrEqual(
                WindowChromeTheme.contrastRatio(hex, SwiftSyntaxHighlighter.backgroundHex),
                4.5,
                hex
            )
        }
    }

    func testSyntaxHighlighterPreservesCodeAndColorsTokens() {
        let code = "struct Card: View { // titulo\n    let title = \"Ola\"\n    var body: some View { Text(title).padding(16) }\n}"
        let highlighted = SwiftSyntaxHighlighter.highlighted(code)
        XCTAssertEqual(String(highlighted.characters), code)
        let colors = Set(highlighted.runs.compactMap { $0.foregroundColor })
        XCTAssertGreaterThanOrEqual(colors.count, 5)
    }
}
