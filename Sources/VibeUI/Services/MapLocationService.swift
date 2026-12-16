import Combine
import CoreLocation
import Foundation

enum MapDefaults {
    static let latitude: Double = -22.9099
    static let longitude: Double = -47.0626
    static let pitch: Double = 60
    static let heading: Double = 35
    static let distance: Double = 1200
}

enum MapCoordinateValidator {
    static func errorKey(latitude: Double, longitude: Double) -> String? {
        if !(-90.0...90.0).contains(latitude) {
            return "map.invalid_latitude"
        }
        if !(-180.0...180.0).contains(longitude) {
            return "map.invalid_longitude"
        }
        return nil
    }
}

protocol MapLocationManaging: AnyObject {
    var delegate: CLLocationManagerDelegate? { get set }
    var authorizationStatus: CLAuthorizationStatus { get }
    func requestWhenInUseAuthorization()
    func requestLocation()
}

extension CLLocationManager: MapLocationManaging {}

@MainActor
final class MapLocationService: NSObject, ObservableObject, @preconcurrency CLLocationManagerDelegate {
    enum Failure: Equatable {
        case denied
        case unavailable

        var localizationKey: String {
            switch self {
            case .denied: return "map.location.permission_error"
            case .unavailable: return "map.location.error"
            }
        }
    }

    @Published private(set) var location: CLLocation?
    @Published private(set) var error: Failure?
    @Published private(set) var isRequesting = false

    private let manager: MapLocationManaging

    init(manager: MapLocationManaging = CLLocationManager()) {
        self.manager = manager
        super.init()
        manager.delegate = self
    }

    func requestLocation() {
        guard !isRequesting else { return }
        error = nil
        isRequesting = true
        continueRequest(for: manager.authorizationStatus)
    }

    private func continueRequest(for status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            isRequesting = false
            error = .denied
        @unknown default:
            isRequesting = false
            error = .unavailable
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard isRequesting, self.manager.authorizationStatus != .notDetermined else { return }
        continueRequest(for: self.manager.authorizationStatus)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isRequesting else { return }
        isRequesting = false
        guard let latest = locations.last, CLLocationCoordinate2DIsValid(latest.coordinate), latest.horizontalAccuracy >= 0 else {
            error = .unavailable
            return
        }
        location = latest
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard isRequesting else { return }
        isRequesting = false
        self.error = (error as? CLError)?.code == .denied ? .denied : .unavailable
    }
}
