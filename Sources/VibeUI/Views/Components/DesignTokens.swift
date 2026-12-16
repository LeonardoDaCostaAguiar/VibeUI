import SwiftUI

enum DesignTokens {
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
    }

    enum Radius {
        static let panel: CGFloat = 20
        static let card: CGFloat = 16
        static let inner: CGFloat = 12
    }

    enum BorderOpacity {
        static let subtle: Double = 0.10
        static let medium: Double = 0.16
        static let strong: Double = 0.28
    }

    enum FillOpacity {
        static let subtle: Double = 0.06
        static let medium: Double = 0.12
        static let strong: Double = 0.20
    }

    enum Typography {
        static let minimumChromeSize: CGFloat = 10
        static let badgeSize: CGFloat = 10
        static let captionSize: CGFloat = 11
        static let codeSize: CGFloat = 12
        static let paletteNameSize: CGFloat = 13
        static let paletteDescriptionHeight: CGFloat = 28
    }

    enum HitTarget {
        static let minimum: CGFloat = 28
        static let controlHeight: CGFloat = 32
    }

    enum Layout {
        static let shellMargin: CGFloat = 24
        static let panelPadding: CGFloat = 20
        static let cardPadding: CGFloat = 16
        static let gridSpacing: CGFloat = 20
        static let gridMinCardWidth: CGFloat = 240
        static let gridMaxCardWidth: CGFloat = 320
        static let sidebarMinWidth: CGFloat = 256
        static let sidebarIdealWidth: CGFloat = 320
        static let sidebarMaxWidth: CGFloat = 360
        static let previewPanelMinWidth: CGFloat = 440
        static let previewPanelIdealWidth: CGFloat = 480
        static let previewPanelMaxWidth: CGFloat = 520
        static let searchFieldWidth: CGFloat = 220
        static let paletteCardMinWidth: CGFloat = 176
        static let paletteCardMaxWidth: CGFloat = 220
        static let paletteCardMinHeight: CGFloat = 104
        static let paletteSwatchHeight: CGFloat = 24
        static let paletteSegmentMinWidth: CGFloat = 132
        static let paletteSegmentHeight: CGFloat = 32
        static let fontPanelHeight: CGFloat = 268
        static let chipScrollInset: CGFloat = Neumorphic.cardShadowRadius

        static var paletteColumns: [GridItem] {
            [GridItem(.adaptive(minimum: paletteCardMinWidth, maximum: paletteCardMaxWidth), spacing: Spacing.md)]
        }
        static let windowMinWidth: CGFloat = 1180
        static let windowMinHeight: CGFloat = 760
        static var isUITestMode: Bool {
            ProcessInfo.processInfo.environment["VIBEUI_UI_TEST"] == "1"
        }
        static var effectiveWindowMinWidth: CGFloat {
            isUITestMode ? 900 : windowMinWidth
        }
        static var effectiveWindowMinHeight: CGFloat {
            isUITestMode ? 600 : windowMinHeight
        }
        static let windowDefaultWidth: CGFloat = 1760
        static let windowDefaultHeight: CGFloat = 1140

        static var catalogColumns: [GridItem] {
            [GridItem(.adaptive(minimum: gridMinCardWidth, maximum: gridMaxCardWidth), spacing: gridSpacing)]
        }
    }

    enum Shadow {
        static let panelRadius: CGFloat = 6
        static let panelYOffset: CGFloat = 3
        static let cardRadius: CGFloat = 8
        static let cardYOffset: CGFloat = 4
        static let toastRadius: CGFloat = 12
        static let toastYOffset: CGFloat = 6
    }

    enum Motion {
        static let themeTransitionDuration: Double = 0.35
    }

    enum Neumorphic {
        static let panelShadowRadius: CGFloat = 14
        static let panelShadowOffset: CGFloat = 7
        static let cardShadowRadius: CGFloat = 11
        static let cardShadowOffset: CGFloat = 6
        static let controlShadowRadius: CGFloat = 7
        static let controlShadowOffset: CGFloat = 4
        static let insetShadowRadius: CGFloat = 8
        static let insetShadowOffset: CGFloat = 5
        static let borderWidth: CGFloat = 0.5
        static let strongBorderWidth: CGFloat = 1.5
        static let selectedBorderWidth: CGFloat = 2
    }
}

private struct WindowChromeThemeKey: EnvironmentKey {
    static let defaultValue = WindowChromeTheme.fallback
}

extension EnvironmentValues {
    var windowChromeTheme: WindowChromeTheme {
        get { self[WindowChromeThemeKey.self] }
        set { self[WindowChromeThemeKey.self] = newValue }
    }
}

extension StudioViewModel {
    @MainActor
    var windowChromeTheme: WindowChromeTheme {
        windowChromeTheme(isDark: forceDarkAppearance)
    }

    @MainActor
    func windowChromeTheme(isDark: Bool) -> WindowChromeTheme {
        WindowChromeTheme(
            tokens: project.tokens,
            isDark: isDark,
            solidBackgroundHex: project.useSolidBackground ? project.customBackgroundHex : nil
        )
    }
}
