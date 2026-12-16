import SwiftUI

struct MotionPressButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(reduceMotion ? 1 : (configuration.isPressed ? 0.975 : 1))
            .brightness(configuration.isPressed ? -0.025 : 0)
            .animation(reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.68), value: configuration.isPressed)
    }
}

enum NeumorphicDepth {
    case panel
    case card
    case control
    case inset
}

struct NeumorphicSurfaceModifier<SurfaceShape: Shape>: ViewModifier {
    @Environment(\.windowChromeTheme) private var theme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let shape: SurfaceShape
    let fill: Color
    let depth: NeumorphicDepth
    var borderColor: Color? = nil
    var borderWidth: CGFloat? = nil
    var shadowTint: Color? = nil
    var isLifted: Bool = false

    private var shadowRadius: CGFloat {
        switch depth {
        case .panel: return DesignTokens.Neumorphic.panelShadowRadius
        case .card: return DesignTokens.Neumorphic.cardShadowRadius + (isLifted ? 2 : 0)
        case .control: return DesignTokens.Neumorphic.controlShadowRadius
        case .inset: return DesignTokens.Neumorphic.insetShadowRadius
        }
    }

    private var shadowOffset: CGFloat {
        switch depth {
        case .panel: return DesignTokens.Neumorphic.panelShadowOffset
        case .card: return DesignTokens.Neumorphic.cardShadowOffset + (isLifted ? 1 : 0)
        case .control: return DesignTokens.Neumorphic.controlShadowOffset
        case .inset: return DesignTokens.Neumorphic.insetShadowOffset
        }
    }

    private var darkShadowColor: Color {
        let base = shadowTint ?? theme.neumorphicShadow
        let opacity = theme.neumorphicShadowOpacity * (reduceTransparency ? 0.55 : 1)
        return base.opacity(shadowTint == nil ? opacity : DesignTokens.BorderOpacity.strong)
    }

    private var highlightShadowColor: Color {
        if let shadowTint {
            return shadowTint.opacity(reduceTransparency ? 0 : DesignTokens.BorderOpacity.strong)
        }
        return theme.neumorphicHighlight.opacity(reduceTransparency ? 0 : (depth == .inset ? theme.neumorphicInsetHighlightOpacity : theme.neumorphicHighlightOpacity))
    }

    private var effectiveBorderWidth: CGFloat {
        if let borderWidth {
            return borderWidth
        }
        return colorSchemeContrast == .increased ? DesignTokens.Neumorphic.strongBorderWidth : DesignTokens.Neumorphic.borderWidth
    }

    func body(content: Content) -> some View {
        content
            .background {
                if depth == .inset {
                    shape.fill(
                        fill
                            .shadow(.inner(color: darkShadowColor, radius: shadowRadius, x: shadowOffset, y: shadowOffset))
                            .shadow(.inner(color: highlightShadowColor, radius: shadowRadius, x: -shadowOffset, y: -shadowOffset))
                    )
                } else {
                    shape
                        .fill(fill)
                        .shadow(color: darkShadowColor, radius: shadowRadius, x: shadowOffset, y: shadowOffset)
                        .shadow(color: highlightShadowColor, radius: shadowRadius, x: -shadowOffset, y: -shadowOffset)
                }
            }
            .overlay {
                shape.stroke(borderColor ?? theme.border.opacity(0.35), lineWidth: effectiveBorderWidth)
            }
    }
}

extension View {
    func neumorphicSurface<SurfaceShape: Shape>(
        shape: SurfaceShape,
        fill: Color,
        depth: NeumorphicDepth,
        borderColor: Color? = nil,
        borderWidth: CGFloat? = nil,
        shadowTint: Color? = nil,
        isLifted: Bool = false
    ) -> some View {
        modifier(NeumorphicSurfaceModifier(
            shape: shape,
            fill: fill,
            depth: depth,
            borderColor: borderColor,
            borderWidth: borderWidth,
            shadowTint: shadowTint,
            isLifted: isLifted
        ))
    }
}

enum StagePanelFill {
    case surface
    case sidebar
}

struct StagePanel<Content: View>: View {
    @Environment(\.windowChromeTheme) private var theme
    var padding: CGFloat = DesignTokens.Layout.panelPadding
    var fill: StagePanelFill = .surface
    @ViewBuilder let content: () -> Content

    private var fillColor: Color {
        fill == .sidebar ? theme.sidebar : theme.surface
    }

    var body: some View {
        content()
            .padding(padding)
            .neumorphicSurface(
                shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.panel, style: .continuous),
                fill: fillColor,
                depth: .panel
            )
    }
}

struct CatalogCard<Content: View>: View {
    @Environment(\.windowChromeTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var isSelected: Bool = false
    var minHeight: CGFloat? = nil
    var action: (() -> Void)? = nil
    @ViewBuilder let content: () -> Content

    @State private var isHovered = false

    var body: some View {
        Group {
            if let action {
                Button(action: action) {
                    cardBody
                }
                .buttonStyle(MotionPressButtonStyle())
            } else {
                cardBody
            }
        }
        .onHover { hovering in
            isHovered = hovering
        }
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private var cardBody: some View {
        content()
            .padding(DesignTokens.Layout.cardPadding)
            .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .topLeading)
            .neumorphicSurface(
                shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous),
                fill: isSelected ? theme.selectedCard : theme.card,
                depth: isSelected ? .inset : .card,
                borderColor: isSelected ? theme.accent : theme.border,
                borderWidth: isSelected ? DesignTokens.Neumorphic.selectedBorderWidth : nil,
                shadowTint: isSelected ? theme.accent : nil,
                isLifted: isHovered
            )
            .scaleEffect(reduceMotion ? 1 : (isHovered ? 1.012 : 1))
            .animation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.78), value: isHovered)
            .contentShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
    }
}

struct FilterChip: View {
    @Environment(\.windowChromeTheme) private var theme
    let title: String
    var systemImage: String? = nil
    var dotColors: [Color] = []
    var isSelected: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                if !dotColors.isEmpty {
                    HStack(spacing: DesignTokens.Spacing.xs) {
                        ForEach(Array(dotColors.enumerated()), id: \.offset) { _, color in
                            Circle()
                                .fill(color)
                                .frame(width: 8, height: 8)
                                .overlay(Circle().stroke(theme.border, lineWidth: 0.5))
                        }
                    }
                }
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: DesignTokens.Typography.captionSize, weight: .semibold))
                }
                Text(title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
            }
            .padding(.horizontal, DesignTokens.Spacing.md)
            .padding(.vertical, DesignTokens.Spacing.xs)
            .frame(minHeight: DesignTokens.HitTarget.minimum)
            .foregroundStyle(isSelected ? theme.onAccent : theme.textPrimary)
            .neumorphicSurface(
                shape: Capsule(),
                fill: isSelected ? theme.accent : theme.card,
                depth: isSelected ? .inset : .control,
                borderColor: isSelected ? theme.accent : theme.border,
                shadowTint: isSelected ? theme.accent : nil
            )
            .contentShape(Capsule())
            .padding(.vertical, DesignTokens.Spacing.sm)
        }
        .buttonStyle(MotionPressButtonStyle())
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

struct IconButton: View {
    @Environment(\.windowChromeTheme) private var theme
    let systemImage: String
    let label: String
    var isSelected: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 12, weight: .semibold))
                .frame(width: DesignTokens.HitTarget.minimum, height: DesignTokens.HitTarget.minimum)
                .foregroundStyle(isSelected ? theme.onAccent : theme.textPrimary)
                .neumorphicSurface(
                    shape: Circle(),
                    fill: isSelected ? theme.accent : theme.card,
                    depth: isSelected ? .inset : .control,
                    borderColor: isSelected ? theme.accent : theme.border,
                    shadowTint: isSelected ? theme.accent : nil
                )
                .contentShape(Circle())
        }
        .buttonStyle(MotionPressButtonStyle())
        .help(label)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

struct ChromeActionButton: View {
    @Environment(\.windowChromeTheme) private var theme
    let title: String
    var systemImage: String? = nil
    var isProminent: Bool = false
    var expands: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .lineLimit(1)
            }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, DesignTokens.Spacing.md)
            .frame(maxWidth: expands ? .infinity : nil, minHeight: DesignTokens.HitTarget.controlHeight)
            .foregroundStyle(isProminent ? theme.onAccent : theme.textPrimary)
            .neumorphicSurface(
                shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
                fill: isProminent ? theme.accent : theme.card,
                depth: .control,
                borderColor: isProminent ? theme.accent : theme.border,
                shadowTint: isProminent ? theme.accent : nil
            )
            .contentShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous))
        }
        .buttonStyle(MotionPressButtonStyle())
    }
}

struct CatalogSearchField: View {
    @Environment(\.windowChromeTheme) private var theme
    @Binding var text: String
    let placeholder: String
    let clearLabel: String
    var expands: Bool = false

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(theme.textSecondary)
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(.system(size: DesignTokens.Typography.codeSize))
                .foregroundStyle(theme.textPrimary)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(theme.textSecondary)
                        .frame(width: DesignTokens.HitTarget.minimum, height: DesignTokens.HitTarget.minimum)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(clearLabel)
                .accessibilityLabel(clearLabel)
            }
        }
        .padding(.leading, DesignTokens.Spacing.md)
        .padding(.trailing, DesignTokens.Spacing.xs)
        .frame(minWidth: expands ? nil : DesignTokens.Layout.searchFieldWidth, maxWidth: expands ? .infinity : DesignTokens.Layout.searchFieldWidth, minHeight: DesignTokens.HitTarget.controlHeight)
        .neumorphicSurface(
            shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
            fill: theme.well,
            depth: .inset
        )
    }
}

struct BadgeChip: View {
    @Environment(\.windowChromeTheme) private var theme
    let title: String
    var systemImage: String? = nil
    var isProminent: Bool = false
    var tintText: Color? = nil

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.xs) {
            if let systemImage {
                Image(systemName: systemImage)
            }
            Text(title)
                .lineLimit(1)
        }
        .font(.system(size: DesignTokens.Typography.badgeSize, weight: .bold))
        .padding(.horizontal, DesignTokens.Spacing.sm)
        .padding(.vertical, DesignTokens.Spacing.xs)
        .foregroundStyle(isProminent ? theme.onAccent : (tintText ?? theme.textSecondary))
        .neumorphicSurface(
            shape: Capsule(),
            fill: isProminent ? theme.accent : theme.elevated,
            depth: isProminent ? .inset : .control,
            borderColor: isProminent ? theme.accent : theme.border,
            shadowTint: isProminent ? theme.accent : nil
        )
    }
}

struct ScaledIPhonePreview<Content: View>: View {
    var maxScale: CGFloat = 1
    @ViewBuilder let content: () -> Content

    private let naturalWidth: CGFloat = 346
    private let naturalHeight: CGFloat = 702

    var body: some View {
        GeometryReader { geometry in
            let scale = max(0.1, min(maxScale, geometry.size.width / naturalWidth, geometry.size.height / naturalHeight))
            content()
                .frame(width: naturalWidth, height: naturalHeight)
                .scaleEffect(scale)
                .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .frame(minHeight: 300)
    }
}

extension View {
    func catalogGridContentInset() -> some View {
        self
            .padding(.horizontal, DesignTokens.Layout.panelPadding)
            .padding(.top, DesignTokens.Spacing.lg)
            .padding(.bottom, DesignTokens.Spacing.xl)
    }

    func catalogPanelHeaderInset() -> some View {
        self
            .padding(.horizontal, DesignTokens.Layout.panelPadding)
            .padding(.top, DesignTokens.Layout.panelPadding)
    }
}

