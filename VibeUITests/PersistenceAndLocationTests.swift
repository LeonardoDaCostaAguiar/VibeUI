import XCTest
import CoreLocation
@testable import VibeUI

@MainActor
final class PersistenceAndLocationTests: XCTestCase {
    func testAllContentTypesSaveAndReopen() throws {
        let directory = try temporaryDirectory()
        let source = StudioViewModel(autosaveURL: directory.appendingPathComponent("source.json"))
        source.project.title = "Test palette"
        source.selectedAnimation = FullScreenAnimationPreset.allPresets[1]
        source.selectedInteraction = MicroInteractionPreset.allPresets[1]
        source.selectedTransition = TransitionPreset.all[1]
        source.mapLatitude = -23.55
        source.mapLongitude = -46.63
        for type in SavedContentType.allCases {
            let url = directory.appendingPathComponent("\(type.rawValue).json")
            XCTAssertTrue(source.saveContent(type, to: url))
            let opened = StudioViewModel(autosaveURL: directory.appendingPathComponent("opened.json"))
            try opened.loadContent(from: url)
            XCTAssertEqual(opened.project, source.project)
            switch type {
            case .palette:
                XCTAssertEqual(try JSONDecoder().decode(PaletteProject.self, from: Data(contentsOf: url)), source.project)
                XCTAssertEqual(opened.selectedMode, .palette)
            case .animation:
                XCTAssertEqual(opened.selectedAnimation.id, source.selectedAnimation.id)
            case .interaction:
                XCTAssertEqual(opened.selectedInteraction.id, source.selectedInteraction.id)
            case .transition:
                XCTAssertEqual(opened.selectedTransition.id, source.selectedTransition.id)
            case .map:
                XCTAssertEqual(opened.mapLatitude, source.mapLatitude)
                XCTAssertEqual(opened.mapLongitude, source.mapLongitude)
            }
        }
    }

    func testInvalidFilesDoNotReplaceWorkspaceAndSaveFailureIsVisible() throws {
        let directory = try temporaryDirectory()
        let model = StudioViewModel(autosaveURL: directory.appendingPathComponent("autosave.json"))
        let original = model.project
        let invalid = directory.appendingPathComponent("invalid.json")
        try Data("invalid".utf8).write(to: invalid)
        XCTAssertThrowsError(try model.loadContent(from: invalid))
        XCTAssertEqual(model.project, original)
        XCTAssertFalse(model.saveContent(.palette, to: directory.appendingPathComponent("missing/palette.json")))
        XCTAssertNotNil(model.copiedToastMessage)
    }

    func testSaveAsSuggestsContentForEveryWorkspaceMode() {
        let expected: [StudioMode: SavedContentType] = [
            .palette: .palette, .colorMeter: .palette, .imageExtraction: .palette,
            .fonts: .palette, .appIcons: .palette, .fullScreenAnimations: .animation,
            .microInteractions: .interaction, .transitions: .transition, .mapKit: .map
        ]
        XCTAssertEqual(expected.count, StudioMode.allCases.count)
        for mode in StudioMode.allCases {
            XCTAssertEqual(SavedContentType.suggested(for: mode), expected[mode])
        }
        for type in SavedContentType.allCases {
            for language in AppLanguage.allCases {
                XCTAssertFalse(type.localizedName(language).hasPrefix("save.content."))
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
        manager.authorizationStatus = .denied
        service.requestLocation()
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
