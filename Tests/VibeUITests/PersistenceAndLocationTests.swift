import XCTest
import CoreLocation
@testable import VibeUI

@MainActor
final class PersistenceAndLocationTests: XCTestCase {
    private func divergentProject() -> PaletteProject {
        PaletteProject(
            title: "Divergent palette",
            tokens: [
                ColorToken(name: "divergent-primary", lightHex: "#7A1F1F", darkHex: "#F2A9A9", role: .primary),
                ColorToken(name: "divergent-secondary", lightHex: "#1F7A4D", darkHex: "#A9F2C4", role: .secondary),
                ColorToken(name: "divergent-accent", lightHex: "#7A5A1F", darkHex: "#F2D8A9", role: .accent),
                ColorToken(name: "divergent-background", lightHex: "#F5EFE0", darkHex: "#201A12", role: .background),
                ColorToken(name: "divergent-surface", lightHex: "#FAF7F2", darkHex: "#2A2622", role: .surface),
                ColorToken(name: "divergent-text", lightHex: "#14181F", darkHex: "#F2EEE6", role: .textPrimary)
            ],
            useSolidBackground: true,
            solidBackgroundExplicitlyChosen: true,
            customBackgroundHex: "#123ABC",
            revision: 9
        )
    }

    func testSolidBackgroundStartsOffOnCleanAndSavedLaunch() throws {
        let directory = try temporaryDirectory()
        let store = PaletteStore(fileURL: directory.appendingPathComponent("palette.json"))
        let clean = StudioViewModel(paletteStore: store)
        XCTAssertFalse(clean.project.useSolidBackground, "abertura limpa nasce com solido desligado")
        try store.save(divergentProject())
        let relaunched = StudioViewModel(paletteStore: store)
        XCTAssertFalse(relaunched.project.useSolidBackground, "solido salvo ligado nao religa na abertura")
        XCTAssertFalse(relaunched.project.solidBackgroundExplicitlyChosen)
        XCTAssertEqual(relaunched.project.customBackgroundHex, "#123ABC", "cor solida escolhida fica preservada")
    }

    func testAllContentTypesSaveAndReopen() throws {
        let directory = try temporaryDirectory()
        let divergent = divergentProject()
        let defaultsByRole = Dictionary(
            uniqueKeysWithValues: PaletteProject.defaultStudioPalette.tokens.map { ($0.role, $0) }
        )
        for token in divergent.tokens {
            XCTAssertNotEqual(token.lightHex, defaultsByRole[token.role]?.lightHex, token.role.rawValue)
            XCTAssertNotEqual(token.darkHex, defaultsByRole[token.role]?.darkHex, token.role.rawValue)
        }
        let source = StudioViewModel()
        source.project.title = divergent.title
        source.project.tokens = divergent.tokens
        source.project.useSolidBackground = true
        source.project.solidBackgroundExplicitlyChosen = true
        source.project.customBackgroundHex = divergent.customBackgroundHex
        source.project.revision = divergent.revision
        source.selectedAnimation = FullScreenAnimationPreset.allPresets[1]
        source.animationDuration = 0.25
        source.selectedInteraction = MicroInteractionPreset.allPresets[1]
        source.selectedTransitionID = TransitionPreset.all[1].id
        source.mapLatitude = -23.55
        source.mapLongitude = -46.63
        for type in SavedContentType.allCases {
            let url = directory.appendingPathComponent("\(type.rawValue).json")
            XCTAssertTrue(source.saveContent(type, to: url), type.rawValue)
            if type != .palette {
                let root = try XCTUnwrap(
                    JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any],
                    type.rawValue
                )
                XCTAssertEqual(root["format"] as? String, "VibeUI.Workspace", type.rawValue)
                XCTAssertEqual(root["version"] as? Int, 1, type.rawValue)
            }
            let opened = StudioViewModel()
            try opened.loadContent(from: url)
            XCTAssertEqual(opened.project.title, source.project.title, type.rawValue)
            XCTAssertEqual(opened.project.tokens, divergent.tokens, type.rawValue)
            XCTAssertEqual(opened.project.customBackgroundHex, "#123ABC", type.rawValue)
            XCTAssertTrue(opened.project.useSolidBackground, type.rawValue)
            XCTAssertTrue(opened.project.solidBackgroundExplicitlyChosen, type.rawValue)
            XCTAssertEqual(opened.project.revision, 9, type.rawValue)
            switch type {
            case .palette:
                let decoded = try JSONDecoder().decode(PaletteProject.self, from: Data(contentsOf: url))
                XCTAssertEqual(decoded.title, source.project.title)
                XCTAssertEqual(decoded.tokens, divergent.tokens)
                XCTAssertEqual(opened.selectedMode, .palette)
            case .animation:
                XCTAssertEqual(opened.selectedAnimation.id, source.selectedAnimation.id)
                XCTAssertEqual(opened.animationDuration, 0.25, accuracy: 0.001)
                XCTAssertEqual(opened.animationSpeed, 4, accuracy: 0.001)
            case .interaction:
                XCTAssertEqual(opened.selectedInteraction.id, source.selectedInteraction.id)
            case .transition:
                XCTAssertEqual(opened.selectedTransitionID, source.selectedTransitionID)
            case .map:
                XCTAssertEqual(opened.mapLatitude, source.mapLatitude)
                XCTAssertEqual(opened.mapLongitude, source.mapLongitude)
            }
        }
    }

    func testPaletteStoreWritesLiteralFormatVersionAndDivergentTokens() throws {
        let directory = try temporaryDirectory()
        let url = directory.appendingPathComponent("palette.json")
        let store = PaletteStore(fileURL: url)
        let divergent = divergentProject()
        try store.save(divergent)
        let root = try XCTUnwrap(
            JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any]
        )
        XCTAssertEqual(root["formatVersion"] as? Int, 1)
        XCTAssertNotNil(root["savedAt"] as? String)
        let storedProject = try XCTUnwrap(root["project"] as? [String: Any])
        let storedTokens = try XCTUnwrap(storedProject["tokens"] as? [[String: Any]])
        XCTAssertEqual(storedTokens.count, 6)
        XCTAssertEqual(
            Set(storedTokens.compactMap { $0["lightHex"] as? String }),
            Set(divergent.tokens.map(\.lightHex))
        )
        XCTAssertEqual(
            Set(storedTokens.compactMap { $0["darkHex"] as? String }),
            Set(divergent.tokens.map(\.darkHex))
        )
        let document = try XCTUnwrap(try store.loadDocument())
        XCTAssertEqual(document.formatVersion, 1)
        XCTAssertEqual(document.project, divergent)
        let futureData = try PaletteStore.makeEncoder().encode(
            PaletteDocument(formatVersion: 2, project: divergent)
        )
        XCTAssertThrowsError(try PaletteStore.decodeDocument(from: futureData)) { error in
            guard case PaletteStoreError.unsupportedFormatVersion(let version) = error else {
                return XCTFail("expected unsupportedFormatVersion, got \(error)")
            }
            XCTAssertEqual(version, 2)
        }
    }

    func testLegacyWorkspaceFixtureDecisionSolidWithoutMarkerMigratesOff() throws {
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
            "customBackgroundHex" : "#123ABC",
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
            "useSolidBackground" : true
          },
          "version" : 1
        }
        """
        let viewModel = StudioViewModel()
        try viewModel.loadContent(from: Data(fixture.utf8))
        XCTAssertEqual(viewModel.project.title, "Aurora Studio")
        XCTAssertEqual(viewModel.project.revision, 7)
        XCTAssertEqual(viewModel.selectedAnimation.id, 3)
        XCTAssertEqual(viewModel.animationDuration, 0.5, accuracy: 0.001)
        XCTAssertEqual(viewModel.animationSpeed, 2, accuracy: 0.001)
        XCTAssertEqual(viewModel.selectedMode, .fullScreenAnimations)
        XCTAssertTrue(viewModel.forceDarkAppearance)
        XCTAssertTrue(viewModel.iphoneDarkWallpaper)
        XCTAssertEqual(viewModel.project.customBackgroundHex, "#123ABC")
        XCTAssertFalse(viewModel.project.solidBackgroundExplicitlyChosen)
        XCTAssertFalse(
            viewModel.project.useSolidBackground,
            "decisao atual: solido legado sem marker de escolha explicita migra desligado, cor preservada"
        )
        XCTAssertEqual(viewModel.project.tokens.map(\.role), ColorToken.TokenRole.allCases)
        let expected: [ColorToken.TokenRole: (name: String, lightHex: String, darkHex: String)] = [
            .primary: ("Primaria", "#D9480F", "#FF6B3D"),
            .secondary: ("brandSecondary", "#0E7490", "#38BDF8"),
            .accent: ("Acento 2", "#1971C2", "#4DABF7"),
            .background: ("Background", "#F6F6F4", "#0E1013"),
            .surface: ("baseSurface", "#F7F9FC", "#131C2E"),
            .textPrimary: ("Muted", "#6B7280", "#8A919C")
        ]
        for (role, pair) in expected {
            let token = try XCTUnwrap(viewModel.project.tokens.first { $0.role == role }, role.rawValue)
            XCTAssertEqual(token.name, pair.name, role.rawValue)
            XCTAssertEqual(token.lightHex, pair.lightHex, role.rawValue)
            XCTAssertEqual(token.darkHex, pair.darkHex, role.rawValue)
        }
    }

    func testSavedWorkspaceEnvelopeRoundTripsEveryContentKind() throws {
        let palette = divergentProject()
        let contents: [SavedWorkspace.Content] = [
            .animation(presetID: 42, duration: 0.5, speed: 2),
            .transition(presetID: 7, duration: 0.35, reduceMotion: true),
            .interaction(presetID: 12),
            .map(configuration: StudioMapConfiguration(
                latitude: -23.55, longitude: -46.63, style: .hybrid,
                is3D: true, showTraffic: false, showPOI: true,
                distance: 1300, pitch: 50, heading: 90
            ))
        ]
        for content in contents {
            let workspace = SavedWorkspace(
                palette: palette,
                forceDarkAppearance: true,
                iphoneDarkWallpaper: false,
                content: content
            )
            let data = try JSONEncoder().encode(workspace)
            let root = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
            XCTAssertEqual(root["format"] as? String, "VibeUI.Workspace")
            XCTAssertEqual(root["version"] as? Int, 1)
            let decoded = try JSONDecoder().decode(SavedWorkspace.self, from: data)
            XCTAssertEqual(decoded.format, "VibeUI.Workspace")
            XCTAssertEqual(decoded.version, 1)
            XCTAssertEqual(decoded.palette, palette)
            XCTAssertTrue(decoded.forceDarkAppearance)
            XCTAssertFalse(decoded.iphoneDarkWallpaper)
            switch (content, decoded.content) {
            case let (.animation(id, duration, speed), .animation(decodedID, decodedDuration, decodedSpeed)):
                XCTAssertEqual(decodedID, id)
                XCTAssertEqual(decodedDuration, duration)
                XCTAssertEqual(decodedSpeed, speed)
            case let (.transition(id, duration, reduceMotion), .transition(decodedID, decodedDuration, decodedReduceMotion)):
                XCTAssertEqual(decodedID, id)
                XCTAssertEqual(decodedDuration, duration)
                XCTAssertEqual(decodedReduceMotion, reduceMotion)
            case let (.interaction(id), .interaction(decodedID)):
                XCTAssertEqual(decodedID, id)
            case let (.map(configuration), .map(decodedConfiguration)):
                XCTAssertEqual(decodedConfiguration, configuration)
            default:
                XCTFail("Content kind changed across round trip")
            }
        }
    }

    func testInvalidFilesDoNotReplaceWorkspaceAndSaveFailureIsVisible() throws {
        let directory = try temporaryDirectory()
        let model = StudioViewModel()
        let originalTitle = model.project.title
        let originalTokens = model.project.tokens
        let invalid = directory.appendingPathComponent("invalid.json")
        try Data("invalid".utf8).write(to: invalid)
        XCTAssertThrowsError(try model.loadContent(from: invalid))
        XCTAssertEqual(model.project.title, originalTitle)
        XCTAssertEqual(model.project.tokens, originalTokens)
        XCTAssertFalse(model.saveContent(.palette, to: directory.appendingPathComponent("missing/palette.json")))
        XCTAssertNotNil(model.copiedToastMessage)
    }

    func testSaveAsSuggestsContentForEveryWorkspaceMode() {
        let expected: [StudioMode: SavedContentType] = [
            .palette: .palette, .colorMeter: .palette, .imageExtraction: .palette,
            .fonts: .palette, .appIcons: .palette, .exportCode: .palette,
            .fullScreenAnimations: .animation, .microInteractions: .interaction,
            .transitions: .transition, .mapKit: .map
        ]
        XCTAssertEqual(StudioMode.allCases.count, 10)
        XCTAssertEqual(expected.count, StudioMode.allCases.count)
        for mode in StudioMode.allCases {
            XCTAssertEqual(SavedContentType.suggested(for: mode), expected[mode], mode.rawValue)
        }
        for type in SavedContentType.allCases {
            for language in AppLanguage.allCases {
                XCTAssertFalse(type.localizedName(language).hasPrefix("save.content."))
                XCTAssertFalse(type.localizedName(language).isEmpty)
            }
        }
    }

    func testLocationAuthorizationSuccessAndFailure() {
        let manager = LocationStub()
        let service = MapLocationService(manager: manager)
        service.requestLocation()
        service.requestLocation()
        XCTAssertEqual(manager.authorizationRequests, 1)
        manager.authorizationStatus = .authorizedAlways
        service.locationManagerDidChangeAuthorization(CLLocationManager())
        XCTAssertEqual(manager.locationRequests, 1)
        service.locationManager(CLLocationManager(), didUpdateLocations: [CLLocation(latitude: -23.55, longitude: -46.63)])
        XCTAssertEqual(service.location?.coordinate.latitude, -23.55)
        XCTAssertNil(service.error)
        XCTAssertFalse(service.isRequesting)
        manager.authorizationStatus = .denied
        service.requestLocation()
        XCTAssertEqual(service.error, .denied)
        XCTAssertFalse(service.isRequesting)
    }

    func testLocationFailureAndInvalidFixAreReported() {
        let manager = LocationStub()
        manager.authorizationStatus = .authorizedAlways
        let service = MapLocationService(manager: manager)
        service.requestLocation()
        XCTAssertEqual(manager.locationRequests, 1)
        service.locationManager(
            CLLocationManager(),
            didUpdateLocations: [CLLocation(
                coordinate: CLLocationCoordinate2D(latitude: -23.55, longitude: -46.63),
                altitude: 0,
                horizontalAccuracy: -1,
                verticalAccuracy: -1,
                timestamp: Date()
            )]
        )
        XCTAssertEqual(service.error, .unavailable)
        XCTAssertNil(service.location)
        XCTAssertFalse(service.isRequesting)
        service.requestLocation()
        service.locationManager(CLLocationManager(), didFailWithError: CLError(.denied))
        XCTAssertEqual(service.error, .denied)
        XCTAssertFalse(service.isRequesting)
    }

    private func temporaryDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("VibeUI-Persistence-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: directory) }
        return directory
    }
}

private final class LocationStub: MapLocationManaging {
    weak var delegate: CLLocationManagerDelegate?
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var authorizationRequests = 0
    var locationRequests = 0

    func requestWhenInUseAuthorization() {
        authorizationRequests += 1
    }

    func requestLocation() {
        locationRequests += 1
    }
}
