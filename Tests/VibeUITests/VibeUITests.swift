import XCTest
import AppKit
import SwiftUI
@testable import VibeUI

final class VibeUITests: XCTestCase {
    func testCIELABRoundTrip() {
        let lab = CIELABConverter.rgbToLab(r: 0.145, g: 0.388, b: 0.921)
        let rgb = CIELABConverter.labToRgb(l: lab.l, a: lab.a, b: lab.b)
        XCTAssertEqual(rgb.r, 0.145, accuracy: 0.02)
        XCTAssertEqual(rgb.g, 0.388, accuracy: 0.02)
        XCTAssertEqual(rgb.b, 0.921, accuracy: 0.02)
    }

    func testOKLCHRoundTrip() {
        let oklch = OKLCHConverter.rgbToOklch(r: 0.114, g: 0.306, b: 0.847)
        let rgb = OKLCHConverter.oklchToRgb(oklch)
        XCTAssertEqual(rgb.r, 0.114, accuracy: 0.01)
        XCTAssertEqual(rgb.g, 0.306, accuracy: 0.01)
        XCTAssertEqual(rgb.b, 0.847, accuracy: 0.01)
    }

    func testHexNormalizationValidation() {
        XCTAssertEqual(ColorHexConverter.normalize("abc"), "#AABBCC")
        XCTAssertEqual(ColorHexConverter.normalize("#1e293b"), "#1E293B")
        XCTAssertEqual(ColorHexConverter.normalize("ZZZZZZ"), "#2563EB")
        XCTAssertEqual(ColorHexConverter.normalize("12"), "#2563EB")
    }

    func testHexNormalizationHandlesAlphaAndPaddedInput() {
        XCTAssertEqual(ColorHexConverter.normalize("#abcd"), "#AABBCC")
        XCTAssertEqual(ColorHexConverter.normalize("#1E293BFF"), "#1E293B")
        XCTAssertEqual(ColorHexConverter.normalize("  #fff  "), "#FFFFFF")

        let black = ColorHexConverter.rgb(from: "#000000")
        XCTAssertEqual(black.r, 0.0, accuracy: 0.0001)
        XCTAssertEqual(black.g, 0.0, accuracy: 0.0001)
        XCTAssertEqual(black.b, 0.0, accuracy: 0.0001)

        let white = ColorHexConverter.rgb(from: "ffffff")
        XCTAssertEqual(white.r, 1.0, accuracy: 0.0001)
        XCTAssertEqual(white.b, 1.0, accuracy: 0.0001)
    }

    func testWCAGHighContrastAndEnforcement() {
        let ratio = WCAGAuditor.contrastRatio(hex1: "#FFFFFF", hex2: "#000000")
        XCTAssertEqual(ratio, 21.0, accuracy: 0.05)

        let enforcedDark = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: "#334155",
            againstBackgroundHex: "#0B0E14",
            minimumRatio: 4.5,
            preferLighter: true
        )
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: enforcedDark, hex2: "#0B0E14"), 4.5)
    }

    func testEnforceWCAGContrastFallsBackToOppositeDirection() {
        let onLight = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: "#F1F5F9",
            againstBackgroundHex: "#F8FAFC",
            minimumRatio: 4.5,
            preferLighter: true
        )
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: onLight, hex2: "#F8FAFC"), 4.5)

        let onDark = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: "#1E293B",
            againstBackgroundHex: "#0B0E14",
            minimumRatio: 4.5,
            preferLighter: false
        )
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: onDark, hex2: "#0B0E14"), 4.5)
    }

    func testUniquePresetsAndCounts() {
        let animations = FullScreenAnimationPreset.allPresets
        XCTAssertEqual(animations.count, 100)
        XCTAssertEqual(Set(animations.map(\.kind)).count, 100)
        XCTAssertEqual(Set(animations.map(\.title)).count, 100)

        let interactions = MicroInteractionPreset.allPresets
        XCTAssertEqual(interactions.count, 85)
        XCTAssertEqual(Set(interactions.map(\.kind)).count, 85)
        XCTAssertEqual(Set(interactions.map(\.title)).count, 85)

        let transitions = TransitionPreset.all
        XCTAssertEqual(transitions.count, 105)
        XCTAssertEqual(Set(transitions.map(\.motion)).count, 105)
        XCTAssertEqual(Set(transitions.map { $0.localizedTitle(language: .en) }).count, 105)
    }

    func testCodeExportIncludesLightDarkAndDynamicSlug() {
        var project = PaletteProject.defaultStudioPalette
        if let idx = project.tokens.firstIndex(where: { $0.role == .background }) {
            project.tokens[idx].name = "customBgCanvas"
        }
        let css = CodeExportGenerator.generate(
            project: project,
            format: .cssVariables,
            selectedAnimation: FullScreenAnimationPreset.allPresets[0],
            selectedInteraction: MicroInteractionPreset.allPresets[0]
        )
        XCTAssertTrue(css.contains("light-dark("))
        XCTAssertTrue(css.contains("--cc-canvas-bg: var(--cc-custom-bg-canvas,"))
    }

    func testMapKitAndSwiftUISnippetGeneration() {
        let project = PaletteProject.defaultStudioPalette
        let config = StudioMapConfiguration(
            latitude: 37.33182,
            longitude: -122.03118,
            style: .standard,
            is3D: true,
            showTraffic: true,
            showPOI: true,
            distance: 950,
            pitch: 58,
            heading: 28
        )
        let mapCode = CodeExportGenerator.generateSwiftUIMapKitSnippet(project: project, config: config)
        XCTAssertTrue(mapCode.contains("import MapKit"))
        XCTAssertTrue(mapCode.contains("37.33182"))
        XCTAssertTrue(mapCode.contains("-122.03118"))
        XCTAssertTrue(mapCode.contains(".realistic"))
        XCTAssertTrue(mapCode.contains("showsTraffic: true"))

        let paletteCode = CodeExportGenerator.generateSwiftUIPaletteSnippet(project: project)
        XCTAssertTrue(paletteCode.contains("enum VibeUIPalette"))
    }

    func testMapSnippetShipsHexInitializerAndHonoursStyle() {
        let project = PaletteProject.defaultStudioPalette
        let config = StudioMapConfiguration(
            latitude: 1,
            longitude: 2,
            style: .hybrid,
            is3D: false,
            showTraffic: true,
            showPOI: false,
            distance: 500,
            pitch: 10,
            heading: 20
        )
        let code = CodeExportGenerator.generateSwiftUIMapKitSnippet(project: project, config: config)
        XCTAssertTrue(code.contains(".hybrid(elevation: .flat"))
        XCTAssertTrue(code.contains("pointsOfInterest: .excludingAll"))
        XCTAssertTrue(code.contains("showsTraffic: true"))
        XCTAssertTrue(code.contains("init(hex: String)"), "snippet must define the Color(hex:) helper it calls")
    }

    func testPaletteSnippetIsSelfContainedAndSanitizesIdentifiers() {
        var project = PaletteProject.defaultStudioPalette
        project.tokens[0].name = "123 - weird name"
        let code = CodeExportGenerator.generateSwiftUIPaletteSnippet(project: project)
        XCTAssertTrue(code.contains("static func adaptive("), "snippet must ship the Color.adaptive helper")
        XCTAssertTrue(code.contains("color123weirdname"), "token names must be sanitized into identifiers")
        XCTAssertFalse(code.contains("static let 123"))
    }

    func testEveryExportFormatProducesRealContent() {
        let project = PaletteProject.defaultStudioPalette
        let animation = FullScreenAnimationPreset.allPresets[0]
        let interaction = MicroInteractionPreset.allPresets[0]

        let expectedMarker: [ExportFormat: String] = [
            .swiftUI: "VibeUITokens",
            .metalAndPhysics: "VibeUIMotionConfig",
            .jsonTokens: "\"tokens\"",
            .cssVariables: "--cc-canvas-bg"
        ]

        for format in ExportFormat.allCases {
            let code = CodeExportGenerator.generate(
                project: project,
                format: format,
                selectedAnimation: animation,
                selectedInteraction: interaction
            )
            XCTAssertFalse(code.contains("struct GeneratedView"), "\(format.rawValue) still exports the placeholder")
            XCTAssertGreaterThan(code.count, 200, "\(format.rawValue) output looks truncated")
            if let marker = expectedMarker[format] {
                XCTAssertTrue(code.contains(marker), "\(format.rawValue) is missing '\(marker)'")
            }
        }

        let swift = CodeExportGenerator.generate(
            project: project,
            format: .swiftUI,
            selectedAnimation: animation,
            selectedInteraction: interaction
        )
        XCTAssertTrue(swift.contains("VibeUITokens"))
        XCTAssertTrue(swift.contains("static func adaptive("))
    }

    func testTokenCategoryFilterMatchesRoles() {
        XCTAssertEqual(ColorToken.TokenRole.primary.category, .brand)
        XCTAssertEqual(ColorToken.TokenRole.accent.category, .brand)
        XCTAssertEqual(ColorToken.TokenRole.background.category, .surface)
        XCTAssertEqual(ColorToken.TokenRole.surface.category, .surface)
        XCTAssertEqual(ColorToken.TokenRole.textPrimary.category, .typography)

        XCTAssertTrue(TokenCategoryFilter.all.matches(.accent))
        XCTAssertTrue(TokenCategoryFilter.brand.matches(.accent))
        XCTAssertTrue(TokenCategoryFilter.surface.matches(.surface))
        XCTAssertFalse(TokenCategoryFilter.brand.matches(.background))
        XCTAssertFalse(TokenCategoryFilter.brand.matches(.textPrimary))
    }

    func testTranslationsExistForKeysPreviouslyResolvedWithoutTable() {
        let keys = [
            "role.category.brand", "role.category.surface", "role.category.typography",
            "role.primary", "role.secondary", "role.accent", "role.background", "role.surface",
            "role.textPrimary",
            "icon.error.invalid_data", "icon.error.not_png", "icon.error.dimensions", "icon.error.processing",
            "palette.cat.all",
            "common.copied", "palette.column.light", "palette.column.dark", "palette.empty",
            "image.error", "image.imported"
        ]

        for key in keys {
            for language in AppLanguage.allCases {
                let value = L10n.string(key, language: language)
                XCTAssertNotEqual(
                    value,
                    key,
                    "Missing translation for '\(key)' in \(language.rawValue)"
                )
                XCTAssertFalse(
                    value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    "Empty translation for '\(key)' in \(language.rawValue)"
                )
            }
        }
    }

    func testRoleNamesAreLocalized() {
        XCTAssertEqual(ColorToken.TokenRole.textPrimary.localizedName(.ptBR), "Texto")
        XCTAssertEqual(ColorToken.TokenRole.background.localizedName(.en), "Background")
        XCTAssertEqual(ColorToken.TokenRole.accent.localizedName(.es), "Acento")
    }

    func testKMeansReturnsRequestedNumberOfSeparatedClusters() {
        var points: [KMeansLabExtractor.LabPoint] = []
        for index in 0..<40 {
            points.append(KMeansLabExtractor.LabPoint(l: 20 + Double(index % 5), a: 10, b: 8))
        }
        for index in 0..<40 {
            points.append(KMeansLabExtractor.LabPoint(l: 80 + Double(index % 5), a: -12, b: -9))
        }

        let centroids = KMeansLabExtractor.runKMeansPlusPlus(points: points, k: 2, maxIterations: 20)
        XCTAssertEqual(centroids.count, 2)
        guard centroids.count == 2 else { return }
        XCTAssertGreaterThan(abs(centroids[0].l - centroids[1].l), 20.0, "clusters must stay separated")
    }

    @MainActor
    func testRandomizePalettePublishesSingleRevisionAndKeepsDarkTokens() {
        let viewModel = StudioViewModel()
        let tokensBefore = viewModel.project.tokens
        let revisionBefore = viewModel.project.revision

        viewModel.randomizePalette()

        XCTAssertEqual(viewModel.project.revision, revisionBefore + 1, "batched mutation must bump once")
        XCTAssertEqual(viewModel.project.tokens.count, tokensBefore.count)
        for (old, new) in zip(tokensBefore, viewModel.project.tokens) {
            XCTAssertEqual(old.id, new.id)
            XCTAssertNotEqual(old.lightHex, new.lightHex)
            XCTAssertNotEqual(old.darkHex, new.darkHex)
        }
    }

    @MainActor
    func testInvalidImageImportReportsErrorAndKeepsPalette() {
        let viewModel = StudioViewModel()
        let tokensBefore = viewModel.project.tokens

        let imported = viewModel.importPalette(fromImageData: Data("not an image".utf8))

        XCTAssertFalse(imported)
        XCTAssertEqual(viewModel.project.tokens.count, tokensBefore.count)
        XCTAssertEqual(viewModel.toastMessage, L10n.string("image.error", language: viewModel.language))
    }

    @MainActor
    func testExportedCodeMatchesVisibleStage() {
        let viewModel = StudioViewModel()
        viewModel.exportFormat = .jsonTokens
        let code = viewModel.generatedCode
        XCTAssertTrue(code.contains("\"tokens\""))
        XCTAssertTrue(code.contains(viewModel.project.title))
        XCTAssertFalse(code.contains("struct GeneratedView"))
    }


    private func makeTempStore() -> (store: PaletteStore, directory: URL) {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("VibeUITests-\(UUID().uuidString)", isDirectory: true)
        let store = PaletteStore(fileURL: directory.appendingPathComponent("palette.json"))
        return (store, directory)
    }

    func testPaletteStoreRoundTripsProject() throws {
        let (store, directory) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        XCTAssertFalse(store.exists)
        XCTAssertNil(store.load())

        let project = PaletteProject.defaultStudioPalette
        try store.save(project)

        XCTAssertTrue(store.exists)
        let loaded = try XCTUnwrap(store.load())
        XCTAssertEqual(loaded, project)
        XCTAssertEqual(loaded.title, project.title)
        XCTAssertEqual(loaded.tokens.map(\.lightHex), project.tokens.map(\.lightHex))
        XCTAssertEqual(loaded.tokens.map(\.darkHex), project.tokens.map(\.darkHex))

        let document = try XCTUnwrap(store.loadDocument())
        XCTAssertEqual(document.formatVersion, PaletteDocument.currentFormatVersion)
        XCTAssertEqual(document.project, project)

        try store.clear()
        XCTAssertFalse(store.exists)
        XCTAssertNil(store.load())
    }

    func testPaletteStoreRejectsCorruptAndEmptyFiles() throws {
        let (store, directory) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: store.fileURL)
        XCTAssertNil(store.load())
        XCTAssertThrowsError(try store.loadDocument())

        let project = PaletteProject.defaultStudioPalette
        let bareData = try PaletteStore.makeEncoder().encode(project)
        try bareData.write(to: store.fileURL, options: [.atomic])
        XCTAssertEqual(store.load(), project)

        var empty = project
        empty.tokens = []
        XCTAssertThrowsError(try store.save(empty))
    }

    func testPaletteStoreDocumentIsVersionedJSON() throws {
        let (store, directory) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        try store.save(PaletteProject.defaultStudioPalette)
        let data = try Data(contentsOf: store.fileURL)
        let object = try JSONSerialization.jsonObject(with: data)
        let json = try XCTUnwrap(object as? [String: Any])
        XCTAssertEqual(json["formatVersion"] as? Int, PaletteDocument.currentFormatVersion)
        XCTAssertNotNil(json["savedAt"])
        XCTAssertNotNil(json["project"])
    }

    @MainActor
    func testViewModelLoadsSavedPaletteOnInit() throws {
        let (store, directory) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        var saved = PaletteProject.defaultStudioPalette
        saved.title = "Persisted Palette"
        try store.save(saved)

        let viewModel = StudioViewModel(paletteStore: store)
        XCTAssertEqual(viewModel.project.title, "Persisted Palette")
        XCTAssertEqual(viewModel.project.tokens.count, saved.tokens.count)
        XCTAssertEqual(viewModel.project.tokens.map(\.lightHex), saved.tokens.map(\.lightHex))
    }

    @MainActor
    func testViewModelWithoutStoreDoesNotTouchDisk() {
        let viewModel = StudioViewModel()
        XCTAssertFalse(viewModel.savePalette())
        XCTAssertNil(viewModel.lastSavedAt)
        XCTAssertFalse(viewModel.loadSavedPalette())
    }

    @MainActor
    func testViewModelSaveAndImportRoundTrip() throws {
        let (store, directory) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        let viewModel = StudioViewModel(paletteStore: store)
        viewModel.updateTokenName(viewModel.project.tokens[0].id, newName: "renamedToken")
        XCTAssertTrue(viewModel.savePalette())
        XCTAssertNotNil(viewModel.lastSavedAt)

        let restored = StudioViewModel(paletteStore: store)
        XCTAssertEqual(restored.project.tokens[0].name, "renamedToken")

        let importURL = directory.appendingPathComponent("imported.json")
        var imported = PaletteProject.defaultStudioPalette
        imported.title = "Imported Palette"
        try PaletteStore(fileURL: importURL).save(imported)
        XCTAssertTrue(restored.importPalette(from: importURL))
        XCTAssertEqual(restored.project.title, "Imported Palette")
        XCTAssertEqual(StudioViewModel(paletteStore: store).project.title, "Imported Palette")

        let corruptURL = directory.appendingPathComponent("corrupt.json")
        try Data("garbage".utf8).write(to: corruptURL)
        XCTAssertFalse(restored.importPalette(from: corruptURL))
        XCTAssertEqual(restored.project.title, "Imported Palette")
    }

    @MainActor
    func testPersistenceTranslationsExist() {
        let keys = [
            "palette.save", "palette.save_as", "palette.open", "palette.saved",
            "palette.saved_at", "palette.not_saved", "palette.loaded",
            "palette.load_error"
        ]
        for key in keys {
            for language in AppLanguage.allCases {
                let value = L10n.string(key, language: language)
                XCTAssertNotEqual(
                    value,
                    key,
                    "Missing translation for '\(key)' in \(language.rawValue)"
                )
                XCTAssertFalse(
                    value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    "Empty translation for '\(key)' in \(language.rawValue)"
                )
            }
        }
    }


    func testDarkRgbIsExplicitAndMatchesDarkHex() {
        let token = ColorToken(name: "t", lightHex: "#1D4ED8", darkHex: "#60A5FA", role: .primary)
        let expected = ColorHexConverter.rgb(from: "#60A5FA")
        XCTAssertEqual(token.darkRgb.r, expected.r, accuracy: 0.0001)
        XCTAssertEqual(token.darkRgb.g, expected.g, accuracy: 0.0001)
        XCTAssertEqual(token.darkRgb.b, expected.b, accuracy: 0.0001)
        XCTAssertEqual(token.hex(forDarkMode: true), "#60A5FA")
        XCTAssertEqual(token.hex(forDarkMode: false), "#1D4ED8")
    }

    @MainActor
    func testSynthesizeUsesTheSameSynthesizerAsPresets() throws {
        let viewModel = StudioViewModel()
        let synthesizedDark = viewModel.project.tokens.map { token in
            OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: token.lightHex, role: token.role)
        }
        let darkBackground = synthesizedDark[try XCTUnwrap(viewModel.project.tokens.firstIndex(where: { $0.role == .background }))] 
        let expectedDark = zip(viewModel.project.tokens, synthesizedDark).map { token, hex in
            StudioViewModel.contrastEnforcedForegroundRoles.contains(token.role)
                ? OKLCHThemeSynthesizer.enforceWCAGContrast(
                    foregroundHex: hex, againstBackgroundHex: darkBackground,
                    minimumRatio: 4.5, preferLighter: true)
                : hex
        }
        viewModel.synthesizeDarkFromLight()
        XCTAssertEqual(viewModel.project.tokens.map(\.darkHex), expectedDark)

        let synthesizedLight = viewModel.project.tokens.map { token in
            OKLCHThemeSynthesizer.synthesizeLightHex(fromDarkHex: token.darkHex, role: token.role)
        }
        let lightBackground = synthesizedLight[try XCTUnwrap(viewModel.project.tokens.firstIndex(where: { $0.role == .background }))] 
        let expectedLight = zip(viewModel.project.tokens, synthesizedLight).map { token, hex in
            StudioViewModel.contrastEnforcedForegroundRoles.contains(token.role)
                ? OKLCHThemeSynthesizer.enforceWCAGContrast(
                    foregroundHex: hex, againstBackgroundHex: lightBackground,
                    minimumRatio: 4.5, preferLighter: false)
                : hex
        }
        viewModel.synthesizeLightFromDark()
        XCTAssertEqual(viewModel.project.tokens.map(\.lightHex), expectedLight)
    }

    @MainActor
    func testGenerateLightAndDarkApplyModeWithValidContrast() throws {
        let viewModel = StudioViewModel()
        viewModel.forceDarkAppearance = false
        let darkBefore = viewModel.project.tokens.map(\.darkHex)
        viewModel.synthesizeDarkFromLight()
        XCTAssertTrue(viewModel.forceDarkAppearance, "Gerar Escuro mostra o modo gerado")
        XCTAssertNotEqual(viewModel.project.tokens.map(\.darkHex), darkBefore)
        let darkBackground = try XCTUnwrap(viewModel.project.tokens.first(where: { $0.role == .background })).darkHex
        for role in StudioViewModel.contrastEnforcedForegroundRoles {
            let hex = try XCTUnwrap(viewModel.project.tokens.first(where: { $0.role == role })).darkHex
            XCTAssertGreaterThanOrEqual(
                WCAGAuditor.contrastRatio(hex1: hex, hex2: darkBackground), 4.5, "dark \(role.rawValue)")
        }
        let lightBefore = viewModel.project.tokens.map(\.lightHex)
        viewModel.synthesizeLightFromDark()
        XCTAssertFalse(viewModel.forceDarkAppearance, "Gerar Claro mostra o modo gerado")
        XCTAssertNotEqual(viewModel.project.tokens.map(\.lightHex), lightBefore)
        let lightBackground = try XCTUnwrap(viewModel.project.tokens.first(where: { $0.role == .background })).lightHex
        for role in StudioViewModel.contrastEnforcedForegroundRoles {
            let hex = try XCTUnwrap(viewModel.project.tokens.first(where: { $0.role == role })).lightHex
            XCTAssertGreaterThanOrEqual(
                WCAGAuditor.contrastRatio(hex1: hex, hex2: lightBackground), 4.5, "light \(role.rawValue)")
        }
    }

    @MainActor
    func testDefaultPaletteCoversContrastEnforcedRoles() {
        XCTAssertEqual(StudioViewModel.defaultTokens().count, 6)
        XCTAssertEqual(StudioViewModel.defaultTokens().count, PaletteProject.defaultStudioPalette.tokens.count)

        let viewModel = StudioViewModel()
        let roles = Set(viewModel.project.tokens.map(\.role))
        for role in StudioViewModel.contrastEnforcedForegroundRoles {
            XCTAssertTrue(roles.contains(role), "Default palette is missing contrast-enforced role \(role)")
        }
    }

    @MainActor
    func testAnimationAndMicroSnippetsReflectThePreset() {
        let project = PaletteProject.defaultStudioPalette
        let first = FullScreenAnimationPreset.allPresets[0]
        let second = FullScreenAnimationPreset.allPresets[1]

        let code1 = CodeExportGenerator.generateSwiftUIAnimationSnippet(project: project, animation: first, speed: 1.0)
        let code2 = CodeExportGenerator.generateSwiftUIAnimationSnippet(project: project, animation: second, speed: 1.0)
        XCTAssertNotEqual(code1, code2, "Different presets must export different code")
        XCTAssertTrue(code1.contains(first.title))
        XCTAssertTrue(code1.contains(String(describing: first.kind)))
        XCTAssertTrue(code1.contains(first.engine.rawValue))
        XCTAssertTrue(code1.contains("Metal"))

        let interaction = MicroInteractionPreset.allPresets[0]
        let micro = CodeExportGenerator.generateSwiftUIMicroInteractionSnippet(project: project, interaction: interaction)
        XCTAssertTrue(micro.contains(interaction.title))
        XCTAssertTrue(micro.contains(String(describing: interaction.kind)))
        XCTAssertTrue(micro.contains(interaction.sourceReference))
        XCTAssertTrue(micro.contains(interaction.engine.rawValue))

        let viewModel = StudioViewModel()
        viewModel.selectedAnimation = first
        XCTAssertTrue(viewModel.swiftUIAnimationCode.contains(first.title))
        viewModel.selectedInteraction = interaction
        XCTAssertTrue(viewModel.swiftUIMicroInteractionCode.contains(interaction.title))
    }

    func testVariableFontLoaderRejectsWoffWithAnError() {
        XCTAssertFalse(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/font.woff")))
        XCTAssertFalse(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/font.woff2")))
        XCTAssertTrue(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/font.ttf")))
        XCTAssertTrue(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/font.otf")))

        let result = VariableFontLoader.loadFontResult(from: URL(fileURLWithPath: "/tmp/font.woff"))
        guard case .failure(let error) = result else {
            return XCTFail("WOFF must fail with an unsupported-format error")
        }
        XCTAssertFalse(error.localizedDescription.contains("TTF"))
        XCTAssertFalse(error.localizedDescription.isEmpty)
    }

    @MainActor
    func testSurfaceTranslationsExist() {
        let keys = [
            "surface.mode.light_upper", "surface.mode.dark_upper", "surface.layer",
            "surface.card_component", "surface.action", "surface.elevated_popover"
        ]
        for key in keys {
            for language in AppLanguage.allCases {
                let value = L10n.string(key, language: language)
                XCTAssertNotEqual(
                    value,
                    key,
                    "Missing translation for '\(key)' in \(language.rawValue)"
                )
                XCTAssertFalse(
                    value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    "Empty translation for '\(key)' in \(language.rawValue)"
                )
            }
        }
    }



    func testHexRoundTripAndClamping() {
        let rgb = ColorHexConverter.rgb(from: "#1D4ED8")
        XCTAssertEqual(ColorHexConverter.hex(r: rgb.r, g: rgb.g, b: rgb.b), "#1D4ED8")
        XCTAssertEqual(ColorHexConverter.hex(r: 2.0, g: -1.0, b: 0.5), "#FF0080")
        XCTAssertEqual(ColorHexConverter.hex(r: 0, g: 0, b: 0), "#000000")
    }

    func testOKLCHAchromaticHasZeroHueAndKnownLightness() {
        let black = OKLCHConverter.oklch(from: "#000000")
        XCTAssertEqual(black.l, 0.0, accuracy: 0.01)
        XCTAssertEqual(black.c, 0.0, accuracy: 0.01)
        XCTAssertEqual(black.h, 0.0, accuracy: 0.01)

        let white = OKLCHConverter.oklch(from: "#FFFFFF")
        XCTAssertEqual(white.l, 1.0, accuracy: 0.01)
        XCTAssertEqual(white.c, 0.0, accuracy: 0.01)

        let gray = OKLCHConverter.oklch(from: "#808080")
        XCTAssertEqual(gray.h, 0.0, accuracy: 0.01)
        XCTAssertLessThan(gray.c, 0.01)
    }

    func testOKLCHFormattedString() {
        let formatted = OKLCHColor(l: 0.5, c: 0.1, h: 180).formatted
        XCTAssertTrue(formatted.hasPrefix("oklch(50.0%"))
        XCTAssertTrue(formatted.contains("0.100"))
        XCTAssertTrue(formatted.contains("180"))
    }

    func testCIELABKnownValuesAndDeltaE() {
        let white = CIELABConverter.rgbToLab(r: 1, g: 1, b: 1)
        XCTAssertEqual(white.l, 100.0, accuracy: 0.5)
        XCTAssertEqual(white.a, 0.0, accuracy: 0.5)
        XCTAssertEqual(white.b, 0.0, accuracy: 0.5)

        let black = CIELABConverter.rgbToLab(r: 0, g: 0, b: 0)
        XCTAssertEqual(black.l, 0.0, accuracy: 0.5)

        XCTAssertEqual(CIELABConverter.deltaE(white, white), 0.0, accuracy: 0.0001)
        XCTAssertGreaterThan(CIELABConverter.deltaE(white, black), 90.0)

        let red = CIELABConverter.rgbToLab(r: 1, g: 0, b: 0)
        XCTAssertGreaterThan(red.a, 50.0, "pure red must be far along the red-green axis")
    }

    func testWCAGContrastIsSymmetricAndBounded() {
        let ratio = WCAGAuditor.contrastRatio(hex1: "#1D4ED8", hex2: "#F8FAFC")
        XCTAssertEqual(ratio, WCAGAuditor.contrastRatio(hex1: "#F8FAFC", hex2: "#1D4ED8"), accuracy: 0.001)
        XCTAssertEqual(WCAGAuditor.contrastRatio(hex1: "#60A5FA", hex2: "#60A5FA"), 1.0, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(ratio, 1.0)
        XCTAssertLessThanOrEqual(ratio, 21.0)
        XCTAssertEqual(WCAGAuditor.relativeLuminance(hex: "#FFFFFF"), 1.0, accuracy: 0.001)
        XCTAssertEqual(WCAGAuditor.relativeLuminance(hex: "#000000"), 0.0, accuracy: 0.001)
    }

    func testEnforceWCAGContrastReturnsInputWhenAlreadyPassing() {
        XCTAssertEqual(
            OKLCHThemeSynthesizer.enforceWCAGContrast(
                foregroundHex: "#000000", againstBackgroundHex: "#FFFFFF",
                minimumRatio: 7.0, preferLighter: false),
            "#000000")
    }

    func testEnforceWCAGContrastReachesAAALevel() {
        let enforced = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: "#94A3B8", againstBackgroundHex: "#0B0E14",
            minimumRatio: 7.0, preferLighter: true)
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: enforced, hex2: "#0B0E14"), 7.0)
    }

    func testSynthesizeDarkKeepsHueAndLightensBrand() {
        let light = "#1D4ED8"
        let dark = OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: light, role: .primary)
        let lightOklch = OKLCHConverter.oklch(from: light)
        let darkOklch = OKLCHConverter.oklch(from: dark)
        XCTAssertEqual(darkOklch.h, lightOklch.h, accuracy: 5.0)
        XCTAssertGreaterThan(darkOklch.l, lightOklch.l, "dark-mode brand must be lighter than its light variant")

        let bgDark = OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: "#F8FAFC", role: .background)
        XCTAssertLessThan(OKLCHConverter.oklch(from: bgDark).l, 0.2, "dark background must stay dark")

        let textDark = OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: "#0F172A", role: .textPrimary)
        XCTAssertGreaterThan(OKLCHConverter.oklch(from: textDark).l, 0.9, "dark-mode text must be near-white")
    }

    func testSynthesizeLightFromDarkKeepsSurfacesNearWhite() {
        for role in [ColorToken.TokenRole.background, .surface] {
            let light = OKLCHThemeSynthesizer.synthesizeLightHex(fromDarkHex: "#121722", role: role)
            XCTAssertGreaterThan(OKLCHConverter.oklch(from: light).l, 0.9, "light \(role) must be near-white")
        }
    }

    func testOKLCHLinearRoundTrip() {
        for value in [0.0, 0.18, 0.5, 0.9, 1.0] {
            let linear = OKLCHConverter.srgbToLinear(value)
            XCTAssertEqual(OKLCHConverter.linearToSrgb(linear), value, accuracy: 0.001)
        }
    }


    func testDefaultPaletteHasSixUniqueRolesAndNames() {
        let project = PaletteProject.defaultStudioPalette
        XCTAssertEqual(project.tokens.count, 6)
        XCTAssertEqual(Set(project.tokens.map(\.role)).count, 6)
        XCTAssertEqual(Set(project.tokens.map(\.name)).count, 6)
        XCTAssertEqual(Set(project.tokens.map(\.id)).count, 6)
        XCTAssertEqual(project.title, "OKLCH Adaptive Design System")
        for token in project.tokens {
            XCTAssertTrue(token.lightHex.hasPrefix("#") && token.lightHex.count == 7)
            XCTAssertTrue(token.darkHex.hasPrefix("#") && token.darkHex.count == 7)
        }
    }

    func testColorTokenNormalizesHexAndSynthesizesDark() {
        let token = ColorToken(name: "t", lightHex: "1d4ed8", role: .primary)
        XCTAssertEqual(token.lightHex, "#1D4ED8")
        XCTAssertTrue(token.darkHex.hasPrefix("#"))
        XCTAssertNotEqual(token.darkHex, token.lightHex)
        XCTAssertEqual(token.hex(forDarkMode: false), "#1D4ED8")
        XCTAssertEqual(token.hex(forDarkMode: true), token.darkHex)
    }

    func testColorTokenDarkLabUsesDarkVariant() {
        let black = ColorToken(name: "b", lightHex: "#FFFFFF", darkHex: "#000000", role: .background)
        XCTAssertEqual(black.darkLab.l, 0.0, accuracy: 0.5)
        let white = ColorToken(name: "w", lightHex: "#000000", darkHex: "#FFFFFF", role: .background)
        XCTAssertEqual(white.darkLab.l, 100.0, accuracy: 0.5)
    }

    func testTokenRoleCategoriesCoverAllRoles() {
        let counts = Dictionary(grouping: ColorToken.TokenRole.allCases, by: \.category)
        XCTAssertEqual(counts[.brand]?.count, 3)
        XCTAssertEqual(counts[.surface]?.count, 2)
        XCTAssertEqual(counts[.typography]?.count, 1)
        XCTAssertEqual(TokenCategory.allCases.count, 3)
        XCTAssertEqual(ColorToken.TokenRole.background.category, .surface)
        XCTAssertEqual(ColorToken.TokenRole.primary.category, .brand)
    }

    func testPaletteProjectStateSignatureTracksRevision() {
        let a = PaletteProject.defaultStudioPalette
        var b = a
        b.revision = a.revision + 1
        XCTAssertNotEqual(a.stateSignature, b.stateSignature)
        XCTAssertEqual(a, a, "the same project content must compare equal")
    }

    func testDefaultPaletteTextPassesAAAOnBothModes() throws {
        let project = PaletteProject.defaultStudioPalette
        let bg = try XCTUnwrap(project.tokens.first(where: { $0.role == .background }))
        let text = try XCTUnwrap(project.tokens.first(where: { $0.role == .textPrimary }))
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: text.lightHex, hex2: bg.lightHex), 7.0)
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: text.darkHex, hex2: bg.darkHex), 7.0)
    }


    @MainActor
    func testTokenEditingKeepsExactlySixTokens() throws {
        let viewModel = StudioViewModel()
        XCTAssertEqual(viewModel.project.tokens.count, 6)
        viewModel.addToken()
        XCTAssertEqual(viewModel.project.tokens.count, 6, "adding beyond the six roles is a no-op")
        let primary = try XCTUnwrap(viewModel.project.tokens.first(where: { $0.role == .primary }))
        viewModel.updateTokenName(primary.id, newName: "myToken")
        XCTAssertEqual(viewModel.project.tokens.first(where: { $0.id == primary.id })?.name, "myToken")
        viewModel.updateTokenRole(primary.id, newRole: .accent)
        XCTAssertEqual(viewModel.project.tokens.first(where: { $0.id == primary.id })?.role, .accent)
        XCTAssertEqual(Set(viewModel.project.tokens.map(\.role)), Set(ColorToken.TokenRole.allCases), "role change swaps instead of duplicating")
        viewModel.removeToken(primary.id)
        XCTAssertEqual(viewModel.project.tokens.count, 6, "removing a canonical token is a no-op")
        viewModel.removeToken(UUID())
        XCTAssertEqual(viewModel.project.tokens.count, 6)
    }

    @MainActor
    func testRandomizePaletteEnforcesWCAGContrast() throws {
        let viewModel = StudioViewModel()
        for _ in 0..<5 {
            viewModel.randomizePalette()
            let bg = try XCTUnwrap(viewModel.project.tokens.first(where: { $0.role == .background }))
            for role in StudioViewModel.contrastEnforcedForegroundRoles {
                let token = try XCTUnwrap(viewModel.project.tokens.first(where: { $0.role == role }))
                XCTAssertGreaterThanOrEqual(
                    WCAGAuditor.contrastRatio(hex1: token.lightHex, hex2: bg.lightHex), 4.5,
                    "\(role) fails AA in light mode after randomize")
                XCTAssertGreaterThanOrEqual(
                    WCAGAuditor.contrastRatio(hex1: token.darkHex, hex2: bg.darkHex), 4.5,
                    "\(role) fails AA in dark mode after randomize")
            }
        }
    }

    @MainActor
    func testApplyPresetPaletteAndReset() {
        let viewModel = StudioViewModel()
        viewModel.applyPresetPalette(title: "Preset", seedHex: "#FF0000", secondaryHex: "#00FF00", accentHex: "#0000FF")
        XCTAssertEqual(viewModel.project.title, "Preset")
        XCTAssertEqual(viewModel.project.tokens.first(where: { $0.role == .primary })?.lightHex, "#FF0000")
        XCTAssertEqual(viewModel.project.tokens.first(where: { $0.role == .secondary })?.lightHex, "#00FF00")
        XCTAssertEqual(viewModel.project.tokens.first(where: { $0.role == .accent })?.lightHex, "#0000FF")

        viewModel.resetDefaultPalette()
        let fallback = PaletteProject.defaultStudioPalette
        XCTAssertEqual(viewModel.project.title, fallback.title)
        XCTAssertEqual(viewModel.project.tokens.count, 6)
        XCTAssertEqual(viewModel.project.tokens.map(\.name), fallback.tokens.map(\.name))
        XCTAssertEqual(viewModel.project.tokens.map(\.role), fallback.tokens.map(\.role))
        XCTAssertEqual(viewModel.project.tokens.map(\.lightHex), fallback.tokens.map(\.lightHex))
        XCTAssertEqual(viewModel.project.tokens.map(\.darkHex), fallback.tokens.map(\.darkHex))
        XCTAssertEqual(viewModel.project.tokens.first(where: { $0.role == .primary })?.lightHex, "#1D4ED8")
    }

    @MainActor
    func testSynthesizeSingleTokenMatchesSynthesizer() throws {
        let viewModel = StudioViewModel()
        let token = try XCTUnwrap(viewModel.project.tokens.first(where: { $0.role == .primary }))
        viewModel.synthesizeDarkFromLight(for: token.id)
        let expected = OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: token.lightHex, role: .primary)
        XCTAssertEqual(viewModel.project.tokens.first(where: { $0.id == token.id })?.darkHex, expected)
        viewModel.synthesizeDarkFromLight(for: UUID())
    }

    @MainActor
    func testSolidBackgroundSettingsNormalize() {
        let viewModel = StudioViewModel()
        viewModel.setSolidBackgroundEnabled(true)
        XCTAssertTrue(viewModel.project.useSolidBackground)
        viewModel.setCustomBackgroundHex("ff0000")
        XCTAssertEqual(viewModel.project.customBackgroundHex, "#FF0000")
        XCTAssertEqual(viewModel.exportProject.customBackgroundHex, "#FF0000")
        viewModel.setSolidBackgroundEnabled(false)
        XCTAssertFalse(viewModel.project.useSolidBackground)
    }

    @MainActor
    func testAnimationSpeedClamping() {
        let viewModel = StudioViewModel()
        viewModel.animationDuration = 0.5
        XCTAssertEqual(viewModel.animationSpeed, 2.0, accuracy: 0.001)
        viewModel.animationSpeed = 2.0
        XCTAssertEqual(viewModel.animationDuration, 0.5, accuracy: 0.001)
        viewModel.animationSpeed = 0.5
        XCTAssertEqual(viewModel.animationDuration, 1.0, accuracy: 0.001, "speed below 1 clamps to the 1.0 s duration")
        viewModel.animationDuration = 0.1
        XCTAssertEqual(viewModel.animationSpeed, 10.0, accuracy: 0.001)
    }

    @MainActor
    func testTriggerAnimationSelectsPresetAndPlays() {
        let viewModel = StudioViewModel()
        let before = viewModel.animationTriggerID
        let preset = FullScreenAnimationPreset.allPresets[10]
        viewModel.triggerAnimation(preset)
        XCTAssertEqual(viewModel.selectedAnimation, preset)
        XCTAssertTrue(viewModel.isAnimationPlaying)
        XCTAssertNotEqual(viewModel.animationTriggerID, before)
    }

    @MainActor
    func testMapDefaultsAreCampinasFromSingleSource() {
        XCTAssertEqual(MapDefaults.latitude, -22.9099, accuracy: 0.0001)
        XCTAssertEqual(MapDefaults.longitude, -47.0626, accuracy: 0.0001)
        XCTAssertEqual(MapDefaults.pitch, 60, accuracy: 0.001)
        XCTAssertEqual(MapDefaults.heading, 35, accuracy: 0.001)
        XCTAssertEqual(MapDefaults.distance, 1200, accuracy: 0.001)

        let viewModel = StudioViewModel()
        XCTAssertEqual(viewModel.mapLatitude, MapDefaults.latitude, accuracy: 0.0001)
        XCTAssertEqual(viewModel.mapLongitude, MapDefaults.longitude, accuracy: 0.0001)
        XCTAssertEqual(viewModel.mapPitch, MapDefaults.pitch, accuracy: 0.001)
        XCTAssertEqual(viewModel.mapHeading, MapDefaults.heading, accuracy: 0.001)
        XCTAssertEqual(viewModel.mapDistance, MapDefaults.distance, accuracy: 0.001)

        let config = StudioMapConfiguration()
        XCTAssertEqual(config.latitude, MapDefaults.latitude, accuracy: 0.0001)
        XCTAssertEqual(config.longitude, MapDefaults.longitude, accuracy: 0.0001)
        XCTAssertEqual(config.pitch, MapDefaults.pitch, accuracy: 0.001)
        XCTAssertEqual(config.heading, MapDefaults.heading, accuracy: 0.001)
        XCTAssertEqual(config.distance, MapDefaults.distance, accuracy: 0.001)

        let vmConfig = viewModel.studioMapConfiguration
        XCTAssertEqual(vmConfig.latitude, viewModel.mapLatitude, accuracy: 0.0001)
        XCTAssertEqual(vmConfig.longitude, viewModel.mapLongitude, accuracy: 0.0001)
        XCTAssertTrue(vmConfig.is3D)
        XCTAssertTrue(vmConfig.showPOI)
    }

    @MainActor
    func testMapResetRestoresInitialDefaults() {
        let viewModel = StudioViewModel()
        let initial = (
            latitude: viewModel.mapLatitude,
            longitude: viewModel.mapLongitude,
            pitch: viewModel.mapPitch,
            heading: viewModel.mapHeading,
            distance: viewModel.mapDistance
        )

        viewModel.mapLatitude = 0
        viewModel.mapLongitude = 0
        viewModel.mapPitch = 0
        viewModel.mapHeading = 0
        viewModel.mapDistance = 500
        viewModel.resetMapToDefaults()

        XCTAssertEqual(viewModel.mapLatitude, initial.latitude, accuracy: 0.0001)
        XCTAssertEqual(viewModel.mapLongitude, initial.longitude, accuracy: 0.0001)
        XCTAssertEqual(viewModel.mapPitch, initial.pitch, accuracy: 0.001)
        XCTAssertEqual(viewModel.mapHeading, initial.heading, accuracy: 0.001)
        XCTAssertEqual(viewModel.mapDistance, initial.distance, accuracy: 0.001)
        XCTAssertEqual(viewModel.mapLatitude, MapDefaults.latitude, accuracy: 0.0001)
        XCTAssertEqual(viewModel.mapLongitude, MapDefaults.longitude, accuracy: 0.0001)
        XCTAssertEqual(viewModel.mapPitch, MapDefaults.pitch, accuracy: 0.001)
        XCTAssertEqual(viewModel.mapHeading, MapDefaults.heading, accuracy: 0.001)
        XCTAssertEqual(viewModel.mapDistance, MapDefaults.distance, accuracy: 0.001)
    }

    @MainActor
    func testMapCodeFromViewModelUsesCampinasDefaults() {
        let viewModel = StudioViewModel()
        let code = viewModel.currentMapKitSwiftCode()
        XCTAssertTrue(code.contains("-22.90990"))
        XCTAssertTrue(code.contains("-47.06260"))
        XCTAssertTrue(code.contains("import MapKit"))
        XCTAssertEqual(code, viewModel.currentMapKitSwiftCode())
    }

    @MainActor
    func testGeneratedCodePerFormat() {
        let viewModel = StudioViewModel()
        let markers: [ExportFormat: String] = [
            .swiftUI: "VibeUITokens",
            .metalAndPhysics: "VibeUIMotionConfig",
            .jsonTokens: "\"tokens\"",
            .cssVariables: "light-dark("
        ]
        for format in ExportFormat.allCases {
            viewModel.exportFormat = format
            let code = viewModel.generatedCode
            XCTAssertFalse(code.isEmpty)
            if let marker = markers[format] {
                XCTAssertTrue(code.contains(marker), "\(format.rawValue) is missing '\(marker)'")
            }
        }
    }

    @MainActor
    func testSwiftUIPaletteCodeFromViewModel() {
        let viewModel = StudioViewModel()
        let code = viewModel.swiftUIPaletteCode
        XCTAssertTrue(code.contains("enum VibeUIPalette"))
        XCTAssertTrue(code.contains("static func adaptive("))
        XCTAssertTrue(code.contains("brandPrimary"))
    }


    func testAnimationCatalogEnginesAndCategories() {
        let presets = FullScreenAnimationPreset.allPresets
        XCTAssertEqual(presets.map(\.id), Array(1...100), "animation ids must be 1...100 with no gaps")
        XCTAssertTrue(presets.allSatisfy { !$0.title.isEmpty && !$0.subtitle.isEmpty })
        let engineCounts = Dictionary(grouping: presets, by: \.engine).mapValues(\.count)
        XCTAssertEqual(engineCounts[.metalShader], 11)
        XCTAssertEqual(engineCounts[.spriteKit], 2)
        XCTAssertEqual(engineCounts[.coreAnimation], 4)
        XCTAssertEqual(engineCounts[.realityKit], 1)
        XCTAssertEqual(engineCounts[.swiftUICanvas], 82)
        XCTAssertEqual(Set(presets.map(\.category)).count, FullScreenAnimationPreset.Category.allCases.count)
    }

    func testMicroCatalogSourceReferences() {
        let presets = MicroInteractionPreset.allPresets
        XCTAssertEqual(presets.map(\.id), Array(1...85), "micro-interaction ids must be 1...85 with no gaps")
        XCTAssertTrue(presets.allSatisfy { !$0.title.isEmpty && !$0.sourceReference.isEmpty })
        XCTAssertEqual(Set(presets.map(\.category)).count, MicroInteractionPreset.Category.allCases.count)
    }

    func testTransitionCatalogCompleteness() {
        let presets = TransitionPreset.all
        XCTAssertEqual(presets.map(\.id), Array(1...105), "transition ids must be 1...105 with no gaps")
        XCTAssertEqual(Set(presets.map(\.motion)).count, 105)
        XCTAssertEqual(Set(presets.map(\.category)).count, TransitionPreset.Category.allCases.count)
        for preset in presets {
            let englishTitle = preset.localizedTitle(language: .en)
            let englishSubtitle = preset.localizedSubtitle(language: .en)
            let englishMotionName = preset.motion.localizedName(language: .en)
            for language in AppLanguage.allCases {
                let title = preset.localizedTitle(language: language)
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "transition \(preset.id) has no title in \(language.rawValue)")
                XCTAssertFalse(title.contains("transition."), "transition \(preset.id) title is an unresolved key: \(title)")
                let subtitle = preset.localizedSubtitle(language: language)
                XCTAssertFalse(subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "transition \(preset.id) has no subtitle in \(language.rawValue)")
                XCTAssertFalse(subtitle.contains("transition."), "transition \(preset.id) subtitle is an unresolved key: \(subtitle)")
                let motionName = preset.motion.localizedName(language: language)
                XCTAssertFalse(motionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "transition \(preset.id) motion has no name in \(language.rawValue)")
                XCTAssertFalse(motionName.contains("transition.motion"), "motion \(preset.motion) name is an unresolved key: \(motionName)")
                if language != .en {
                    XCTAssertNotEqual(title, englishTitle, "transition \(preset.id) \(language.rawValue) title falls back to English")
                    XCTAssertNotEqual(subtitle, englishSubtitle, "transition \(preset.id) \(language.rawValue) subtitle falls back to English")
                    XCTAssertNotEqual(motionName, englishMotionName, "transition \(preset.id) motion \(language.rawValue) name falls back to English")
                }
            }
        }
        for category in TransitionPreset.Category.allCases {
            let englishTitle = category.localizedTitle(language: .en)
            for language in AppLanguage.allCases {
                let title = category.localizedTitle(language: language)
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "transition category \(category.rawValue) has no title in \(language.rawValue)")
                XCTAssertFalse(title.contains("transitions.cat"), "transition category \(category.rawValue) title is an unresolved key: \(title)")
                if language != .en {
                    XCTAssertNotEqual(title, englishTitle, "transition category \(category.rawValue) \(language.rawValue) title falls back to English")
                }
            }
        }
    }

    func testExportFormatFileExtensions() {
        XCTAssertEqual(ExportFormat.swiftUI.fileExtension, "swift")
        XCTAssertEqual(ExportFormat.metalAndPhysics.fileExtension, "swift")
        XCTAssertEqual(ExportFormat.jsonTokens.fileExtension, "json")
        XCTAssertEqual(ExportFormat.cssVariables.fileExtension, "css")
    }

    func testLocalizedPresetTitlesAndSubtitles() {
        for preset in FullScreenAnimationPreset.allPresets {
            let englishTitle = preset.localizedTitle(language: .en)
            let englishSubtitle = preset.localizedSubtitle(language: .en)
            for language in AppLanguage.allCases {
                let title = preset.localizedTitle(language: language)
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "animation \(preset.id) has no title in \(language.rawValue)")
                XCTAssertFalse(title.contains("animations.preset"), "animation \(preset.id) title is an unresolved key")
                let subtitle = preset.localizedSubtitle(language: language)
                XCTAssertFalse(subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "animation \(preset.id) has no subtitle in \(language.rawValue)")
                XCTAssertFalse(subtitle.contains("animations.preset"), "animation \(preset.id) subtitle is an unresolved key")
                if language != .en {
                    XCTAssertNotEqual(title, englishTitle, "animation \(preset.id) \(language.rawValue) title falls back to English")
                    XCTAssertNotEqual(subtitle, englishSubtitle, "animation \(preset.id) \(language.rawValue) subtitle falls back to English")
                }
            }
        }
        for preset in MicroInteractionPreset.allPresets {
            let englishTitle = preset.localizedTitle(language: .en)
            let englishSubtitle = preset.localizedSubtitle(language: .en)
            for language in AppLanguage.allCases {
                let title = preset.localizedTitle(language: language)
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "micro \(preset.id) has no title in \(language.rawValue)")
                XCTAssertFalse(title.contains("micro.preset"), "micro \(preset.id) title is an unresolved key")
                let subtitle = preset.localizedSubtitle(language: language)
                XCTAssertFalse(subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "micro \(preset.id) has no subtitle in \(language.rawValue)")
                XCTAssertFalse(subtitle.contains("micro.preset"), "micro \(preset.id) subtitle is an unresolved key")
                if language != .en {
                    XCTAssertNotEqual(title, englishTitle, "micro \(preset.id) \(language.rawValue) title falls back to English")
                    XCTAssertNotEqual(subtitle, englishSubtitle, "micro \(preset.id) \(language.rawValue) subtitle falls back to English")
                }
            }
        }
        for category in FullScreenAnimationPreset.Category.allCases {
            let englishTitle = category.localizedTitle(language: .en)
            for language in AppLanguage.allCases {
                let title = category.localizedTitle(language: language)
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "animation category \(category.rawValue) has no title in \(language.rawValue)")
                XCTAssertFalse(title.contains("animations.cat"), "animation category \(category.rawValue) title is an unresolved key: \(title)")
                if language != .en {
                    XCTAssertNotEqual(title, englishTitle, "animation category \(category.rawValue) \(language.rawValue) title falls back to English")
                }
            }
        }
        for category in MicroInteractionPreset.Category.allCases {
            let englishTitle = category.localizedTitle(language: .en)
            for language in AppLanguage.allCases {
                let title = category.localizedTitle(language: language)
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "micro category \(category.rawValue) has no title in \(language.rawValue)")
                XCTAssertFalse(title.contains("micro.cat"), "micro category \(category.rawValue) title is an unresolved key: \(title)")
                if language != .en {
                    XCTAssertNotEqual(title, englishTitle, "micro category \(category.rawValue) \(language.rawValue) title falls back to English")
                }
            }
        }
    }

    func testExportedNumbersUseDotDecimalSeparator() {
        let project = PaletteProject.defaultStudioPalette
        let paletteCode = CodeExportGenerator.generateSwiftUIPaletteSnippet(project: project)
        XCTAssertNil(paletteCode.range(of: ",\\d", options: .regularExpression))
        let json = CodeExportGenerator.generate(
            project: project, format: .jsonTokens,
            selectedAnimation: FullScreenAnimationPreset.allPresets[0],
            selectedInteraction: MicroInteractionPreset.allPresets[0])
        XCTAssertNil(json.range(of: ",\\d", options: .regularExpression))
        XCTAssertEqual(OKLCHColor(l: 0.5, c: 0.123, h: 180).formatted, "oklch(50.0% 0.123 180°)")
    }


    func testJSONExportIsValidJSONWithAllTokens() throws {
        let project = PaletteProject.defaultStudioPalette
        let json = CodeExportGenerator.generate(
            project: project, format: .jsonTokens,
            selectedAnimation: FullScreenAnimationPreset.allPresets[0],
            selectedInteraction: MicroInteractionPreset.allPresets[0])
        let object = try JSONSerialization.jsonObject(with: Data(json.utf8))
        let dict = try XCTUnwrap(object as? [String: Any])
        XCTAssertEqual(dict["project"] as? String, project.title)
        XCTAssertEqual(dict["colorSpace"] as? String, "OKLCH + sRGB")
        let tokens = try XCTUnwrap(dict["tokens"] as? [String: Any])
        XCTAssertEqual(tokens.count, 6)
        let primary = try XCTUnwrap(tokens["brandPrimary"] as? [String: Any])
        XCTAssertEqual(primary["role"] as? String, "Primary")
    }

    func testCSSExportContainsEveryToken() {
        let project = PaletteProject.defaultStudioPalette
        let css = CodeExportGenerator.generate(
            project: project, format: .cssVariables,
            selectedAnimation: FullScreenAnimationPreset.allPresets[0],
            selectedInteraction: MicroInteractionPreset.allPresets[0])
        XCTAssertTrue(css.contains("color-scheme: light dark"))
        XCTAssertEqual(css.components(separatedBy: "--cc-").count - 1, 17, "6 token vars + 9 derived vars + the canvas-bg var (named twice: declaration and var() fallback)")
        XCTAssertTrue(css.contains("--cc-brand-primary: light-dark(#1D4ED8, #7FB0FF);"))
    }

    func testMapSnippetStyleVariants() {
        let project = PaletteProject.defaultStudioPalette
        var config = StudioMapConfiguration()
        config.style = .imagery
        XCTAssertTrue(CodeExportGenerator.generateSwiftUIMapKitSnippet(project: project, config: config).contains(".imagery(elevation:"))
        config.style = .standard
        XCTAssertTrue(CodeExportGenerator.generateSwiftUIMapKitSnippet(project: project, config: config).contains(".standard(elevation:"))
        config.is3D = false
        XCTAssertTrue(CodeExportGenerator.generateSwiftUIMapKitSnippet(project: project, config: config).contains(".flat"))
    }

    func testTransitionSnippetReflectsPresetAndDuration() {
        let project = PaletteProject.defaultStudioPalette
        let slow = CodeExportGenerator.generateSwiftUIAnimationSnippet(
            project: project, animation: FullScreenAnimationPreset.allPresets[0], speed: 0.5)
        let fast = CodeExportGenerator.generateSwiftUIAnimationSnippet(
            project: project, animation: FullScreenAnimationPreset.allPresets[0], speed: 2.0)
        XCTAssertNotEqual(slow, fast)
        XCTAssertTrue(slow.contains("0.50"))
        XCTAssertTrue(fast.contains("2.00"))
    }


    private func makeSolidPNGData(width: Int, height: Int, red: CGFloat = 0.78, green: CGFloat = 0.16, blue: CGFloat = 0.24) -> Data? {
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: width,
            pixelsHigh: height,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        NSColor(red: red, green: green, blue: blue, alpha: 1.0).setFill()
        NSRect(x: 0, y: 0, width: width, height: height).fill()
        NSGraphicsContext.restoreGraphicsState()
        return rep.representation(using: .png, properties: [:])
    }

    private func makeStripedPNGData(width: Int, height: Int) -> Data? {
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: width,
            pixelsHigh: height,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        let bandWidth = CGFloat(width) / 3.0
        let colors: [NSColor] = [
            NSColor(red: 0.78, green: 0.16, blue: 0.24, alpha: 1.0),
            NSColor(red: 0.16, green: 0.62, blue: 0.24, alpha: 1.0),
            NSColor(red: 0.16, green: 0.32, blue: 0.78, alpha: 1.0)
        ]
        for (index, color) in colors.enumerated() {
            color.setFill()
            NSRect(x: CGFloat(index) * bandWidth, y: 0, width: bandWidth, height: CGFloat(height)).fill()
        }
        NSGraphicsContext.restoreGraphicsState()
        return rep.representation(using: .png, properties: [:])
    }

    func testKMeansExtractsFullPaletteFromImage() throws {
        let data = try XCTUnwrap(makeStripedPNGData(width: 9, height: 8))
        let tokens = try XCTUnwrap(KMeansLabExtractor.extractPalette(from: data))
        XCTAssertEqual(tokens.count, 6)
        XCTAssertEqual(Set(tokens.map(\.role)).count, 6)
        let bg = try XCTUnwrap(tokens.first(where: { $0.role == .background }))
        let primary = try XCTUnwrap(tokens.first(where: { $0.role == .primary }))
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: primary.lightHex, hex2: bg.lightHex), 4.5)
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: primary.darkHex, hex2: bg.darkHex), 4.5)
        let secondary = try XCTUnwrap(tokens.first(where: { $0.role == .secondary }))
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: secondary.lightHex, hex2: bg.lightHex), 4.5)
    }

    func testKMeansExtractReturnsNilForGarbage() {
        XCTAssertNil(KMeansLabExtractor.extractPalette(from: Data("not an image".utf8)))
        XCTAssertNil(KMeansLabExtractor.extractPalette(from: Data()))
    }

    func testKMeansEdgeCases() {
        XCTAssertTrue(KMeansLabExtractor.runKMeansPlusPlus(points: [], k: 3, maxIterations: 5).isEmpty)
        let points = [KMeansLabExtractor.LabPoint(l: 50, a: 0, b: 0)]
        XCTAssertTrue(KMeansLabExtractor.runKMeansPlusPlus(points: points, k: 0, maxIterations: 5).isEmpty)
        XCTAssertEqual(KMeansLabExtractor.runKMeansPlusPlus(points: points, k: 1, maxIterations: 5).count, 1)
        XCTAssertEqual(KMeansLabExtractor.runKMeansPlusPlus(points: points, k: 4, maxIterations: 5).count, 1)
    }


    func testAppIconValidationAccepts1024PNG() throws {
        let data = try XCTUnwrap(makeSolidPNGData(width: 1024, height: 1024))
        let variants = try AppIconVariantGenerator.validateAndGenerate(from: data)
        XCTAssertFalse(variants.darkPNGData.isEmpty)
        XCTAssertFalse(variants.tintedPNGData.isEmpty)
        XCTAssertEqual(variants.originalImage.size, NSSize(width: 1024, height: 1024))
        XCTAssertEqual(variants.darkImage.size, NSSize(width: 1024, height: 1024))
        XCTAssertEqual(variants.tintedImage.size, NSSize(width: 1024, height: 1024))
        XCTAssertNotEqual(variants.darkPNGData, data)
    }

    func testAppIconValidationRejectsNonPNGAndWrongSize() throws {
        XCTAssertThrowsError(try AppIconVariantGenerator.validateAndGenerate(from: Data("jpeg bytes".utf8))) { error in
            guard case AppIconValidationError.notPNGFormat = error else {
                return XCTFail("expected notPNGFormat, got \(error)")
            }
        }
        let small = try XCTUnwrap(makeSolidPNGData(width: 100, height: 100))
        XCTAssertThrowsError(try AppIconVariantGenerator.validateAndGenerate(from: small)) { error in
            guard case AppIconValidationError.invalidDimensions(let w, let h) = error else {
                return XCTFail("expected invalidDimensions, got \(error)")
            }
            XCTAssertEqual(w, 100)
            XCTAssertEqual(h, 100)
        }
        XCTAssertFalse(AppIconValidationError.notPNGFormat.message(for: .en).isEmpty)
        XCTAssertFalse(AppIconValidationError.invalidDimensions(width: 1, height: 2).message(for: .ptBR).isEmpty)
    }


    func testFontLoaderSupportedExtensions() {
        XCTAssertTrue(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/font.TTF")))
        XCTAssertTrue(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/font.otc")))
        XCTAssertTrue(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/font.dfont")))
        XCTAssertFalse(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/font.txt")))
        XCTAssertFalse(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/font")))
        XCTAssertEqual(VariableFontLoader.supportedExtensions.count, 5)
    }

    func testFontLoaderMissingFileFailsWithRegistrationError() {
        let result = VariableFontLoader.loadFontResult(from: URL(fileURLWithPath: "/tmp/does-not-exist-12345.ttf"))
        guard case .failure(let error) = result else {
            return XCTFail("missing font file must fail")
        }
        guard case .registrationFailed = error else {
            return XCTFail("missing font file must fail with registrationFailed, got \(error)")
        }
        XCTAssertNil(VariableFontLoader.loadFont(from: URL(fileURLWithPath: "/tmp/does-not-exist-12345.ttf")))
        XCTAssertFalse(error.localizedDescription.isEmpty)
    }

    func testFontLoaderErrorMessages() {
        XCTAssertEqual(
            VariableFontLoadError.noFontDescriptor.localizedDescription,
            L10n.string("font.error.no_descriptor", language: AppLanguage.detectFromSystem()))
        XCTAssertFalse(VariableFontLoadError.unsupportedFormat("woff").localizedDescription.contains("TTF"))
    }


    func testPaletteStoreRejectsUnsupportedVersion() throws {
        let (store, directory) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let document = PaletteDocument(formatVersion: 99, savedAt: Date(), project: PaletteProject.defaultStudioPalette)
        let data = try PaletteStore.makeEncoder().encode(document)
        try data.write(to: store.fileURL, options: [.atomic])

        XCTAssertNil(store.load())
        XCTAssertThrowsError(try store.loadDocument()) { error in
            guard case PaletteStoreError.unsupportedFormatVersion(let version) = error else {
                return XCTFail("expected unsupportedFormatVersion, got \(error)")
            }
            XCTAssertEqual(version, 99)
        }
        XCTAssertThrowsError(try PaletteStore.decodeProject(from: data))
    }

    func testPaletteStoreSaveDocumentPreservesSavedAt() throws {
        let (store, directory) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let savedAt = Date(timeIntervalSince1970: 1_700_000_000)
        try store.saveDocument(PaletteDocument(savedAt: savedAt, project: PaletteProject.defaultStudioPalette))
        let loaded = try XCTUnwrap(store.loadDocument())
        XCTAssertEqual(loaded.savedAt.timeIntervalSince1970, savedAt.timeIntervalSince1970, accuracy: 1.0)
        XCTAssertEqual(loaded.formatVersion, PaletteDocument.currentFormatVersion)
    }

    func testPaletteStoreClearOnMissingFileIsNoop() throws {
        let (store, _) = makeTempStore()
        XCTAssertFalse(store.exists)
        XCTAssertNoThrow(try store.clear())
    }

    func testPaletteStoreErrorMessages() {
        XCTAssertEqual(
            PaletteStoreError.emptyPalette.localizedDescription,
            L10n.string("palette.error.empty", language: AppLanguage.detectFromSystem()))
        XCTAssertTrue(PaletteStoreError.unsupportedFormatVersion(3).localizedDescription.contains("3"))
    }

    @MainActor
    func testViewModelExportImportAndClearSavedPalette() throws {
        let (store, directory) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let viewModel = StudioViewModel(paletteStore: store)
        XCTAssertTrue(viewModel.savePalette())

        let exportURL = directory.appendingPathComponent("exported.json")
        try viewModel.exportPalette(to: exportURL)
        XCTAssertTrue(FileManager.default.fileExists(atPath: exportURL.path))

        let other = StudioViewModel(paletteStore: store)
        XCTAssertTrue(other.importPalette(from: exportURL))
        XCTAssertEqual(other.project.title, viewModel.project.title)

        other.clearSavedPalette()
        XCTAssertFalse(store.exists)
        XCTAssertNil(other.lastSavedAt)
    }


    func testCoreKeysTranslatedInAllLanguages() {
        let keys = [
            "mode.palette", "mode.map_kit", "mode.animations", "mode.micro", "mode.app_icons", "mode.export",
            "map.style.standard", "map.style.imagery", "map.style.hybrid",
            "about.version", "about.description", "about.menu.title",
            "action.copy_code", "action.extract_ai",
            "mode.group.studio", "mode.group.stages",
            "transitions.cat.swiftui_native", "transitions.cat.perspective_3d", "transitions.cat.geometric", "transitions.cat.physics_portal",
            "transitions.badge.swiftui", "transitions.badge.3d", "transitions.badge.mask", "transitions.badge.spring",
            "transition.motion.pushLeading", "transition.motion.glassMorphDissolve",
            "transition.01.title", "transition.30.subtitle",
            "tokens.reset", "tokens.name_placeholder",
            "common.copied", "palette.save", "palette.open"
        ]
        for key in keys {
            for language in AppLanguage.allCases {
                let value = L10n.string(key, language: language)
                XCTAssertNotEqual(value, key, "Missing translation for '\(key)' in \(language.rawValue)")
                XCTAssertFalse(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "Empty translation for '\(key)' in \(language.rawValue)")
            }
        }
        XCTAssertGreaterThan(L10n.allKeys.count, 1000)
        for key in L10n.allKeys {
            for language in AppLanguage.allCases {
                let value = L10n.string(key, language: language)
                XCTAssertNotEqual(value, key, "Existing key '\(key)' leaks in \(language.rawValue)")
                XCTAssertFalse(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "Existing key '\(key)' is empty in \(language.rawValue)")
            }
        }
        XCTAssertEqual(L10n.string("definitely.not.a.key", language: .ptBR), "definitely.not.a.key")
    }

    func testDetectFromSystemReturnsValidLanguage() {
        XCTAssertTrue(AppLanguage.allCases.contains(AppLanguage.detectFromSystem()))
        XCTAssertEqual(AppLanguage.allCases.count, 3)
    }

    func testStudioModeAndMapStyleTitles() {
        for mode in StudioMode.allCases {
            let englishTitle = mode.localizedTitle(language: .en)
            let englishSubtitle = mode.localizedSubtitle(language: .en)
            for language in AppLanguage.allCases {
                let title = mode.localizedTitle(language: language)
                let subtitle = mode.localizedSubtitle(language: language)
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(mode) has no title in \(language.rawValue)")
                XCTAssertFalse(subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(mode) has no subtitle in \(language.rawValue)")
                XCTAssertFalse(title.contains("mode."), "\(mode) title is an unresolved key: \(title)")
                XCTAssertFalse(title.contains("animations.tab."), "\(mode) title is an unresolved key: \(title)")
                XCTAssertFalse(subtitle.contains("mode."), "\(mode) subtitle is an unresolved key: \(subtitle)")
                XCTAssertFalse(subtitle.contains("transitions.catalog_subtitle"), "\(mode) subtitle is an unresolved key: \(subtitle)")
                if language != .en {
                    if mode == .mapKit {
                        XCTAssertEqual(title, "MapKit 3D", "mapKit mode keeps its proper name in \(language.rawValue)")
                    } else {
                        XCTAssertNotEqual(title, englishTitle, "\(mode) \(language.rawValue) title falls back to English")
                    }
                    XCTAssertNotEqual(subtitle, englishSubtitle, "\(mode) \(language.rawValue) subtitle falls back to English")
                }
            }
            XCTAssertFalse(mode.systemImage.isEmpty)
        }
        for group in StudioMode.SectionGroup.allCases {
            let englishTitle = group.localizedTitle(language: .en)
            for language in AppLanguage.allCases {
                let title = group.localizedTitle(language: language)
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "mode group \(group.rawValue) has no title in \(language.rawValue)")
                XCTAssertFalse(title.contains("mode.group"), "mode group \(group.rawValue) title is an unresolved key: \(title)")
                if language != .en {
                    XCTAssertNotEqual(title, englishTitle, "mode group \(group.rawValue) \(language.rawValue) title falls back to English")
                }
            }
        }
        for style in MapStyleOption.allCases {
            for language in AppLanguage.allCases {
                let title = style.localizedTitle(language: language)
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(style) has no title in \(language.rawValue)")
                XCTAssertFalse(title.contains("map.style."), "\(style) title is an unresolved key: \(title)")
            }
        }
    }

    func testL10nFormatInterpolates() {
        let formatted = L10n.format("image.imported", language: .en, 15)
        XCTAssertTrue(formatted.contains("15"), "formatted string must include the count: \(formatted)")
        XCTAssertEqual(
            L10n.format("icon.error.dimensions", language: .en, 100, 200),
            "Invalid dimensions (100\u{00D7}200 px). Icon must be exactly 1024\u{00D7}1024 px."
        )
        XCTAssertEqual(
            L10n.format("icon.error.dimensions", language: .ptBR, 100, 200),
            "Dimens\u{00F5}es inv\u{00E1}lidas (100\u{00D7}200 px). O \u{00ED}cone deve ter exatamente 1024\u{00D7}1024 px."
        )
        XCTAssertEqual(
            L10n.format("icon.error.dimensions", language: .es, 100, 200),
            "Dimensiones no v\u{00E1}lidas (100\u{00D7}200 px). El \u{00ED}cono debe medir exactamente 1024\u{00D7}1024 px."
        )
        for language in AppLanguage.allCases {
            let dimensions = L10n.format("icon.error.dimensions", language: language, 100, 200)
            let widthRange = dimensions.range(of: "100")
            let heightRange = dimensions.range(of: "200")
            XCTAssertNotNil(widthRange, "\(language.rawValue) dimensions must include the width: \(dimensions)")
            XCTAssertNotNil(heightRange, "\(language.rawValue) dimensions must include the height: \(dimensions)")
            if let widthRange, let heightRange {
                XCTAssertLessThan(widthRange.lowerBound, heightRange.lowerBound, "\(language.rawValue) width 100 must come before height 200: \(dimensions)")
            }
            XCTAssertFalse(dimensions.contains("%d"), "\(language.rawValue) dimensions leaks a format specifier: \(dimensions)")
        }
    }


    func testExportDeduplicatesCollidingTokenNames() {
        let project = PaletteProject(title: "Collision", tokens: [
            ColorToken(name: "Brand Primary", lightHex: "#1D4ED8", darkHex: "#60A5FA", role: .primary),
            ColorToken(name: "brandPrimary", lightHex: "#0891B2", darkHex: "#22D3EE", role: .secondary),
            ColorToken(name: "class", lightHex: "#D97706", darkHex: "#FBBF24", role: .accent),
        ])
        let snippet = CodeExportGenerator.generateSwiftUIPaletteSnippet(project: project)
        XCTAssertEqual(snippet.components(separatedBy: "static let brandPrimary =").count - 1, 1)
        XCTAssertTrue(snippet.contains("static let brandPrimary2 ="))
        XCTAssertTrue(snippet.contains("static let classToken ="))
        XCTAssertFalse(snippet.contains("static let class ="))
    }

    func testCSSExportDeduplicatesCollidingSlugs() throws {
        let project = PaletteProject(title: "Collision", tokens: [
            ColorToken(name: "Brand Primary", lightHex: "#F8FAFC", darkHex: "#0B0E14", role: .background),
            ColorToken(name: "brand-primary", lightHex: "#1D4ED8", darkHex: "#60A5FA", role: .primary),
        ])
        let animation = try XCTUnwrap(FullScreenAnimationPreset.allPresets.first)
        let interaction = try XCTUnwrap(MicroInteractionPreset.allPresets.first)
        let css = CodeExportGenerator.generate(project: project, format: .cssVariables, selectedAnimation: animation, selectedInteraction: interaction)
        XCTAssertEqual(css.components(separatedBy: "--cc-brand-primary:").count - 1, 1)
        XCTAssertTrue(css.contains("--cc-brand-primary: light-dark(#1D4ED8, #60A5FA);"))
        XCTAssertTrue(css.contains("--cc-brand-primary-2: light-dark(#F8FAFC, #0B0E14);"))
        XCTAssertTrue(css.contains("--cc-canvas-bg: var(--cc-brand-primary-2, light-dark(#F8FAFC, #0B0E14));"), "canvas-bg must reference the background token's own deduplicated slug")
    }

    func testExportEscapesNewlinesInTitle() throws {
        let project = PaletteProject(title: "Line1\nLine2\tTabbed", tokens: PaletteProject.defaultStudioPalette.tokens)
        let animation = try XCTUnwrap(FullScreenAnimationPreset.allPresets.first)
        let interaction = try XCTUnwrap(MicroInteractionPreset.allPresets.first)
        let json = CodeExportGenerator.generate(project: project, format: .jsonTokens, selectedAnimation: animation, selectedInteraction: interaction)
        let parsed = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
        XCTAssertEqual(parsed["project"] as? String, "Line1\nLine2\tTabbed")
    }

    func testPaletteProjectNormalizesCustomBackgroundHex() {
        let invalid = PaletteProject(title: "X", tokens: PaletteProject.defaultStudioPalette.tokens, customBackgroundHex: "red")
        XCTAssertEqual(invalid.customBackgroundHex, "#2563EB")
        let short = PaletteProject(title: "X", tokens: PaletteProject.defaultStudioPalette.tokens, customBackgroundHex: "#abc")
        XCTAssertEqual(short.customBackgroundHex, "#AABBCC")
    }

    func testStateSignatureChangesOnRename() {
        let a = PaletteProject.defaultStudioPalette
        var b = a
        b.tokens[0].name = "renamed"
        XCTAssertNotEqual(a.stateSignature, b.stateSignature)
    }

    func testKMeansPlusPlusKeepsCentroidsDistinct() {
        let identical = Array(repeating: KMeansLabExtractor.LabPoint(l: 50, a: 10, b: 10), count: 8)
        let single = KMeansLabExtractor.runKMeansPlusPlus(points: identical, k: 6, maxIterations: 5)
        XCTAssertEqual(single.count, 1)

        var mixed: [KMeansLabExtractor.LabPoint] = []
        mixed += Array(repeating: KMeansLabExtractor.LabPoint(l: 50, a: 10, b: 10), count: 5)
        mixed += Array(repeating: KMeansLabExtractor.LabPoint(l: 80, a: -20, b: 30), count: 5)
        let centroids = KMeansLabExtractor.runKMeansPlusPlus(points: mixed, k: 4, maxIterations: 5)
        XCTAssertEqual(centroids.count, 2)
        let keys = Set(centroids.map { "\($0.l)-\($0.a)-\($0.b)" })
        XCTAssertEqual(keys.count, centroids.count, "centroids must be distinct")
    }

    @MainActor
    func testAddAndRemoveNeverBreakSixTokenInvariant() {
        let viewModel = StudioViewModel()
        viewModel.addToken()
        viewModel.addToken()
        XCTAssertEqual(viewModel.project.tokens.count, 6)
        XCTAssertEqual(Set(viewModel.project.tokens.map(\.name)).count, 6)
        if let first = viewModel.project.tokens.first {
            viewModel.removeToken(first.id)
        }
        XCTAssertEqual(viewModel.project.tokens.count, 6)
        XCTAssertEqual(Set(viewModel.project.tokens.map(\.role)), Set(ColorToken.TokenRole.allCases))
    }

    @MainActor
    func testResetDefaultPaletteRestoresFullState() {
        let viewModel = StudioViewModel()
        viewModel.applyPresetPalette(title: "Preset", seedHex: "#FF0000", secondaryHex: "#00FF00", accentHex: "#0000FF")
        viewModel.setSolidBackgroundEnabled(true)
        viewModel.randomizePalette()
        viewModel.resetDefaultPalette()
        let fallback = PaletteProject.defaultStudioPalette
        XCTAssertEqual(viewModel.project.title, fallback.title)
        XCTAssertFalse(viewModel.project.useSolidBackground)
        XCTAssertEqual(viewModel.project.customBackgroundHex, "#1E293B")
        XCTAssertEqual(viewModel.project.tokens.count, 6)
        XCTAssertEqual(viewModel.project.tokens.map(\.name), fallback.tokens.map(\.name))
        XCTAssertEqual(viewModel.project.tokens.map(\.role), fallback.tokens.map(\.role))
        XCTAssertEqual(viewModel.project.tokens.map(\.lightHex), fallback.tokens.map(\.lightHex))
        XCTAssertEqual(viewModel.project.tokens.map(\.darkHex), fallback.tokens.map(\.darkHex))
        XCTAssertEqual(viewModel.project.tokens.first(where: { $0.role == .primary })?.lightHex, "#1D4ED8")
    }

    @MainActor
    func testLoadingPaletteDoesNotBumpRevision() throws {
        let (store, directory) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let viewModel = StudioViewModel(paletteStore: store)
        try store.save(viewModel.exportProject)
        let savedRevision = viewModel.project.revision

        let restored = StudioViewModel(paletteStore: store)
        XCTAssertEqual(restored.project.revision, savedRevision, "loading must keep the saved revision")

        viewModel.randomizePalette()
        XCTAssertNotEqual(viewModel.project.revision, savedRevision)
        XCTAssertTrue(viewModel.loadSavedPalette())
        XCTAssertEqual(viewModel.project.revision, savedRevision, "explicit reload must not bump the revision either")
    }

    @MainActor
    func testSavePaletteWithoutStoreSetsError() {
        let viewModel = StudioViewModel()
        XCTAssertFalse(viewModel.savePalette())
        XCTAssertNotNil(viewModel.paletteSaveError, "a failed save must say why instead of doing nothing visible")
    }

    @MainActor
    func testCorruptSavedFileSurfacesErrorOnInit() throws {
        let (store, directory) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("this is not json".utf8).write(to: store.fileURL)
        let viewModel = StudioViewModel(paletteStore: store)
        XCTAssertNotNil(viewModel.paletteSaveError, "a corrupt saved file must be surfaced, not silently discarded")
        XCTAssertEqual(viewModel.project.tokens.count, 6, "corrupt file keeps the default palette")
    }

    func testMalformedEnvelopeReportsEnvelopeError() throws {
        let bad = try XCTUnwrap("""
        {"formatVersion": 1, "savedAt": "not-a-date", "project": {"id": "\(UUID().uuidString)", "title": "X", "tokens": [], "useSolidBackground": false, "customBackgroundHex": "#0F1117", "revision": 1}}
        """.data(using: .utf8))
        XCTAssertThrowsError(try PaletteStore.decodeProject(from: bad)) { error in
            XCTAssertTrue(error is DecodingError, "expected the real envelope decoding error, got \(error)")
        }
    }

    func testMicroCatalogKeysExistInAllLanguages() {
        let keys = ["micro.tap_hint", "micro.trigger", "micro.reset_state", "micro.catalog_title", "micro.catalog_subtitle", "micro.search", "micro.all_engines", "micro.all_categories"]
        for key in keys {
            for language in AppLanguage.allCases {
                let value = L10n.string(key, language: language)
                XCTAssertNotEqual(value, key, "Missing translation for '\(key)' in \(language.rawValue)")
            }
        }
        XCTAssertTrue(L10n.format("micro.catalog_title", language: .en, 62).contains("62"))
        XCTAssertTrue(L10n.format("micro.all_categories", language: .en, 62).contains("62"))
    }

    func testAnimationSnippetUsesRoleColorsNotPositions() throws {
        let reordered = PaletteProject(title: "Reordered", tokens: [
            ColorToken(name: "canvasBackground", lightHex: "#F8FAFC", darkHex: "#0B0E14", role: .background),
            ColorToken(name: "baseSurface", lightHex: "#F1F5F9", darkHex: "#121722", role: .surface),
            ColorToken(name: "brandPrimary", lightHex: "#1D4ED8", darkHex: "#60A5FA", role: .primary),
            ColorToken(name: "brandSecondary", lightHex: "#0891B2", darkHex: "#22D3EE", role: .secondary),
            ColorToken(name: "brandAccent", lightHex: "#D97706", darkHex: "#FBBF24", role: .accent),
        ])
        let animation = try XCTUnwrap(FullScreenAnimationPreset.allPresets.first)
        let snippet = CodeExportGenerator.generateSwiftUIAnimationSnippet(project: reordered, animation: animation, speed: 1.0)
        guard let start = snippet.range(of: "paletteColors: [Color] = [") else {
            XCTFail("snippet has no paletteColors")
            return
        }
        let list = String(snippet[start.upperBound...].prefix(while: { $0 != "]" }))
        XCTAssertTrue(list.hasPrefix("Color(red: 0.3765, green: 0.6471, blue: 0.9804)"), "first palette color must be the primary token by role, got: \(list)")
    }

    func testTransitionSnippetsMatchPreview() throws {
        let byMotion = Dictionary(uniqueKeysWithValues: TransitionPreset.all.map { ($0.motion, $0) })
        let blur = try XCTUnwrap(byMotion[.blurMaterialize])
        XCTAssertTrue(blur.swiftUISnippet.contains(".opacity.combined(with: .scale(scale: 0.96))"))
        let zoom = try XCTUnwrap(byMotion[.scaleCenterSpring])
        XCTAssertTrue(zoom.swiftUISnippet.contains(".scale(scale: 0.55, anchor: .center).combined(with: .opacity)"))
        let glass = try XCTUnwrap(byMotion[.glassMorphDissolve])
        XCTAssertTrue(glass.swiftUISnippet.contains(".scale(scale: 1.08).combined(with: .opacity)"))
        let flip = try XCTUnwrap(byMotion[.centuryCardFlipHalfTurn])
        XCTAssertTrue(flip.swiftUISnippet.contains("CenturyTiltModifier(angleXDegrees: 0, angleYDegrees: 72"))
        let doors = try XCTUnwrap(byMotion[.curtainRevealTop])
        XCTAssertTrue(doors.swiftUISnippet.contains(".mask("))
        let iris = try XCTUnwrap(byMotion[.irisCircleExpand])
        XCTAssertTrue(iris.swiftUISnippet.contains(".clipShape(Circle()"))
        for preset in TransitionPreset.all {
            XCTAssertFalse(preset.swiftUISnippet.isEmpty, "transition \(preset.id) has an empty snippet")
            XCTAssertFalse(preset.reference.isEmpty, "transition \(preset.id) has an empty reference")
            _ = preset.transition
        }
    }

    @MainActor
    func testRandomizePaletteSyncsSurfaceColors() {
        let viewModel = StudioViewModel()
        viewModel.randomizePalette()
        guard let primary = viewModel.project.tokens.first(where: { $0.role == .primary }) else {
            XCTFail("no primary token after randomize")
            return
        }
        let expected = ColorHexConverter.rgb(from: primary.lightHex)
        viewModel.removeToken(primary.id)
        let resolved = viewModel.resolvedSurfaceColor(for: .primary, isDark: false)
        guard let ns = NSColor(resolved).usingColorSpace(.sRGB) else {
            XCTFail("resolved color has no sRGB form")
            return
        }
        XCTAssertEqual(Double(ns.redComponent), expected.r, accuracy: 0.01)
        XCTAssertEqual(Double(ns.greenComponent), expected.g, accuracy: 0.01)
        XCTAssertEqual(Double(ns.blueComponent), expected.b, accuracy: 0.01)
    }

    func testSanitizedExportFilename() {
        XCTAssertEqual(sanitizedPaletteExportFilename("My Palette"), "My Palette")
        XCTAssertEqual(sanitizedPaletteExportFilename("a/b:c*d?e"), "a-b-c-d-e")
        XCTAssertEqual(sanitizedPaletteExportFilename("   "), "VibeUI Palette")
        XCTAssertEqual(sanitizedPaletteExportFilename(""), "VibeUI Palette")
    }

    @MainActor
    func testStudioViewModelInitialisesWithDefaults() {
        let viewModel = StudioViewModel()
        XCTAssertEqual(viewModel.selectedMode, .palette)
        XCTAssertEqual(viewModel.project.title, PaletteProject.defaultStudioPalette.title)
        XCTAssertEqual(viewModel.project.tokens.count, 6)
        XCTAssertEqual(viewModel.mapLatitude, MapDefaults.latitude, accuracy: 0.0001)
        XCTAssertEqual(viewModel.mapLongitude, MapDefaults.longitude, accuracy: 0.0001)
        XCTAssertEqual(viewModel.mapPitch, MapDefaults.pitch, accuracy: 0.001)
        XCTAssertEqual(viewModel.mapHeading, MapDefaults.heading, accuracy: 0.001)
        XCTAssertFalse(viewModel.forceDarkAppearance)
        XCTAssertFalse(viewModel.selectedAnimation.title.isEmpty)
        XCTAssertFalse(viewModel.selectedInteraction.title.isEmpty)
    }

    func testStudioModeHasTransitionsCase() {
        XCTAssertEqual(StudioMode.allCases.count, 10)
        XCTAssertEqual(StudioMode.allCases, [
            .palette, .colorMeter, .fullScreenAnimations, .microInteractions, .transitions,
            .imageExtraction, .fonts, .mapKit, .appIcons, .exportCode
        ])
        XCTAssertTrue(StudioMode.allCases.contains(.transitions))
        XCTAssertEqual(StudioMode.transitions.sectionGroup, .studio)
        XCTAssertEqual(StudioMode.transitions.systemImage, "arrow.left.arrow.right")
        XCTAssertEqual(StudioMode.transitions.rawValue, "transitions")
        for mode in StudioMode.allCases {
            XCTAssertFalse(mode.systemImage.isEmpty)
            XCTAssertFalse(mode.sectionGroup.rawValue.isEmpty)
        }
    }

    func testMotionTypeHasExactlyOneHundredFiveCases() {
        XCTAssertEqual(TransitionPreset.MotionType.allCases.count, 105)
        XCTAssertEqual(Set(TransitionPreset.MotionType.allCases.map(\.rawValue)).count, 105)
        XCTAssertTrue(TransitionPreset.MotionType.allCases.contains(.pushLeading))
        XCTAssertTrue(TransitionPreset.MotionType.allCases.contains(.glassMorphDissolve))
    }

    func testTransitionPresetsHaveUniqueIdsOneThroughOneHundredFive() {
        let presets = TransitionPreset.all
        XCTAssertEqual(presets.count, 105)
        XCTAssertEqual(presets.map(\.id), Array(1...105))
        XCTAssertEqual(Set(presets.map(\.id)).count, 105)
        XCTAssertEqual(Set(presets.map(\.motion)).count, 105)
        for preset in presets {
            XCTAssertFalse(preset.reference.isEmpty)
            XCTAssertFalse(preset.swiftUISnippet.isEmpty)
            _ = preset.transition
        }
    }

    @MainActor
    func testResolvedSurfaceColorUsesTokenColorsAndDerivedValues() {
        let viewModel = StudioViewModel()
        viewModel.mutateProject { state in
            for index in state.tokens.indices where state.tokens[index].role == .textPrimary {
                state.tokens[index].lightHex = "#112233"
                state.tokens[index].darkHex = "#DDEEFF"
            }
        }
        func hex(of color: Color) -> String? {
            guard let ns = NSColor(color).usingColorSpace(.sRGB) else { return nil }
            return ColorHexConverter.hex(r: Double(ns.redComponent), g: Double(ns.greenComponent), b: Double(ns.blueComponent))
        }
        XCTAssertEqual(hex(of: viewModel.resolvedSurfaceColor(for: .textPrimary, isDark: false)), "#112233")
        XCTAssertEqual(hex(of: viewModel.resolvedSurfaceColor(for: .textPrimary, isDark: true)), "#DDEEFF")
        XCTAssertNotNil(hex(of: viewModel.resolvedSurfaceColor(for: .textSecondary, isDark: false)))
        XCTAssertNotNil(hex(of: viewModel.resolvedSurfaceColor(for: .border, isDark: true)))
        XCTAssertNotNil(hex(of: viewModel.resolvedSurfaceColor(for: .card, isDark: false)))
        XCTAssertNotNil(hex(of: viewModel.resolvedSurfaceColor(for: .elevatedSurface, isDark: true)))
    }

    @MainActor
    func testMapConfigurationDefaultsMatchViewModel() {
        let viewModel = StudioViewModel()
        let config = StudioMapConfiguration()
        XCTAssertEqual(config.distance, viewModel.mapDistance, accuracy: 0.001)
        XCTAssertEqual(config.pitch, viewModel.mapPitch, accuracy: 0.001)
        XCTAssertEqual(config.heading, viewModel.mapHeading, accuracy: 0.001)
        XCTAssertEqual(config.latitude, viewModel.mapLatitude, accuracy: 0.0001)
        XCTAssertEqual(config.longitude, viewModel.mapLongitude, accuracy: 0.0001)
        XCTAssertEqual(config.distance, MapDefaults.distance, accuracy: 0.001)
        XCTAssertEqual(config.pitch, MapDefaults.pitch, accuracy: 0.001)
        XCTAssertEqual(config.heading, MapDefaults.heading, accuracy: 0.001)
        XCTAssertEqual(config.latitude, MapDefaults.latitude, accuracy: 0.0001)
        XCTAssertEqual(config.longitude, MapDefaults.longitude, accuracy: 0.0001)
    }

    @MainActor
    func testExportedMapSnippetUsesViewModelCameraDefaults() {
        let viewModel = StudioViewModel()
        let code = CodeExportGenerator.generateSwiftUIMapKitSnippet(project: viewModel.exportProject, config: viewModel.studioMapConfiguration)
        XCTAssertTrue(code.contains("distance: \(Int(MapDefaults.distance))"))
        XCTAssertTrue(code.contains("heading: \(Int(MapDefaults.heading))"))
        XCTAssertTrue(code.contains("pitch: \(Int(MapDefaults.pitch))"))
    }

    func testPortuguesePresetSubtitlesUseAccents() {
        let unaccented = ["Cartao", "Botao", "Expansao", "Transicao", "transicao", "elastico", "elastica", "dinamico", "dinamica", "fisica", "fisico", "particulas", "rotacao", "metalico", "metalica", "liquido", "liquida", "cromatico", "cromatica", "ondulacao", "Refracao", "Turbulencia", "Vortice", "colisao", "Pendulo", "deformacao", "harmonicos", "giroscopicos", "transformacao", "cartoes", "Helice", "translucido", "translucida", "iluminacao", "vibracao", "Aneis", "concentricos", "interferencia", "topograficas", "caleidoscopica", "isometricos", "Nucleo", "continuo", "continua", "Capsula", "cronometro", "localizacao", "Explosao", "atracao", "esforco", "cardiaco", "Trofeu", "tracado", "preco", "fusao", "pagina", "elevacao", "expansivel", "haptica", "instantanea", "Alternancia", "inclinacao", "circulo", "Reacoes", "trajetoria", "Validacao", "numerico", "Celebracao", "Maquina", "Icones", "Analise", "frequencia", "identificacao", "reproducao", "giratorio", "tatil", "marcacoes", "acoes", "celulas", "erupcoes", "entrelacadas", "dobraveis", "botoes"]
        for preset in FullScreenAnimationPreset.allPresets {
            let subtitle = preset.localizedSubtitle(language: .ptBR)
            for word in unaccented {
                XCTAssertFalse(subtitle.contains(word), "animation \(preset.id) pt-BR subtitle still has unaccented '\(word)': \(subtitle)")
            }
            XCTAssertFalse(subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "animation \(preset.id) pt-BR subtitle is empty")
            XCTAssertNotEqual(subtitle, preset.localizedSubtitle(language: .en), "animation \(preset.id) pt-BR subtitle falls back to English")
        }
        for preset in MicroInteractionPreset.allPresets {
            let subtitle = preset.localizedSubtitle(language: .ptBR)
            for word in unaccented {
                XCTAssertFalse(subtitle.contains(word), "micro \(preset.id) pt-BR subtitle still has unaccented '\(word)': \(subtitle)")
            }
            XCTAssertFalse(subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "micro \(preset.id) pt-BR subtitle is empty")
            XCTAssertNotEqual(subtitle, preset.localizedSubtitle(language: .en), "micro \(preset.id) pt-BR subtitle falls back to English")
        }
        XCTAssertEqual(L10n.string("animations.preset.1.subtitle", language: .ptBR), "Refração cáustica em vidro líquido com shader Metal")
        XCTAssertTrue(L10n.string("micro.preset.47.subtitle", language: .ptBR).contains("Some progresso"))
    }

    func testSpanishPreset51BookmarkSaveConfirmation() {
        XCTAssertEqual(L10n.string("micro.preset.51.title", language: .es), "Guardar con Confirmación")
        XCTAssertTrue(L10n.string("micro.preset.51.subtitle", language: .es).contains("El marcador"))
    }

}
