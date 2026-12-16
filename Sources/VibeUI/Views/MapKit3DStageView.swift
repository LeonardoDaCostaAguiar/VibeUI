import SwiftUI
import MapKit

struct MapKit3DStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var cameraSyncTask: Task<Void, Never>?
    @State private var cachedMapCode = ""
    @StateObject private var locationService = MapLocationService()

    private var currentMapStyle: MapStyle {
        switch viewModel.selectedMapStyle {
        case .standard:
            return viewModel.isMapElevation3DEnabled ? .standard(elevation: .realistic) : .standard(elevation: .flat)
        case .imagery:
            return viewModel.isMapElevation3DEnabled ? .imagery(elevation: .realistic) : .imagery(elevation: .flat)
        case .hybrid:
            return viewModel.isMapElevation3DEnabled ? .hybrid(elevation: .realistic) : .hybrid(elevation: .flat)
        }
    }

    private var mapCodeIdentity: String {
        [
            String(format: "%.6f", locale: Locale(identifier: "en_US_POSIX"), viewModel.mapLatitude),
            String(format: "%.6f", locale: Locale(identifier: "en_US_POSIX"), viewModel.mapLongitude),
            String(format: "%.1f", locale: Locale(identifier: "en_US_POSIX"), viewModel.mapPitch),
            String(format: "%.1f", locale: Locale(identifier: "en_US_POSIX"), viewModel.mapHeading),
            String(format: "%.1f", locale: Locale(identifier: "en_US_POSIX"), viewModel.mapDistance),
            "\(viewModel.isMapElevation3DEnabled)",
            "\(viewModel.showMapUserPin)",
            "\(viewModel.selectedMapStyle.rawValue)"
        ].joined(separator: "|")
    }

    private var clampedCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: min(90, max(-90, viewModel.mapLatitude)),
            longitude: min(180, max(-180, viewModel.mapLongitude))
        )
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(spacing: DesignTokens.Spacing.lg) {
                StagePanel {
                    VStack(spacing: DesignTokens.Spacing.lg) {
                        mapControlsBar

                        mapPreviewCanvas
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 300, idealHeight: 380)
                    }
                }

                mapSwiftCodeCard
            }
            .padding(.bottom, DesignTokens.Spacing.lg)
        }
        .scrollClipDisabled()
        .onAppear {
            syncCameraFromViewModel()
        }
        .onReceive(locationService.$location) { location in
            guard let coordinate = location?.coordinate else { return }
            viewModel.mapLatitude = coordinate.latitude
            viewModel.mapLongitude = coordinate.longitude
            viewModel.showMapUserPin = true
            syncCameraFromViewModel()
        }
        .onChange(of: mapCodeIdentity) { _, _ in
            cameraSyncTask?.cancel()
            cameraSyncTask = Task {
                try? await Task.sleep(for: .milliseconds(120))
                guard !Task.isCancelled else { return }
                syncCameraFromViewModel()
            }
        }
        .task(id: mapCodeIdentity) {
            cachedMapCode = viewModel.currentMapKitSwiftCode()
        }
    }

    private func syncCameraFromViewModel() {
        let camera = MapCamera(
            centerCoordinate: clampedCoordinate,
            distance: viewModel.mapDistance,
            heading: viewModel.mapHeading,
            pitch: CGFloat(viewModel.mapPitch)
        )
        withAnimation(.easeInOut(duration: 0.25)) {
            cameraPosition = .camera(camera)
        }
    }

    private var coordinateErrorKey: String? {
        MapCoordinateValidator.errorKey(latitude: viewModel.mapLatitude, longitude: viewModel.mapLongitude)
    }

    private func resetToDefault() {
        viewModel.resetMapToDefaults()
        syncCameraFromViewModel()
    }

    private var mapPreviewCanvas: some View {
        Map(position: $cameraPosition) {
            if viewModel.showMapUserPin {
                UserAnnotation()
            }
            Marker(
                L10n.string("map.selected_location", language: viewModel.language),
                coordinate: clampedCoordinate
            )
            .tint(theme.accent)
        }
        .mapStyle(currentMapStyle)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                .stroke(theme.border.opacity(0.35), lineWidth: DesignTokens.Neumorphic.borderWidth)
        )
        .shadow(color: theme.neumorphicShadow.opacity(theme.neumorphicShadowOpacity), radius: DesignTokens.Neumorphic.cardShadowRadius, x: DesignTokens.Neumorphic.cardShadowOffset, y: DesignTokens.Neumorphic.cardShadowOffset)
        .shadow(color: theme.neumorphicHighlight.opacity(theme.neumorphicHighlightOpacity), radius: DesignTokens.Neumorphic.cardShadowRadius, x: -DesignTokens.Neumorphic.cardShadowOffset, y: -DesignTokens.Neumorphic.cardShadowOffset)
    }

    private var mapControlsBar: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            HStack(alignment: .top, spacing: DesignTokens.Spacing.md) {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(L10n.string("map.preview.title", language: viewModel.language))
                        .font(.headline)
                        .foregroundStyle(theme.textPrimary)
                    Text(L10n.string("map.preview.subtitle", language: viewModel.language))
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                BadgeChip(title: "MapKit", systemImage: "map.fill", tintText: theme.accentText)
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: DesignTokens.Spacing.md) {
                    mapStyleGroup
                    Spacer()
                    coordinateGroup
                }
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    mapStyleGroup
                    coordinateGroup
                }
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: DesignTokens.Spacing.lg) {
                    mapSlider(label: "\(L10n.string("map.pitch", language: viewModel.language)): \(Int(viewModel.mapPitch))°", value: $viewModel.mapPitch, range: 0...80)
                    mapSlider(label: "\(L10n.string("map.heading", language: viewModel.language)): \(Int(viewModel.mapHeading))°", value: $viewModel.mapHeading, range: 0...360)
                    mapSlider(label: "\(L10n.string("map.distance", language: viewModel.language)): \(Int(viewModel.mapDistance))m", value: $viewModel.mapDistance, range: 150...25000)
                }
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    mapSlider(label: "\(L10n.string("map.pitch", language: viewModel.language)): \(Int(viewModel.mapPitch))°", value: $viewModel.mapPitch, range: 0...80)
                    mapSlider(label: "\(L10n.string("map.heading", language: viewModel.language)): \(Int(viewModel.mapHeading))°", value: $viewModel.mapHeading, range: 0...360)
                    mapSlider(label: "\(L10n.string("map.distance", language: viewModel.language)): \(Int(viewModel.mapDistance))m", value: $viewModel.mapDistance, range: 150...25000)
                }
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: DesignTokens.Spacing.lg) {
                    mapToggleGroup
                    Spacer()
                }
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    mapToggleGroup
                }
            }

            if let coordinateErrorKey {
                Label(
                    L10n.string(coordinateErrorKey, language: viewModel.language),
                    systemImage: "exclamationmark.triangle.fill"
                )
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.errorText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            }

            if let locationError = locationService.error {
                Label(
                    L10n.string(locationError.localizationKey, language: viewModel.language),
                    systemImage: "exclamationmark.triangle.fill"
                )
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.errorText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(DesignTokens.Layout.cardPadding)
        .neumorphicSurface(shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous), fill: theme.card, depth: .card)
    }

    private var mapStyleGroup: some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            Text(L10n.string("map.style.label", language: viewModel.language))
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.textPrimary)

            NeumorphicSegmentedControl(
                selection: $viewModel.selectedMapStyle,
                options: MapStyleOption.allCases.map { styleOption in
                    (value: styleOption, title: styleOption.localizedTitle(language: viewModel.language))
                },
                accessibilityLabel: L10n.string("map.style.label", language: viewModel.language)
            )
            .frame(width: 300)
            .accessibilityIdentifier("map.style-picker")
        }
    }

    private var coordinateGroup: some View {
        HStack(spacing: DesignTokens.Spacing.sm) {
            Text(L10n.string("map.lat", language: viewModel.language))
                .font(.caption2.weight(.semibold))
                .foregroundStyle(theme.textSecondary)
            NeumorphicNumberField(
                label: L10n.string("map.lat", language: viewModel.language),
                placeholder: L10n.string("map.lat_placeholder", language: viewModel.language),
                value: $viewModel.mapLatitude,
                width: 96
            )
            .accessibilityIdentifier("map.latitude-field")

            Text(L10n.string("map.lon", language: viewModel.language))
                .font(.caption2.weight(.semibold))
                .foregroundStyle(theme.textSecondary)
            NeumorphicNumberField(
                label: L10n.string("map.lon", language: viewModel.language),
                placeholder: L10n.string("map.lon_placeholder", language: viewModel.language),
                value: $viewModel.mapLongitude,
                width: 100
            )
            .accessibilityIdentifier("map.longitude-field")

            ChromeActionButton(title: L10n.string("map.go", language: viewModel.language)) {
                syncCameraFromViewModel()
            }

            ChromeActionButton(title: L10n.string("map.reset", language: viewModel.language)) {
                resetToDefault()
            }
        }
    }

    private func mapSlider(label: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(theme.textSecondary)
            NeumorphicSlider(value: value, range: range, accessibilityLabel: label)
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
        .padding(.vertical, DesignTokens.Spacing.sm)
        .neumorphicSurface(
            shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
            fill: theme.well,
            depth: .inset
        )
    }

    @ViewBuilder
    private var mapToggleGroup: some View {
        NeumorphicToggle(
            title: L10n.string("map.elevation_3d", language: viewModel.language),
            isOn: $viewModel.isMapElevation3DEnabled
        )
        .accessibilityIdentifier("map.elevation-toggle")

        NeumorphicToggle(
            title: L10n.string("map.user_pin", language: viewModel.language),
            isOn: $viewModel.showMapUserPin
        )
        .accessibilityIdentifier("map.user-pin-toggle")

        ChromeActionButton(
            title: L10n.string("map.use_location", language: viewModel.language),
            systemImage: "location.fill"
        ) {
            locationService.requestLocation()
        }
        .disabled(locationService.isRequesting)
        .opacity(locationService.isRequesting ? 0.55 : 1)
        .accessibilityIdentifier("map.use-location")

        if locationService.isRequesting {
            HStack(spacing: DesignTokens.Spacing.sm) {
                ProgressView()
                    .controlSize(.small)
                    .tint(theme.accent)
                Text(L10n.string("map.location.requesting", language: viewModel.language))
                    .font(.caption)
                    .foregroundStyle(theme.textSecondary)
            }
        }
    }

    private var mapSwiftCodeCard: some View {
        SwiftUICodeInspectorSection(
            title: L10n.string("map.code_title", language: viewModel.language),
            subtitle: L10n.string("map.code_subtitle", language: viewModel.language),
            code: cachedMapCode,
            copyButtonLabel: L10n.string("map.copy_code", language: viewModel.language),
            toastMessage: L10n.string("map.toast_copied", language: viewModel.language),
            maxCodeHeight: 240,
            toggleAccessibilityIdentifier: "map.code-toggle",
            viewAndCopyAccessibilityIdentifier: "map.view-and-copy-code",
            copyAccessibilityIdentifier: "map.copy-code",
            hideAccessibilityIdentifier: "map.hide-code",
            codeAccessibilityIdentifier: "map.swift-code"
        ) {
            viewModel.copyCurrentMapKitSwiftCode()
        }
    }
}

