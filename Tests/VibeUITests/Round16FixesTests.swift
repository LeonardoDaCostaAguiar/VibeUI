import XCTest
@testable import VibeUI
#if os(macOS)
import AppKit
import SwiftUI
#endif

final class Round16FixesTests: XCTestCase {

    private func deltaE(_ firstHex: String, _ secondHex: String) -> Double {
        let first = OKLCHConverter.oklch(from: firstHex)
        let second = OKLCHConverter.oklch(from: secondHex)
        let firstA = first.c * cos(first.h * .pi / 180)
        let firstB = first.c * sin(first.h * .pi / 180)
        let secondA = second.c * cos(second.h * .pi / 180)
        let secondB = second.c * sin(second.h * .pi / 180)
        return 100 * (pow(first.l - second.l, 2) + pow(firstA - secondA, 2) + pow(firstB - secondB, 2)).squareRoot()
    }

    private var repositoryRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    func testUnifiedMapCoordinateValidationAndDefaults() {
        XCTAssertNil(MapCoordinateValidator.errorKey(latitude: MapDefaults.latitude, longitude: MapDefaults.longitude))
        XCTAssertNil(MapCoordinateValidator.errorKey(latitude: -90, longitude: 180))
        XCTAssertEqual(MapCoordinateValidator.errorKey(latitude: 90.1, longitude: 0), "map.invalid_latitude")
        XCTAssertEqual(MapCoordinateValidator.errorKey(latitude: 0, longitude: -180.1), "map.invalid_longitude")
        XCTAssertEqual(MapDefaults.latitude, -22.9099, accuracy: 0.0001)
        XCTAssertEqual(MapDefaults.longitude, -47.0626, accuracy: 0.0001)
        for language in AppLanguage.allCases {
            for key in ["map.preview.title", "map.preview.subtitle", "map.reset", "map.selected_location", "map.invalid_latitude", "map.invalid_longitude"] {
                XCTAssertFalse(L10n.string(key, language: language).isEmpty, key)
                XCTAssertNotEqual(L10n.string(key, language: language), key, key)
            }
        }
    }

    func testSupportAssetIsUniversalSlotWithRealPNG() throws {
        let imageset = repositoryRoot.appendingPathComponent("Sources/VibeUI/Resources/Assets.xcassets/support_me.imageset")
        let contents = try String(contentsOf: imageset.appendingPathComponent("Contents.json"), encoding: .utf8)
        XCTAssertTrue(contents.contains("\"filename\" : \"support_me.png\""))
        XCTAssertTrue(contents.contains("\"idiom\" : \"universal\""))
        XCTAssertFalse(contents.contains("\"scale\" : \"3x\""))
        let data = try Data(contentsOf: imageset.appendingPathComponent("support_me.png"))
        XCTAssertEqual(Array(data.prefix(8)), [137, 80, 78, 71, 13, 10, 26, 10])
        let width = data[16..<20].reduce(0) { ($0 << 8) | Int($1) }
        let height = data[20..<24].reduce(0) { ($0 << 8) | Int($1) }
        XCTAssertEqual(width, 980)
        XCTAssertEqual(height, 198)
        let loose = repositoryRoot.appendingPathComponent("Sources/VibeUI/Resources/support_me.png")
        XCTAssertEqual(try Data(contentsOf: loose), data)
        for language in AppLanguage.allCases {
            XCTAssertFalse(L10n.string("about.support", language: language).isEmpty)
        }
    }

    #if os(macOS)
    @MainActor
    func testAboutViewMountsWithSupportButtonAreaInLightAndDark() {
        for scheme in [ColorScheme.light, ColorScheme.dark] {
            let hostingView = NSHostingView(rootView: AboutView()
                .environmentObject(StudioViewModel())
                .preferredColorScheme(scheme))
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 460, height: 620),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.contentView = hostingView
            window.layoutIfNeeded()
            hostingView.layoutSubtreeIfNeeded()
            XCTAssertGreaterThanOrEqual(hostingView.fittingSize.height, 420, "\(scheme)")
            XCTAssertEqual(hostingView.fittingSize.width, 450, accuracy: 2, "\(scheme)")
        }
    }
    #endif

    func testSolidBackgroundIsAppliedExactlyInBothModes() {
        let tokens = PaletteProject.defaultStudioPalette.tokens
        for hex in ["#FF0000", "#123456", "#F5C518"] {
            for isDark in [false, true] {
                let theme = WindowChromeTheme(tokens: tokens, isDark: isDark, solidBackgroundHex: hex)
                XCTAssertEqual(theme.backgroundHex, hex, "\(hex) dark=\(isDark)")
                XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.textPrimaryHex, theme.backgroundHex), 4.5, "\(hex) dark=\(isDark)")
                XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.textSecondaryHex, theme.backgroundHex), 4.5, "\(hex) dark=\(isDark)")
                let highlight = OKLCHConverter.oklch(from: theme.neumorphicHighlightHex).l
                let elevated = OKLCHConverter.oklch(from: theme.elevatedHex).l
                XCTAssertGreaterThan(highlight, elevated, "\(hex) dark=\(isDark) highlight")
                let shadow = OKLCHConverter.oklch(from: theme.neumorphicShadowHex).l
                let well = OKLCHConverter.oklch(from: theme.wellHex).l
                XCTAssertLessThan(shadow, well, "\(hex) dark=\(isDark) shadow")
                XCTAssertGreaterThanOrEqual(deltaE(theme.sidebarHex, theme.backgroundHex), 0.4, "\(hex) dark=\(isDark) sidebar derivada do solido")
                XCTAssertGreaterThanOrEqual(deltaE(theme.cardHex, theme.backgroundHex), 1.5, "\(hex) dark=\(isDark) card derivado do solido")
                XCTAssertGreaterThanOrEqual(deltaE(theme.borderHex, theme.backgroundHex), 3.0, "\(hex) dark=\(isDark) borda perceptivel sobre o solido")
                XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.textPrimaryHex, theme.sidebarHex), 4.5, "\(hex) dark=\(isDark) texto na sidebar")
                XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.textPrimaryHex, theme.cardHex), 4.5, "\(hex) dark=\(isDark) texto no card")
                let paletteTheme = WindowChromeTheme(tokens: tokens, isDark: isDark)
                XCTAssertNotEqual(theme.sidebarHex, paletteTheme.sidebarHex, "\(hex) dark=\(isDark) sidebar nao e a da paleta")
                XCTAssertNotEqual(theme.cardHex, paletteTheme.cardHex, "\(hex) dark=\(isDark) card nao e o da paleta")
                XCTAssertNotEqual(theme.borderHex, paletteTheme.borderHex, "\(hex) dark=\(isDark) borda nao e a da paleta")
            }
        }
    }

    func testSolidPureWhiteAndBlackAreClampedOffPure() {
        let tokens = PaletteProject.defaultStudioPalette.tokens
        for hex in ["#FFFFFF", "#000000"] {
            for isDark in [false, true] {
                let theme = WindowChromeTheme(tokens: tokens, isDark: isDark, solidBackgroundHex: hex)
                XCTAssertNotEqual(theme.backgroundHex, "#FFFFFF", "\(hex) dark=\(isDark)")
                XCTAssertNotEqual(theme.backgroundHex, "#000000", "\(hex) dark=\(isDark)")
                XCTAssertGreaterThanOrEqual(deltaE(theme.backgroundHex, hex), 1.5, "\(hex) dark=\(isDark) clamp longe do puro \(theme.backgroundHex)")
                let lightness = OKLCHConverter.oklch(from: theme.backgroundHex).l
                XCTAssertTrue((0.025...0.99).contains(lightness), "\(hex) dark=\(isDark) clamp L=\(lightness)")
                XCTAssertGreaterThanOrEqual(deltaE(theme.sidebarHex, theme.backgroundHex), 0.4, "\(hex) dark=\(isDark) sidebar apos clamp")
                XCTAssertGreaterThanOrEqual(deltaE(theme.cardHex, theme.backgroundHex), 1.5, "\(hex) dark=\(isDark) card apos clamp")
                XCTAssertGreaterThanOrEqual(deltaE(theme.borderHex, theme.backgroundHex), 3.0, "\(hex) dark=\(isDark) borda apos clamp")
                XCTAssertGreaterThanOrEqual(WindowChromeTheme.contrastRatio(theme.textPrimaryHex, theme.backgroundHex), 4.5)
            }
        }
    }

    @MainActor
    func testSolidBackgroundFlowsFromViewModelToWindowTheme() {
        let viewModel = StudioViewModel()
        viewModel.setSolidBackgroundEnabled(true)
        viewModel.setCustomBackgroundHex("#FF0000")
        XCTAssertEqual(viewModel.windowChromeTheme.backgroundHex, "#FF0000")
        XCTAssertEqual(viewModel.windowChromeTheme(isDark: true).backgroundHex, "#FF0000")
        XCTAssertEqual(viewModel.windowChromeTheme(isDark: false).backgroundHex, "#FF0000")
        viewModel.setCustomBackgroundHex("#0A7C42")
        XCTAssertEqual(viewModel.windowChromeTheme.backgroundHex, "#0A7C42")
        viewModel.setSolidBackgroundEnabled(false)
        let backgroundToken = viewModel.project.tokens.first { $0.role == .background }
        XCTAssertNotNil(backgroundToken)
        XCTAssertEqual(viewModel.windowChromeTheme(isDark: false).backgroundHex, backgroundToken?.lightHex)
        XCTAssertEqual(viewModel.windowChromeTheme(isDark: true).backgroundHex, backgroundToken?.darkHex)
        XCTAssertNotEqual(viewModel.windowChromeTheme.backgroundHex, "#0A7C42")
    }

    func testSolidBackgroundOffReturnsExactlyToPaletteBackgroundForEveryPalette() {
        for preset in PresetPalettes.all {
            for isDark in [false, true] {
                let theme = WindowChromeTheme(tokens: preset.project.tokens, isDark: isDark, solidBackgroundHex: nil)
                let paletteBackground = preset.project.tokens.first { $0.role == .background }?.hex(forDarkMode: isDark)
                XCTAssertEqual(theme.backgroundHex, paletteBackground, "\(preset.id) dark=\(isDark)")
            }
        }
    }

    func testAppMenuOrderIsAboutSeparatorThenUpdates() throws {
        let source = try String(
            contentsOf: repositoryRoot.appendingPathComponent("Sources/VibeUI/VibeUICommands.swift"),
            encoding: .utf8
        )
        let appInfo = try XCTUnwrap(source.range(of: "CommandGroup(replacing: .appInfo)"))
        let about = try XCTUnwrap(source.range(of: "\"about.menu.title\"", range: appInfo.lowerBound..<source.endIndex))
        let divider = try XCTUnwrap(source.range(of: "Divider()", range: about.upperBound..<source.endIndex))
        let updates = try XCTUnwrap(source.range(of: "\"updates.menu\"", range: divider.upperBound..<source.endIndex))
        XCTAssertLessThan(about.lowerBound, divider.lowerBound)
        XCTAssertLessThan(divider.lowerBound, updates.lowerBound)
        for language in AppLanguage.allCases {
            XCTAssertFalse(L10n.string("about.menu.title", language: language).isEmpty)
            XCTAssertFalse(L10n.string("updates.menu", language: language).isEmpty)
            XCTAssertNotEqual(
                L10n.string("about.menu.title", language: language),
                L10n.string("updates.menu", language: language)
            )
        }
    }

    func testNeumorphicHighlightStaysLowWithReadableReliefInBothModes() {
        let projects = PresetPalettes.all.map { $0.project } + [PaletteProject.defaultStudioPalette]
        for project in projects {
            for isDark in [false, true] {
                let theme = WindowChromeTheme(tokens: project.tokens, isDark: isDark)
                let delta = OKLCHConverter.oklch(from: theme.neumorphicHighlightHex).l
                    - OKLCHConverter.oklch(from: theme.cardHex).l
                XCTAssertGreaterThanOrEqual(delta, isDark ? 0.02 : 0.025, "dark=\(isDark) delta=\(delta)")
                XCTAssertLessThanOrEqual(delta, isDark ? 0.09 : 0.07, "dark=\(isDark) delta=\(delta)")
                XCTAssertLessThanOrEqual(theme.neumorphicHighlightOpacity, isDark ? 0.55 : 0.70)
                XCTAssertLessThanOrEqual(theme.neumorphicInsetHighlightOpacity, isDark ? 0.22 : 0.28)
                XCTAssertLessThan(theme.neumorphicInsetHighlightOpacity, theme.neumorphicHighlightOpacity)
                let shadowDelta = OKLCHConverter.oklch(from: theme.backgroundHex).l
                    - OKLCHConverter.oklch(from: theme.neumorphicShadowHex).l
                XCTAssertGreaterThanOrEqual(shadowDelta, isDark ? 0.09 : 0.16, "dark=\(isDark) shadow=\(shadowDelta)")
            }
        }
        XCTAssertLessThanOrEqual(DesignTokens.Neumorphic.panelShadowRadius, 14)
        XCTAssertLessThanOrEqual(DesignTokens.Neumorphic.panelShadowOffset, 7)
        XCTAssertLessThanOrEqual(DesignTokens.Neumorphic.cardShadowRadius, 11)
        XCTAssertLessThanOrEqual(DesignTokens.Neumorphic.controlShadowRadius, 7)
    }

    func testFontSpecimenIsExactLoremInEveryLanguage() {
        let expected = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce fermentum nulla non sem rutrum dapibus. Integer congue sagittis neque et imperdiet. Integer luctus orci eget malesuada elementum. Aenean eget lectus urna. Nulla vehicula odio eu nunc vulputate finibus. Praesent posuere pellentesque elit ut gravida. Mauris venenatis at tellus id porta. Nam tempor magna eu finibus volutpat. Maecenas malesuada nisi nec nulla viverra, quis interdum nibh commodo. Donec risus risus, mollis a sapien vel, sollicitudin luctus neque"
        for language in AppLanguage.allCases {
            XCTAssertEqual(L10n.string("fonts.sample", language: language), expected, "\(language)")
        }
    }

    func testFontDropFieldMatchesSpecimenHeight() throws {
        let source = try String(
            contentsOf: repositoryRoot.appendingPathComponent("Sources/VibeUI/Views/OriginsStageViews.swift"),
            encoding: .utf8
        )
        let panelFrames = source.components(separatedBy: ".frame(height: DesignTokens.Layout.fontPanelHeight)").count - 1
        XCTAssertEqual(panelFrames, 1)
    }

    func testOnlyLandscapeImageFillsPanelWidthWithoutCropping() throws {
        let panelWidth: CGFloat = 880

        XCTAssertTrue(ImagePreviewLayout.isSquare(width: 1000, height: 1020))
        XCTAssertFalse(ImagePreviewLayout.isSquare(width: 1600, height: 1200))
        XCTAssertTrue(ImagePreviewLayout.fillsPanelWidth(width: 1600, height: 1200))
        XCTAssertTrue(ImagePreviewLayout.fillsPanelWidth(width: 8000, height: 1000))
        XCTAssertFalse(ImagePreviewLayout.fillsPanelWidth(width: 900, height: 1600))
        XCTAssertFalse(ImagePreviewLayout.fillsPanelWidth(width: 1000, height: 1020))
        XCTAssertFalse(ImagePreviewLayout.fillsPanelWidth(width: 1040, height: 1000))
        XCTAssertTrue(ImagePreviewLayout.fillsPanelWidth(width: 2016, height: 1512))
        XCTAssertFalse(ImagePreviewLayout.fillsPanelWidth(width: 1200, height: 1600))

        let seaPhoto = ImagePreviewLayout.displayedSize(panelWidth: panelWidth, imageWidth: 2016, imageHeight: 1512)
        XCTAssertEqual(seaPhoto.width, panelWidth, accuracy: 0.001)
        XCTAssertEqual(seaPhoto.height, 660, accuracy: 0.001)

        let portraitPhoto = ImagePreviewLayout.displayedSize(panelWidth: panelWidth, imageWidth: 1200, imageHeight: 1600)
        XCTAssertEqual(portraitPhoto.height, 568, accuracy: 0.001)
        XCTAssertEqual(portraitPhoto.width, 426, accuracy: 0.001)
        XCTAssertEqual(portraitPhoto.width / portraitPhoto.height, 1200.0 / 1600.0, accuracy: 0.001)

        let landscape = ImagePreviewLayout.displayedSize(panelWidth: panelWidth, imageWidth: 1600, imageHeight: 1200)
        XCTAssertEqual(landscape.width, panelWidth, accuracy: 0.001)
        XCTAssertEqual(landscape.height, 660, accuracy: 0.001)
        XCTAssertEqual(
            ImagePreviewLayout.panelHeight(panelWidth: panelWidth, imageWidth: 1600, imageHeight: 1200),
            660,
            accuracy: 0.001
        )

        let panorama = ImagePreviewLayout.displayedSize(panelWidth: panelWidth, imageWidth: 8000, imageHeight: 1000)
        XCTAssertEqual(panorama.width, panelWidth, accuracy: 0.001)
        XCTAssertEqual(panorama.height, 110, accuracy: 0.001)
        XCTAssertEqual(
            ImagePreviewLayout.panelHeight(panelWidth: panelWidth, imageWidth: 8000, imageHeight: 1000),
            ImagePreviewLayout.minimumPanelHeight,
            accuracy: 0.001
        )

        let portrait = ImagePreviewLayout.displayedSize(panelWidth: panelWidth, imageWidth: 900, imageHeight: 1600)
        XCTAssertEqual(portrait.height, 568, accuracy: 0.001)
        XCTAssertEqual(portrait.width / portrait.height, 900.0 / 1600.0, accuracy: 0.001)
        XCTAssertLessThan(portrait.width, panelWidth)
        XCTAssertEqual(
            ImagePreviewLayout.panelHeight(panelWidth: panelWidth, imageWidth: 900, imageHeight: 1600),
            ImagePreviewLayout.portraitPanelHeight,
            accuracy: 0.001
        )

        let square = ImagePreviewLayout.displayedSize(panelWidth: panelWidth, imageWidth: 1000, imageHeight: 1000)
        XCTAssertEqual(square.width, square.height, accuracy: 0.001)
        XCTAssertEqual(square.height, 296, accuracy: 0.001)
        XCTAssertEqual(
            ImagePreviewLayout.panelHeight(panelWidth: panelWidth, imageWidth: 1000, imageHeight: 1000),
            ImagePreviewLayout.squarePanelHeight,
            accuracy: 0.001
        )

        for size in [landscape, panorama, portrait, square] {
            XCTAssertGreaterThan(size.width, 0)
            XCTAssertGreaterThan(size.height, 0)
        }

        let source = try String(
            contentsOf: repositoryRoot.appendingPathComponent("Sources/VibeUI/Views/OriginsStageViews.swift"),
            encoding: .utf8
        )
        XCTAssertTrue(source.contains("extractedImageFillsPanelWidth"))
        XCTAssertTrue(source.contains(".aspectRatio(size.width / size.height, contentMode: .fit)"))
        XCTAssertTrue(source.contains("ImagePreviewLayout.containedPanelHeight"))
        XCTAssertFalse(source.contains(".scaledToFill()"))
        XCTAssertFalse(source.contains("maximumPanelHeight"))
    }

}
