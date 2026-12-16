import XCTest
@testable import VibeUI
#if os(macOS)
import AppKit
#endif

final class WindowAndIconTests: XCTestCase {

    func testDefaultWindowIsStudioSized() {
        XCTAssertGreaterThan(DesignTokens.Layout.windowDefaultWidth, DesignTokens.Layout.windowMinWidth)
        XCTAssertGreaterThan(DesignTokens.Layout.windowDefaultHeight, DesignTokens.Layout.windowMinHeight)
        XCTAssertEqual(DesignTokens.Layout.windowDefaultWidth, 1760)
        XCTAssertEqual(DesignTokens.Layout.windowDefaultHeight, 1140)
    }

    #if os(macOS)
    func testStudioWindowSizeRespectsVisibleFrame() {
        let small = AppDelegate.studioWindowSize(visibleSize: NSSize(width: 1280, height: 800))
        XCTAssertLessThanOrEqual(small.width, 1280)
        XCTAssertLessThanOrEqual(small.height, 800)
        XCTAssertGreaterThanOrEqual(small.width, DesignTokens.Layout.windowMinWidth)
        let large = AppDelegate.studioWindowSize(visibleSize: NSSize(width: 2560, height: 1440))
        XCTAssertEqual(large.width, DesignTokens.Layout.windowDefaultWidth)
        XCTAssertEqual(large.height, DesignTokens.Layout.windowDefaultHeight)
        let tiny = AppDelegate.studioWindowSize(visibleSize: NSSize(width: 900, height: 600))
        XCTAssertEqual(tiny.width, 900)
        XCTAssertEqual(tiny.height, 600)
        let barelyFits = AppDelegate.studioWindowSize(visibleSize: NSSize(width: 1200, height: 780))
        XCTAssertEqual(barelyFits.width, DesignTokens.Layout.windowMinWidth)
        XCTAssertEqual(barelyFits.height, DesignTokens.Layout.windowMinHeight)
        let visible = NSRect(x: 100, y: 50, width: 2560, height: 1440)
        let frame = AppDelegate.studioWindowFrame(visibleFrame: visible)
        XCTAssertEqual(frame.midX, visible.midX, accuracy: 0.001)
        XCTAssertEqual(frame.midY, visible.midY, accuracy: 0.001)
        XCTAssertEqual(frame.width, DesignTokens.Layout.windowDefaultWidth)
        XCTAssertEqual(frame.height, DesignTokens.Layout.windowDefaultHeight)
    }
    #endif

    func testPreviewPanelWidthIsConsistentAcrossSections() {
        XCTAssertEqual(DesignTokens.Layout.previewPanelMinWidth, 440)
        XCTAssertEqual(DesignTokens.Layout.previewPanelIdealWidth, 480)
        XCTAssertEqual(DesignTokens.Layout.previewPanelMaxWidth, 520)
        XCTAssertLessThan(DesignTokens.Layout.previewPanelMinWidth, DesignTokens.Layout.previewPanelIdealWidth)
        XCTAssertLessThan(DesignTokens.Layout.previewPanelIdealWidth, DesignTokens.Layout.previewPanelMaxWidth)
    }

    func testAppIconFilesHaveRealDimensionsAndTransparentCorners() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let assets = root.appendingPathComponent("Sources/VibeUI/Resources/Assets.xcassets")
        let expected: [(url: URL, pixelSize: Int, opaqueCenter: Bool)] = [
            (assets.appendingPathComponent("AppIcon.appiconset/icon-16.png"), 16, true),
            (assets.appendingPathComponent("AppIcon.appiconset/icon-32.png"), 32, true),
            (assets.appendingPathComponent("AppIcon.appiconset/icon-64.png"), 64, true),
            (assets.appendingPathComponent("AppIcon.appiconset/icon-128.png"), 128, true),
            (assets.appendingPathComponent("AppIcon.appiconset/icon-256.png"), 256, true),
            (assets.appendingPathComponent("AppIcon.appiconset/icon-512.png"), 512, true),
            (assets.appendingPathComponent("AppIcon.appiconset/icon-1024.png"), 1024, true),
            (assets.appendingPathComponent("ApplicationIcon.imageset/icon.png"), 1024, true),
            (assets.appendingPathComponent("AboutArtwork.imageset/icon-1024.png"), 1024, true),
            (root.appendingPathComponent("Sources/VibeUI/Resources/github-mark.png"), 560, false)
        ]
        for file in expected {
            let name = file.url.lastPathComponent
            let data = try Data(contentsOf: file.url)
            XCTAssertEqual(Array(data.prefix(8)), [137, 80, 78, 71, 13, 10, 26, 10], name)
            func bigEndian32(at offset: Int) -> Int {
                data[offset..<offset + 4].reduce(0) { ($0 << 8) | Int($1) }
            }
            XCTAssertEqual(bigEndian32(at: 16), file.pixelSize, "\(name) IHDR width")
            XCTAssertEqual(bigEndian32(at: 20), file.pixelSize, "\(name) IHDR height")
            XCTAssertTrue([4, 6].contains(data[25]), "\(name) sem canal alpha")
            #if os(macOS)
            let rep = try XCTUnwrap(NSBitmapImageRep(data: data), name)
            XCTAssertEqual(rep.pixelsWide, file.pixelSize, name)
            XCTAssertEqual(rep.pixelsHigh, file.pixelSize, name)
            XCTAssertTrue(rep.hasAlpha, name)
            let last = file.pixelSize - 1
            for (x, y) in [(0, 0), (last, 0), (0, last), (last, last)] {
                let alpha = try XCTUnwrap(rep.colorAt(x: x, y: y), name).alphaComponent
                XCTAssertEqual(alpha, 0, accuracy: 0.01, "\(name) canto (\(x),\(y))")
            }
            if file.opaqueCenter {
                let center = file.pixelSize / 2
                let alpha = try XCTUnwrap(rep.colorAt(x: center, y: center), name).alphaComponent
                XCTAssertEqual(alpha, 1, accuracy: 0.01, "\(name) centro")
            }
            #endif
        }
    }

    #if os(macOS)
    @MainActor
    func testWindowPaintFollowsAppliedPaletteInBothModes() throws {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        for isDark in [false, true] {
            var painted: Set<String> = []
            for preset in PresetPalettes.all {
                let theme = WindowChromeTheme(tokens: preset.project.tokens, isDark: isDark)
                WindowChromeController.apply(theme: theme, to: window)
                let tokenHex = try XCTUnwrap(
                    preset.project.tokens.first { $0.role == .background }?.hex(forDarkMode: isDark)
                )
                let paintedColor = try XCTUnwrap(window.backgroundColor.usingColorSpace(.sRGB))
                let paintedHex = ColorHexConverter.hex(
                    r: Double(paintedColor.redComponent),
                    g: Double(paintedColor.greenComponent),
                    b: Double(paintedColor.blueComponent)
                )
                let tokenRgb = ColorHexConverter.rgb(from: tokenHex)
                XCTAssertEqual(Double(paintedColor.redComponent), tokenRgb.r, accuracy: 1.5 / 255, "\(preset.id) dark=\(isDark)")
                XCTAssertEqual(Double(paintedColor.greenComponent), tokenRgb.g, accuracy: 1.5 / 255, "\(preset.id) dark=\(isDark)")
                XCTAssertEqual(Double(paintedColor.blueComponent), tokenRgb.b, accuracy: 1.5 / 255, "\(preset.id) dark=\(isDark)")
                XCTAssertNotEqual(paintedHex, "#FFFFFF", "\(preset.id) dark=\(isDark)")
                XCTAssertTrue(window.titlebarAppearsTransparent, "\(preset.id) dark=\(isDark)")
                XCTAssertEqual(window.titlebarSeparatorStyle, .none, "\(preset.id) dark=\(isDark)")
                XCTAssertFalse(window.styleMask.contains(.fullSizeContentView), "\(preset.id) dark=\(isDark)")
                XCTAssertFalse(WindowChromeController.needsPaint(theme: theme, window: window), "\(preset.id) dark=\(isDark)")
                painted.insert(paintedHex)
            }
            let distinctTokenHexes = Set(PresetPalettes.all.compactMap {
                $0.project.tokens.first { $0.role == .background }?.hex(forDarkMode: isDark)
            })
            XCTAssertGreaterThanOrEqual(painted.count, distinctTokenHexes.count - 1, "dark=\(isDark)")
        }
    }

    @MainActor
    func testWindowPaintIsIdempotentAndPreservesSwiftUIWindowConfiguration() throws {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        let toolbar = NSToolbar(identifier: "vibeui-test-toolbar")
        window.toolbar = toolbar
        let appearance = NSAppearance(named: .darkAqua)
        window.appearance = appearance
        let contentView = NSView(frame: NSRect(x: 0, y: 0, width: 800, height: 600))
        window.contentView = contentView
        let preset = try XCTUnwrap(PresetPalettes.all.first)
        let theme = WindowChromeTheme(tokens: preset.project.tokens, isDark: false)
        XCTAssertTrue(WindowChromeController.needsPaint(theme: theme, window: window))
        WindowChromeController.apply(theme: theme, to: window)
        XCTAssertFalse(WindowChromeController.needsPaint(theme: theme, window: window))
        let painted = window.backgroundColor
        WindowChromeController.apply(theme: theme, to: window)
        XCTAssertEqual(window.backgroundColor, painted)
        XCTAssertTrue(window.toolbar === toolbar)
        XCTAssertEqual(window.appearance?.name, appearance?.name)
        XCTAssertTrue(window.contentView === contentView)
        XCTAssertFalse(contentView.wantsLayer)
        window.backgroundColor = .white
        XCTAssertTrue(WindowChromeController.needsPaint(theme: theme, window: window))
        WindowChromeController.apply(theme: theme, to: window)
        XCTAssertFalse(WindowChromeController.needsPaint(theme: theme, window: window))
    }

    func testAppIconMasterIsOpaqueSquircleBody() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let assets = root.appendingPathComponent("Sources/VibeUI/Resources/Assets.xcassets")
        let urls = [
            assets.appendingPathComponent("AppIcon.appiconset/icon-1024.png"),
            assets.appendingPathComponent("AboutArtwork.imageset/icon-1024.png"),
            assets.appendingPathComponent("ApplicationIcon.imageset/icon.png")
        ]
        for url in urls {
            let data = try Data(contentsOf: url)
            let rep = try XCTUnwrap(NSBitmapImageRep(data: data), url.lastPathComponent)
            XCTAssertEqual(rep.pixelsWide, 1024, url.lastPathComponent)
            XCTAssertEqual(rep.pixelsHigh, 1024, url.lastPathComponent)
            XCTAssertTrue(rep.hasAlpha, url.lastPathComponent)
            let bitmap = try XCTUnwrap(rep.bitmapData, url.lastPathComponent)
            let samples = rep.samplesPerPixel
            let rowBytes = rep.bytesPerRow
            func alpha(_ x: Int, _ y: Int) -> UInt8 {
                bitmap[y * rowBytes + x * samples + (samples - 1)]
            }
            XCTAssertEqual(alpha(0, 0), 0, url.lastPathComponent)
            XCTAssertEqual(alpha(1023, 0), 0, url.lastPathComponent)
            XCTAssertEqual(alpha(0, 1023), 0, url.lastPathComponent)
            XCTAssertEqual(alpha(1023, 1023), 0, url.lastPathComponent)
            XCTAssertEqual(alpha(512, 512), 255, url.lastPathComponent)
            XCTAssertEqual(alpha(512, 101), 255, url.lastPathComponent)
            XCTAssertEqual(alpha(101, 512), 255, url.lastPathComponent)
            XCTAssertEqual(alpha(922, 512), 255, url.lastPathComponent)
            XCTAssertEqual(alpha(512, 922), 255, url.lastPathComponent)
            var minX = 1024
            var maxX = -1
            var minY = 1024
            var maxY = -1
            for y in 0..<1024 {
                for x in 0..<1024 where alpha(x, y) > 0 {
                    minX = min(minX, x)
                    maxX = max(maxX, x)
                    minY = min(minY, y)
                    maxY = max(maxY, y)
                }
            }
            XCTAssertLessThanOrEqual(abs(minX - 100), 2, url.lastPathComponent)
            XCTAssertLessThanOrEqual(abs(maxX - 923), 2, url.lastPathComponent)
            XCTAssertLessThanOrEqual(abs(minY - 100), 2, url.lastPathComponent)
            XCTAssertLessThanOrEqual(abs(maxY - 923), 2, url.lastPathComponent)
        }
    }
    #endif
}
