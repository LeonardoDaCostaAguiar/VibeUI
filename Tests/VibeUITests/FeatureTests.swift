import XCTest
import AppKit
import SwiftUI
import MetalKit
@testable import VibeUI

final class FeatureTests: XCTestCase {
    func testPalettePresetsHaveUniqueNamesCompleteColorsAndTranslations() {
        let renewed = PresetPalettes.renewed
        let classic = PresetPalettes.classic
        let all = PresetPalettes.all
        XCTAssertEqual(renewed.count, 14)
        XCTAssertEqual(classic.count, 14)
        XCTAssertEqual(all.count, 28)
        XCTAssertEqual(Set(all.map(\.id)).count, all.count)
        XCTAssertEqual(StudioPalettePreset.all.count, 13)
        XCTAssertEqual(Set(StudioPalettePreset.all.map(\.id)).count, 13)
        for preset in all {
            XCTAssertEqual(preset.project.tokens.count, 6, preset.id)
            XCTAssertEqual(Set(preset.project.tokens.map(\.role)).count, 6, preset.id)
            for token in preset.project.tokens {
                XCTAssertEqual(ColorHexConverter.normalize(token.lightHex), token.lightHex, preset.id)
                XCTAssertEqual(ColorHexConverter.normalize(token.darkHex), token.darkHex, preset.id)
            }
            let englishDescription = preset.localizedDescription(language: .en)
            for language in AppLanguage.allCases {
                let description = preset.localizedDescription(language: language)
                XCTAssertFalse(description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, preset.id)
                XCTAssertFalse(description.hasPrefix("palette.preset."), preset.id)
                if language != .en {
                    XCTAssertNotEqual(description, englishDescription, "\(preset.id) \(language.rawValue) description falls back to English")
                }
            }
        }
        for preset in StudioPalettePreset.all {
            XCTAssertFalse(preset.colors.isEmpty, preset.id)
            for colors in preset.colors.values {
                XCTAssertEqual(ColorHexConverter.normalize(colors.light), colors.light, preset.id)
                XCTAssertEqual(ColorHexConverter.normalize(colors.dark), colors.dark, preset.id)
            }
            XCTAssertEqual(Set(preset.descriptions.keys), Set(AppLanguage.allCases), preset.id)
            for language in AppLanguage.allCases {
                let description = preset.descriptions[language] ?? ""
                XCTAssertFalse(description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, preset.id)
            }
            XCTAssertNotEqual(preset.descriptions[.en], preset.descriptions[.ptBR], preset.id)
            XCTAssertNotEqual(preset.descriptions[.en], preset.descriptions[.es], preset.id)
        }
    }

    func testWorkspaceAccentColorAdaptsToLightAndDarkAppearance() {
        let tokens = PaletteProject.defaultStudioPalette.tokens
        let light = WindowChromeTheme(tokens: tokens, isDark: false)
        let dark = WindowChromeTheme(tokens: tokens, isDark: true)
        XCTAssertNotEqual(light.accentHex, dark.accentHex)
        XCTAssertNotEqual(light.backgroundHex, dark.backgroundHex)
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: light.onAccentHex, hex2: light.accentHex), 4.5)
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: dark.onAccentHex, hex2: dark.accentHex), 4.5)
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: light.accentTextHex, hex2: light.backgroundHex), 4.5)
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: dark.accentTextHex, hex2: dark.backgroundHex), 4.5)
    }

    @MainActor
    func testMapKitControlsRenderInBothAppearanceModes() {
        let model = StudioViewModel()
        model.selectedMode = .mapKit
        for isDark in [false, true] {
            model.forceDarkAppearance = isDark
            let host = NSHostingView(
                rootView: MainWorkspaceView()
                    .environmentObject(model)
                    .preferredColorScheme(isDark ? .dark : .light)
            )
            host.frame = NSRect(x: 0, y: 0, width: 1180, height: 760)
            host.layoutSubtreeIfNeeded()
            XCTAssertEqual(host.frame.size, CGSize(width: 1180, height: 760))
            XCTAssertGreaterThan(host.frame.width, host.frame.height)
            XCTAssertGreaterThan(host.fittingSize.width, 0)
            XCTAssertGreaterThan(host.fittingSize.height, 0)
        }
        for language in AppLanguage.allCases {
            let detail = L10n.string("help.map.detail", language: language)
            XCTAssertNotEqual(detail, "help.map.detail")
            XCTAssertFalse(detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if language != .en {
                XCTAssertNotEqual(detail, L10n.string("help.map.detail", language: .en), "\(language.rawValue) help.map.detail falls back to English")
            }
            XCTAssertEqual(L10n.string("mode.map_kit", language: language), "MapKit 3D")
        }
    }

    @MainActor
    func testApplyingEveryPaletteUpdatesBothColorVariants() {
        let model = StudioViewModel()
        for preset in PresetPalettes.all {
            model.applyPresetPalette(preset)
            XCTAssertEqual(model.project.title, preset.title, preset.id)
            XCTAssertEqual(model.project.tokens, preset.project.tokens, preset.id)
            for token in model.project.tokens {
                let expected = preset.project.tokens.first { $0.role == token.role }
                XCTAssertEqual(token.lightHex, expected?.lightHex, "\(preset.id) \(token.role)")
                XCTAssertEqual(token.darkHex, expected?.darkHex, "\(preset.id) \(token.role)")
            }
        }
    }

    func testColorConversionsAndContrast() {
        XCTAssertEqual(ColorHexConverter.normalize("abc"), "#AABBCC")
        XCTAssertEqual(ColorHexConverter.normalize("invalid"), ColorHexConverter.fallbackHex)
        XCTAssertEqual(WCAGAuditor.contrastRatio(hex1: "#FFFFFF", hex2: "#000000"), 21, accuracy: 0.01)
        let lab = CIELABConverter.rgbToLab(r: 0.2, g: 0.4, b: 0.8)
        let rgb = CIELABConverter.labToRgb(l: lab.l, a: lab.a, b: lab.b)
        XCTAssertEqual(rgb.r, 0.2, accuracy: 0.01)
        XCTAssertEqual(rgb.g, 0.4, accuracy: 0.01)
        XCTAssertEqual(rgb.b, 0.8, accuracy: 0.01)
        let teal = ColorMeasurements(hex: "#76C8C8")
        XCTAssertEqual(teal.red, 118)
        XCTAssertEqual(teal.green, 200)
        XCTAssertEqual(teal.blue, 200)
        XCTAssertEqual(teal.hue, 180, accuracy: 0.1)
        let generated = MeasuredColorPaletteGenerator.makePreset(from: teal.hex)
        XCTAssertEqual(generated.colors[.primary]?.light, teal.hex)
        XCTAssertEqual(generated.colors.count, ColorToken.TokenRole.allCases.count)
        let foreground = OKLCHThemeSynthesizer.enforceWCAGContrast(
            foregroundHex: "#334155", againstBackgroundHex: "#0B0E14",
            minimumRatio: 4.5, preferLighter: true
        )
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: foreground, hex2: "#0B0E14"), 4.5)
    }

    func testAllMotionCatalogsHaveUniquePresetsAndLocalizedContent() {
        let animations = FullScreenAnimationPreset.allPresets
        let interactions = MicroInteractionPreset.allPresets
        let transitions = TransitionPreset.all
        XCTAssertEqual(animations.count, 100)
        XCTAssertEqual(interactions.count, 85)
        XCTAssertEqual(transitions.count, 105)
        XCTAssertEqual(animations.map(\.id), Array(1...100))
        XCTAssertEqual(interactions.map(\.id), Array(1...85))
        XCTAssertEqual(transitions.map(\.id), Array(1...105))
        XCTAssertEqual(Set(animations.map(\.kind)).count, animations.count)
        XCTAssertEqual(Set(interactions.map(\.kind)).count, interactions.count)
        XCTAssertEqual(Set(transitions.map(\.motion)).count, transitions.count)
        for preset in animations {
            assertLocalizedPair(
                title: { preset.localizedTitle(language: $0) },
                subtitle: { preset.localizedSubtitle(language: $0) },
                keyPrefix: "animations.preset.",
                context: "animation \(preset.id)"
            )
        }
        for preset in interactions {
            assertLocalizedPair(
                title: { preset.localizedTitle(language: $0) },
                subtitle: { preset.localizedSubtitle(language: $0) },
                keyPrefix: "micro.preset.",
                context: "micro \(preset.id)"
            )
        }
        for preset in transitions {
            assertLocalizedPair(
                title: { preset.localizedTitle(language: $0) },
                subtitle: { preset.localizedSubtitle(language: $0) },
                keyPrefix: "transition.",
                context: "transition \(preset.id)"
            )
            let englishMotionName = preset.motion.localizedName(language: .en)
            for language in AppLanguage.allCases {
                let motionName = preset.motion.localizedName(language: language)
                XCTAssertFalse(motionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "transition \(preset.id) motion \(language.rawValue)")
                XCTAssertFalse(motionName.hasPrefix("transition.motion."), "transition \(preset.id) motion leaks key: \(motionName)")
                if language != .en {
                    XCTAssertNotEqual(motionName, englishMotionName, "transition \(preset.id) motion \(language.rawValue) falls back to English")
                }
            }
            XCTAssertFalse(preset.swiftUISnippet.isEmpty, "transition \(preset.id)")
        }
        for category in FullScreenAnimationPreset.Category.allCases {
            for language in AppLanguage.allCases where language != .en {
                XCTAssertNotEqual(
                    category.localizedTitle(language: language),
                    category.localizedTitle(language: .en),
                    "animation category \(category.rawValue) \(language.rawValue) falls back to English"
                )
            }
        }
        for category in TransitionPreset.Category.allCases {
            for language in AppLanguage.allCases where language != .en {
                XCTAssertNotEqual(
                    category.localizedTitle(language: language),
                    category.localizedTitle(language: .en),
                    "transition category \(category.rawValue) \(language.rawValue) falls back to English"
                )
            }
        }
        for category in MicroInteractionPreset.Category.allCases {
            for language in AppLanguage.allCases where language != .en {
                XCTAssertNotEqual(
                    category.localizedTitle(language: language),
                    category.localizedTitle(language: .en),
                    "micro category \(category.rawValue) \(language.rawValue) falls back to English"
                )
            }
        }
    }

    func testEveryLocalizationKeyHasMatchingFormatSpecifiersAndInsertsArgumentsInOrder() {
        let keys = L10n.allKeys
        XCTAssertGreaterThan(keys.count, 1000)
        var formatKeyCount = 0
        for key in keys {
            let englishTemplate = L10n.string(key, language: .en)
            let englishSpecifiers = L10n.formatSpecifiers(in: englishTemplate)
            for language in AppLanguage.allCases {
                let template = L10n.string(key, language: language)
                XCTAssertNotEqual(template, key, "\(key) \(language.rawValue) leaks its key")
                XCTAssertFalse(
                    template.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    "\(key) \(language.rawValue) is empty"
                )
                XCTAssertEqual(
                    L10n.formatSpecifiers(in: template),
                    englishSpecifiers,
                    "\(key) \(language.rawValue) format specifiers differ from English: \(template)"
                )
            }
            guard !englishSpecifiers.isEmpty else { continue }
            formatKeyCount += 1
            XCTAssertLessThanOrEqual(englishSpecifiers.count, 3, key)
            var arguments: [CVarArg] = []
            var sentinels: [String] = []
            for (index, specifier) in englishSpecifiers.enumerated() {
                if specifier == "%@" {
                    arguments.append("ZZSENTINEL\(index)ZZ")
                    sentinels.append("ZZSENTINEL\(index)ZZ")
                } else if specifier.hasSuffix("f") {
                    arguments.append(Double(901 + index) + 0.25)
                    sentinels.append("\(901 + index)")
                } else {
                    arguments.append(901 + index)
                    sentinels.append("\(901 + index)")
                }
            }
            for language in AppLanguage.allCases {
                let formatted: String
                switch arguments.count {
                case 1:
                    formatted = L10n.format(key, language: language, arguments[0])
                case 2:
                    formatted = L10n.format(key, language: language, arguments[0], arguments[1])
                default:
                    formatted = L10n.format(key, language: language, arguments[0], arguments[1], arguments[2])
                }
                var searchStart = formatted.startIndex
                for (index, sentinel) in sentinels.enumerated() {
                    let range = formatted.range(of: sentinel, range: searchStart..<formatted.endIndex)
                    XCTAssertNotNil(range, "\(key) \(language.rawValue) argument \(index) not inserted in order: \(formatted)")
                    if let range {
                        searchStart = range.upperBound
                    }
                    XCTAssertFalse(
                        formatted.contains(englishSpecifiers[index]),
                        "\(key) \(language.rawValue) left specifier \(englishSpecifiers[index]) in: \(formatted)"
                    )
                }
            }
        }
        XCTAssertGreaterThan(formatKeyCount, 40)
    }

    func testCenturyAnimationPresetsHaveDistinctExportMetadata() throws {
        let project = PaletteProject.defaultStudioPalette
        let interaction = try XCTUnwrap(MicroInteractionPreset.allPresets.first)
        let additions = FullScreenAnimationPreset.allPresets.filter { (73...100).contains($0.id) }
        XCTAssertEqual(additions.count, 28)
        XCTAssertEqual(Set(additions.map(\.kind)).count, 28)
        XCTAssertEqual(Set(additions.map(\.title)).count, 28)
        for preset in additions {
            let swiftUI = CodeExportGenerator.generate(
                project: project,
                format: .swiftUI,
                selectedAnimation: preset,
                selectedInteraction: interaction
            )
            XCTAssertTrue(swiftUI.contains(preset.title), preset.title)
            XCTAssertTrue(swiftUI.contains(preset.engine.rawValue), preset.title)
            let nativeConfig = CodeExportGenerator.generate(
                project: project,
                format: .metalAndPhysics,
                selectedAnimation: preset,
                selectedInteraction: interaction
            )
            XCTAssertTrue(nativeConfig.contains(preset.title), preset.title)
            let json = CodeExportGenerator.generate(
                project: project,
                format: .jsonTokens,
                selectedAnimation: preset,
                selectedInteraction: interaction
            )
            let root = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
            let motion = try XCTUnwrap(root["motion"] as? [String: Any])
            let animation = try XCTUnwrap(motion["fullScreenAnimation"] as? [String: Any])
            XCTAssertEqual(animation["title"] as? String, preset.title)
            XCTAssertEqual(animation["engine"] as? String, preset.engine.rawValue)
            XCTAssertEqual(animation["category"] as? String, preset.category.rawValue)
        }
    }

    func testCodeExportFormatsAndEveryInteraction() throws {
        let project = PaletteProject.defaultStudioPalette
        let animation = FullScreenAnimationPreset.allPresets[0]
        let markers: [ExportFormat: String] = [
            .swiftUI: "VibeUITokens", .metalAndPhysics: "VibeUIMotionConfig",
            .jsonTokens: "\"tokens\"", .cssVariables: "--cc-canvas-bg"
        ]
        XCTAssertEqual(Set(markers.keys), Set(ExportFormat.allCases))
        for format in ExportFormat.allCases {
            let code = CodeExportGenerator.generate(
                project: project, format: format, selectedAnimation: animation,
                selectedInteraction: MicroInteractionPreset.allPresets[0]
            )
            XCTAssertTrue(code.contains(try XCTUnwrap(markers[format])), format.rawValue)
            XCTAssertFalse(code.contains("struct GeneratedView"), format.rawValue)
        }
        for interaction in MicroInteractionPreset.allPresets {
            let json = CodeExportGenerator.generate(
                project: project, format: .jsonTokens,
                selectedAnimation: animation, selectedInteraction: interaction
            )
            let root = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
            let motion = try XCTUnwrap(root["motion"] as? [String: Any])
            let metadata = try XCTUnwrap(motion["microInteraction"] as? [String: String])
            XCTAssertEqual(metadata["title"], interaction.title)
            XCTAssertEqual(metadata["engine"], interaction.engine.rawValue)
            XCTAssertFalse(
                CodeExportGenerator.generateSwiftUIMicroInteractionSnippet(
                    project: project, interaction: interaction
                ).isEmpty,
                interaction.title
            )
        }
    }

    @MainActor
    func testAnimationPlaybackAndMapCodeReflectCurrentState() {
        let model = StudioViewModel()
        let trigger = model.animationTriggerID
        model.triggerAnimation(FullScreenAnimationPreset.allPresets[1])
        XCTAssertTrue(model.isAnimationPlaying)
        XCTAssertNotEqual(model.animationTriggerID, trigger)
        XCTAssertEqual(model.selectedAnimation.id, FullScreenAnimationPreset.allPresets[1].id)
        model.mapLatitude = 40.7128
        model.mapLongitude = -74.006
        model.mapDistance = 1300
        XCTAssertTrue(model.currentMapKitSwiftCode().contains("40.7128"))
        XCTAssertTrue(model.currentMapKitSwiftCode().contains("-74.006"))
        XCTAssertTrue(model.currentMapKitSwiftCode().contains("1300"))
    }

    @MainActor
    func testMotionSectionsRenderAndKeepSelection() throws {
        let model = StudioViewModel()
        model.selectedAnimation = try XCTUnwrap(FullScreenAnimationPreset.allPresets.last)
        model.selectedInteraction = try XCTUnwrap(MicroInteractionPreset.allPresets.last)
        model.selectedTransitionID = try XCTUnwrap(TransitionPreset.all.last).id
        let stages: [(StudioMode, AnyView)] = [
            (.fullScreenAnimations, AnyView(FullScreenAnimationsStageView().environmentObject(model))),
            (.microInteractions, AnyView(MicroInteractionsStageView().environmentObject(model))),
            (.transitions, AnyView(TransitionsLibraryView().environmentObject(model)))
        ]
        for (mode, stage) in stages {
            model.selectedMode = mode
            let host = NSHostingView(rootView: stage)
            host.frame = NSRect(x: 0, y: 0, width: 1180, height: 760)
            host.layoutSubtreeIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.1))
            XCTAssertEqual(host.frame.size, CGSize(width: 1180, height: 760), mode.rawValue)
            XCTAssertGreaterThan(host.frame.width, host.frame.height, mode.rawValue)
            XCTAssertGreaterThan(host.fittingSize.width, 0, mode.rawValue)
            XCTAssertGreaterThan(host.fittingSize.height, 0, mode.rawValue)
        }
        XCTAssertEqual(model.selectedAnimation.id, FullScreenAnimationPreset.allPresets.last?.id)
        XCTAssertEqual(model.selectedInteraction.id, MicroInteractionPreset.allPresets.last?.id)
        XCTAssertEqual(model.selectedTransitionID, TransitionPreset.all.last?.id)
    }

    @MainActor
    func testCanvasAnimationsRenderDistinctPreviews() throws {
        let presets = Array(FullScreenAnimationPreset.allPresets.filter { $0.engine == .swiftUICanvas }.prefix(5))
        XCTAssertEqual(presets.count, 5)
        let colors: [Color] = [.cyan, .purple, .mint]
        var previews = Set<Data>()
        for preset in presets {
            previews.insert(try previewPixels(
                FullScreenAnimationsStageView.FullScreenProceduralCanvas(
                    preset: preset,
                    colors: colors,
                    backgroundColor: .black,
                    speed: 1,
                    isPlaying: false
                )
            ))
        }
        XCTAssertEqual(previews.count, presets.count)
    }

    @MainActor
    func testNativeEnginePreviewsRender() {
        let colors: [Color] = [.cyan, .purple, .mint]
        let previews: [(String, AnyView)] = [
            ("metal", AnyView(MetalShaderCanvasView(mode: .liquidGlassRefraction, colors: colors, speed: 1, isPlaying: false))),
            ("spriteKit", AnyView(SpriteKitPhysicsStageView(kind: .orbitalOrbs, colors: colors, speed: 1, isPlaying: false))),
            ("coreAnimation", AnyView(CoreAnimationLayerStageView(preset: .replicatorPulseHalo, colors: colors, speed: 1, isPlaying: false))),
            ("sceneKit", AnyView(RealityKitSpatialStageView(preset: .glassTorusKnot, colors: colors, speed: 1, isPlaying: false)))
        ]
        for (name, preview) in previews {
            let size = CGSize(width: 260, height: 480)
            let host = NSHostingView(rootView: preview.frame(width: size.width, height: size.height))
            host.frame = CGRect(origin: .zero, size: size)
            host.layoutSubtreeIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
            XCTAssertEqual(host.frame.size, CGSize(width: 260, height: 480), name)
            XCTAssertEqual(host.fittingSize.width, 260, accuracy: 0.5, name)
            XCTAssertEqual(host.fittingSize.height, 480, accuracy: 0.5, name)
            XCTAssertGreaterThan(host.fittingSize.height, host.fittingSize.width, name)
        }
    }

    func testMetalShaderModesCoverEveryRawValue() {
        for rawValue in 0...9 {
            XCTAssertNotNil(MetalShaderCanvasView.ShaderMode(rawValue: rawValue))
        }
        XCTAssertNil(MetalShaderCanvasView.ShaderMode(rawValue: 10))
        XCTAssertNil(MetalShaderCanvasView.ShaderMode(rawValue: -1))
        let metalPresets = FullScreenAnimationPreset.allPresets.filter { $0.engine == .metalShader }
        XCTAssertFalse(metalPresets.isEmpty)
    }

    func testImageExtractionAndIconValidationRejectInvalidInput() {
        let invalid = Data("invalid".utf8)
        XCTAssertNil(KMeansLabExtractor.extractPalette(from: invalid))
        XCTAssertThrowsError(try AppIconVariantGenerator.validateAndGenerate(from: invalid))
        XCTAssertFalse(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/example.png")))
        XCTAssertTrue(VariableFontLoader.isSupportedFontURL(URL(fileURLWithPath: "/tmp/example.TTF")))
    }

    func testImageExtractionFromColoredPNG() throws {
        let image = try coloredPNG(size: 48)
        let colors = try XCTUnwrap(KMeansLabExtractor.extractPalette(from: image))
        XCTAssertFalse(colors.isEmpty)
        for token in colors {
            XCTAssertEqual(ColorHexConverter.normalize(token.lightHex), token.lightHex)
            XCTAssertEqual(ColorHexConverter.normalize(token.darkHex), token.darkHex)
        }
    }

    @MainActor
    func testImageImportKeepsOriginalImageAndColors() throws {
        let model = StudioViewModel()
        let data = try coloredPNG(size: 64)
        XCTAssertNil(model.extractedImageData)
        let tokensBefore = model.project.tokens.map(\.lightHex)
        XCTAssertTrue(model.importPalette(fromImageData: data))
        XCTAssertEqual(model.project.tokens.map(\.lightHex), tokensBefore)
        XCTAssertTrue(model.hasPendingExtractedPalette)
        XCTAssertEqual(model.extractedImageData, data)
        model.applyPendingExtractedPalette()
        XCTAssertFalse(model.hasPendingExtractedPalette)
        XCTAssertEqual(model.project.tokens.count, model.extractedImageColors.count)
        XCTAssertEqual(model.project.tokens.map(\.lightHex), model.extractedImageColors.map(\.hex))
        XCTAssertFalse(model.extractedImageColors.isEmpty)
        XCTAssertEqual(model.extractedImageColors.map(\.number), Array(1...model.extractedImageColors.count))
        for color in model.extractedImageColors {
            XCTAssertEqual(ColorHexConverter.normalize(color.hex), color.hex)
        }
        XCTAssertEqual(L10n.format("image.color_number", language: .ptBR, 2), "Cor 2")
        XCTAssertEqual(L10n.format("image.color_number", language: .en, 2), "Color 2")
        XCTAssertEqual(L10n.format("image.color_number", language: .es, 2), "Color 2")
        for language in AppLanguage.allCases {
            let detail = L10n.string("help.image.detail", language: language)
            XCTAssertNotEqual(detail, "help.image.detail")
            XCTAssertFalse(detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if language != .en {
                XCTAssertNotEqual(detail, L10n.string("help.image.detail", language: .en), "\(language.rawValue) help.image.detail falls back to English")
            }
            XCTAssertNotEqual(L10n.string("help.map.detail", language: language), "help.map.detail")
        }
        XCTAssertEqual(L10n.string("image.choose", language: .ptBR), "Escolher uma imagem ou arraste a imagem aqui")
        XCTAssertEqual(L10n.string("image.choose", language: .en), "Choose an image or drag it here")
        XCTAssertEqual(L10n.string("image.choose", language: .es), "Elige una imagen o arrástrala aquí")
        XCTAssertFalse(model.importPalette(fromImageData: Data("invalid".utf8)))
        XCTAssertEqual(model.extractedImageData, data)
    }

    func testIconVariantsAreGenerated() throws {
        let image = try coloredPNG(size: 1024)
        let variants = try AppIconVariantGenerator.validateAndGenerate(from: image)
        let dark = try XCTUnwrap(NSBitmapImageRep(data: variants.darkPNGData))
        let tinted = try XCTUnwrap(NSBitmapImageRep(data: variants.tintedPNGData))
        XCTAssertEqual(dark.pixelsWide, 1024)
        XCTAssertEqual(dark.pixelsHigh, 1024)
        XCTAssertEqual(tinted.pixelsWide, 1024)
        XCTAssertEqual(tinted.pixelsHigh, 1024)
        XCTAssertEqual(dark.pixelsWide, dark.pixelsHigh)
        XCTAssertEqual(tinted.pixelsWide, tinted.pixelsHigh)
        XCTAssertNotEqual(variants.darkPNGData, variants.tintedPNGData)
    }

    func testBundledCodeFontAndLocalizedModes() {
        XCTAssertEqual(CodeFont.makeNSFont(size: 14).fontName, CodeFont.postScriptName)
        XCTAssertEqual(StudioMode.allCases.count, 10)
        for mode in StudioMode.allCases {
            for language in AppLanguage.allCases {
                let title = mode.localizedTitle(language: language)
                let subtitle = mode.localizedSubtitle(language: language)
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, mode.rawValue)
                XCTAssertFalse(subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, mode.rawValue)
                for keyPrefix in ["mode.", "animations.tab.", "image.", "fonts."] {
                    XCTAssertFalse(title.hasPrefix(keyPrefix), "\(mode.rawValue) \(language.rawValue) title leaks key: \(title)")
                }
                XCTAssertFalse(subtitle.hasPrefix("mode."), "\(mode.rawValue) \(language.rawValue) subtitle leaks key: \(subtitle)")
                if language != .en {
                    if mode == .mapKit {
                        XCTAssertEqual(title, "MapKit 3D", mode.rawValue)
                    } else {
                        XCTAssertNotEqual(title, mode.localizedTitle(language: .en), "\(mode.rawValue) \(language.rawValue) title falls back to English")
                    }
                    XCTAssertNotEqual(subtitle, mode.localizedSubtitle(language: .en), "\(mode.rawValue) \(language.rawValue) subtitle falls back to English")
                }
            }
        }
    }

    @MainActor
    func testUpdateResponseAndVersionComparison() throws {
        XCTAssertTrue(try AppVersionComparator.isNewer("v2.0.1", than: "2.0.0"))
        XCTAssertFalse(try AppVersionComparator.isNewer("v2.0.0", than: "2.0.0"))
        XCTAssertThrowsError(try AppVersionComparator.isNewer("v2.x", than: "2.0.0"))
        XCTAssertEqual(
            try AppUpdateChecker.state(for: Data(), statusCode: 404, currentVersion: "2.0.0"),
            .noUpdateAvailable
        )
        XCTAssertThrowsError(try AppUpdateChecker.state(for: Data(), statusCode: 500, currentVersion: "2.0.0"))
    }

    @MainActor
    func testUpdateCheckerReadsVersionFromDmgRelease() throws {
        let json = """
        [
          {"tag_name": "v2.0.0", "assets": [{"name": "VibeUI-macOS.zip", "browser_download_url": "https://example.com/VibeUI-macOS.zip"}]},
          {"tag_name": "v2.1.0", "assets": [{"name": "VibeUI-macOS.dmg", "browser_download_url": "https://example.com/VibeUI-macOS.dmg"}]}
        ]
        """
        let data = Data(json.utf8)
        let expectedURL = try XCTUnwrap(URL(string: "https://example.com/VibeUI-macOS.dmg"))
        XCTAssertEqual(
            try AppUpdateChecker.state(for: data, statusCode: 200, currentVersion: "2.0.0"),
            .updateAvailable(currentVersion: "2.0.0", latestVersion: "v2.1.0", downloadURL: expectedURL)
        )
        XCTAssertEqual(
            try AppUpdateChecker.state(for: data, statusCode: 200, currentVersion: "2.1.0"),
            .upToDate(currentVersion: "2.1.0", latestVersion: "v2.1.0")
        )
        XCTAssertEqual(AppUpdateChecker.dmgAssetNames, ["VibeUI-macOS.dmg"])
    }

    @MainActor
    func testEveryWorkspaceModeRenders() {
        let model = StudioViewModel()
        XCTAssertEqual(StudioMode.allCases.count, 10)
        for mode in StudioMode.allCases {
            model.selectedMode = mode
            let host = NSHostingView(rootView: MainWorkspaceView().environmentObject(model))
            host.frame = NSRect(x: 0, y: 0, width: 1180, height: 760)
            host.layoutSubtreeIfNeeded()
            XCTAssertEqual(host.frame.size, CGSize(width: 1180, height: 760), mode.rawValue)
            XCTAssertGreaterThan(host.frame.width, host.frame.height, mode.rawValue)
            XCTAssertGreaterThan(host.fittingSize.width, 0, mode.rawValue)
            XCTAssertGreaterThan(host.fittingSize.height, 0, mode.rawValue)
        }
    }

private func assertLocalizedPair(
        title: (AppLanguage) -> String,
        subtitle: (AppLanguage) -> String,
        keyPrefix: String,
        context: String
    ) {
        let englishTitle = title(.en)
        let englishSubtitle = subtitle(.en)
        for language in AppLanguage.allCases {
            let localizedTitle = title(language)
            let localizedSubtitle = subtitle(language)
            XCTAssertFalse(
                localizedTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                "\(context) \(language.rawValue) title"
            )
            XCTAssertFalse(
                localizedSubtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                "\(context) \(language.rawValue) subtitle"
            )
            XCTAssertFalse(localizedTitle.hasPrefix(keyPrefix), "\(context) \(language.rawValue) title leaks key: \(localizedTitle)")
            XCTAssertFalse(localizedSubtitle.hasPrefix(keyPrefix), "\(context) \(language.rawValue) subtitle leaks key: \(localizedSubtitle)")
            if language != .en {
                XCTAssertNotEqual(localizedTitle, englishTitle, "\(context) \(language.rawValue) title falls back to English")
                XCTAssertNotEqual(localizedSubtitle, englishSubtitle, "\(context) \(language.rawValue) subtitle falls back to English")
            }
        }
    }

    private func coloredPNG(size: Int) throws -> Data {
        let image = try XCTUnwrap(NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
            samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
            bytesPerRow: 0, bitsPerPixel: 0
        ))
        let context = try XCTUnwrap(NSGraphicsContext(bitmapImageRep: image)).cgContext
        for (index, color) in [NSColor.red, .green, .blue].enumerated() {
            context.setFillColor(color.cgColor)
            context.fill(CGRect(x: size * index / 3, y: 0, width: size / 3 + 1, height: size))
        }
        return try XCTUnwrap(image.representation(using: .png, properties: [:]))
    }

    @MainActor
    private func previewPixels<Content: View>(_ content: Content) throws -> Data {
        let size = CGSize(width: 260, height: 480)
        let host = NSHostingView(rootView: content.frame(width: size.width, height: size.height))
        host.frame = CGRect(origin: .zero, size: size)
        host.layoutSubtreeIfNeeded()
        let bounds = CGRect(origin: .zero, size: size)
        let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: bounds))
        host.cacheDisplay(in: bounds, to: bitmap)
        let pixels = try XCTUnwrap(bitmap.bitmapData)
        return Data(bytes: pixels, count: bitmap.bytesPerRow * bitmap.pixelsHigh)
    }
}
