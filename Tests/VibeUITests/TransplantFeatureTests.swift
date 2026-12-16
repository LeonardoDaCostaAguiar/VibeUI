import XCTest
@testable import VibeUI

@MainActor
final class TransplantFeatureTests: XCTestCase {

    func testColorMeasurementsKnownValues() {
        let red = ColorMeasurements(hex: "#FF0000")
        XCTAssertEqual(red.hex, "#FF0000")
        XCTAssertEqual(red.red, 255)
        XCTAssertEqual(red.green, 0)
        XCTAssertEqual(red.blue, 0)
        XCTAssertEqual(red.cyan, 0, accuracy: 0.01)
        XCTAssertEqual(red.magenta, 100, accuracy: 0.01)
        XCTAssertEqual(red.yellow, 100, accuracy: 0.01)
        XCTAssertEqual(red.key, 0, accuracy: 0.01)
        XCTAssertEqual(red.hue, 0, accuracy: 0.01)
        XCTAssertEqual(red.hslSaturation, 100, accuracy: 0.01)
        XCTAssertEqual(red.lightness, 50, accuracy: 0.01)
        XCTAssertEqual(red.hsvSaturation, 100, accuracy: 0.01)
        XCTAssertEqual(red.value, 100, accuracy: 0.01)

        let steel = ColorMeasurements(hex: "336699")
        XCTAssertEqual(steel.hex, "#336699")
        XCTAssertEqual(steel.red, 51)
        XCTAssertEqual(steel.green, 102)
        XCTAssertEqual(steel.blue, 153)
        XCTAssertEqual(steel.cyan, 66.67, accuracy: 0.01)
        XCTAssertEqual(steel.magenta, 33.33, accuracy: 0.01)
        XCTAssertEqual(steel.yellow, 0, accuracy: 0.01)
        XCTAssertEqual(steel.key, 40, accuracy: 0.01)
        XCTAssertEqual(steel.hue, 210, accuracy: 0.01)
        XCTAssertEqual(steel.hslSaturation, 50, accuracy: 0.01)
        XCTAssertEqual(steel.lightness, 40, accuracy: 0.01)
        XCTAssertEqual(steel.hsvSaturation, 66.67, accuracy: 0.01)
        XCTAssertEqual(steel.value, 60, accuracy: 0.01)

        let black = ColorMeasurements(hex: "#000000")
        XCTAssertEqual(black.key, 100, accuracy: 0.01)
        XCTAssertEqual(black.cyan, 0, accuracy: 0.01)
        XCTAssertEqual(black.hue, 0, accuracy: 0.01)
        XCTAssertEqual(black.value, 0, accuracy: 0.01)

        let measured = ColorMeasurements(hex: "#76C8C8")
        XCTAssertEqual(measured.red, 118)
        XCTAssertEqual(measured.green, 200)
        XCTAssertEqual(measured.blue, 200)
        XCTAssertEqual(measured.hue, 180, accuracy: 0.01)
        XCTAssertEqual(measured.lightness, 62.35, accuracy: 0.01)
    }

    func testMeasuredPaletteGeneratorCoversCurrentRoles() {
        let preset = MeasuredColorPaletteGenerator.makePreset(from: "#76C8C8")
        XCTAssertEqual(preset.colors[.primary]?.light, "#76C8C8")
        for role in ColorToken.TokenRole.allCases {
            XCTAssertNotNil(preset.colors[role], role.rawValue)
        }
        XCTAssertTrue(preset.oceanHex.hasPrefix("#"))
        XCTAssertEqual(preset.oceanHex.count, 7)
    }

    func testLegacyWorkspaceFixtureOpens() throws {
        let fixture = """
        {
          "content" : {
            "animation" : {
              "duration" : 0.5,
              "presetID" : 3,
              "speed" : 2
            }
          },
          "forceDarkAppearance" : true,
          "format" : "VibeUI.Workspace",
          "iphoneDarkWallpaper" : true,
          "palette" : {
            "customBackgroundHex" : "#0F1117",
            "id" : "11111111-1111-4111-8111-111111111111",
            "revision" : 7,
            "title" : "Aurora Studio",
            "tokens" : [
              {
                "darkHex" : "#0E1013",
                "id" : "22222222-2222-4222-8222-222222222222",
                "lightHex" : "#F6F6F4",
                "name" : "Background",
                "role" : "Background"
              },
              {
                "darkHex" : "#FF6B3D",
                "id" : "33333333-3333-4333-8333-333333333333",
                "lightHex" : "#D9480F",
                "name" : "Primaria",
                "role" : "Primary"
              },
              {
                "darkHex" : "#4DABF7",
                "id" : "44444444-4444-4444-8444-444444444444",
                "lightHex" : "#1971C2",
                "name" : "Acento 2",
                "role" : "Accent 2"
              },
              {
                "darkHex" : "#8A919C",
                "id" : "55555555-5555-4555-8555-555555555555",
                "lightHex" : "#6B7280",
                "name" : "Muted",
                "role" : "Muted"
              }
            ],
            "useSolidBackground" : false
          },
          "version" : 1
        }
        """
        let viewModel = StudioViewModel()
        try viewModel.loadContent(from: Data(fixture.utf8))
        XCTAssertEqual(viewModel.project.title, "Aurora Studio")
        XCTAssertEqual(viewModel.project.tokens.count, 6)
        XCTAssertEqual(viewModel.project.tokens.first { $0.role == .accent }?.lightHex, "#1971C2")
        XCTAssertEqual(viewModel.project.tokens.first { $0.role == .textPrimary }?.lightHex, "#6B7280")
        XCTAssertEqual(viewModel.selectedAnimation.id, 3)
        XCTAssertEqual(viewModel.animationDuration, 0.5, accuracy: 0.001)
        XCTAssertEqual(viewModel.selectedMode, .fullScreenAnimations)
        XCTAssertTrue(viewModel.forceDarkAppearance)
        XCTAssertTrue(viewModel.iphoneDarkWallpaper)
    }

    func testLegacyRawPaletteFixtureOpens() throws {
        let fixture = """
        {
          "customBackgroundHex" : "#0F1117",
          "id" : "11111111-1111-4111-8111-111111111111",
          "revision" : 2,
          "title" : "Palette 1.0",
          "tokens" : [
            {
              "darkHex" : "#FF6B3D",
              "id" : "33333333-3333-4333-8333-333333333333",
              "lightHex" : "#D9480F",
              "name" : "Primaria",
              "role" : "Primary"
            }
          ],
          "useSolidBackground" : true
        }
        """
        let viewModel = StudioViewModel()
        try viewModel.loadContent(from: Data(fixture.utf8))
        XCTAssertEqual(viewModel.project.title, "Palette 1.0")
        XCTAssertFalse(viewModel.project.useSolidBackground, "legacy solid background without explicit choice migrates to off")
        XCTAssertEqual(viewModel.project.tokens.count, 6)
        XCTAssertEqual(viewModel.selectedMode, .palette)
    }

    func testSavedWorkspaceRoundTripKeepsLegacyFormat() throws {
        let viewModel = StudioViewModel()
        viewModel.selectedMode = .transitions
        viewModel.selectedTransitionID = 2
        viewModel.reduceTransitionMotion = true
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("vibeui-transplant-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }
        XCTAssertTrue(viewModel.saveContent(.transition, to: url))
        let data = try Data(contentsOf: url)
        let root = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(root["format"] as? String, "VibeUI.Workspace")
        XCTAssertEqual(root["version"] as? Int, 1)
        XCTAssertNotNil(root["palette"])
        XCTAssertNotNil(root["content"])

        let reopened = StudioViewModel()
        try reopened.loadContent(from: url)
        XCTAssertEqual(reopened.selectedTransitionID, 2)
        XCTAssertTrue(reopened.reduceTransitionMotion)
        XCTAssertEqual(reopened.selectedMode, .transitions)
        XCTAssertEqual(reopened.project.title, viewModel.project.title)
    }

    func testSavedContentTypeSuggestionForTenModes() {
        XCTAssertEqual(StudioMode.allCases.count, 10)
        XCTAssertEqual(SavedContentType.suggested(for: .fullScreenAnimations), .animation)
        XCTAssertEqual(SavedContentType.suggested(for: .microInteractions), .interaction)
        XCTAssertEqual(SavedContentType.suggested(for: .transitions), .transition)
        XCTAssertEqual(SavedContentType.suggested(for: .mapKit), .map)
        XCTAssertEqual(SavedContentType.suggested(for: .colorMeter), .palette)
        XCTAssertEqual(SavedContentType.suggested(for: .exportCode), .palette)
    }

    private func releaseData(tag: String) -> Data {
        Data("""
        [{
          "tag_name" : "\(tag)",
          "draft" : false,
          "assets" : [{
            "name" : "VibeUI-macOS.dmg",
            "browser_download_url" : "https://github.com/LeonardoDaCostaAguiar/VibeUI/releases/download/\(tag)/VibeUI-macOS.dmg"
          }]
        }]
        """.utf8)
    }

    private func checker(status: Int, data: Data) -> AppUpdateChecker {
        AppUpdateChecker(
            fetcher: { request in
                let url = try XCTUnwrap(request.url)
                let response = try XCTUnwrap(HTTPURLResponse(
                    url: url,
                    statusCode: status,
                    httpVersion: nil,
                    headerFields: nil
                ))
                return (data, response)
            },
            installedVersionProvider: { "2.0.0" }
        )
    }

    func testUpdateCheckerFindsNewerRelease() async {
        let checker = checker(status: 200, data: releaseData(tag: "v2.1.0"))
        await checker.checkForUpdates(language: .en)
        guard case let .updateAvailable(current, latest, url) = checker.state else {
            return XCTFail("Expected updateAvailable, got \(checker.state)")
        }
        XCTAssertEqual(current, "2.0.0")
        XCTAssertEqual(latest, "v2.1.0")
        XCTAssertTrue(url.absoluteString.hasSuffix("VibeUI-macOS.dmg"))
    }

    func testUpdateCheckerReportsUpToDate() async {
        let checker = checker(status: 200, data: releaseData(tag: "2.0.0"))
        await checker.checkForUpdates(language: .ptBR)
        XCTAssertEqual(checker.state, .upToDate(currentVersion: "2.0.0", latestVersion: "2.0.0"))
    }

    func testUpdateCheckerReportsHTTPError() async {
        let checker = checker(status: 500, data: Data())
        await checker.checkForUpdates(language: .en)
        guard case let .failed(message) = checker.state else {
            return XCTFail("Expected failed, got \(checker.state)")
        }
        XCTAssertTrue(message.contains("500"), message)
    }

    func testUpdateCheckerReportsTransportError() async {
        struct OfflineError: LocalizedError {
            var errorDescription: String? { "offline" }
        }
        let checker = AppUpdateChecker(
            fetcher: { _ in throw OfflineError() },
            installedVersionProvider: { "2.0.0" }
        )
        await checker.checkForUpdates(language: .es)
        XCTAssertEqual(checker.state, .failed("offline"))
    }

    func testUpdateCheckerNoReleaseYet() async {
        let checker = checker(status: 404, data: Data())
        await checker.checkForUpdates(language: .en)
        XCTAssertEqual(checker.state, .noUpdateAvailable)
    }

    func testVersionComparator() throws {
        XCTAssertTrue(try AppVersionComparator.isNewer("v2.0.1", than: "2.0.0"))
        XCTAssertTrue(try AppVersionComparator.isNewer("2.1", than: "2.0.9"))
        XCTAssertFalse(try AppVersionComparator.isNewer("2.0.0", than: "2.0.0"))
        XCTAssertFalse(try AppVersionComparator.isNewer("1.9.9", than: "2.0.0"))
        XCTAssertThrowsError(try AppVersionComparator.isNewer("latest", than: "2.0.0"))
    }

    func testPresetTranslationsFallback() {
        let fallback = "ZZFALLBACKZZ"
        XCTAssertEqual(
            PresetTranslations.animationDescription(id: 1, language: .en, fallback: fallback),
            "Caustic refraction in liquid glass with a Metal shader"
        )
        XCTAssertEqual(
            PresetTranslations.animationDescription(id: 1, language: .es, fallback: fallback),
            "Refracción cáustica en vidrio líquido con shader Metal"
        )
        XCTAssertEqual(
            PresetTranslations.interactionDescription(id: 1, language: .en, fallback: fallback),
            "Translucent capsule with a refractive shader and specular edge"
        )
        XCTAssertEqual(
            PresetTranslations.interactionDescription(id: 1, language: .es, fallback: fallback),
            "Cápsula translúcida con shader refractivo y borde especular"
        )
        for id in 1...100 {
            let english = PresetTranslations.animationDescription(id: id, language: .en, fallback: fallback)
            let spanish = PresetTranslations.animationDescription(id: id, language: .es, fallback: fallback)
            XCTAssertFalse(english.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "animation \(id) en")
            XCTAssertFalse(spanish.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "animation \(id) es")
            XCTAssertNotEqual(english, fallback, "animation \(id) en falls back")
            XCTAssertNotEqual(spanish, fallback, "animation \(id) es falls back")
            XCTAssertNotEqual(spanish, english, "animation \(id) es falls back to English")
            XCTAssertEqual(
                PresetTranslations.animationDescription(id: id, language: .ptBR, fallback: fallback),
                fallback,
                "animation \(id) pt-BR base text comes from the preset, not PresetTranslations"
            )
        }
        for id in 1...85 {
            let english = PresetTranslations.interactionDescription(id: id, language: .en, fallback: fallback)
            let spanish = PresetTranslations.interactionDescription(id: id, language: .es, fallback: fallback)
            XCTAssertFalse(english.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "micro \(id) en")
            XCTAssertFalse(spanish.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "micro \(id) es")
            XCTAssertNotEqual(english, fallback, "micro \(id) en falls back")
            XCTAssertNotEqual(spanish, fallback, "micro \(id) es falls back")
            XCTAssertNotEqual(spanish, english, "micro \(id) es falls back to English")
            XCTAssertEqual(
                PresetTranslations.interactionDescription(id: id, language: .ptBR, fallback: fallback),
                fallback,
                "micro \(id) pt-BR base text comes from the preset, not PresetTranslations"
            )
        }
        for id in [0, -1, 101, 999] {
            for language in AppLanguage.allCases {
                XCTAssertEqual(
                    PresetTranslations.animationDescription(id: id, language: language, fallback: fallback),
                    fallback,
                    "animation \(id) \(language.rawValue) out of range"
                )
            }
        }
        for id in [0, -1, 86, 999] {
            for language in AppLanguage.allCases {
                XCTAssertEqual(
                    PresetTranslations.interactionDescription(id: id, language: language, fallback: fallback),
                    fallback,
                    "micro \(id) \(language.rawValue) out of range"
                )
            }
        }
    }

    func testBundledCodeFont() {
        #if os(macOS)
        XCTAssertEqual(CodeFont.makeNSFont(size: 12).fontName, CodeFont.postScriptName)
        #endif
        XCTAssertNotNil(AppResourceBundle.bundle.url(forResource: "JetBrainsMono-Regular", withExtension: "ttf"))
        XCTAssertNotNil(AppResourceBundle.bundle.url(forResource: "github-mark", withExtension: "png"))
        XCTAssertNotNil(AppResourceBundle.bundle.url(forResource: "support_me", withExtension: "png"))
    }
}
