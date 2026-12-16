import SwiftUI
import Combine
import CoreText
#if os(macOS)
import AppKit
#endif

enum MapStyleOption: String, CaseIterable, Identifiable, Codable {
    case standard
    case imagery
    case hybrid

    var id: String { rawValue }

    func localizedTitle(language: AppLanguage) -> String {
        switch self {
        case .standard: return L10n.string("map.style.standard", language: language)
        case .imagery: return L10n.string("map.style.imagery", language: language)
        case .hybrid: return L10n.string("map.style.hybrid", language: language)
        }
    }
}

@MainActor
final class StudioViewModel: ObservableObject {
    @Published var language: AppLanguage = AppLanguage.detectFromSystem()
    @Published var primaryColor: Color = Color(red: 0.22, green: 0.45, blue: 0.92)
    @Published var secondaryColor: Color = Color(red: 0.13, green: 0.72, blue: 0.65)

    @Published var customFontName: String? = nil
    @Published var loadedCustomFont: LoadedCustomFont? = nil
    @Published var selectedAnimation: FullScreenAnimationPreset = FullScreenAnimationPreset.allPresets.first ?? FullScreenAnimationPreset(id: 1, title: "Liquid Glass Refraction", subtitle: "", category: .metalShaders, engine: .metalShader, kind: .metalLiquidGlassRefraction)
    @Published var selectedInteraction: MicroInteractionPreset = MicroInteractionPreset.allPresets.first ?? MicroInteractionPreset(id: 1, title: "Liquid Glass Refractive Pill", subtitle: "", sourceReference: "Metal shader / refractive glass", category: .liquidGlass, engine: .metalShader, kind: .metalLiquidGlassPill)
    @Published var exportFormat: ExportFormat = ExportFormat.allCases.first ?? .swiftUI
    @Published var toastMessage: String? = nil

    @Published var mapLatitude: Double = MapDefaults.latitude
    @Published var mapLongitude: Double = MapDefaults.longitude
    @Published var mapPitch: Double = MapDefaults.pitch
    @Published var mapHeading: Double = MapDefaults.heading
    @Published var mapDistance: Double = MapDefaults.distance
    @Published var isMapElevation3DEnabled: Bool = true
    @Published var showMapUserPin: Bool = true
    @Published var selectedMapStyle: MapStyleOption = .standard

    @Published var project: PaletteProjectState = PaletteProjectState(
        title: PaletteProject.defaultStudioPalette.title,
        tokens: StudioViewModel.defaultTokens()
    )
    @Published var selectedTokenID: UUID? = nil
    @Published var iphoneDarkWallpaper: Bool = false
    @Published var preferredColorScheme: ColorScheme? = nil
    @Published var forceDarkAppearance: Bool = false
    @Published var selectedMode: StudioMode = .palette
    @Published var selectedTransitionID: Int = 1
    @Published var reduceTransitionMotion: Bool = false
    @Published private(set) var extractedImageColors: [ExtractedImageColor] = []
    @Published private(set) var extractedImageData: Data? = nil
    @Published private(set) var pendingExtractedTokens: [ColorToken] = []

    var hasPendingExtractedPalette: Bool {
        !pendingExtractedTokens.isEmpty
    }
    @Published var isAnimationPlaying: Bool = true
    @Published var animationDuration: Double = 0.5
    @Published var animationTriggerID: UUID = UUID()
    @Published var interactionReplayID: Int = 0
    @Published var isInteractionTriggered: Bool = false
    private var interactionTriggerTask: Task<Void, Never>?


    private let paletteStore: PaletteStore?

    @Published var lastSavedAt: Date? = nil
    @Published var paletteSaveError: String? = nil

    private var autosaveTask: Task<Void, Never>?

    var animationSpeed: Double {
        get { 1.0 / max(0.1, min(1.0, animationDuration)) }
        set { animationDuration = max(0.1, min(1.0, 1.0 / max(1.0, newValue))) }
    }

    private var localeObserver: AnyCancellable?
    private var toastDismissTask: Task<Void, Never>?

    init(paletteStore: PaletteStore? = nil) {
        self.paletteStore = paletteStore

        if let store = paletteStore {
            if let document = try? store.loadDocument() {
                self.lastSavedAt = document.savedAt
            }
            if let saved = store.load() {
                self.project = Self.state(from: saved)
                self.project.useSolidBackground = false
                self.project.solidBackgroundExplicitlyChosen = false
                if let primary = saved.tokens.first(where: { $0.role == .primary }) {
                    self.primaryColor = primary.lightColor
                }
                if let secondary = saved.tokens.first(where: { $0.role == .secondary }) {
                    self.secondaryColor = secondary.lightColor
                }
            } else if store.exists {
                paletteSaveError = L10n.string("palette.load_error", language: language)
            }
        }

        self.selectedTokenID = project.tokens.first?.id
        self.language = AppLanguage.detectFromSystem()

        self.localeObserver = NotificationCenter.default
            .publisher(for: NSLocale.currentLocaleDidChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.language = AppLanguage.detectFromSystem()
                }
            }
    }

    func applyCustomFont(_ font: LoadedCustomFont?) {
        if let old = loadedCustomFont, old != font {
            VariableFontLoader.unregisterFont(old)
        }
        loadedCustomFont = font
        customFontName = font?.displayName
        bumpProject()
    }

    func triggerAnimation(_ preset: FullScreenAnimationPreset? = nil) {
        if let preset {
            selectedAnimation = preset
        }
        isAnimationPlaying = true
        animationTriggerID = UUID()
    }

    func selectInteraction(_ preset: MicroInteractionPreset) {
        selectedInteraction = preset
        replayInteraction()
    }

    func replayInteraction() {
        interactionTriggerTask?.cancel()
        isInteractionTriggered = false
        interactionReplayID += 1
        interactionTriggerTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 140_000_000)
            guard !Task.isCancelled else { return }
            self?.isInteractionTriggered = true
        }
    }

    static func defaultTokens() -> [ColorToken] {
        PaletteProject.defaultStudioPalette.tokens
    }

    var copiedToastMessage: String? {
        get { toastMessage }
        set { toastMessage = newValue }
    }

    var canvasBackgroundColor: Color {
        #if os(macOS)
        iphoneDarkWallpaper
            ? Color(nsColor: .windowBackgroundColor)
            : Color(red: 196.0 / 255.0, green: 196.0 / 255.0, blue: 216.0 / 255.0)
        #else
        iphoneDarkWallpaper ? Color.black : Color(red: 196.0 / 255.0, green: 196.0 / 255.0, blue: 216.0 / 255.0)
        #endif
    }

    var activeColors: [Color] {
        if !project.tokens.isEmpty {
            let mapped = project.tokens.prefix(4).map { forceDarkAppearance ? $0.darkColor : $0.lightColor }
            return Array(mapped)
        }
        return [primaryColor, secondaryColor, .orange]
    }

    var swiftUIAnimationCode: String {
        CodeExportGenerator.generateSwiftUIAnimationSnippet(
            project: exportProject,
            animation: selectedAnimation,
            speed: animationSpeed
        )
    }

    var swiftUIMicroInteractionCode: String {
        CodeExportGenerator.generateSwiftUIMicroInteractionSnippet(
            project: exportProject,
            interaction: selectedInteraction
        )
    }

    var swiftUIPaletteCode: String {
        CodeExportGenerator.generateSwiftUIPaletteSnippet(project: exportProject)
    }

    var exportProject: PaletteProject {
        PaletteProject(
            title: project.title,
            tokens: project.tokens,
            useSolidBackground: project.useSolidBackground,
            solidBackgroundExplicitlyChosen: project.solidBackgroundExplicitlyChosen,
            customBackgroundHex: project.customBackgroundHex,
            revision: project.revision
        )
    }

    var studioMapConfiguration: StudioMapConfiguration {
        StudioMapConfiguration(
            latitude: mapLatitude,
            longitude: mapLongitude,
            style: selectedMapStyle,
            is3D: isMapElevation3DEnabled,
            showTraffic: false,
            showPOI: true,
            distance: mapDistance,
            pitch: mapPitch,
            heading: mapHeading
        )
    }

    func resetMapToDefaults() {
        mapLatitude = MapDefaults.latitude
        mapLongitude = MapDefaults.longitude
        mapPitch = MapDefaults.pitch
        mapHeading = MapDefaults.heading
        mapDistance = MapDefaults.distance
    }

    static let contrastEnforcedForegroundRoles: [ColorToken.TokenRole] = [
        .textPrimary, .primary, .secondary, .accent
    ]

    func currentMapKitSwiftCode() -> String {
        CodeExportGenerator.generateSwiftUIMapKitSnippet(
            project: exportProject,
            config: studioMapConfiguration
        )
    }

    func copyCurrentMapKitSwiftCode() {
        copyCustomCode(currentMapKitSwiftCode(), label: L10n.string("map.toast_copied", language: language))
    }

    func copyCustomCode(_ code: String, label: String) {
        #if os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(code, forType: .string)
        #endif
        showToast(label)
    }

    var generatedCode: String {
        CodeExportGenerator.generate(
            project: exportProject,
            format: exportFormat,
            selectedAnimation: selectedAnimation,
            selectedInteraction: selectedInteraction
        )
    }

    func showToast(_ message: String) {
        toastMessage = message
        toastDismissTask?.cancel()
        toastDismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_400_000_000)
            guard !Task.isCancelled, let self else { return }
            guard self.toastMessage == message else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                self.toastMessage = nil
            }
        }
    }

    func copyGeneratedCode() {
        copyCustomCode(generatedCode, label: L10n.string("action.copy_code", language: language))
    }


    func mutateProject(_ body: (inout PaletteProjectState) -> Void) {
        body(&project)
        bumpProject()
    }

    func setSolidBackgroundEnabled(_ isEnabled: Bool) {
        guard project.useSolidBackground != isEnabled || !project.solidBackgroundExplicitlyChosen else { return }
        mutateProject {
            $0.useSolidBackground = isEnabled
            $0.solidBackgroundExplicitlyChosen = true
        }
    }

    func setCustomBackgroundHex(_ hex: String) {
        let normalized = ColorHexConverter.normalize(hex)
        guard project.customBackgroundHex != normalized else { return }
        mutateProject { $0.customBackgroundHex = normalized }
    }

    func randomizePalette() {
        let baseHue = Double.random(in: 0...360)
        let saturation = Double.random(in: 0.68...0.82)
        let brightness = Double.random(in: 0.78...0.90)
        let light = generateAppPalette(baseHue: baseHue, saturation: saturation, brightness: brightness, isDarkMode: false)
        let dark = generateAppPalette(baseHue: baseHue, saturation: saturation, brightness: brightness, isDarkMode: true)
        let lightBackgroundHex = Self.hex(from: light.background) ?? "#F8FAFC"
        let darkBackgroundHex = Self.hex(from: dark.background) ?? "#0B0E14"

        let lightRoles: [ColorToken.TokenRole: Color] = [
            .background: light.background, .surface: light.surface,
            .primary: light.primary, .secondary: light.accentCool, .accent: light.accentWarm,
            .textPrimary: light.textPrimary
        ]
        let darkRoles: [ColorToken.TokenRole: Color] = [
            .background: dark.background, .surface: dark.surface,
            .primary: dark.primary, .secondary: dark.accentCool, .accent: dark.accentWarm,
            .textPrimary: dark.textPrimary
        ]
        let fallbackLight = [light.primary, light.accentWarm, light.accentCool, light.surface, light.background]
        let fallbackDark = [dark.primary, dark.accentWarm, dark.accentCool, dark.surface, dark.background]

        mutateProject { state in
            for index in state.tokens.indices {
                let role = state.tokens[index].role
                let lightColor = lightRoles[role] ?? fallbackLight[index % fallbackLight.count]
                let darkColor = darkRoles[role] ?? fallbackDark[index % fallbackDark.count]
                guard var lightHex = Self.hex(from: lightColor),
                      var darkHex = Self.hex(from: darkColor) else { continue }
                if Self.contrastEnforcedForegroundRoles.contains(role) {
                    lightHex = OKLCHThemeSynthesizer.enforceWCAGContrast(
                        foregroundHex: lightHex, againstBackgroundHex: lightBackgroundHex,
                        minimumRatio: 4.5, preferLighter: false)
                    darkHex = OKLCHThemeSynthesizer.enforceWCAGContrast(
                        foregroundHex: darkHex, againstBackgroundHex: darkBackgroundHex,
                        minimumRatio: 4.5, preferLighter: true)
                }
                state.tokens[index].lightHex = lightHex
                state.tokens[index].darkHex = darkHex
            }
        }
        primaryColor = light.primary
        secondaryColor = light.accentCool
    }

    private static func hex(from color: Color) -> String? {
        #if os(macOS)
        guard let ns = NSColor(color).usingColorSpace(.sRGB) else { return nil }
        return ColorHexConverter.hex(
            r: Double(ns.redComponent),
            g: Double(ns.greenComponent),
            b: Double(ns.blueComponent)
        )
        #else
        return nil
        #endif
    }

    func resolvedSurfaceColor(for role: SurfaceRole, isDark: Bool) -> Color {
        let theme = WindowChromeTheme(
            tokens: project.tokens,
            isDark: isDark,
            solidBackgroundHex: project.useSolidBackground ? project.customBackgroundHex : nil
        )
        func tokenColor(_ tokenRole: ColorToken.TokenRole) -> Color? {
            project.tokens.first(where: { $0.role == tokenRole })?.color(forDarkMode: isDark)
        }
        switch role {
        case .background:
            return project.useSolidBackground
                ? ColorHexConverter.color(from: project.customBackgroundHex)
                : tokenColor(.background) ?? theme.background
        case .surface:
            return tokenColor(.surface) ?? theme.surface
        case .card:
            return theme.card
        case .elevatedSurface:
            return theme.elevated
        case .primary:
            return tokenColor(.primary) ?? primaryColor
        case .secondary:
            return tokenColor(.secondary) ?? secondaryColor
        case .accent:
            return tokenColor(.accent) ?? theme.accent
        case .textPrimary:
            return tokenColor(.textPrimary) ?? theme.textPrimary
        case .textSecondary:
            return theme.textSecondary
        case .border:
            return theme.border
        case .success:
            return theme.successText
        }
    }

    func bumpProject() {
        project.revision += 1
        project.stateSignature = "\(project.title)-\(project.revision)"
        objectWillChange.send()
        scheduleAutosave()
    }


    static func state(from project: PaletteProject) -> PaletteProjectState {
        PaletteProjectState(
            title: project.title,
            tokens: project.tokens,
            revision: project.revision,
            stateSignature: project.stateSignature,
            useSolidBackground: project.useSolidBackground,
            solidBackgroundExplicitlyChosen: project.solidBackgroundExplicitlyChosen,
            customBackgroundHex: project.customBackgroundHex
        )
    }

    func applyLoadedProject(_ loaded: PaletteProject) {
        project = Self.state(from: loaded)
        selectedTokenID = project.tokens.first?.id
        if let primary = loaded.tokens.first(where: { $0.role == .primary }) {
            primaryColor = primary.lightColor
        }
        if let secondary = loaded.tokens.first(where: { $0.role == .secondary }) {
            secondaryColor = secondary.lightColor
        }
        objectWillChange.send()
    }

    @discardableResult
    func savePalette() -> Bool {
        guard let store = paletteStore else {
            paletteSaveError = L10n.string("palette.not_saved", language: language)
            return false
        }
        do {
            try store.save(exportProject)
            lastSavedAt = Date()
            paletteSaveError = nil
            return true
        } catch {
            paletteSaveError = error.localizedDescription
            return false
        }
    }

    private func scheduleAutosave() {
        guard paletteStore != nil else { return }
        autosaveTask?.cancel()
        autosaveTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 750_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run { [weak self] in
                _ = self?.savePalette()
            }
        }
    }

    @discardableResult
    func loadSavedPalette() -> Bool {
        autosaveTask?.cancel()
        guard let store = paletteStore else { return false }
        do {
            guard let document = try store.loadDocument() else { return false }
            applyLoadedProject(document.project)
            lastSavedAt = document.savedAt
            paletteSaveError = nil
            return true
        } catch {
            paletteSaveError = error.localizedDescription
            return false
        }
    }

    @discardableResult
    func importPalette(from url: URL) -> Bool {
        do {
            try loadContent(from: url)
            _ = savePalette()
            showToast(L10n.string("palette.loaded", language: language))
            return true
        } catch {
            showToast(L10n.format("workspace.open.failed", language: language, error.localizedDescription))
            return false
        }
    }

    func exportPalette(to url: URL) throws {
        try PaletteStore(fileURL: url).save(exportProject)
    }

    func clearSavedPalette() {
        autosaveTask?.cancel()
        guard let store = paletteStore else { return }
        try? store.clear()
        lastSavedAt = nil
    }

    @discardableResult
    func importPalette(fromImageData data: Data) -> Bool {
        guard let tokens = KMeansLabExtractor.extractPalette(from: data) else {
            showToast(L10n.string("image.error", language: language))
            return false
        }
        previewExtractedImagePalette(tokens: tokens, imageData: data)
        return true
    }

    func previewExtractedImagePalette(tokens: [ColorToken], imageData data: Data) {
        extractedImageData = data
        extractedImageColors = tokens.enumerated().map { index, token in
            ExtractedImageColor(number: index + 1, hex: token.lightHex)
        }
        pendingExtractedTokens = tokens
        showToast(L10n.format("image.imported", language: language, tokens.count))
    }

    func applyPendingExtractedPalette() {
        let tokens = pendingExtractedTokens
        guard !tokens.isEmpty else { return }
        pendingExtractedTokens = []
        mutateProject { state in
            state.tokens = tokens
        }
        selectedTokenID = tokens.first?.id
        if let primary = tokens.first(where: { $0.role == .primary }) {
            primaryColor = primary.lightColor
        }
        if let secondary = tokens.first(where: { $0.role == .secondary }) {
            secondaryColor = secondary.lightColor
        }
        showToast(L10n.string("image.applied", language: language))
    }


}

struct ExtractedImageColor: Identifiable, Hashable {
    let number: Int
    let hex: String

    var id: Int { number }
}

struct PaletteProjectState {
    var title: String = PaletteProject.defaultStudioPalette.title
    var tokens: [ColorToken] = []
    var revision: Int = 1
    var stateSignature: String = "rev-1"
    var useSolidBackground: Bool = false
    var solidBackgroundExplicitlyChosen: Bool = false
    var customBackgroundHex: String = "#1E293B"
}

enum SurfaceRole: String, CaseIterable {
    case background
    case surface
    case card
    case elevatedSurface
    case primary
    case secondary
    case accent
    case textPrimary
    case textSecondary
    case border
    case success
}

