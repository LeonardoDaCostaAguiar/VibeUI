import SwiftUI
import Combine
#if os(macOS)
import AppKit

extension View {
    @ViewBuilder
    func windowPaletteBackground(_ color: Color) -> some View {
        if #available(macOS 15.0, *) {
            self
                .containerBackground(color, for: .window)
                .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        } else {
            self
        }
    }
}

@MainActor
final class WindowChromeController: ObservableObject {
    private let viewModel: StudioViewModel
    private var cancellables: Set<AnyCancellable> = []
    private var observers: [NSObjectProtocol] = []
    private var isPaintScheduled = false
    private var isThemeDirty = false
    private var currentTheme: WindowChromeTheme

    init(viewModel: StudioViewModel) {
        self.viewModel = viewModel
        self.currentTheme = viewModel.windowChromeTheme
        viewModel.objectWillChange
            .sink { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.markThemeDirtyAndSchedulePaint()
                }
            }
            .store(in: &cancellables)
        let center = NotificationCenter.default
        for name in [
            NSWindow.didBecomeKeyNotification,
            NSWindow.didBecomeMainNotification,
            NSApplication.didFinishLaunchingNotification
        ] {
            let observer = center.addObserver(
                forName: name,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.schedulePaint()
                }
            }
            observers.append(observer)
        }
        let updateObserver = center.addObserver(
            forName: NSWindow.didUpdateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.repaintAllWindowsIfNeeded()
            }
        }
        observers.append(updateObserver)
        schedulePaint()
    }

    private func markThemeDirtyAndSchedulePaint() {
        isThemeDirty = true
        schedulePaint()
    }

    func schedulePaint() {
        guard !isPaintScheduled else { return }
        isPaintScheduled = true
        Task { @MainActor [weak self] in
            await Task.yield()
            guard let self else { return }
            self.isPaintScheduled = false
            self.paintAllWindows()
        }
    }

    func paintAllWindows() {
        refreshThemeIfNeeded(force: true)
        for window in NSApp.windows where Self.isPaintable(window) {
            Self.apply(theme: currentTheme, to: window)
        }
    }

    private func repaintAllWindowsIfNeeded() {
        refreshThemeIfNeeded(force: false)
        for window in NSApp.windows where Self.isPaintable(window) {
            if Self.needsPaint(theme: currentTheme, window: window) {
                Self.apply(theme: currentTheme, to: window)
            }
        }
    }

    private func refreshThemeIfNeeded(force: Bool) {
        guard force || isThemeDirty else { return }
        currentTheme = viewModel.windowChromeTheme
        isThemeDirty = false
    }

    static func isPaintable(_ window: NSWindow) -> Bool {
        window.styleMask.contains(.titled) && !(window is NSPanel)
    }

    static func resolvedBackgroundColor(theme: WindowChromeTheme) -> NSColor {
        let rgb = ColorHexConverter.rgb(from: theme.backgroundHex)
        return NSColor(
            srgbRed: CGFloat(rgb.r),
            green: CGFloat(rgb.g),
            blue: CGFloat(rgb.b),
            alpha: 1
        )
    }

    static func needsPaint(theme: WindowChromeTheme, window: NSWindow) -> Bool {
        if !window.titlebarAppearsTransparent { return true }
        if window.titlebarSeparatorStyle != .none { return true }
        if !window.isOpaque { return true }
        guard let current = window.backgroundColor.usingColorSpace(.sRGB) else { return true }
        let target = ColorHexConverter.rgb(from: theme.backgroundHex)
        let tolerance = 1.5 / 255.0
        return abs(Double(current.redComponent) - target.r) > tolerance
            || abs(Double(current.greenComponent) - target.g) > tolerance
            || abs(Double(current.blueComponent) - target.b) > tolerance
            || abs(Double(current.alphaComponent) - 1) > tolerance
    }

    static func apply(theme: WindowChromeTheme, to window: NSWindow) {
        guard needsPaint(theme: theme, window: window) else { return }
        window.titlebarAppearsTransparent = true
        window.titlebarSeparatorStyle = .none
        window.isOpaque = true
        window.backgroundColor = resolvedBackgroundColor(theme: theme)
    }
}
#endif
