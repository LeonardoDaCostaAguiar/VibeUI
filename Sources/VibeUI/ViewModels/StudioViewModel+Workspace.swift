import SwiftUI
import UniformTypeIdentifiers
#if os(macOS)
import AppKit
#endif

@MainActor
extension StudioViewModel {
    var hasSavedPalette: Bool {
        lastSavedAt != nil
    }

    func applyMeasuredPalette(_ preset: MeasuredPalettePreset) {
        mutateProject { state in
            state.title = preset.name
            for index in state.tokens.indices {
                guard let colors = preset.colors[state.tokens[index].role] else { continue }
                state.tokens[index].lightHex = colors.light
                state.tokens[index].darkHex = colors.dark
            }
        }
        selectedTokenID = project.tokens.first?.id
        if let primary = project.tokens.first(where: { $0.role == .primary }) {
            primaryColor = primary.lightColor
        }
        if let secondary = project.tokens.first(where: { $0.role == .secondary }) {
            secondaryColor = secondary.lightColor
        }
    }

    func removeCustomFont() {
        guard let font = loadedCustomFont else { return }
        VariableFontLoader.unregisterFont(font)
        loadedCustomFont = nil
        customFontName = nil
        showToast(L10n.string("fonts.removed", language: language))
    }

    func saveProject() {
        #if os(macOS)
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "\(sanitizedPaletteExportFilename(project.title)).json"
        panel.title = L10n.string("save.palette_title", language: language)
        guard panel.runModal() == .OK, let url = panel.url else { return }
        _ = saveContent(.palette, to: url)
        #endif
    }

    func saveProjectAs() {
        #if os(macOS)
        let alert = NSAlert()
        alert.messageText = L10n.string("save.choose_title", language: language)
        alert.informativeText = L10n.string("save.choose_message", language: language)
        alert.addButton(withTitle: L10n.string("file.save", language: language))
        alert.addButton(withTitle: L10n.string("common.cancel", language: language))
        let contentPicker = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: 250, height: 28), pullsDown: false)
        contentPicker.addItems(withTitles: SavedContentType.allCases.map { $0.localizedName(language) })
        let suggested = SavedContentType.suggested(for: selectedMode)
        contentPicker.selectItem(at: SavedContentType.allCases.firstIndex(of: suggested) ?? 0)
        alert.accessoryView = contentPicker
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let type = SavedContentType.allCases[contentPicker.indexOfSelectedItem]

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "\(sanitizedPaletteExportFilename(project.title)) - \(type.localizedName(language)).json"
        panel.title = L10n.format("save.panel_title", language: language, type.localizedName(language))
        guard panel.runModal() == .OK, let url = panel.url else { return }
        _ = saveContent(type, to: url)
        #endif
    }

    @discardableResult
    func saveContent(_ type: SavedContentType, to url: URL) -> Bool {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            func snapshot(_ content: SavedWorkspace.Content) -> SavedWorkspace {
                SavedWorkspace(
                    palette: exportProject,
                    forceDarkAppearance: forceDarkAppearance,
                    iphoneDarkWallpaper: iphoneDarkWallpaper,
                    content: content
                )
            }
            let data: Data
            switch type {
            case .palette:
                data = try encoder.encode(exportProject)
            case .animation:
                data = try encoder.encode(snapshot(.animation(
                    presetID: selectedAnimation.id, duration: animationDuration, speed: animationSpeed
                )))
            case .transition:
                data = try encoder.encode(snapshot(.transition(
                    presetID: selectedTransitionID, duration: animationDuration, reduceMotion: reduceTransitionMotion
                )))
            case .interaction:
                data = try encoder.encode(snapshot(.interaction(presetID: selectedInteraction.id)))
            case .map:
                data = try encoder.encode(snapshot(.map(configuration: studioMapConfiguration)))
            }
            try data.write(to: url, options: .atomic)
            showToast(L10n.format("save.success", language: language, type.localizedName(language)))
            return true
        } catch {
            showToast(L10n.format("save.failed", language: language, error.localizedDescription))
            return false
        }
    }

    func openProject() {
        #if os(macOS)
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.title = L10n.string("workspace.open.title", language: language)
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try loadContent(from: url)
            _ = savePalette()
            showToast(L10n.string("palette.loaded", language: language))
        } catch {
            showToast(L10n.format("workspace.open.failed", language: language, error.localizedDescription))
        }
        #endif
    }

    func loadContent(from url: URL) throws {
        let data = try Data(contentsOf: url)
        try loadContent(from: data)
    }

    func loadContent(from data: Data) throws {
        let root = try JSONSerialization.jsonObject(with: data)
        guard let object = root as? [String: Any] else { throw SavedWorkspaceError.invalidContent }
        if object["format"] != nil {
            let saved = try JSONDecoder().decode(SavedWorkspace.self, from: data)
            guard saved.format == SavedWorkspace.formatName else { throw SavedWorkspaceError.invalidContent }
            guard saved.version == SavedWorkspace.currentVersion else { throw SavedWorkspaceError.unsupportedVersion }
            guard !saved.palette.tokens.isEmpty else { throw SavedWorkspaceError.invalidContent }
            switch saved.content {
            case let .animation(id, duration, speed):
                guard let preset = FullScreenAnimationPreset.allPresets.first(where: { $0.id == id }),
                      duration.isFinite, (0.1...1.0).contains(duration), speed.isFinite, speed > 0 else {
                    throw SavedWorkspaceError.invalidContent
                }
                selectedAnimation = preset
                animationDuration = duration
                selectedMode = .fullScreenAnimations
                triggerAnimation()
            case let .transition(id, duration, reduceMotion):
                guard TransitionPreset.all.contains(where: { $0.id == id }),
                      duration.isFinite, (0.1...1.0).contains(duration) else { throw SavedWorkspaceError.invalidContent }
                selectedTransitionID = id
                animationDuration = duration
                reduceTransitionMotion = reduceMotion
                selectedMode = .transitions
            case let .interaction(id):
                guard let preset = MicroInteractionPreset.allPresets.first(where: { $0.id == id }) else {
                    throw SavedWorkspaceError.invalidContent
                }
                selectedMode = .microInteractions
                selectInteraction(preset)
            case let .map(configuration):
                guard (-90...90).contains(configuration.latitude), (-180...180).contains(configuration.longitude),
                      configuration.distance.isFinite, configuration.distance > 0,
                      configuration.pitch.isFinite, configuration.heading.isFinite else { throw SavedWorkspaceError.invalidContent }
                mapLatitude = configuration.latitude
                mapLongitude = configuration.longitude
                selectedMapStyle = configuration.style
                isMapElevation3DEnabled = configuration.is3D
                showMapUserPin = configuration.showPOI
                mapDistance = configuration.distance
                mapPitch = configuration.pitch
                mapHeading = configuration.heading
                selectedMode = .mapKit
            }
            applyLoadedProject(saved.palette)
            forceDarkAppearance = saved.forceDarkAppearance
            iphoneDarkWallpaper = saved.iphoneDarkWallpaper
        } else if object["formatVersion"] != nil {
            applyLoadedProject(try PaletteStore.decodeProject(from: data))
            selectedMode = .palette
        } else {
            let palette = try JSONDecoder().decode(PaletteProject.self, from: data)
            guard !palette.tokens.isEmpty else { throw SavedWorkspaceError.invalidContent }
            applyLoadedProject(palette)
            selectedMode = .palette
        }
    }

    func deleteSavedPalette() {
        guard lastSavedAt != nil else {
            showToast(L10n.string("projects.nothing_saved", language: language))
            return
        }
        clearSavedPalette()
        showToast(L10n.string("projects.deleted", language: language))
    }
}
