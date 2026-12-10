import CoreLocation
import Foundation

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
