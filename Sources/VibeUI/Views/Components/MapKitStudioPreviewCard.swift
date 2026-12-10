import SwiftUI
import MapKit

struct MapKitStudioPreviewCard: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    static let defaultLatitude: Double = -22.9099
    static let defaultLongitude: Double = -47.0626

    @State private var latitudeText: String
    @State private var longitudeText: String
    @State private var coordinateError: String?

    @State private var cameraPosition: MapCameraPosition
    @State private var currentCoordinate: CLLocationCoordinate2D

    init(
        initialLatitude: Double = MapKitStudioPreviewCard.defaultLatitude,
        initialLongitude: Double = MapKitStudioPreviewCard.defaultLongitude
    ) {
        let initialCoord = CLLocationCoordinate2D(latitude: initialLatitude, longitude: initialLongitude)
        _currentCoordinate = State(initialValue: initialCoord)
        _latitudeText = State(initialValue: String(format: "%.6f", initialLatitude))
        _longitudeText = State(initialValue: String(format: "%.6f", initialLongitude))
        _cameraPosition = State(
            initialValue: .camera(
                MapCamera(
                    centerCoordinate: initialCoord,
                    distance: 1200,
                    heading: 35,
                    pitch: 60
                )
            )
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("3D Map Kit")
                .font(.title3.bold())

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.string("map.lat", language: viewModel.language))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("-22.909900", text: $latitudeText)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { applyCoordinates() }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.string("map.lon", language: viewModel.language))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("-47.062600", text: $longitudeText)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { applyCoordinates() }
                }

                VStack(spacing: 6) {
                    Button(L10n.string("map.go", language: viewModel.language)) {
                        applyCoordinates()
                    }
                    .buttonStyle(.borderedProminent)

                    Button(L10n.string("map.reset", language: viewModel.language)) {
                        resetToDefault()
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.top, 14)
            }

            if let coordinateError {
                Text(coordinateError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            Map(position: $cameraPosition) {
                Marker(L10n.string("map.selected_location", language: viewModel.language), coordinate: currentCoordinate)
            }
            .mapStyle(.standard(elevation: .realistic))
            .frame(minHeight: 320)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding(16)
    }

    private func applyCoordinates() {
        let normalizedLat = latitudeText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedLon = longitudeText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)

        guard let lat = Double(normalizedLat), (-90.0...90.0).contains(lat) else {
            coordinateError = L10n.string("map.invalid_latitude", language: viewModel.language)
            return
        }

        guard let lon = Double(normalizedLon), (-180.0...180.0).contains(lon) else {
            coordinateError = L10n.string("map.invalid_longitude", language: viewModel.language)
            return
        }

        coordinateError = nil
        let coord = CLLocationCoordinate2D(latitude: lat, longitude: lon)
        currentCoordinate = coord

        withAnimation(.easeInOut(duration: 0.6)) {
            cameraPosition = .camera(
                MapCamera(
                    centerCoordinate: coord,
                    distance: 1200,
                    heading: 35,
                    pitch: 60
                )
            )
        }
    }

    private func resetToDefault() {
        latitudeText = String(format: "%.6f", Self.defaultLatitude)
        longitudeText = String(format: "%.6f", Self.defaultLongitude)
        applyCoordinates()
    }
}

