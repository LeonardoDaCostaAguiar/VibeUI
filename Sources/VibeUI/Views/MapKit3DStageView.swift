import SwiftUI
import MapKit

struct MapKit3DStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @State private var cameraPosition: MapCameraPosition = .automatic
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
            String(format: "%.6f", viewModel.mapLatitude),
            String(format: "%.6f", viewModel.mapLongitude),
            String(format: "%.1f", viewModel.mapPitch),
            String(format: "%.1f", viewModel.mapHeading),
            String(format: "%.1f", viewModel.mapDistance),
            "\(viewModel.isMapElevation3DEnabled)",
            "\(viewModel.showMapUserPin)",
            "\(viewModel.selectedMapStyle.rawValue)",
            viewModel.language.rawValue
        ].joined(separator: "|")
    }

    var body: some View {
        VStack(spacing: 14) {
            mapControlsBar

            mapPreviewCanvas
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .frame(minHeight: 280)

            mapSwiftCodeCard
                .frame(height: 195)
        }
        .padding(18)
        .neumorphicSurface(cornerRadius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.primary.opacity(0.14), lineWidth: 1)
        )
        .onAppear {
            syncCameraFromViewModel()
        }
        .onChange(of: mapCodeIdentity) { _, _ in
            syncCameraFromViewModel()
        }
        .onReceive(locationService.$location) { location in
            guard let coordinate = location?.coordinate else { return }
            viewModel.mapLatitude = coordinate.latitude
            viewModel.mapLongitude = coordinate.longitude
            viewModel.showMapUserPin = true
            syncCameraFromViewModel()
        }
    }

    private func syncCameraFromViewModel() {
        let camera = MapCamera(
            centerCoordinate: CLLocationCoordinate2D(
                latitude: viewModel.mapLatitude,
                longitude: viewModel.mapLongitude
            ),
            distance: viewModel.mapDistance,
            heading: viewModel.mapHeading,
            pitch: viewModel.mapPitch
        )
        withAnimation(.easeInOut(duration: 0.25)) {
            cameraPosition = .camera(camera)
        }
    }

    private var mapPreviewCanvas: some View {
        Map(position: $cameraPosition) {
            if viewModel.showMapUserPin {
                UserAnnotation()
            }
            Annotation(
                L10n.string("map.custom_pin", language: viewModel.language),
                coordinate: CLLocationCoordinate2D(
                    latitude: viewModel.mapLatitude,
                    longitude: viewModel.mapLongitude
                )
            ) {
                ZStack {
                    Circle()
                        .fill(WorkspaceColors.accent.opacity(0.25))
                        .frame(width: 28, height: 28)
                    Circle()
                        .fill(WorkspaceColors.accent)
                        .frame(width: 12, height: 12)
                        .overlay(Circle().stroke(.white, lineWidth: 2))
                }
            }
        }
        .mapStyle(currentMapStyle)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.primary.opacity(0.12), lineWidth: 1)
        )
        .padding(4)
        .neumorphicSurface(cornerRadius: 18)
    }

    private var mapControlsBar: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Text(L10n.string("map.style.label", language: viewModel.language))
                    .font(.caption.weight(.semibold))

                MapStyleSelector(
                    selection: $viewModel.selectedMapStyle,
                    language: viewModel.language
                )
                .frame(maxWidth: 280)

                Spacer()

                HStack(spacing: 6) {
                    Text(L10n.string("map.lat", language: viewModel.language))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                    TextField(
                        L10n.string("map.lat.placeholder", language: viewModel.language),
                        value: $viewModel.mapLatitude,
                        format: .number.precision(.fractionLength(4))
                    )
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, weight: .semibold, design: .default))
                    .padding(.horizontal, 9)
                    .frame(width: 104, height: 34)
                    .background(Color.primary.opacity(0.10), in: RoundedRectangle(cornerRadius: 7))
                    .neumorphicSurface(cornerRadius: 7, inset: true)

                    Text(L10n.string("map.lon", language: viewModel.language))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                    TextField(
                        L10n.string("map.lon.placeholder", language: viewModel.language),
                        value: $viewModel.mapLongitude,
                        format: .number.precision(.fractionLength(4))
                    )
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, weight: .semibold, design: .default))
                    .padding(.horizontal, 9)
                    .frame(width: 112, height: 34)
                    .background(Color.primary.opacity(0.10), in: RoundedRectangle(cornerRadius: 7))
                    .neumorphicSurface(cornerRadius: 7, inset: true)

                    Button(L10n.string("map.go", language: viewModel.language)) {
                        syncCameraFromViewModel()
                    }
                    .buttonStyle(WorkspaceNeumorphicButtonStyle())
                    .accessibilityIdentifier("map.go")
                }
            }

            HStack(spacing: 16) {
                MapNeumorphicSlider(
                    title: L10n.string("map.pitch", language: viewModel.language),
                    value: $viewModel.mapPitch,
                    range: 0...80,
                    displayValue: "\(Int(viewModel.mapPitch))°",
                    accessibilityID: "map.pitch"
                )

                MapNeumorphicSlider(
                    title: L10n.string("map.heading", language: viewModel.language),
                    value: $viewModel.mapHeading,
                    range: 0...360,
                    displayValue: "\(Int(viewModel.mapHeading))°",
                    accessibilityID: "map.heading"
                )

                MapNeumorphicSlider(
                    title: L10n.string("map.distance", language: viewModel.language),
                    value: $viewModel.mapDistance,
                    range: 150...25000,
                    displayValue: "\(Int(viewModel.mapDistance))m",
                    accessibilityID: "map.distance"
                )
            }

            HStack(spacing: 16) {
                Toggle(L10n.string("map.elevation_3d", language: viewModel.language), isOn: $viewModel.isMapElevation3DEnabled)
                    .toggleStyle(MapNeumorphicToggleStyle(language: viewModel.language))
                    .accessibilityIdentifier("map.elevation-3d")

                Toggle(L10n.string("map.user_pin", language: viewModel.language), isOn: $viewModel.showMapUserPin)
                    .toggleStyle(MapNeumorphicToggleStyle(language: viewModel.language))
                    .accessibilityIdentifier("map.user-pin")

                Button {
                    locationService.requestLocation()
                } label: {
                    Label(L10n.string("map.use_location", language: viewModel.language), systemImage: "location.fill")
                }
                .buttonStyle(WorkspaceNeumorphicButtonStyle())
                .disabled(locationService.isRequesting)
                .accessibilityIdentifier("map.use-location")

                if locationService.isRequesting {
                    ProgressView().controlSize(.small)
                }
                Spacer()
            }
            if let error = locationService.error {
                Text(L10n.string(error.localizationKey, language: viewModel.language))
                    .font(.caption)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(14)
        .neumorphicSurface(cornerRadius: 14)
    }

    private var mapSwiftCodeCard: some View {
        let currentCode = viewModel.currentMapKitSwiftCode

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.string("map.code_title", language: viewModel.language))
                        .font(.subheadline.weight(.bold))
                    Text(L10n.string("map.code_subtitle", language: viewModel.language))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    viewModel.copyCurrentMapKitSwiftCode()
                } label: {
                    Label(L10n.string("map.copy_code", language: viewModel.language), systemImage: "doc.on.doc")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(WorkspaceNeumorphicButtonStyle(
                    background: WorkspaceColors.accent,
                    foreground: WorkspaceColors.accentForeground
                ))
                .accessibilityIdentifier("map.copy-code")
            }

            ScrollView([.vertical, .horizontal]) {
                Text(currentCode)
                    .font(CodeFont.make(size: NSFont.preferredFont(forTextStyle: .caption1).pointSize))
                    .contentTransition(.opacity)
                    .animation(.easeInOut(duration: 0.2), value: currentCode)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
                    .padding(12)
            }
            .frame(maxHeight: .infinity)
            .background(Color.black.opacity(0.85), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .foregroundStyle(.white)
            .codeUpdateAnimation(for: currentCode)
            .accessibilityIdentifier("map.swift-code")
        }
        .padding(14)
        .neumorphicSurface(cornerRadius: 14)
    }
}

private struct MapStyleSelector: View {
    @Binding var selection: MapStyleOption
    let language: AppLanguage

    var body: some View {
        HStack(spacing: 5) {
            ForEach(MapStyleOption.allCases) { option in
                let isSelected = selection == option
                Button {
                    selection = option
                } label: {
                    Text(option.localizedTitle(language: language))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(isSelected ? WorkspaceColors.accentForeground : .primary)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 7)
                        .background {
                            if isSelected {
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(WorkspaceColors.accent)
                                    .shadow(color: WorkspaceColors.shadow.opacity(0.55), radius: 3, x: 2, y: 2)
                                    .shadow(color: WorkspaceColors.highlight.opacity(0.45), radius: 3, x: -2, y: -2)
                            }
                        }
                        .contentShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("map.style.\(option.rawValue)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(4)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(WorkspaceColors.background)
                .shadow(color: WorkspaceColors.shadow.opacity(0.55), radius: 4, x: 3, y: 3)
                .shadow(color: WorkspaceColors.highlight.opacity(0.45), radius: 4, x: -3, y: -3)
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(WorkspaceColors.line.opacity(0.6), lineWidth: 1)
                }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(L10n.string("map.style.label", language: language))
    }
}

private struct MapNeumorphicToggleStyle: ToggleStyle {
    let language: AppLanguage

    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 10) {
                configuration.label
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.primary)
                Spacer(minLength: 4)
                ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                    Capsule()
                        .fill(configuration.isOn ? WorkspaceColors.accent : WorkspaceColors.background)
                        .frame(width: 42, height: 24)
                        .overlay {
                            Capsule().stroke(WorkspaceColors.line.opacity(0.45), lineWidth: 1)
                        }
                        .shadow(color: WorkspaceColors.shadow.opacity(0.65), radius: 4, x: 3, y: 3)
                        .shadow(color: WorkspaceColors.highlight.opacity(0.5), radius: 4, x: -3, y: -3)
                    Circle()
                        .fill(WorkspaceColors.panelRaised)
                        .frame(width: 20, height: 20)
                        .overlay {
                            Circle().stroke(WorkspaceColors.highlight.opacity(0.55), lineWidth: 1)
                        }
                        .shadow(color: WorkspaceColors.shadow.opacity(0.65), radius: 3, x: 2, y: 2)
                        .shadow(color: WorkspaceColors.highlight.opacity(0.65), radius: 3, x: -2, y: -2)
                        .padding(2)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(WorkspaceColors.panelRaised)
                    .shadow(color: WorkspaceColors.shadow.opacity(0.55), radius: 5, x: 4, y: 4)
                    .shadow(color: WorkspaceColors.highlight.opacity(0.5), radius: 5, x: -4, y: -4)
            }
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isToggle)
        .accessibilityValue(Text(L10n.string(configuration.isOn ? "map.toggle.on" : "map.toggle.off", language: language)))
    }
}

private struct MapNeumorphicSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let displayValue: String
    let accessibilityID: String

    private let thumbSize: CGFloat = 22

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title)
                    .font(.caption2.weight(.semibold))
                Spacer()
                Text(displayValue)
                    .font(.caption2.weight(.semibold).monospacedDigit())
            }
            GeometryReader { geometry in
                let fraction = normalizedValue
                let travel = max(geometry.size.width - thumbSize, 0)
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(WorkspaceColors.background)
                        .overlay {
                            Capsule()
                                .stroke(WorkspaceColors.line.opacity(0.45), lineWidth: 1)
                        }
                        .shadow(color: WorkspaceColors.shadow.opacity(0.6), radius: 3, x: 2, y: 2)
                        .shadow(color: WorkspaceColors.highlight.opacity(0.45), radius: 3, x: -2, y: -2)
                        .frame(height: 8)
                    Capsule()
                        .fill(WorkspaceColors.accent)
                        .frame(width: max(thumbSize / 2 + travel * fraction, thumbSize / 2), height: 4)
                    Circle()
                        .fill(WorkspaceColors.panelRaised)
                        .frame(width: thumbSize, height: thumbSize)
                        .overlay {
                            Circle().stroke(WorkspaceColors.highlight.opacity(0.6), lineWidth: 1)
                        }
                        .shadow(color: WorkspaceColors.shadow.opacity(0.75), radius: 4, x: 3, y: 3)
                        .shadow(color: WorkspaceColors.highlight.opacity(0.7), radius: 4, x: -3, y: -3)
                        .offset(x: travel * fraction)
                }
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            let position = min(max(gesture.location.x - thumbSize / 2, 0), travel)
                            value = range.lowerBound + (range.upperBound - range.lowerBound) * Double(position / max(travel, 1))
                        }
                )
            }
            .frame(height: 30)
            .accessibilityElement()
            .accessibilityLabel(Text(title))
            .accessibilityValue(Text(displayValue))
            .accessibilityAdjustableAction { direction in
                let step = (range.upperBound - range.lowerBound) / 100
                switch direction {
                case .increment:
                    value = min(value + step, range.upperBound)
                case .decrement:
                    value = max(value - step, range.lowerBound)
                @unknown default:
                    break
                }
            }
            .accessibilityIdentifier(accessibilityID)
        }
    }

    private var normalizedValue: CGFloat {
        let boundedValue = min(max(value, range.lowerBound), range.upperBound)
        return CGFloat((boundedValue - range.lowerBound) / (range.upperBound - range.lowerBound))
    }
}

