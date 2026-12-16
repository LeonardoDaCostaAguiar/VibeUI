#if os(macOS)
import XCTest
import AppKit
import MetalKit
import SceneKit
import SwiftUI
@testable import VibeUI

@MainActor
final class SmokeTests: XCTestCase {

    private func mountInWindow<V: View>(_ view: V, size: NSSize, visible: Bool = false) -> (window: NSWindow, hostingView: NSHostingView<V>) {
        let hostingView = NSHostingView(rootView: view)
        hostingView.frame = NSRect(origin: .zero, size: size)
        let window = NSWindow(
            contentRect: hostingView.frame,
            styleMask: [.titled, .resizable],
            backing: .buffered,
            defer: false
        )
        window.contentView = hostingView
        if visible { window.orderFrontRegardless() }
        window.layoutIfNeeded()
        hostingView.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.15))
        hostingView.layoutSubtreeIfNeeded()
        return (window: window, hostingView: hostingView)
    }

    private final class SizeProbe: @unchecked Sendable {
        var size = CGSize.zero
    }

    private func renderedFingerprint(of view: NSView) throws -> (distinctColors: Int, hash: UInt64) {
        let rep = try XCTUnwrap(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: rep)
        let bitmap = try XCTUnwrap(rep.bitmapData)
        let samples = rep.samplesPerPixel
        guard samples >= 3 else {
            XCTFail("bitmap sem canais RGB: samplesPerPixel=\(samples)")
            return (distinctColors: 0, hash: 0)
        }
        var colors = Set<UInt32>()
        var hash: UInt64 = 14_695_981_039_346_656_037
        for y in stride(from: 0, to: rep.pixelsHigh, by: 16) {
            for x in stride(from: 0, to: rep.pixelsWide, by: 16) {
                let offset = y * rep.bytesPerRow + x * samples
                let packed = UInt32(bitmap[offset]) << 16
                    | UInt32(bitmap[offset + 1]) << 8
                    | UInt32(bitmap[offset + 2])
                colors.insert(packed)
                hash ^= UInt64(packed)
                hash &*= 1_099_511_628_211
            }
        }
        return (distinctColors: colors.count, hash: hash)
    }

    private func findSubview<T: NSView>(ofType type: T.Type, in view: NSView) -> T? {
        if let match = view as? T {
            return match
        }
        for subview in view.subviews {
            if let match = findSubview(ofType: type, in: subview) {
                return match
            }
        }
        return nil
    }

    func testMainWindowMountsAtMinimumAndDefaultSizesInLightAndDark() {
        let viewModel = StudioViewModel()
        let sizes = [
            NSSize(width: 1640, height: 1020),
            NSSize(width: 1880, height: 1160)
        ]
        var windows: [NSWindow] = []
        for size in sizes {
            for scheme in [ColorScheme.light, ColorScheme.dark] {
                let mounted = mountInWindow(
                    MainWorkspaceView()
                        .environmentObject(viewModel)
                        .preferredColorScheme(scheme)
                        .frame(minWidth: 1640, minHeight: 1020),
                    size: size
                )
                windows.append(mounted.window)
                let contentView: NSView? = mounted.hostingView
                XCTAssertNotNil(contentView)
                XCTAssertEqual(contentView?.bounds.width ?? 0, size.width, accuracy: 1)
                XCTAssertEqual(contentView?.bounds.height ?? 0, size.height, accuracy: 1)
                XCTAssertGreaterThan(mounted.hostingView.fittingSize.width, 0)
                XCTAssertGreaterThan(mounted.hostingView.fittingSize.height, 0)
            }
        }
        XCTAssertEqual(windows.count, 4)
    }

    func testMainWindowMountsInAllLanguages() {
        let viewModel = StudioViewModel()
        var windows: [NSWindow] = []
        for language in AppLanguage.allCases {
            viewModel.language = language
            let mounted = mountInWindow(
                MainWorkspaceView()
                    .environmentObject(viewModel)
                    .frame(minWidth: 1640, minHeight: 1020),
                size: NSSize(width: 1640, height: 1020)
            )
            windows.append(mounted.window)
            XCTAssertNotNil(mounted.window.contentView)
        }
        XCTAssertEqual(windows.count, AppLanguage.allCases.count)
    }

    func testEverySectionMountsAtMinimumAndLargeSizesInLightAndDark() throws {
        let viewModel = StudioViewModel()
        let sizes = [
            NSSize(width: 1180, height: 760),
            NSSize(width: 1640, height: 1020)
        ]
        var windows: [NSWindow] = []
        var fingerprints: [StudioMode: (distinctColors: Int, hash: UInt64)] = [:]
        for mode in StudioMode.allCases {
            viewModel.selectedMode = mode
            for size in sizes {
                for scheme in [ColorScheme.light, ColorScheme.dark] {
                    let mounted = mountInWindow(
                        MainWorkspaceView()
                            .environmentObject(viewModel)
                            .preferredColorScheme(scheme)
                            .frame(minWidth: 1180, minHeight: 760),
                        size: size
                    )
                    windows.append(mounted.window)
                    XCTAssertNotNil(mounted.window.contentView, "secao \(mode.rawValue) nao montou")
                    XCTAssertEqual(mounted.hostingView.bounds.width, size.width, accuracy: 1)
                    XCTAssertEqual(mounted.hostingView.bounds.height, size.height, accuracy: 1)
                    if size == sizes[0], scheme == .light {
                        fingerprints[mode] = try renderedFingerprint(of: mounted.hostingView)
                    }
                }
            }
        }
        XCTAssertEqual(windows.count, StudioMode.allCases.count * 4)
        XCTAssertEqual(fingerprints.count, StudioMode.allCases.count)
        for mode in StudioMode.allCases {
            let fingerprint = try XCTUnwrap(fingerprints[mode], mode.rawValue)
            XCTAssertGreaterThan(
                fingerprint.distinctColors, 20,
                "secao \(mode.rawValue) renderizou quase em branco (\(fingerprint.distinctColors) cores)"
            )
        }
        XCTAssertEqual(
            Set(fingerprints.values.map(\.hash)).count, StudioMode.allCases.count,
            "duas secoes renderizaram o mesmo conteudo: \(fingerprints.mapValues(\.hash))"
        )
    }

    func testTransplantedWindowsMount() {
        let viewModel = StudioViewModel()
        let help = mountInWindow(
            HelpView().environmentObject(viewModel),
            size: NSSize(width: 720, height: 560)
        )
        XCTAssertNotNil(help.window.contentView)
        let updates = mountInWindow(
            UpdateCheckView().environmentObject(viewModel).environmentObject(AppUpdateChecker()),
            size: NSSize(width: 460, height: 420)
        )
        XCTAssertNotNil(updates.window.contentView)
    }

    func testIPhoneFrameScreenKeeps393By852ProportionAtStageAndPaletteScales() throws {
        let viewModel = StudioViewModel()
        let deviceRatio = 393.0 / 852.0
        for scale in [CGFloat(1), CGFloat(0.5)] {
            let probe = SizeProbe()
            let mounted = mountInWindow(
                IPhone18MockupFrame(isDarkScreen: false, showSystemOverlay: true, scale: scale) {
                    GeometryReader { geometry in
                        Color.clear.onAppear { probe.size = geometry.size }
                    }
                },
                size: NSSize(width: 346 * scale, height: 702 * scale),
                visible: true
            )
            XCTAssertEqual(mounted.hostingView.fittingSize.width, 346 * scale, accuracy: 1)
            XCTAssertEqual(mounted.hostingView.fittingSize.height, 702 * scale, accuracy: 1)
            XCTAssertEqual(probe.size.width, 312 * scale, accuracy: 1, "scale \(scale)")
            XCTAssertEqual(probe.size.height, 676 * scale, accuracy: 1, "scale \(scale)")
            XCTAssertEqual(
                Double(probe.size.width / probe.size.height), deviceRatio, accuracy: 0.001,
                "tela do frame fora da proporcao 393/852 na escala \(scale): \(probe.size)"
            )
            _ = mounted.window
        }
        let stageProbe = SizeProbe()
        let stage = mountInWindow(
            ScaledIPhonePreview {
                IPhone18MockupFrame(isDarkScreen: false, showSystemOverlay: true) {
                    GeometryReader { geometry in
                        Color.clear.onAppear { stageProbe.size = geometry.size }
                    }
                }
            },
            size: NSSize(width: 420, height: 760)
        )
        XCTAssertEqual(stage.hostingView.bounds.width, 420, accuracy: 1)
        XCTAssertEqual(stage.hostingView.bounds.height, 760, accuracy: 1)
        XCTAssertEqual(
            Double(stageProbe.size.width / stageProbe.size.height), deviceRatio, accuracy: 0.001,
            "stage: \(stageProbe.size)"
        )
        let palette = mountInWindow(
            ProportionalIPhoneSurfacePreview(viewModel: viewModel, isDark: true),
            size: NSSize(width: 180, height: 380)
        )
        XCTAssertEqual(palette.hostingView.bounds.width, 180, accuracy: 1)
        XCTAssertEqual(palette.hostingView.bounds.height, 380, accuracy: 1)
        let paletteFingerprint = try renderedFingerprint(of: palette.hostingView)
        XCTAssertGreaterThan(paletteFingerprint.distinctColors, 20)
        _ = stage.window
        _ = palette.window
    }

    func testAboutWindowMounts() {
        let viewModel = StudioViewModel()
        let mounted = mountInWindow(
            AboutView().environmentObject(viewModel),
            size: NSSize(width: 460, height: 520)
        )
        XCTAssertNotNil(mounted.window.contentView)
    }

    func testFontsStageMountsSurfaceHierarchyPhones() {
        let viewModel = StudioViewModel()
        let mounted = mountInWindow(
            FontsStageView().environmentObject(viewModel),
            size: NSSize(width: 1280, height: 1100)
        )
        XCTAssertNotNil(mounted.window.contentView)
        _ = mounted.window
    }

    func testPaletteStageMountsWithoutTypographyTest() {
        let viewModel = StudioViewModel()
        let mounted = mountInWindow(
            PaletteStageView().environmentObject(viewModel),
            size: NSSize(width: 1200, height: 1600)
        )
        XCTAssertNotNil(mounted.window.contentView)
        _ = mounted.window
    }

    func testMetalShaderCanvasMounts() throws {
        let mounted = mountInWindow(
            MetalShaderCanvasView(
                mode: .liquidGlassRefraction,
                colors: [.blue, .cyan],
                speed: 1,
                isPlaying: false
            )
            .frame(width: 320, height: 240),
            size: NSSize(width: 320, height: 240)
        )
        let contentView: NSView = mounted.hostingView
        let metalView = try XCTUnwrap(
            findSubview(ofType: MTKView.self, in: contentView),
            "MetalShaderCanvasView deveria montar um MTKView"
        )
        XCTAssertTrue(metalView.isPaused)
    }

    func testCoreAnimationStageMounts() throws {
        let mounted = mountInWindow(
            CoreAnimationLayerStageView(
                preset: .replicatorPulseHalo,
                colors: [.blue, .cyan],
                speed: 1,
                isPlaying: false
            )
            .frame(width: 320, height: 240),
            size: NSSize(width: 320, height: 240)
        )
        let contentView: NSView = mounted.hostingView
        let hostView = try XCTUnwrap(
            findSubview(ofType: CoreAnimationHostNSView.self, in: contentView),
            "CoreAnimationLayerStageView deveria montar um CoreAnimationHostNSView"
        )
        XCTAssertNotNil(hostView.layer)
        XCTAssertGreaterThan(hostView.layer?.sublayers?.count ?? 0, 0)
    }

    func testRealityKitStageMounts() throws {
        let mounted = mountInWindow(
            RealityKitSpatialStageView(
                preset: .glassTorusKnot,
                colors: [.blue, .cyan],
                speed: 1,
                isPlaying: false
            )
            .frame(width: 320, height: 240),
            size: NSSize(width: 320, height: 240)
        )
        let contentView: NSView = mounted.hostingView
        let sceneView = try XCTUnwrap(
            findSubview(ofType: SCNView.self, in: contentView),
            "RealityKitSpatialStageView deveria montar um SCNView"
        )
        XCTAssertNotNil(sceneView.scene)
        XCTAssertGreaterThan(sceneView.scene?.rootNode.childNodes.count ?? 0, 0)
    }
}
#endif
