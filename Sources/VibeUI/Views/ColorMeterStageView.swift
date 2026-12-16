import SwiftUI
#if os(macOS)
import AppKit
#endif

struct ColorMeterStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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

    private var previewSwatches: [(String, String)] {
        [
            ("color_meter.primary", generatedPalette.colors[.primary]?.light ?? selectedHex),
            ("color_meter.secondary", generatedPalette.colors[.secondary]?.light ?? selectedHex),
            ("color_meter.ocean", generatedPalette.oceanHex),
            ("color_meter.neutral", generatedPalette.colors[.background]?.light ?? selectedHex),
            ("color_meter.highlight", generatedPalette.colors[.accent]?.light ?? selectedHex)
        ]
    }

    private var swatchIconColor: Color {
        measurements.lightness > 55
            ? ColorHexConverter.color(from: "#17202B")
            : ColorHexConverter.color(from: "#F7F9FB")
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                header
                colorPickerCard
                measurementsCard
                generatedPaletteCard
            }
            .frame(maxWidth: 920, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(.bottom, DesignTokens.Spacing.lg)
        }
        .scrollClipDisabled()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
            Text(L10n.string("mode.color_meter", language: viewModel.language))
                .font(.title2.bold())
                .foregroundStyle(theme.textPrimary)
            Text(L10n.string("mode.color_meter.subtitle", language: viewModel.language))
                .font(.caption)
                .foregroundStyle(theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, DesignTokens.Spacing.xs)
    }

    private var colorPickerCard: some View {
        StagePanel {
            HStack(alignment: .center, spacing: DesignTokens.Spacing.lg) {
                ZStack {
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                        .fill(ColorHexConverter.color(from: selectedHex))
                    Image(systemName: "eyedropper")
                        .font(.system(size: 23, weight: .medium))
                        .foregroundStyle(swatchIconColor)
                }
                .frame(width: 76, height: 76)
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                        .stroke(theme.border.opacity(0.35), lineWidth: DesignTokens.Neumorphic.borderWidth)
                )
                .accessibilityLabel(L10n.string("color_meter.selected_color", language: viewModel.language))
                .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.78), value: selectedHex)

                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(L10n.string("color_meter.pick_title", language: viewModel.language))
                        .font(.headline)
                        .foregroundStyle(theme.textPrimary)
                    Text(L10n.string("color_meter.pick_description", language: viewModel.language))
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(selectedHex)
                        .font(CodeFont.make(size: DesignTokens.Typography.codeSize))
                        .foregroundStyle(theme.accentText)
                        .contentTransition(.numericText())
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .trailing, spacing: DesignTokens.Spacing.sm) {
                    ColorPicker(
                        L10n.string("color_meter.choose_color", language: viewModel.language),
                        selection: selectedColor,
                        supportsOpacity: false
                    )
                    .labelsHidden()
                    .help(L10n.string("color_meter.choose_color", language: viewModel.language))
                    .accessibilityLabel(L10n.string("color_meter.choose_color", language: viewModel.language))

                    ChromeActionButton(
                        title: L10n.string("color_meter.sample_screen", language: viewModel.language),
                        systemImage: "eyedropper"
                    ) {
                        sampleFromScreen()
                    }
                }
            }
        }
    }

    private var measurementsCard: some View {
        StagePanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                Label(L10n.string("color_meter.values_title", language: viewModel.language), systemImage: "number")
                    .font(.headline)
                    .foregroundStyle(theme.textPrimary)

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 150, maximum: 220), spacing: DesignTokens.Spacing.sm)],
                    alignment: .leading,
                    spacing: DesignTokens.Spacing.sm
                ) {
                    ForEach(measurementRows.indices, id: \.self) { index in
                        let row = measurementRows[index]
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                            Text(L10n.string(row.0, language: viewModel.language))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(theme.textSecondary)
                            Text(row.1)
                                .font(CodeFont.make(size: DesignTokens.Typography.codeSize))
                                .foregroundStyle(theme.textPrimary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .contentTransition(.numericText())
                                .textSelection(.enabled)
                        }
                        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                        .padding(.horizontal, DesignTokens.Spacing.md)
                        .padding(.vertical, DesignTokens.Spacing.sm)
                        .neumorphicSurface(shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous), fill: theme.well, depth: .inset)
                    }
                }
            }
        }
    }

    private var generatedPaletteCard: some View {
        StagePanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                HStack(alignment: .top, spacing: DesignTokens.Spacing.md) {
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                        Text(L10n.string("color_meter.palette_title", language: viewModel.language))
                            .font(.headline)
                            .foregroundStyle(theme.textPrimary)
                        Text(L10n.string("color_meter.palette_description", language: viewModel.language))
                            .font(.caption)
                            .foregroundStyle(theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    ChromeActionButton(
                        title: L10n.string("color_meter.apply_palette", language: viewModel.language),
                        systemImage: "paintpalette",
                        isProminent: true
                    ) {
                        withAnimation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.82)) {
                            viewModel.applyMeasuredPalette(generatedPalette)
                        }
                        viewModel.showToast(L10n.string("color_meter.palette_applied", language: viewModel.language))
                    }
                }

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 120, maximum: 180), spacing: DesignTokens.Spacing.sm)],
                    alignment: .leading,
                    spacing: DesignTokens.Spacing.sm
                ) {
                    ForEach(previewSwatches.indices, id: \.self) { index in
                        let swatch = previewSwatches[index]
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                            RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous)
                                .fill(ColorHexConverter.color(from: swatch.1))
                                .frame(height: 54)
                                .overlay(
                                    RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous)
                                        .stroke(theme.border.opacity(0.35), lineWidth: DesignTokens.Neumorphic.borderWidth)
                                )
                            Text(L10n.string(swatch.0, language: viewModel.language))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(theme.textPrimary)
                                .lineLimit(1)
                            Text(swatch.1)
                                .font(CodeFont.make(size: DesignTokens.Typography.badgeSize))
                                .foregroundStyle(theme.textSecondary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.82), value: selectedHex)
            }
        }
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
        withAnimation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.82)) {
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
