import XCTest
import AppKit
import SwiftUI
import MetalKit
@testable import VibeUI

final class FeatureTests: XCTestCase {
    func testPalettePresetsHaveUniqueNamesCompleteColorsAndTranslations() {
        let presets = StudioPalettePreset.all
        XCTAssertEqual(presets.count, 14)
        XCTAssertEqual(Set(presets.map(\.name)).count, presets.count)
        for preset in presets {
            for role in PaletteProject.defaultStudioPalette.tokens.map(\.role) {
                guard let colors = preset.colors[role] else {
                    XCTFail("\(preset.name): \(role)")
                    continue
                }
                XCTAssertEqual(ColorHexConverter.normalize(colors.light), colors.light)
                XCTAssertEqual(ColorHexConverter.normalize(colors.dark), colors.dark)
            }
            for language in AppLanguage.allCases {
                XCTAssertFalse(preset.localizedName(language).isEmpty)
                XCTAssertFalse(preset.localizedDescription(language).isEmpty)
                if language != .ptBR {
                    XCTAssertNotEqual(preset.localizedDescription(language), preset.description)
                }
            }
        }
    }

    func testWorkspaceAccentColorAdaptsToLightAndDarkAppearance() throws {
        let color = NSColor(WorkspaceColors.accent)
        let foregroundColor = NSColor(WorkspaceColors.accentForeground)
        let lightAppearance = try XCTUnwrap(NSAppearance(named: .aqua))
        let darkAppearance = try XCTUnwrap(NSAppearance(named: .darkAqua))
        var lightColor: NSColor?
        var darkColor: NSColor?
        var lightForegroundColor: NSColor?
        var darkForegroundColor: NSColor?
        lightAppearance.performAsCurrentDrawingAppearance {
            lightColor = color.usingColorSpace(.deviceRGB)
            lightForegroundColor = foregroundColor.usingColorSpace(.deviceRGB)
        }
        darkAppearance.performAsCurrentDrawingAppearance {
            darkColor = color.usingColorSpace(.deviceRGB)
            darkForegroundColor = foregroundColor.usingColorSpace(.deviceRGB)
        }
        let light = try XCTUnwrap(lightColor)
        let dark = try XCTUnwrap(darkColor)
        let lightForeground = try XCTUnwrap(lightForegroundColor)
        let darkForeground = try XCTUnwrap(darkForegroundColor)

        XCTAssertEqual(light.redComponent, 8.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(light.greenComponent, 116.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(light.blueComponent, 129.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(dark.redComponent, 107.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(dark.greenComponent, 220.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(dark.blueComponent, 215.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(lightForeground.redComponent, 1, accuracy: 0.01)
        XCTAssertEqual(lightForeground.greenComponent, 1, accuracy: 0.01)
        XCTAssertEqual(lightForeground.blueComponent, 1, accuracy: 0.01)
        XCTAssertEqual(darkForeground.redComponent, 27.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(darkForeground.greenComponent, 38.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(darkForeground.blueComponent, 49.0 / 255.0, accuracy: 0.01)
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: "#FFFFFF", hex2: "#087481"), 4.5)
        XCTAssertGreaterThanOrEqual(WCAGAuditor.contrastRatio(hex1: "#1B2631", hex2: "#6BDCD7"), 4.5)
    }

    @MainActor
    func testMapKitControlsRenderInBothAppearanceModes() throws {
        let directory = try temporaryDirectory()
        let model = StudioViewModel(autosaveURL: directory.appendingPathComponent("autosave.json"))
        model.selectedMode = .mapKit

        for isDark in [false, true] {
            model.forceDarkAppearance = isDark
            let host = NSHostingView(
                rootView: MainWorkspaceView()
                    .environmentObject(model)
                    .preferredColorScheme(isDark ? .dark : .light)
            )
            host.frame = NSRect(x: 0, y: 0, width: 1440, height: 900)
            host.layoutSubtreeIfNeeded()
            XCTAssertGreaterThan(host.fittingSize.width, 0)
            XCTAssertGreaterThan(host.fittingSize.height, 0)
        }

        for language in AppLanguage.allCases {
            XCTAssertFalse(L10n.string("map.toggle.on", language: language).isEmpty)
            XCTAssertFalse(L10n.string("map.toggle.off", language: language).isEmpty)
        }
    }

    @MainActor
    func testApplyingEveryPaletteUpdatesBothColorVariants() throws {
        let directory = try temporaryDirectory()
        let model = StudioViewModel(autosaveURL: directory.appendingPathComponent("autosave.json"))
        for preset in StudioPalettePreset.all {
            model.applyPresetPalette(preset)
            for token in model.project.tokens {
                guard let colors = preset.colors[token.role] else { continue }
                XCTAssertEqual(token.lightHex, colors.light, "\(preset.name) \(token.role)")
                XCTAssertEqual(token.darkHex, colors.dark, "\(preset.name) \(token.role)")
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
        XCTAssertEqual(teal.hue, 180, accuracy: 0.1)
        let generated = MeasuredColorPaletteGenerator.makePreset(from: teal.hex)
        XCTAssertEqual(generated.colors[.primary]?.light, teal.hex)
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
        XCTAssertEqual(Set(animations.map(\.id)).count, animations.count)
        XCTAssertEqual(Set(interactions.map(\.id)).count, interactions.count)
        XCTAssertEqual(Set(transitions.map(\.id)).count, transitions.count)
        XCTAssertEqual(animations.count, 64)
        XCTAssertEqual(interactions.count, 64)
        XCTAssertEqual(transitions.count, 32)
        let removedAnimationIDs: Set<Int> = [
            34, 36, 37, 39, 41, 42, 43, 44, 45, 46, 47, 48, 49,
            50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62
        ]
        XCTAssertTrue(removedAnimationIDs.isDisjoint(with: Set(animations.map(\.id))))
        XCTAssertEqual(FullScreenAnimationPreset.preset(forID: 34)?.id, 40)
        XCTAssertEqual(FullScreenAnimationPreset.preset(forID: 37)?.id, 33)
        XCTAssertEqual(FullScreenAnimationPreset.preset(forID: 42)?.id, 35)
        XCTAssertEqual(FullScreenAnimationPreset.preset(forID: 60)?.id, 38)
        for language in AppLanguage.allCases {
            for preset in animations {
                XCTAssertFalse(preset.localizedSubtitle(language).isEmpty)
            }

            func testNewAnimationPresetsUseEveryEngineAndHaveDistinctExportMetadata() throws {
                let project = PaletteProject.defaultStudioPalette
                let interaction = try XCTUnwrap(MicroInteractionPreset.allPresets.first)
                let additions = FullScreenAnimationPreset.allPresets.filter { (65...90).contains($0.id) }
                XCTAssertEqual(additions.count, 26)
                XCTAssertEqual(Set(additions.map(\.kind)).count, 26)
                XCTAssertEqual(Set(additions.map(\.id)), Set(65...90))

                let engineCounts = Dictionary(grouping: additions, by: \.engine).mapValues(\.count)
                XCTAssertEqual(engineCounts[.metalShader], 6)
                XCTAssertEqual(engineCounts[.spriteKit], 5)
                XCTAssertEqual(engineCounts[.coreAnimation], 5)
                XCTAssertEqual(engineCounts[.realityKit], 5)
                XCTAssertEqual(engineCounts[.swiftUICanvas], 5)

                for preset in additions {
                    switch preset.engine {
                    case .metalShader:
                        XCTAssertNotNil(MetalShaderCanvasView.ShaderMode(rawValue: try XCTUnwrap(preset.nativeRendererIndex)), preset.title)
                    case .spriteKit:
                        XCTAssertNotNil(SpriteKitPhysicsStageView.SceneKind(rawValue: try XCTUnwrap(preset.nativeRendererIndex)), preset.title)
                    case .coreAnimation:
                        XCTAssertNotNil(CoreAnimationLayerStageView.LayerPreset(rawValue: try XCTUnwrap(preset.nativeRendererIndex)), preset.title)
                    case .realityKit:
                        XCTAssertNotNil(RealityKitSpatialStageView.SpatialPreset(rawValue: try XCTUnwrap(preset.nativeRendererIndex)), preset.title)
                    case .swiftUICanvas:
                        XCTAssertNil(preset.nativeRendererIndex, preset.title)
                    }

                    let swiftUI = CodeExportGenerator.generate(
                        project: project,
                        format: .swiftUI,
                        selectedAnimation: preset,
                        selectedInteraction: interaction
                    )
                    XCTAssertTrue(swiftUI.contains("activeFullScreenPresetID = \(preset.id)"), preset.title)
                    XCTAssertTrue(swiftUI.contains(preset.title), preset.title)

                    let nativeConfig = CodeExportGenerator.generate(
                        project: project,
                        format: .metalAndPhysics,
                        selectedAnimation: preset,
                        selectedInteraction: interaction
                    )
                    XCTAssertTrue(nativeConfig.contains("activeFullScreenPresetID = \(preset.id)"), preset.title)

                    let json = CodeExportGenerator.generate(
                        project: project,
                        format: .jsonTokens,
                        selectedAnimation: preset,
                        selectedInteraction: interaction
                    )
                    let root = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
                    let motion = try XCTUnwrap(root["motion"] as? [String: Any])
                    let animation = try XCTUnwrap(motion["fullScreenAnimation"] as? [String: Any])
                    XCTAssertEqual(animation["id"] as? Int, preset.id)
                    XCTAssertEqual(animation["title"] as? String, preset.title)
                    XCTAssertEqual(animation["engine"] as? String, preset.engine.rawValue)
                }
            }
            for preset in interactions {
                XCTAssertFalse(preset.localizedSubtitle(language).isEmpty)
            }
            for preset in transitions {
                XCTAssertFalse(preset.localizedTitle(language: language).hasPrefix("transitions."))
                XCTAssertFalse(preset.localizedSubtitle(language: language).hasPrefix("transitions."))
                XCTAssertFalse(preset.swiftUISnippet.isEmpty)
            }
        }
    }

    func testCodeExportFormatsAndEveryInteraction() throws {
        let project = PaletteProject.defaultStudioPalette
        let animation = FullScreenAnimationPreset.allPresets[0]
        let markers: [ExportFormat: String] = [
            .swiftUI: "VibeUITokens", .metalAndPhysics: "VibeUIMotionConfig",
            .jsonTokens: "\"tokens\"", .cssVariables: "--cc-canvas-bg"
        ]
        for format in ExportFormat.allCases {
            let code = CodeExportGenerator.generate(
                project: project, format: format, selectedAnimation: animation,
                selectedInteraction: MicroInteractionPreset.allPresets[0]
            )
            XCTAssertTrue(code.contains(try XCTUnwrap(markers[format])))
            XCTAssertFalse(code.contains("struct GeneratedView"))
        }
        for interaction in MicroInteractionPreset.allPresets {
            let json = CodeExportGenerator.generate(project: project, format: .jsonTokens, selectedAnimation: animation, selectedInteraction: interaction)
            let root = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
            let motion = try XCTUnwrap(root["motion"] as? [String: Any])
            let metadata = try XCTUnwrap(motion["microInteraction"] as? [String: String])
            XCTAssertEqual(metadata["title"], interaction.title)
            XCTAssertEqual(metadata["category"], interaction.category.rawValue)
            XCTAssertNil(metadata["reference"])
            XCTAssertFalse(CodeExportGenerator.generateSwiftUIMicroInteractionSnippet(project: project, interaction: interaction).isEmpty)
        }
    }

    @MainActor
    func testAnimationPlaybackAndMapCodeReflectCurrentState() throws {
        let directory = try temporaryDirectory()
        let model = StudioViewModel(autosaveURL: directory.appendingPathComponent("autosave.json"))
        let trigger = model.animationTriggerID
        model.triggerAnimation(FullScreenAnimationPreset.allPresets[1])
        XCTAssertTrue(model.isAnimationPlaying)
        XCTAssertEqual(model.animationTriggerID, trigger + 1)
        model.mapLatitude = 40.7128
        model.mapLongitude = -74.006
        model.mapDistance = 1300
        XCTAssertTrue(model.currentMapKitSwiftCode.contains("40.71280"))
        XCTAssertTrue(model.currentMapKitSwiftCode.contains("-74.00600"))
        XCTAssertTrue(model.currentMapKitSwiftCode.contains("distance: 1300"))
    }

    @MainActor
    func testMotionSectionsSelectFirstCatalogItemOnAppearance() throws {
        let directory = try temporaryDirectory()
        let model = StudioViewModel(autosaveURL: directory.appendingPathComponent("autosave.json"))

        model.selectedAnimation = try XCTUnwrap(FullScreenAnimationPreset.allPresets.last)
        let initialAnimationTrigger = model.animationTriggerID
        let animationHost = NSHostingView(rootView: FullScreenAnimationsStageView().environmentObject(model))
        animationHost.frame = NSRect(x: 0, y: 0, width: 1440, height: 900)
        animationHost.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(model.selectedAnimation.id, FullScreenAnimationPreset.allPresets.first?.id)
        XCTAssertTrue(model.isAnimationPlaying)
        XCTAssertEqual(model.animationTriggerID, initialAnimationTrigger + 1)

        model.selectedInteraction = try XCTUnwrap(MicroInteractionPreset.allPresets.last)
        let interactionHost = NSHostingView(rootView: MicroInteractionsStageView().environmentObject(model))
        interactionHost.frame = NSRect(x: 0, y: 0, width: 1440, height: 900)
        interactionHost.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(model.selectedInteraction.id, MicroInteractionPreset.allPresets.first?.id)

        model.selectedTransition = try XCTUnwrap(TransitionPreset.all.last)
        let transitionHost = NSHostingView(rootView: TransitionsLibraryView().environmentObject(model))
        transitionHost.frame = NSRect(x: 0, y: 0, width: 1440, height: 900)
        transitionHost.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(model.selectedTransition.id, TransitionPreset.all.first?.id)
    }

    @MainActor
    func testAnimationPreviewChangesAfterNordicCurtainAndTaskProgressSelections() throws {
        let directory = try temporaryDirectory()
        let model = StudioViewModel(autosaveURL: directory.appendingPathComponent("autosave.json"))
        let presets = FullScreenAnimationPreset.allPresets
        let nordic = try XCTUnwrap(presets.first { $0.kind == .nordicAuroraCurtain })
        let mesh = try XCTUnwrap(presets.first { $0.kind == .liquidMercuryBlobs })
        let taskProgress = try XCTUnwrap(presets.first { $0.kind == .taskProgress })
        let kinetic = try XCTUnwrap(presets.first { $0.kind == .orbitalGyroscopeRings })
        let colors: [Color] = [.cyan, .purple, .mint]

        model.triggerAnimation(nordic)
        let nordicPreview = try previewPixels(
            FullScreenAnimationsStageView.FullScreenProceduralCanvas(
                preset: model.selectedAnimation,
                colors: colors,
                backgroundColor: .black,
                speed: 1,
                isPlaying: false
            )
        )

        model.triggerAnimation(mesh)
        let meshPreview = try previewPixels(
            FullScreenAnimationsStageView.FullScreenProceduralCanvas(
                preset: model.selectedAnimation,
                colors: colors,
                backgroundColor: .black,
                speed: 1,
                isPlaying: false
            )
        )
        XCTAssertNotEqual(nordicPreview, meshPreview)

        model.triggerAnimation(taskProgress)
        let taskPreview = try previewPixels(
            FullScreenAnimationsStageView.UsefulTaskMotionPreview(
                kind: model.selectedAnimation.kind,
                color: colors[0],
                background: .black,
                speed: 1,
                isPlaying: false,
                language: .en
            )
        )
        XCTAssertNotEqual(meshPreview, taskPreview)

        model.triggerAnimation(kinetic)
        let kineticPreview = try previewPixels(
            FullScreenAnimationsStageView.FullScreenProceduralCanvas(
                preset: model.selectedAnimation,
                colors: colors,
                backgroundColor: .black,
                speed: 1,
                isPlaying: false
            )
        )
        XCTAssertNotEqual(taskPreview, kineticPreview)
        XCTAssertEqual(model.selectedAnimation.id, kinetic.id)
    }

    @MainActor
    func testNewCanvasAnimationsRenderDistinctPreviews() throws {
        let presets = FullScreenAnimationPreset.allPresets.filter { (86...90).contains($0.id) }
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
        XCTAssertEqual(previews.count, 5)
    }

    @MainActor
    func testNewNativeEnginePreviewsRender() throws {
        let presets = FullScreenAnimationPreset.allPresets.filter {
            [65, 71, 76, 81].contains($0.id)
        }
        let colors: [Color] = [.cyan, .purple, .mint]
        for preset in presets {
            let index = try XCTUnwrap(preset.nativeRendererIndex)
            let preview: AnyView
            switch preset.engine {
            case .metalShader:
                preview = AnyView(MetalShaderCanvasView(
                    mode: try XCTUnwrap(MetalShaderCanvasView.ShaderMode(rawValue: index)),
                    colors: colors,
                    speed: 1,
                    isPlaying: false
                ))
            case .spriteKit:
                preview = AnyView(SpriteKitPhysicsStageView(
                    kind: try XCTUnwrap(SpriteKitPhysicsStageView.SceneKind(rawValue: index)),
                    colors: colors,
                    speed: 1,
                    isPlaying: false
                ))
            case .coreAnimation:
                preview = AnyView(CoreAnimationLayerStageView(
                    preset: try XCTUnwrap(CoreAnimationLayerStageView.LayerPreset(rawValue: index)),
                    colors: colors,
                    speed: 1,
                    isPlaying: false
                ))
            case .realityKit:
                preview = AnyView(RealityKitSpatialStageView(
                    preset: try XCTUnwrap(RealityKitSpatialStageView.SpatialPreset(rawValue: index)),
                    colors: colors,
                    speed: 1,
                    isPlaying: false
                ))
            case .swiftUICanvas:
                XCTFail("Expected a native graphics engine")
                continue
            }
            let size = CGSize(width: 260, height: 480)
            let host = NSHostingView(rootView: preview.frame(width: size.width, height: size.height))
            host.frame = CGRect(origin: .zero, size: size)
            host.layoutSubtreeIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
            XCTAssertGreaterThan(host.fittingSize.width, 0, preset.title)
            XCTAssertGreaterThan(host.fittingSize.height, 0, preset.title)
        }
    }

    @MainActor
    func testMetalShaderPipelineBuildsForNewAnimationModes() throws {
        let preset = try XCTUnwrap(FullScreenAnimationPreset.allPresets.first { $0.id == 65 })
        let view = MetalShaderCanvasView(
            mode: try XCTUnwrap(MetalShaderCanvasView.ShaderMode(rawValue: preset.nativeRendererIndex ?? -1)),
            colors: [.cyan, .purple, .mint],
            speed: 1,
            isPlaying: false
        )
        let coordinator = MetalShaderCanvasView.Coordinator(view)
        coordinator.setupPipeline(device: MTLCreateSystemDefaultDevice())
        XCTAssertTrue(coordinator.isPipelineReady)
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
    func testImageImportFromFileKeepsOriginalImageAndColors() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = StudioViewModel(autosaveURL: directory.appendingPathComponent("autosave.json"))
        let data = try coloredPNG(size: 64)
        let file = directory.appendingPathComponent("source.png")
        try data.write(to: file)

        XCTAssertNil(model.extractedImageData)
        XCTAssertTrue(model.importPalette(fromImageURL: file))
        XCTAssertEqual(model.extractedImageData, data)
        XCTAssertFalse(model.extractedImageColors.isEmpty)
        XCTAssertEqual(model.extractedImageColors.map(\.number), Array(1...model.extractedImageColors.count))
        for color in model.extractedImageColors {
            XCTAssertEqual(ColorHexConverter.normalize(color.hex), color.hex)
        }
        for language in AppLanguage.allCases {
            XCTAssertTrue(L10n.format("image.color_number", language: language, 2).contains("2"))
            XCTAssertNotEqual(L10n.string("image.color_number", language: language), "image.color_number")
        }
        XCTAssertEqual(L10n.string("image.choose", language: .ptBR), "Escolher uma imagem ou arraste a imagem aqui")
        XCTAssertEqual(L10n.string("image.choose", language: .en), "Choose an image or drag it here")
        XCTAssertEqual(L10n.string("image.choose", language: .es), "Elige una imagen o arrástrala aquí")
        for language in AppLanguage.allCases {
            XCTAssertTrue(L10n.string("help.image.detail", language: language).contains("1"))
            XCTAssertNotEqual(L10n.string("help.map.detail", language: language), "help.map.detail")
        }
        XCTAssertFalse(model.importPalette(fromImageURL: directory.appendingPathComponent("missing.png")))
        XCTAssertEqual(model.extractedImageData, data)
    }

    func testIconVariantsAndPlatformArchives() throws {
        let image = try coloredPNG(size: 1024)
        let variants = try AppIconVariantGenerator.validateAndGenerate(from: image)
        XCTAssertNotNil(NSBitmapImageRep(data: variants.darkPNGData))
        XCTAssertNotNil(NSBitmapImageRep(data: variants.tintedPNGData))
        for platform in AppIconSetPlatform.allCases {
            let archive = try AppIconVariantGenerator.archiveData(for: variants, platform: platform)
            XCTAssertEqual(Array(archive.prefix(4)), [0x50, 0x4B, 0x03, 0x04])
        }
    }

    func testBundledCodeFontAndLocalizedModes() {
        XCTAssertEqual(CodeFont.makeNSFont(size: 14).fontName, CodeFont.postScriptName)
        for mode in StudioMode.allCases {
            for language in AppLanguage.allCases {
                XCTAssertFalse(mode.localizedTitle(language: language).isEmpty)
                XCTAssertFalse(mode.localizedSubtitle(language: language).isEmpty)
            }
        }
    }

    @MainActor
    func testUpdateResponseAndVersionComparison() throws {
        XCTAssertTrue(try AppVersionComparator.isNewer("v1.0.12", than: "1.0.9"))
        XCTAssertThrowsError(try AppVersionComparator.isNewer("v1.x", than: "1.0"))
        XCTAssertEqual(try AppUpdateChecker.state(for: Data(), statusCode: 404, currentVersion: "1.0"), .noUpdateAvailable)
        XCTAssertThrowsError(try AppUpdateChecker.state(for: Data(), statusCode: 500, currentVersion: "1.0"))
    }

    @MainActor
    func testUpdateCheckerReadsVersionFromDmgRelease() throws {
        let json = """
        [
          {"tag_name": "v1.0.9", "assets": [{"name": "VibeUI-macOS.zip", "browser_download_url": "https://example.com/VibeUI-macOS.zip"}]},
          {"tag_name": "v1.0.12", "assets": [{"name": "VibeUI-macOS.dmg", "browser_download_url": "https://example.com/VibeUI-macOS.dmg"}]}
        ]
        """
        let data = Data(json.utf8)
        let expectedURL = try XCTUnwrap(URL(string: "https://example.com/VibeUI-macOS.dmg"))
        XCTAssertEqual(
            try AppUpdateChecker.state(for: data, statusCode: 200, currentVersion: "1.0.9"),
            .updateAvailable(currentVersion: "1.0.9", latestVersion: "v1.0.12", downloadURL: expectedURL)
        )
        XCTAssertEqual(
            try AppUpdateChecker.state(for: data, statusCode: 200, currentVersion: "1.0.12"),
            .upToDate(currentVersion: "1.0.12", latestVersion: "v1.0.12")
        )
        XCTAssertEqual(AppUpdateChecker.dmgAssetNames, ["VibeUI-macOS.dmg"])
    }

    @MainActor
    func testEveryWorkspaceModeRenders() throws {
        let directory = try temporaryDirectory()
        let model = StudioViewModel(autosaveURL: directory.appendingPathComponent("autosave.json"))
        for mode in StudioMode.allCases {
            model.selectedMode = mode
            let host = NSHostingView(rootView: MainWorkspaceView().environmentObject(model))
            host.frame = NSRect(x: 0, y: 0, width: 1120, height: 720)
            host.layoutSubtreeIfNeeded()
            XCTAssertGreaterThan(host.fittingSize.width, 0, mode.rawValue)
            XCTAssertGreaterThan(host.fittingSize.height, 0, mode.rawValue)
        }
    }

    private func temporaryDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("VibeUI-Unit-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: directory) }
        return directory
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
