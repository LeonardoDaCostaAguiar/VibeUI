import SwiftUI
#if os(macOS)
import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    nonisolated override init() {
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        Task { @MainActor in
            Self.sizeMainWindowForStudio()
        }
    }

    nonisolated static func studioWindowSize(visibleSize: NSSize) -> NSSize {
        NSSize(
            width: clampedLength(visible: visibleSize.width, minimum: DesignTokens.Layout.windowMinWidth, preferred: DesignTokens.Layout.windowDefaultWidth),
            height: clampedLength(visible: visibleSize.height, minimum: DesignTokens.Layout.windowMinHeight, preferred: DesignTokens.Layout.windowDefaultHeight)
        )
    }

    nonisolated private static func clampedLength(visible: CGFloat, minimum: CGFloat, preferred: CGFloat) -> CGFloat {
        let lower = min(minimum, visible)
        let upper = min(preferred, visible)
        return min(upper, max(lower, visible * 0.96))
    }

    nonisolated static func studioWindowFrame(visibleFrame: NSRect) -> NSRect {
        let size = studioWindowSize(visibleSize: visibleFrame.size)
        return NSRect(
            x: visibleFrame.midX - size.width / 2,
            y: visibleFrame.midY - size.height / 2,
            width: size.width,
            height: size.height
        )
    }

    private static func sizeMainWindowForStudio() {
        guard let window = NSApp.windows.first(where: { $0.canBecomeMain && $0.contentView != nil }),
              let screen = window.screen ?? NSScreen.main else { return }
        let environment = ProcessInfo.processInfo.environment
        if environment["VIBEUI_UI_TEST"] == "1" {
            let visible = screen.visibleFrame
            let size: NSSize
            if environment["VIBEUI_WINDOW_MINIMUM"] == "1" {
                size = NSSize(
                    width: min(DesignTokens.Layout.windowMinWidth, visible.width),
                    height: min(DesignTokens.Layout.windowMinHeight, visible.height)
                )
            } else {
                size = NSSize(width: visible.width, height: visible.height)
            }
            let frame = NSRect(
                x: visible.midX - size.width / 2,
                y: visible.midY - size.height / 2,
                width: size.width,
                height: size.height
            )
            window.setFrame(frame, display: true, animate: false)
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(600))
                window.setFrame(frame, display: true, animate: false)
            }
            return
        }
        if environment["VIBEUI_WINDOW_MINIMUM"] == "1" {
            let size = NSSize(width: DesignTokens.Layout.windowMinWidth, height: DesignTokens.Layout.windowMinHeight)
            let frame = NSRect(
                x: screen.visibleFrame.midX - size.width / 2,
                y: screen.visibleFrame.midY - size.height / 2,
                width: size.width,
                height: size.height
            )
            window.setFrame(frame, display: true, animate: false)
            return
        }
        window.setFrame(studioWindowFrame(visibleFrame: screen.visibleFrame), display: true, animate: false)
    }
}
#endif

@main
struct VibeUIApp: App {
    #if os(macOS)
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    #endif
    @StateObject private var viewModel: StudioViewModel
    #if os(macOS)
    @StateObject private var windowChromeController: WindowChromeController
    #endif
    @StateObject private var updateChecker = AppUpdateChecker()

    init() {
        let model = StudioViewModel(paletteStore: PaletteStore.live)
        _viewModel = StateObject(wrappedValue: model)
        #if os(macOS)
        _windowChromeController = StateObject(wrappedValue: WindowChromeController(viewModel: model))
        #endif
    }

    var body: some Scene {
        WindowGroup {
            workspaceRoot
                .environmentObject(viewModel)
                .preferredColorScheme(viewModel.forceDarkAppearance ? .dark : .light)
                .windowPaletteBackground(viewModel.windowChromeTheme.background)
                .frame(minWidth: DesignTokens.Layout.effectiveWindowMinWidth, minHeight: DesignTokens.Layout.effectiveWindowMinHeight)
        }
        .windowStyle(.titleBar)
        .defaultSize(width: DesignTokens.Layout.windowDefaultWidth, height: DesignTokens.Layout.windowDefaultHeight)
        .commands {
            VibeUICommands(
                language: viewModel.language,
                viewModel: viewModel,
                updateChecker: updateChecker
            )
        }

        Window(L10n.string("about.menu.title", language: viewModel.language), id: "about") {
            AboutView()
                .environmentObject(viewModel)
                .preferredColorScheme(viewModel.forceDarkAppearance ? .dark : .light)
                .windowPaletteBackground(viewModel.windowChromeTheme.background)
        }
        .windowStyle(.titleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 460, height: 560)

        Window(L10n.string("help.title", language: viewModel.language), id: "help") {
            HelpView()
                .environmentObject(viewModel)
                .preferredColorScheme(viewModel.forceDarkAppearance ? .dark : .light)
                .windowPaletteBackground(viewModel.windowChromeTheme.background)
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 720, height: 760)

        Window(L10n.string("updates.title", language: viewModel.language), id: "updates") {
            UpdateCheckView()
                .environmentObject(viewModel)
                .environmentObject(updateChecker)
                .preferredColorScheme(viewModel.forceDarkAppearance ? .dark : .light)
                .windowPaletteBackground(viewModel.windowChromeTheme.background)
        }
        .windowStyle(.titleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 420, height: 300)
    }
}



extension VibeUIApp {
    @ViewBuilder
    var workspaceRoot: some View {
        if DesignTokens.Layout.isUITestMode {
            GeometryReader { proxy in
                let scale = min(
                    proxy.size.width / DesignTokens.Layout.windowDefaultWidth,
                    proxy.size.height / DesignTokens.Layout.windowDefaultHeight
                )
                MainWorkspaceView()
                    .frame(
                        width: DesignTokens.Layout.windowDefaultWidth,
                        height: DesignTokens.Layout.windowDefaultHeight
                    )
                    .scaleEffect(scale, anchor: .topLeading)
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                    .clipped()
            }
        } else {
            MainWorkspaceView()
        }
    }
}
