import SwiftUI
#if os(macOS)
import AppKit
#endif
import UniformTypeIdentifiers

struct MainWorkspaceView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var theme: WindowChromeTheme {
        viewModel.windowChromeTheme
    }

    @State private var isDeleteSavedPresented = false

    var body: some View {
        ZStack {
            theme.background
                .ignoresSafeArea()

            HStack(spacing: DesignTokens.Spacing.lg) {
                leftNavigationSidebar
                    .frame(
                        minWidth: DesignTokens.Layout.sidebarMinWidth,
                        idealWidth: DesignTokens.Layout.sidebarIdealWidth,
                        maxWidth: DesignTokens.Layout.sidebarMaxWidth
                    )

                centerStageArea
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(DesignTokens.Layout.shellMargin)

            if let toast = viewModel.copiedToastMessage {
                VStack {
                    Spacer()
                    HStack(spacing: DesignTokens.Spacing.sm) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(theme.successText)
                        Text(toast)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(theme.textPrimary)
                    }
                    .padding(.horizontal, DesignTokens.Spacing.xl)
                    .padding(.vertical, DesignTokens.Spacing.md)
                    .neumorphicSurface(shape: Capsule(), fill: theme.elevated, depth: .card)
                    .padding(.bottom, DesignTokens.Spacing.xxl)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .accessibilityAddTraits(.isStaticText)
                .animation(.spring(response: 0.32, dampingFraction: 0.84), value: viewModel.copiedToastMessage)
            }
        }
        .environment(\.windowChromeTheme, theme)
        .animation(reduceMotion ? nil : .easeInOut(duration: DesignTokens.Motion.themeTransitionDuration), value: theme)
        .confirmationDialog(
            L10n.string("projects.delete.title", language: viewModel.language),
            isPresented: $isDeleteSavedPresented,
            titleVisibility: .visible
        ) {
            Button(L10n.string("projects.delete.confirm", language: viewModel.language), role: .destructive) {
                viewModel.deleteSavedPalette()
            }
            Button(L10n.string("common.cancel", language: viewModel.language), role: .cancel) {}
        } message: {
            Text(L10n.string("projects.delete.message", language: viewModel.language))
        }
    }

    private var leftNavigationSidebar: some View {
        StagePanel(fill: .sidebar) {
            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    brandHeader

                    groupedNavigation

                    Divider()
                        .overlay(theme.border)

                    solidBackgroundCard

                    tokenPaletteInspector

                    actionFooterButtons
                }
                .padding(.horizontal, DesignTokens.Spacing.md)
                .padding(.vertical, DesignTokens.Spacing.md)
            }
            .accessibilityIdentifier("workspace.sidebar.scroll")
        }
    }

    private var groupedNavigation: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            ForEach(StudioMode.SectionGroup.allCases, id: \.rawValue) { group in
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(group.localizedTitle(language: viewModel.language))
                        .font(.caption2.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(theme.textSecondary)
                        .padding(.horizontal, DesignTokens.Spacing.sm)

                    ForEach(StudioMode.allCases.filter { $0.sectionGroup == group }) { mode in
                        navigationItemButton(mode)
                    }
                }
            }
        }
    }

    private func modeBadge(_ mode: StudioMode) -> String {
        switch mode {
        case .palette: return "\(viewModel.project.tokens.count)"
        case .colorMeter: return "HEX"
        case .fullScreenAnimations: return "\(FullScreenAnimationPreset.allPresets.count)"
        case .microInteractions: return "\(MicroInteractionPreset.allPresets.count)"
        case .transitions: return "\(TransitionPreset.all.count)"
        case .imageExtraction: return "\(viewModel.extractedImageColors.count)"
        case .fonts:
            return L10n.string(viewModel.loadedCustomFont == nil ? "fonts.count.zero" : "fonts.count.one", language: viewModel.language)
        case .mapKit: return "3D"
        case .appIcons: return "Studio"
        case .exportCode: return viewModel.exportFormat.fileExtension.uppercased()
        }
    }


    private var brandHeader: some View {
        HStack(spacing: DesignTokens.Spacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: theme.brandIconColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 36, height: 36)
                    .overlay(
                        RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous)
                            .stroke(theme.border.opacity(0.35), lineWidth: DesignTokens.Neumorphic.borderWidth)
                    )
                    .shadow(color: theme.accent.opacity(DesignTokens.BorderOpacity.strong), radius: DesignTokens.Neumorphic.controlShadowRadius, x: DesignTokens.Neumorphic.controlShadowOffset, y: DesignTokens.Neumorphic.controlShadowOffset)
                Image(systemName: "wand.and.stars")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(theme.brandIconForeground)
                    .shadow(color: theme.neumorphicShadow.opacity(0.45), radius: 2, y: 1)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text("VibeUI")
                    .font(.title3.bold())
                    .foregroundStyle(theme.textPrimary)
                Text(L10n.string("app.tagline", language: viewModel.language))
                    .font(.caption2)
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: DesignTokens.Spacing.xs)

            HStack(spacing: DesignTokens.Spacing.xs) {
                IconButton(
                    systemImage: "sun.max.fill",
                    label: L10n.string("app.toggle_theme", language: viewModel.language),
                    isSelected: !viewModel.forceDarkAppearance
                ) {
                    viewModel.forceDarkAppearance = false
                }
                .accessibilityIdentifier("workspace.color-mode.light")

                IconButton(
                    systemImage: "moon.stars.fill",
                    label: L10n.string("app.toggle_theme", language: viewModel.language),
                    isSelected: viewModel.forceDarkAppearance
                ) {
                    viewModel.forceDarkAppearance = true
                }
                .accessibilityIdentifier("workspace.color-mode.dark")
            }
        }
    }

    private func navigationItemButton(_ mode: StudioMode) -> some View {
        let isSelected = viewModel.selectedMode == mode
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                viewModel.selectedMode = mode
            }
        } label: {
            HStack(spacing: DesignTokens.Spacing.md) {
                Image(systemName: mode.systemImage)
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: DesignTokens.HitTarget.minimum, height: DesignTokens.HitTarget.minimum)
                    .background(
                        RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous)
                            .fill(isSelected ? theme.onAccent.opacity(DesignTokens.BorderOpacity.strong) : theme.accent.opacity(DesignTokens.FillOpacity.medium))
                    )
                    .foregroundStyle(isSelected ? theme.onAccent : theme.accentText)

                Text(mode.localizedTitle(language: viewModel.language))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(isSelected ? theme.onAccent : theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Spacer(minLength: DesignTokens.Spacing.xs)

                Text(modeBadge(mode))
                    .font(CodeFont.make(size: DesignTokens.Typography.badgeSize))
                    .foregroundStyle(isSelected ? theme.onAccent : theme.textSecondary)
                    .lineLimit(1)

                if isSelected {
                    Image(systemName: "chevron.right")
                        .font(.caption2.bold())
                        .foregroundStyle(theme.onAccent)
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.md)
            .padding(.vertical, DesignTokens.Spacing.sm)
            .neumorphicSurface(
                shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
                fill: isSelected ? theme.accent : theme.card,
                depth: isSelected ? .inset : .control,
                borderColor: isSelected ? theme.accent : theme.border,
                shadowTint: isSelected ? theme.accent : nil
            )
            .contentShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous))
        }
        .buttonStyle(MotionPressButtonStyle())
        .help(mode.localizedSubtitle(language: viewModel.language))
        .accessibilityLabel(mode.localizedTitle(language: viewModel.language))
        .accessibilityHint(mode.localizedSubtitle(language: viewModel.language))
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .accessibilityIdentifier("workspace.mode.\(mode.rawValue)")
    }

    private var solidBackgroundCard: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            Toggle(isOn: Binding(
                get: { viewModel.project.useSolidBackground },
                set: { viewModel.setSolidBackgroundEnabled($0) }
            )) {
                Label(L10n.string("solid_bg.toggle", language: viewModel.language), systemImage: "square.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textPrimary)
            }
            .toggleStyle(.switch)
            .controlSize(.small)

            if viewModel.project.useSolidBackground {
                HStack(spacing: DesignTokens.Spacing.md) {
                    ColorPicker(
                        L10n.string("solid_bg.color_picker", language: viewModel.language),
                        selection: Binding(
                            get: { ColorHexConverter.color(from: viewModel.project.customBackgroundHex) },
                            set: { newColor in
                                #if os(macOS)
                                if let ns = NSColor(newColor).usingColorSpace(.sRGB) {
                                    viewModel.setCustomBackgroundHex(
                                        ColorHexConverter.hex(
                                            r: Double(ns.redComponent),
                                            g: Double(ns.greenComponent),
                                            b: Double(ns.blueComponent)
                                        )
                                    )
                                }
                                #endif
                            }
                        ),
                        supportsOpacity: false
                    )
                    .labelsHidden()

                    Text(viewModel.project.customBackgroundHex)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(theme.textSecondary)

                    Spacer()
                }
            }
        }
        .padding(DesignTokens.Spacing.md)
        .neumorphicSurface(
            shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
            fill: theme.card,
            depth: .card
        )
    }

    private var tokenPaletteInspector: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            HStack {
                Text(
                    L10n.format("tokens.title", language: viewModel.language, viewModel.project.tokens.count)
                )
                .font(.caption.weight(.bold))
                .foregroundStyle(theme.textSecondary)
                Spacer()
                IconButton(
                    systemImage: "arrow.counterclockwise",
                    label: L10n.string("tokens.reset", language: viewModel.language)
                ) {
                    viewModel.resetDefaultPalette()
                }
            }

            VStack(spacing: DesignTokens.Spacing.sm) {
                    ForEach(viewModel.project.tokens) { token in
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                            HStack(spacing: DesignTokens.Spacing.sm) {
                                TextField(
                                    L10n.string("tokens.name_placeholder", language: viewModel.language),
                                    text: Binding(
                                        get: { token.localizedDisplayName(viewModel.language) },
                                        set: { newName in
                                            if newName != token.localizedDisplayName(viewModel.language) {
                                                viewModel.updateTokenName(token.id, newName: newName)
                                            }
                                        }
                                    )
                                )
                                .textFieldStyle(.plain)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.textPrimary)

                                Spacer(minLength: DesignTokens.Spacing.xs)

                                Picker(
                                    "",
                                    selection: Binding(
                                        get: { token.role },
                                        set: { viewModel.updateTokenRole(token.id, newRole: $0) }
                                    )
                                ) {
                                    ForEach(ColorToken.TokenRole.allCases) { role in
                                        Text(role.localizedName(viewModel.language)).tag(role)
                                    }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .controlSize(.small)
                                .font(.system(size: DesignTokens.Typography.captionSize))
                                .frame(minHeight: DesignTokens.HitTarget.minimum)

                            }

                            HStack(spacing: DesignTokens.Spacing.sm) {
                                HStack(spacing: DesignTokens.Spacing.xs) {
                                    ColorPicker(
                                        "",
                                        selection: Binding(
                                            get: { token.lightColor },
                                            set: { viewModel.updateTokenColor(token.id, color: $0, isDark: false) }
                                        ),
                                        supportsOpacity: false
                                    )
                                    .labelsHidden()
                                    Text("\(L10n.string("tokens.light_abbrev", language: viewModel.language)) \(token.lightHex)")
                                        .font(.system(size: DesignTokens.Typography.badgeSize, design: .monospaced))
                                        .foregroundStyle(theme.textSecondary)
                                }

                                Spacer()

                                HStack(spacing: DesignTokens.Spacing.xs) {
                                    ColorPicker(
                                        "",
                                        selection: Binding(
                                            get: { token.darkColor },
                                            set: { viewModel.updateTokenColor(token.id, color: $0, isDark: true) }
                                        ),
                                        supportsOpacity: false
                                    )
                                    .labelsHidden()
                                    Text("\(L10n.string("tokens.dark_abbrev", language: viewModel.language)) \(token.darkHex)")
                                        .font(.system(size: DesignTokens.Typography.badgeSize, design: .monospaced))
                                        .foregroundStyle(theme.textSecondary)
                                }
                            }
                        }
                        .padding(.horizontal, DesignTokens.Spacing.md)
                        .padding(.vertical, DesignTokens.Spacing.sm)
                        .neumorphicSurface(
                            shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
                            fill: viewModel.selectedTokenID == token.id ? theme.selectedCard : theme.card,
                            depth: viewModel.selectedTokenID == token.id ? .inset : .control,
                            borderColor: viewModel.selectedTokenID == token.id ? theme.accent : theme.border,
                            shadowTint: viewModel.selectedTokenID == token.id ? theme.accent : nil
                        )
                        .onTapGesture {
                            viewModel.selectedTokenID = token.id
                        }
                    }
            }
        }
    }

    private var actionFooterButtons: some View {
        VStack(spacing: DesignTokens.Spacing.sm) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                ChromeActionButton(
                    title: L10n.string("palette.save", language: viewModel.language),
                    systemImage: "square.and.arrow.down",
                    expands: true
                ) {
                    if viewModel.savePalette() {
                        viewModel.showToast(L10n.string("palette.saved", language: viewModel.language))
                    } else if let error = viewModel.paletteSaveError {
                        viewModel.showToast(error)
                    }
                }
                ChromeActionButton(
                    title: L10n.string("palette.open", language: viewModel.language),
                    systemImage: "folder",
                    expands: true
                ) {
                    viewModel.openProject()
                }
            }

            HStack(spacing: DesignTokens.Spacing.sm) {
                ChromeActionButton(
                    title: L10n.string("palette.save_as", language: viewModel.language),
                    systemImage: "square.and.arrow.up",
                    expands: true
                ) {
                    viewModel.saveProjectAs()
                }
                ChromeActionButton(
                    title: L10n.string("action.extract_ai", language: viewModel.language),
                    systemImage: "photo.badge.plus",
                    expands: true
                ) {
                    viewModel.selectedMode = .imageExtraction
                }
            }

            HStack(spacing: DesignTokens.Spacing.xs) {
                Image(systemName: viewModel.lastSavedAt == nil ? "exclamationmark.circle" : "checkmark.circle")
                    .font(.caption2)
                    .foregroundStyle(theme.textSecondary)
                Text(paletteSaveStatusText)
                    .font(.caption2)
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(1)
                Spacer(minLength: DesignTokens.Spacing.xs)
                IconButton(
                    systemImage: "trash",
                    label: L10n.string("projects.delete_saved", language: viewModel.language)
                ) {
                    if viewModel.hasSavedPalette {
                        isDeleteSavedPresented = true
                    } else {
                        viewModel.deleteSavedPalette()
                    }
                }
            }
            .accessibilityElement(children: .combine)

            ChromeActionButton(
                title: L10n.string("action.copy_code", language: viewModel.language),
                systemImage: "doc.on.doc",
                isProminent: true,
                expands: true
            ) {
                viewModel.copyGeneratedCode()
            }
        }
    }

    private var paletteSaveStatusText: String {
        if let error = viewModel.paletteSaveError {
            return error
        }
        if let savedAt = viewModel.lastSavedAt {
            return L10n.format(
                "palette.saved_at",
                language: viewModel.language,
                savedAt.formatted(date: .omitted, time: .shortened)
            )
        }
        return L10n.string("palette.not_saved", language: viewModel.language)
    }

    @ViewBuilder
    private var centerStageArea: some View {
        switch viewModel.selectedMode {
        case .palette:
            PaletteStageView()
        case .colorMeter:
            ColorMeterStageView()
        case .fullScreenAnimations:
            FullScreenAnimationsStageView()
        case .microInteractions:
            MicroInteractionsStageView()
        case .transitions:
            TransitionsLibraryView()
        case .imageExtraction:
            ImageExtractionStageView()
        case .fonts:
            FontsStageView()
        case .mapKit:
            MapKit3DStageView()
        case .appIcons:
            AppIconStudioStageView()
        case .exportCode:
            CodeExportStageView()
        }
    }
}

