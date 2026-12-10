import SwiftUI
#if os(macOS)
import AppKit
#endif

struct ColorMeterStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @State private var selectedHex = "#76C8C8"
    @State private var generatedPalette = MeasuredColorPaletteGenerator.makePreset(from: "#76C8C8")

    private var measurements: ColorMeasurements {
        ColorMeasurements(hex: selectedHex)
    }

    private var selectedColor: Binding<Color> {
        Binding(
            get: { ColorHexConverter.color(from: selectedHex) },
            set: { updateColor($0) }
        )
    }

    private var measurementRows: [(String, String)] {
        [
            ("color_meter.hex", measurements.hex),
            ("color_meter.rgb", String(format: "%d, %d, %d", measurements.red, measurements.green, measurements.blue)),
            ("color_meter.cmyk", String(format: "%.0f%%, %.0f%%, %.0f%%, %.0f%%", measurements.cyan, measurements.magenta, measurements.yellow, measurements.key)),
            ("color_meter.hsl", String(format: "%.0f° · %.0f%% · %.0f%%", measurements.hue, measurements.hslSaturation, measurements.lightness)),
            ("color_meter.hsv", String(format: "%.0f° · %.0f%% · %.0f%%", measurements.hue, measurements.hsvSaturation, measurements.value))
        ]
    }

    private var previewRoles: [(ColorToken.TokenRole, String)] {
        [
            (.primary, "color_meter.primary"),
            (.secondary, "color_meter.secondary"),
            (.accent2, "color_meter.ocean"),
            (.background, "color_meter.neutral"),
            (.accent, "color_meter.highlight")
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(L10n.string("mode.color_meter", language: viewModel.language))
                        .font(.system(size: 24, weight: .bold))
                    Text(L10n.string("mode.color_meter.subtitle", language: viewModel.language))
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }

                colorPickerCard
                measurementsCard
                generatedPaletteCard
            }
            .padding(22)
            .frame(maxWidth: 920, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(WorkspaceColors.background)
    }

    private var colorPickerCard: some View {
        HStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 14)
                .fill(ColorHexConverter.color(from: selectedHex))
                .frame(width: 76, height: 76)
                .overlay {
                    Image(systemName: "eyedropper")
                        .font(.system(size: 23, weight: .medium))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.35), radius: 4)
                }
                .accessibilityLabel(L10n.string("color_meter.selected_color", language: viewModel.language))
                .animation(.spring(response: 0.35, dampingFraction: 0.78), value: selectedHex)

            VStack(alignment: .leading, spacing: 5) {
                Text(L10n.string("color_meter.pick_title", language: viewModel.language))
                    .font(.system(size: 14, weight: .semibold))
                Text(L10n.string("color_meter.pick_description", language: viewModel.language))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(selectedHex)
                    .font(.system(size: 12, weight: .semibold, design: .default))
                    .contentTransition(.numericText())
                    .foregroundStyle(WorkspaceColors.accent)
            }

            Spacer(minLength: 10)

            VStack(alignment: .trailing, spacing: 8) {
                ColorPicker(L10n.string("color_meter.choose_color", language: viewModel.language), selection: selectedColor, supportsOpacity: false)
                    .labelsHidden()
                    .help(L10n.string("color_meter.choose_color", language: viewModel.language))
                Button(action: sampleFromScreen) {
                    Label(L10n.string("color_meter.sample_screen", language: viewModel.language), systemImage: "eyedropper")
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(17)
        .background(WorkspaceColors.panel, in: RoundedRectangle(cornerRadius: 14))
        .neumorphicSurface(cornerRadius: 14)
    }

    private var measurementsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(L10n.string("color_meter.values_title", language: viewModel.language), systemImage: "number")
                .font(.system(size: 14, weight: .semibold))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 9) {
                ForEach(measurementRows.indices, id: \.self) { index in
                    let row = measurementRows[index]
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L10n.string(row.0, language: viewModel.language))
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                        Text(row.1)
                            .font(.system(size: 12, weight: .semibold, design: .default))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .contentTransition(.numericText())
                    }
                    .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                    .padding(.horizontal, 12)
                    .background(WorkspaceColors.panelRaised, in: RoundedRectangle(cornerRadius: 9))
                    .neumorphicSurface(cornerRadius: 9, inset: true)
                    .animation(.easeInOut(duration: 0.22), value: selectedHex)
                }
            }
        }
        .padding(17)
        .background(WorkspaceColors.panel, in: RoundedRectangle(cornerRadius: 14))
        .neumorphicSurface(cornerRadius: 14)
    }

    private var generatedPaletteCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.string("color_meter.palette_title", language: viewModel.language))
                        .font(.system(size: 14, weight: .semibold))
                    Text(L10n.string("color_meter.palette_description", language: viewModel.language))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                        viewModel.applyPresetPalette(generatedPalette)
                    }
                    viewModel.showToast(L10n.string("color_meter.palette_applied", language: viewModel.language))
                } label: {
                    Label(L10n.string("color_meter.apply_palette", language: viewModel.language), systemImage: "paintpalette")
                }
                .buttonStyle(.borderedProminent)
            }

            HStack(spacing: 9) {
                ForEach(previewRoles.indices, id: \.self) { index in
                    let (role, labelKey) = previewRoles[index]
                    let hex = generatedPalette.colors[role]?.light ?? selectedHex
                    VStack(alignment: .leading, spacing: 6) {
                        RoundedRectangle(cornerRadius: 9)
                            .fill(ColorHexConverter.color(from: hex))
                            .frame(height: 54)
                            .overlay(RoundedRectangle(cornerRadius: 9).stroke(.white.opacity(0.12)))
                        Text(L10n.string(labelKey, language: viewModel.language))
                            .font(.system(size: 9, weight: .medium))
                            .lineLimit(1)
                        Text(hex)
                            .font(.system(size: 8, design: .default))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .animation(.spring(response: 0.38, dampingFraction: 0.82), value: selectedHex)
        }
        .padding(17)
        .background(WorkspaceColors.panel, in: RoundedRectangle(cornerRadius: 14))
        .neumorphicSurface(cornerRadius: 14)
    }

    private func updateColor(_ color: Color) {
        #if os(macOS)
        guard let srgb = NSColor(color).usingColorSpace(.sRGB) else {
            viewModel.showToast(L10n.string("color_meter.convert_failed", language: viewModel.language))
            return
        }
        updateColor(hex: ColorHexConverter.hex(
            r: Double(srgb.redComponent),
            g: Double(srgb.greenComponent),
            b: Double(srgb.blueComponent)
        ))
        #endif
    }

    private func updateColor(hex: String) {
        let normalizedHex = ColorHexConverter.normalize(hex)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            selectedHex = normalizedHex
            generatedPalette = MeasuredColorPaletteGenerator.makePreset(from: normalizedHex)
        }
    }

    private func sampleFromScreen() {
        #if os(macOS)
        NSColorSampler().show { color in
            guard let color else { return }
            guard let srgb = color.usingColorSpace(.sRGB) else {
                Task { @MainActor in
                    viewModel.showToast(L10n.string("color_meter.convert_failed", language: viewModel.language))
                }
                return
            }
            let hex = ColorHexConverter.hex(
                r: Double(srgb.redComponent),
                g: Double(srgb.greenComponent),
                b: Double(srgb.blueComponent)
            )
            Task { @MainActor in
                updateColor(hex: hex)
            }
        }
        #endif
    }
}
