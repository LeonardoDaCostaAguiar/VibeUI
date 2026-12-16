import XCTest
@testable import VibeUI

final class Round1617Tests: XCTestCase {
    func testExactlySixTokensWithCanonicalRoles() {
        let project = PaletteProject.defaultStudioPalette
        XCTAssertEqual(project.tokens.count, 6)
        XCTAssertEqual(Set(project.tokens.map(\.role)), Set(ColorToken.TokenRole.allCases))
        XCTAssertEqual(ColorToken.TokenRole.allCases.count, 6)
        for preset in PresetPalettes.all {
            XCTAssertEqual(preset.project.tokens.count, 6, preset.title)
            XCTAssertEqual(Set(preset.project.tokens.map(\.role)), Set(ColorToken.TokenRole.allCases), preset.title)
        }
    }

    func testSixTokenPersistenceRoundTrip() throws {
        let project = PaletteProject.defaultStudioPalette
        let data = try JSONEncoder().encode(project)
        let decoded = try JSONDecoder().decode(PaletteProject.self, from: data)
        XCTAssertEqual(decoded, project)
        XCTAssertEqual(decoded.tokens.count, 6)
    }

    func testDerivedExportColorsOnAndStates() throws {
        let brands: [(role: ColorToken.TokenRole, baseName: String, onName: String, lightHex: String, darkHex: String)] = [
            (.primary, "primary", "onPrimary", "#3A6EA5", "#7FA8C9"),
            (.secondary, "secondary", "onSecondary", "#2E7D6B", "#6FAE9E"),
            (.accent, "accent", "onAccent", "#B5651D", "#D69A5D")
        ]
        let project = PaletteProject(
            title: "Derived states",
            tokens: brands.map {
                ColorToken(name: $0.baseName, lightHex: $0.lightHex, darkHex: $0.darkHex, role: $0.role)
            } + [
                ColorToken(name: "canvasBackground", lightHex: "#F4F1EA", darkHex: "#171512", role: .background),
                ColorToken(name: "baseSurface", lightHex: "#FBF9F4", darkHex: "#211E1A", role: .surface),
                ColorToken(name: "textPrimary", lightHex: "#1C1A17", darkHex: "#F2EEE6", role: .textPrimary)
            ]
        )
        let derived = DerivedExportColors.all(project: project)
        XCTAssertEqual(
            derived.map(\.name),
            ["onPrimary", "primaryHover", "primaryActive",
             "onSecondary", "secondaryHover", "secondaryActive",
             "onAccent", "accentHover", "accentActive"]
        )
        let derivedByName = Dictionary(uniqueKeysWithValues: derived.map { ($0.name, $0) })
        func hueDistance(_ first: Double, _ second: Double) -> Double {
            let raw = abs(first - second).truncatingRemainder(dividingBy: 360)
            return min(raw, 360 - raw)
        }
        for brand in brands {
            let on = try XCTUnwrap(derivedByName[brand.onName], brand.onName)
            for (baseHex, onHex) in [(brand.lightHex, on.lightHex), (brand.darkHex, on.darkHex)] {
                XCTAssertTrue(onHex == "#000000" || onHex == "#FFFFFF", "\(brand.onName) \(onHex)")
                let other = onHex == "#000000" ? "#FFFFFF" : "#000000"
                XCTAssertGreaterThanOrEqual(
                    WCAGAuditor.contrastRatio(hex1: onHex, hex2: baseHex),
                    WCAGAuditor.contrastRatio(hex1: other, hex2: baseHex),
                    "\(brand.onName) over \(baseHex)"
                )
            }
            for (suffix, lightDelta, darkDelta) in [("Hover", -0.045, 0.045), ("Active", -0.09, 0.09)] {
                let state = try XCTUnwrap(derivedByName[brand.baseName + suffix], brand.baseName + suffix)
                for (baseHex, stateHex, delta) in [
                    (brand.lightHex, state.lightHex, lightDelta),
                    (brand.darkHex, state.darkHex, darkDelta)
                ] {
                    let base = OKLCHConverter.oklch(from: baseHex)
                    let shifted = OKLCHConverter.oklch(from: stateHex)
                    XCTAssertEqual(
                        shifted.l - base.l, delta, accuracy: 0.004,
                        "\(brand.baseName)\(suffix) \(baseHex) -> \(stateHex)"
                    )
                    XCTAssertLessThanOrEqual(
                        hueDistance(shifted.h, base.h), 5,
                        "\(brand.baseName)\(suffix) hue \(base.h) -> \(shifted.h)"
                    )
                }
            }
        }
    }

    func testDerivedColorsReachSwiftUICSSAndJSONExports() throws {
        let project = PaletteProject.defaultStudioPalette
        let animation = try XCTUnwrap(FullScreenAnimationPreset.allPresets.first)
        let interaction = try XCTUnwrap(MicroInteractionPreset.allPresets.first)
        let snippet = CodeExportGenerator.generateSwiftUIPaletteSnippet(project: project)
        for name in ["onPrimary", "onSecondary", "onAccent", "primaryHover", "primaryActive", "accentHover"] {
            XCTAssertTrue(snippet.contains("static let \(name) ="), name)
        }
        let css = CodeExportGenerator.generate(project: project, format: .cssVariables, selectedAnimation: animation, selectedInteraction: interaction)
        for slug in ["--cc-on-primary:", "--cc-on-secondary:", "--cc-on-accent:", "--cc-primary-hover:", "--cc-accent-active:"] {
            XCTAssertTrue(css.contains(slug), slug)
        }
        let json = CodeExportGenerator.generate(project: project, format: .jsonTokens, selectedAnimation: animation, selectedInteraction: interaction)
        let parsed = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
        let tokens = try XCTUnwrap(parsed["tokens"] as? [String: Any])
        let derived = try XCTUnwrap(parsed["derived"] as? [String: Any])
        XCTAssertEqual(tokens.count, 6)
        XCTAssertEqual(derived.count, 9)
        XCTAssertNotNil(derived["onPrimary"])
    }

    func testEveryPresetExportBodyIsDistinctAndCarriesPaletteColors() {
        let project = PaletteProject(
            title: "Export colors",
            tokens: [
                ColorToken(name: "brandPrimary", lightHex: "#FFEEDD", darkHex: "#112233", role: .primary),
                ColorToken(name: "brandSecondary", lightHex: "#DDEEFF", darkHex: "#445566", role: .secondary),
                ColorToken(name: "brandAccent", lightHex: "#EEFFDD", darkHex: "#778899", role: .accent),
                ColorToken(name: "canvasBackground", lightHex: "#F4F1EA", darkHex: "#171512", role: .background),
                ColorToken(name: "baseSurface", lightHex: "#FBF9F4", darkHex: "#211E1A", role: .surface),
                ColorToken(name: "textPrimary", lightHex: "#1C1A17", darkHex: "#F2EEE6", role: .textPrimary)
            ]
        )
        let primaryLiteral = "Color(red: 0.0667, green: 0.1333, blue: 0.2000)"
        let secondaryLiteral = "Color(red: 0.2667, green: 0.3333, blue: 0.4000)"
        let accentLiteral = "Color(red: 0.4667, green: 0.5333, blue: 0.6000)"
        func normalizedBody(_ snippet: String) -> String {
            snippet.split(separator: "\n", omittingEmptySubsequences: false).compactMap { line -> String? in
                let text = String(line)
                let metadataMarkers = [
                    "animationTitle", "animationKind", "animationCategory",
                    "interactionTitle", "interactionKind", "interactionCategory",
                    "sourceReference", "let engine =", "NOTE:", "approximation of"
                ]
                if metadataMarkers.contains(where: { text.contains($0) }) {
                    return nil
                }
                if text.hasPrefix("struct ") {
                    return "struct PresetView"
                }
                return text
            }.joined(separator: "\n")
        }
        var animationBodies: [String: Int] = [:]
        for preset in FullScreenAnimationPreset.allPresets {
            let snippet = CodeExportGenerator.generateSwiftUIAnimationSnippet(
                project: project, animation: preset, speed: 1
            )
            XCTAssertTrue(snippet.contains("import SwiftUI"), "animation \(preset.id)")
            XCTAssertTrue(snippet.contains(primaryLiteral), "animation \(preset.id) primary color")
            XCTAssertTrue(snippet.contains(secondaryLiteral), "animation \(preset.id) secondary color")
            XCTAssertTrue(snippet.contains(accentLiteral), "animation \(preset.id) accent color")
            XCTAssertFalse(snippet.contains("__COLORS__"), "animation \(preset.id)")
            let body = normalizedBody(snippet)
            if let other = animationBodies[body] {
                XCTFail("animation presets \(other) and \(preset.id) export the same body")
            }
            animationBodies[body] = preset.id
        }
        XCTAssertEqual(animationBodies.count, FullScreenAnimationPreset.allPresets.count)
        var interactionBodies: [String: Int] = [:]
        for preset in MicroInteractionPreset.allPresets {
            let snippet = CodeExportGenerator.generateSwiftUIMicroInteractionSnippet(
                project: project, interaction: preset
            )
            XCTAssertTrue(snippet.contains("import SwiftUI"), "interaction \(preset.id)")
            XCTAssertTrue(snippet.contains(primaryLiteral), "interaction \(preset.id) primary color")
            XCTAssertTrue(snippet.contains(secondaryLiteral), "interaction \(preset.id) secondary color")
            XCTAssertFalse(snippet.contains("__COLORS__"), "interaction \(preset.id)")
            let body = normalizedBody(snippet)
            if let other = interactionBodies[body] {
                XCTFail("interaction presets \(other) and \(preset.id) export the same body")
            }
            interactionBodies[body] = preset.id
        }
        XCTAssertEqual(interactionBodies.count, MicroInteractionPreset.allPresets.count)
    }

    func testViceCityAndNightExactHexesAndContrast() throws {
        let expected: [String: [ColorToken.TokenRole: (String, String)]] = [
            "vice-city": [
                .primary: ("#A4136B", "#FF7AB0"), .secondary: ("#01616A", "#35E2E6"),
                .accent: ("#9F330F", "#FFA948"), .background: ("#F5D9BE", "#1E002E"),
                .surface: ("#FFF8EE", "#361A4D"), .textPrimary: ("#240038", "#FFF1DC")
            ],
            "vice-city-night": [
                .primary: ("#5B21B6", "#C77DFF"), .secondary: ("#015E74", "#35E2E6"),
                .accent: ("#A01E68", "#FA64A8"), .background: ("#DFD6F9", "#0C0D1B"),
                .surface: ("#F8F5FF", "#24253B"), .textPrimary: ("#171233", "#FFF1DC")
            ]
        ]
        for (id, roles) in expected {
            let preset = try XCTUnwrap(PresetPalettes.palette(id: id))
            XCTAssertEqual(preset.collection, .renewed, id)
            let tokens = Dictionary(uniqueKeysWithValues: preset.project.tokens.map { ($0.role, $0) })
            for (role, pair) in roles {
                let token = try XCTUnwrap(tokens[role])
                XCTAssertEqual(token.lightHex, pair.0, "\(id) \(role.rawValue) light")
                XCTAssertEqual(token.darkHex, pair.1, "\(id) \(role.rawValue) dark")
            }
            for isDark in [false, true] {
                func hex(_ role: ColorToken.TokenRole) -> String {
                    tokens[role]?.hex(forDarkMode: isDark) ?? "#000000"
                }
                var worst = Double.greatestFiniteMagnitude
                for foreground in [ColorToken.TokenRole.textPrimary] {
                    for surface in [ColorToken.TokenRole.background, .surface] {
                        worst = min(worst, WCAGAuditor.contrastRatio(hex1: hex(foreground), hex2: hex(surface)))
                    }
                }
                for foreground in [ColorToken.TokenRole.primary, .secondary, .accent] {
                    for surface in [ColorToken.TokenRole.background, .surface] {
                        worst = min(worst, WCAGAuditor.contrastRatio(hex1: hex(foreground), hex2: hex(surface)))
                    }
                }
                XCTAssertGreaterThanOrEqual(worst, 5.2, "\(id) dark=\(isDark) worst=\(worst)")
            }
        }
        XCTAssertEqual(PresetPalettes.renewed.count, 14)
        XCTAssertEqual(PresetPalettes.classic.count, 14)
        XCTAssertEqual(Set(PresetPalettes.all.map(\.title)).count, 28)
        XCTAssertEqual(PresetPalettes.palette(id: "mono-violeta")?.collection, .classic)
        XCTAssertEqual(PresetPalettes.palette(id: "classica-night-vice-city")?.title, "Night Vice City")
    }

    private struct LegacyRoleFixture {
        let legacyRole: String
        let expectedRole: ColorToken.TokenRole
        let lightHex: String
        let darkHex: String
    }

    private var legacyRoleFixtures: [LegacyRoleFixture] {
        [
            LegacyRoleFixture(legacyRole: "Primary", expectedRole: .primary, lightHex: "#7A1F1F", darkHex: "#F2A9A9"),
            LegacyRoleFixture(legacyRole: "Secondary", expectedRole: .secondary, lightHex: "#1F7A4D", darkHex: "#A9F2C4"),
            LegacyRoleFixture(legacyRole: "Accent", expectedRole: .accent, lightHex: "#1F4D7A", darkHex: "#A9CFF2"),
            LegacyRoleFixture(legacyRole: "Accent 2", expectedRole: .accent, lightHex: "#7A5A1F", darkHex: "#F2D8A9"),
            LegacyRoleFixture(legacyRole: "Background", expectedRole: .background, lightHex: "#F5EFE0", darkHex: "#201A12"),
            LegacyRoleFixture(legacyRole: "Overlay", expectedRole: .background, lightHex: "#E0F5EF", darkHex: "#12201A"),
            LegacyRoleFixture(legacyRole: "Surface", expectedRole: .surface, lightHex: "#FAF7F2", darkHex: "#2A2622"),
            LegacyRoleFixture(legacyRole: "Elevated Surface", expectedRole: .surface, lightHex: "#F2EAF7", darkHex: "#221A2E"),
            LegacyRoleFixture(legacyRole: "Card", expectedRole: .surface, lightHex: "#EAF7F2", darkHex: "#1A2E26"),
            LegacyRoleFixture(legacyRole: "Border", expectedRole: .surface, lightHex: "#E8E8E8", darkHex: "#3A3A3A"),
            LegacyRoleFixture(legacyRole: "Text Primary", expectedRole: .textPrimary, lightHex: "#14181F", darkHex: "#EDF1F7"),
            LegacyRoleFixture(legacyRole: "Text Secondary", expectedRole: .textPrimary, lightHex: "#4A5261", darkHex: "#B9C2D0"),
            LegacyRoleFixture(legacyRole: "Muted", expectedRole: .textPrimary, lightHex: "#6B7280", darkHex: "#8A919C"),
            LegacyRoleFixture(legacyRole: "Success", expectedRole: .accent, lightHex: "#1E7A34", darkHex: "#7FE39A"),
            LegacyRoleFixture(legacyRole: "Warning", expectedRole: .accent, lightHex: "#9A6B00", darkHex: "#FFD34D"),
            LegacyRoleFixture(legacyRole: "Error", expectedRole: .accent, lightHex: "#B3261E", darkHex: "#FF8A80"),
            LegacyRoleFixture(legacyRole: "Info", expectedRole: .accent, lightHex: "#0B57D0", darkHex: "#8AB4F8")
        ]
    }

    private func decodeLegacyProject(
        fixtures: [LegacyRoleFixture],
        useSolidBackground: Bool = false,
        customBackgroundHex: String = "#FF0000"
    ) throws -> PaletteProject {
        let tokenJSON = fixtures.enumerated().map { index, fixture in
            "{\"id\":\"00000000-0000-4000-8000-\(String(format: "%012d", index + 1))\",\"name\":\"legacy-\(fixture.legacyRole)\",\"lightHex\":\"\(fixture.lightHex)\",\"darkHex\":\"\(fixture.darkHex)\",\"role\":\"\(fixture.legacyRole)\"}"
        }.joined(separator: ",")
        let json = "{\"id\":\"11111111-1111-4111-8111-111111111111\",\"title\":\"Legacy\",\"tokens\":[\(tokenJSON)],\"useSolidBackground\":\(useSolidBackground),\"customBackgroundHex\":\"\(customBackgroundHex)\",\"revision\":3}"
        return try JSONDecoder().decode(PaletteProject.self, from: Data(json.utf8))
    }

    func testEachLegacyRoleMigratesToItsCanonicalRoleWithItsOwnHexes() throws {
        XCTAssertEqual(Set(legacyRoleFixtures.map(\.lightHex)).count, legacyRoleFixtures.count)
        XCTAssertEqual(Set(legacyRoleFixtures.map(\.darkHex)).count, legacyRoleFixtures.count)
        for fixture in legacyRoleFixtures {
            let decoded = try decodeLegacyProject(fixtures: [fixture])
            XCTAssertEqual(decoded.tokens.count, 6, fixture.legacyRole)
            let migrated = try XCTUnwrap(
                decoded.tokens.first { $0.role == fixture.expectedRole },
                fixture.legacyRole
            )
            XCTAssertEqual(migrated.name, "legacy-\(fixture.legacyRole)", fixture.legacyRole)
            XCTAssertEqual(migrated.lightHex, fixture.lightHex, fixture.legacyRole)
            XCTAssertEqual(migrated.darkHex, fixture.darkHex, fixture.legacyRole)
        }
    }

    func testLegacyFifteenTokenProjectKeepsFirstTokenPerCanonicalRole() throws {
        let fifteen = legacyRoleFixtures.filter { $0.legacyRole != "Accent 2" && $0.legacyRole != "Muted" }
        XCTAssertEqual(fifteen.count, 15)
        let decoded = try decodeLegacyProject(fixtures: fifteen, useSolidBackground: true)
        XCTAssertEqual(decoded.tokens.count, 6)
        XCTAssertEqual(Set(decoded.tokens.map(\.role)), Set(ColorToken.TokenRole.allCases))
        let expectedKept: [ColorToken.TokenRole: String] = [
            .primary: "Primary", .secondary: "Secondary", .accent: "Accent",
            .background: "Background", .surface: "Surface", .textPrimary: "Text Primary"
        ]
        for (role, legacyRole) in expectedKept {
            let fixture = try XCTUnwrap(fifteen.first { $0.legacyRole == legacyRole })
            let kept = try XCTUnwrap(decoded.tokens.first { $0.role == role }, legacyRole)
            XCTAssertEqual(kept.name, "legacy-\(legacyRole)", legacyRole)
            XCTAssertEqual(kept.lightHex, fixture.lightHex, legacyRole)
            XCTAssertEqual(kept.darkHex, fixture.darkHex, legacyRole)
        }
        XCTAssertEqual(decoded.title, "Legacy")
        XCTAssertEqual(decoded.revision, 3)
    }

    func testDecisionLegacySolidWithoutExplicitMarkerMigratesOffButKeepsColor() throws {
        let decoded = try decodeLegacyProject(
            fixtures: Array(legacyRoleFixtures.prefix(6)),
            useSolidBackground: true,
            customBackgroundHex: "#123ABC"
        )
        XCTAssertFalse(decoded.solidBackgroundExplicitlyChosen)
        XCTAssertFalse(
            decoded.useSolidBackground,
            "decisao atual: solido legado sem marker de escolha explicita migra desligado"
        )
        XCTAssertEqual(
            decoded.customBackgroundHex, "#123ABC",
            "a cor escolhida fica guardada para um enable explicito futuro"
        )
    }

    func testExplicitSolidChoiceSurvivesRoundTrip() throws {
        var project = PaletteProject.defaultStudioPalette
        project.useSolidBackground = true
        project.solidBackgroundExplicitlyChosen = true
        project.customBackgroundHex = "#123456"
        let decoded = try JSONDecoder().decode(PaletteProject.self, from: JSONEncoder().encode(project))
        XCTAssertTrue(decoded.useSolidBackground)
        XCTAssertTrue(decoded.solidBackgroundExplicitlyChosen)
        XCTAssertEqual(decoded.customBackgroundHex, "#123456")
        XCTAssertEqual(decoded.tokens.count, 6)
    }

    @MainActor
    func testFreshViewModelStartsWithSolidBackgroundOff() {
        let viewModel = StudioViewModel()
        XCTAssertFalse(viewModel.project.useSolidBackground)
        XCTAssertEqual(viewModel.project.tokens.count, 6)
        let background = viewModel.project.tokens.first { $0.role == .background }
        XCTAssertEqual(viewModel.windowChromeTheme.backgroundHex, background?.lightHex)
        XCTAssertEqual(viewModel.windowChromeTheme(isDark: true).backgroundHex, background?.darkHex)
    }
}
