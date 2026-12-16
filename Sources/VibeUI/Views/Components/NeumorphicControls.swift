import SwiftUI
#if os(macOS)
import AppKit
#endif

extension View {
    func pointingHandCursorOnHover(perform action: ((Bool) -> Void)? = nil) -> some View {
        #if os(macOS)
        return onHover { hovering in
            if hovering {
                NSCursor.pointingHand.push()
            } else {
                NSCursor.pop()
            }
            action?(hovering)
        }
        #else
        return onHover { hovering in
            action?(hovering)
        }
        #endif
    }
}

struct NeumorphicSlider: View {
    @Environment(\.windowChromeTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step: Double? = nil
    let accessibilityLabel: String
    var accessibilityValueText: String? = nil

    @State private var isHovered = false
    @State private var isDragging = false
    @FocusState private var isFocused: Bool

    private let thumbDiameter: CGFloat = 22
    private let trackHeight: CGFloat = 10
    private let hitHeight: CGFloat = DesignTokens.HitTarget.minimum

    private var fraction: Double {
        NeumorphicSliderMath.fraction(value: value, range: range)
    }

    var body: some View {
        GeometryReader { geometry in
            let width = max(thumbDiameter, geometry.size.width)
            let thumbCenterX = thumbDiameter / 2 + CGFloat(fraction) * (width - thumbDiameter)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(theme.well)
                    .frame(height: trackHeight)
                    .neumorphicSurface(shape: Capsule(), fill: theme.well, depth: .inset)

                Capsule()
                    .fill(theme.accent)
                    .frame(width: max(trackHeight, thumbCenterX), height: trackHeight)

                Circle()
                    .fill(theme.elevated)
                    .frame(width: thumbDiameter, height: thumbDiameter)
                    .neumorphicSurface(shape: Circle(), fill: theme.elevated, depth: .control, borderColor: theme.border)
                    .overlay {
                        Circle()
                            .fill(theme.accent)
                            .frame(width: 7, height: 7)
                    }
                    .scaleEffect(reduceMotion ? 1 : ((isHovered || isDragging) ? 1.1 : 1))
                    .offset(x: thumbCenterX - thumbDiameter / 2)
            }
            .frame(width: width, height: hitHeight)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        isDragging = true
                        let usable = max(1, width - thumbDiameter)
                        let dragFraction = Double((drag.location.x - thumbDiameter / 2) / usable)
                        value = NeumorphicSliderMath.value(fraction: dragFraction, range: range, step: step)
                    }
                    .onEnded { _ in
                        isDragging = false
                    }
            )
        }
        .frame(height: hitHeight)
        .opacity(isEnabled ? 1 : 0.5)
        .onHover { hovering in
            isHovered = hovering
        }
        .focusable(isEnabled)
        .focused($isFocused)
        .overlay {
            Capsule()
                .stroke(theme.accent, lineWidth: DesignTokens.Neumorphic.selectedBorderWidth)
                .opacity(isFocused ? 1 : 0)
                .padding(-3)
        }
        .onKeyPress(.leftArrow) { adjust(direction: -1) }
        .onKeyPress(.downArrow) { adjust(direction: -1) }
        .onKeyPress(.rightArrow) { adjust(direction: 1) }
        .onKeyPress(.upArrow) { adjust(direction: 1) }
        .animation(reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.78), value: isHovered)
        .accessibilityElement()
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(accessibilityValueText ?? "\(Int((fraction * 100).rounded()))%")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                _ = adjust(direction: 1)
            case .decrement:
                _ = adjust(direction: -1)
            @unknown default:
                break
            }
        }
    }

    private func adjust(direction: Double) -> KeyPress.Result {
        guard isEnabled else { return .ignored }
        value = NeumorphicSliderMath.adjusted(value: value, range: range, step: step, direction: direction)
        return .handled
    }
}

struct NeumorphicToggle: View {
    @Environment(\.windowChromeTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    let title: String
    @Binding var isOn: Bool

    @State private var isHovered = false

    var body: some View {
        Button {
            withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.78)) {
                isOn.toggle()
            }
        } label: {
            HStack(spacing: DesignTokens.Spacing.sm) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)

                ZStack {
                    Capsule()
                        .fill(isOn ? theme.accent : theme.well)
                        .neumorphicSurface(
                            shape: Capsule(),
                            fill: isOn ? theme.accent : theme.well,
                            depth: .inset,
                            borderColor: isOn ? theme.accent : theme.border
                        )

                    Circle()
                        .fill(theme.elevated)
                        .frame(width: 22, height: 22)
                        .neumorphicSurface(shape: Circle(), fill: theme.elevated, depth: .control, borderColor: theme.border)
                        .scaleEffect(reduceMotion ? 1 : (isHovered ? 1.07 : 1))
                        .offset(x: isOn ? 10 : -10)
                }
                .frame(width: 46, height: DesignTokens.HitTarget.minimum)
                .contentShape(Capsule())
            }
            .frame(minHeight: DesignTokens.HitTarget.minimum)
            .contentShape(Rectangle())
        }
        .buttonStyle(MotionPressButtonStyle())
        .opacity(isEnabled ? 1 : 0.5)
        .onHover { hovering in
            isHovered = hovering
        }
        .accessibilityLabel(title)
        .accessibilityValue(isOn ? "1" : "0")
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

struct NeumorphicSegmentedControl<Value: Hashable>: View {
    @Environment(\.windowChromeTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var selection: Value
    let options: [(value: Value, title: String)]
    let accessibilityLabel: String

    @State private var hoveredValue: Value?

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.xs) {
            ForEach(options, id: \.value) { option in
                segment(option)
            }
        }
        .padding(DesignTokens.Spacing.xs)
        .neumorphicSurface(shape: Capsule(), fill: theme.well, depth: .inset)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
    }

    private func segment(_ option: (value: Value, title: String)) -> some View {
        let isSelected = selection == option.value
        let isHovered = hoveredValue == option.value

        return Button {
            withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.82)) {
                selection = option.value
            }
        } label: {
            Text(option.title)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, DesignTokens.Spacing.md)
                .frame(maxWidth: .infinity, minHeight: DesignTokens.HitTarget.minimum)
                .foregroundStyle(isSelected ? theme.onAccent : theme.textPrimary)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(theme.accent)
                            .neumorphicSurface(shape: Capsule(), fill: theme.accent, depth: .inset, borderColor: theme.accent, shadowTint: theme.accent)
                    } else if isHovered {
                        Capsule()
                            .fill(theme.elevated)
                            .neumorphicSurface(shape: Capsule(), fill: theme.elevated, depth: .control, borderColor: theme.border)
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(MotionPressButtonStyle())
        .onHover { hovering in
            hoveredValue = hovering ? option.value : nil
        }
        .accessibilityLabel(option.title)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

struct NeumorphicNumberField: View {
    @Environment(\.windowChromeTheme) private var theme
    let label: String
    let placeholder: String
    @Binding var value: Double
    var width: CGFloat = 96

    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(placeholder, value: $value, format: .number.precision(.fractionLength(4)))
            .textFieldStyle(.plain)
            .font(.system(.caption, design: .monospaced))
            .foregroundStyle(theme.textPrimary)
            .padding(.horizontal, DesignTokens.Spacing.sm)
            .frame(width: width, height: DesignTokens.HitTarget.controlHeight)
            .neumorphicSurface(
                shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
                fill: theme.well,
                depth: .inset,
                borderColor: isFocused ? theme.accent : theme.border,
                borderWidth: isFocused ? DesignTokens.Neumorphic.selectedBorderWidth : nil
            )
            .focused($isFocused)
            .accessibilityLabel(label)
    }
}

struct NeumorphicLoadingCard: View {
    @Environment(\.windowChromeTheme) private var theme
    let title: String

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            ProgressView()
                .controlSize(.large)
                .tint(theme.accent)

            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(DesignTokens.Spacing.xl)
        .frame(minWidth: 230)
        .neumorphicSurface(
            shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous),
            fill: theme.card,
            depth: .card,
            borderColor: theme.border
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.updatesFrequently)
    }
}
