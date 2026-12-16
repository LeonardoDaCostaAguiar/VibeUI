import SwiftUI

struct FullScreenAnimationsStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme
    @State private var selectedCategory: FullScreenAnimationPreset.Category?
    @State private var selectedEngine: NativeEngineBadge?
    @State private var searchText: String = ""

    private var filteredPresets: [FullScreenAnimationPreset] {
        FullScreenAnimationPreset.allPresets.filter { preset in
            let matchesCategory = selectedCategory == nil || preset.category == selectedCategory
            let matchesEngine = selectedEngine == nil || preset.engine == selectedEngine
            let matchesSearch = searchText.isEmpty
                || preset.title.localizedCaseInsensitiveContains(searchText)
                || preset.subtitle.localizedCaseInsensitiveContains(searchText)
                || preset.localizedTitle(language: viewModel.language).localizedCaseInsensitiveContains(searchText)
                || preset.localizedSubtitle(language: viewModel.language).localizedCaseInsensitiveContains(searchText)
                || preset.engine.rawValue.localizedCaseInsensitiveContains(searchText)
                || preset.engine.localizedTitle(language: viewModel.language).localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesEngine && matchesSearch
        }
    }

    private var animationCodeIdentity: String {
        "\(viewModel.selectedAnimation.id)-\(viewModel.language.rawValue)"
    }

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            HStack(spacing: DesignTokens.Spacing.md) {
                Label(L10n.stageString("animations.library_title", language: viewModel.language), systemImage: "sparkles")
                    .font(.headline)
                    .foregroundStyle(theme.textPrimary)
                Spacer()
            }
            Group {
                VStack(spacing: DesignTokens.Spacing.md) {
                    HStack(spacing: DesignTokens.Spacing.lg) {
                        animationLibraryCatalog.frame(maxWidth: .infinity, maxHeight: .infinity)
                        iphonePreviewStage
                            .frame(
                                minWidth: DesignTokens.Layout.previewPanelMinWidth,
                                idealWidth: DesignTokens.Layout.previewPanelIdealWidth,
                                maxWidth: DesignTokens.Layout.previewPanelMaxWidth
                            )
                            .frame(maxHeight: .infinity)
                    }

                    SwiftUICodeInspectorSection(
                        title: "\(L10n.stageString("animations.code_title", language: viewModel.language)) (#\(viewModel.selectedAnimation.id) • \(viewModel.selectedAnimation.localizedTitle(language: viewModel.language)))",
                        subtitle: L10n.stageFormat("animations.code_subtitle", language: viewModel.language, viewModel.selectedAnimation.engine.localizedTitle(language: viewModel.language)),
                        code: viewModel.swiftUIAnimationCode,
                        copyButtonLabel: L10n.stageString("animations.copy_code", language: viewModel.language),
                        toastMessage: L10n.stageString("animations.toast_copied", language: viewModel.language),
                        maxCodeHeight: 165
                    )
                    .id(animationCodeIdentity)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: viewModel.selectedAnimation.id)
    }

    private var iphonePreviewStage: some View {
        StagePanel {
            VStack(spacing: DesignTokens.Spacing.md) {
                HStack(spacing: DesignTokens.Spacing.sm) {
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                        Text(L10n.stageString("preview.iphone18", language: viewModel.language))
                            .font(.headline)
                            .foregroundStyle(theme.textPrimary)
                        Text("#\(viewModel.selectedAnimation.id) • \(viewModel.selectedAnimation.localizedTitle(language: viewModel.language))")
                            .font(.caption)
                            .foregroundStyle(theme.textSecondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    IconButton(
                        systemImage: viewModel.iphoneDarkWallpaper ? "moon.fill" : "sun.max.fill",
                        label: L10n.string("preview.toggle_wallpaper", language: viewModel.language),
                        isSelected: viewModel.iphoneDarkWallpaper
                    ) {
                        viewModel.iphoneDarkWallpaper.toggle()
                    }
                    IconButton(
                        systemImage: "arrow.counterclockwise",
                        label: L10n.stageString("transitions.replay", language: viewModel.language)
                    ) {
                        viewModel.triggerAnimation()
                    }
                    .accessibilityIdentifier("animations.replay")
                    IconButton(
                        systemImage: viewModel.isAnimationPlaying ? "pause.fill" : "play.fill",
                        label: L10n.string(viewModel.isAnimationPlaying ? "preview.pause" : "preview.play", language: viewModel.language),
                        isSelected: viewModel.isAnimationPlaying
                    ) {
                        viewModel.isAnimationPlaying.toggle()
                    }
                }

                ScaledIPhonePreview(maxScale: 1.18) {
                    IPhone18MockupFrame(isDarkScreen: viewModel.iphoneDarkWallpaper, showSystemOverlay: true) {
                        ZStack {
                            activeAnimationRenderer
                                .id("\(viewModel.selectedAnimation.id)-\(viewModel.iphoneDarkWallpaper)-\(viewModel.animationTriggerID)")
                                .environment(\.previewIsPlaying, viewModel.isAnimationPlaying)
                                .environment(\.previewPlaybackSpeed, viewModel.animationSpeed)

                            VStack {
                                Spacer()
                                VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                                    HStack(spacing: DesignTokens.Spacing.sm) {
                                        Label(viewModel.selectedAnimation.engine.localizedTitle(language: viewModel.language).uppercased(), systemImage: viewModel.selectedAnimation.engine.symbolName)
                                            .font(.system(size: DesignTokens.Typography.badgeSize, weight: .bold, design: .monospaced))
                                            .padding(.horizontal, DesignTokens.Spacing.sm)
                                            .padding(.vertical, DesignTokens.Spacing.xs)
                                            .background(theme.accent, in: Capsule())
                                            .foregroundStyle(theme.onAccent)

                                        Text(viewModel.selectedAnimation.category.localizedTitle(language: viewModel.language).uppercased())
                                            .font(.system(size: DesignTokens.Typography.badgeSize, weight: .bold, design: .monospaced))
                                            .foregroundStyle(theme.codeText.opacity(0.85))
                                            .lineLimit(1)
                                    }
                                    Text(viewModel.selectedAnimation.localizedTitle(language: viewModel.language))
                                        .font(.headline.bold())
                                        .foregroundStyle(theme.codeText)
                                    Text(viewModel.selectedAnimation.localizedSubtitle(language: viewModel.language))
                                        .font(.caption2)
                                        .foregroundStyle(theme.codeText.opacity(0.85))
                                        .lineLimit(2)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(DesignTokens.Layout.cardPadding)
                                .background(theme.codeBackground.opacity(0.72), in: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                                        .stroke(theme.codeText.opacity(DesignTokens.BorderOpacity.strong), lineWidth: 1)
                                )
                                .padding(.horizontal, DesignTokens.Layout.cardPadding)
                                .padding(.bottom, DesignTokens.Spacing.xxl)
                            }
                        }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.triggerAnimation()
                    }
                    }
                }

                HStack(spacing: DesignTokens.Spacing.md) {
                    Image(systemName: "timer")
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                    Text(L10n.stageString("animations.speed", language: viewModel.language))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(theme.textPrimary)
                    NeumorphicSlider(
                        value: $viewModel.animationSpeed,
                        range: 1.0...4.0,
                        step: 0.5,
                        accessibilityLabel: L10n.stageString("animations.speed", language: viewModel.language),
                        accessibilityValueText: String(format: "%.1fx", viewModel.animationSpeed)
                    )
                    Text(String(format: "%.1fx", viewModel.animationSpeed))
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(theme.textSecondary)
                        .frame(width: 40, alignment: .trailing)
                }
                .padding(.horizontal, DesignTokens.Spacing.md)
                .padding(.vertical, DesignTokens.Spacing.sm)
                .neumorphicSurface(
                    shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
                    fill: theme.well,
                    depth: .inset
                )
            }
        }
        .onAppear {
            viewModel.triggerAnimation()
        }
    }

    private var stageBackgroundColor: Color {
        if viewModel.project.useSolidBackground {
            return ColorHexConverter.color(from: viewModel.project.customBackgroundHex)
        }
        return viewModel.windowChromeTheme(isDark: viewModel.iphoneDarkWallpaper).background
    }

    @ViewBuilder
    private var activeAnimationRenderer: some View {
        let preset = viewModel.selectedAnimation
        let speed = viewModel.animationSpeed
        let playing = viewModel.isAnimationPlaying
        let colors = viewModel.activeColors

        if RenewedAnimationRenderer.renewedIDs.contains(preset.id) {
            RenewedAnimationRenderer(
                preset: preset,
                colors: colors,
                backgroundColor: stageBackgroundColor
            )
        } else if preset.id >= 63 {
            IntegratedAnimationRenderer(
                preset: preset,
                colors: colors,
                backgroundColor: stageBackgroundColor
            )
        } else {
            switch preset.engine {
        case .metalShader:
            let modeIndex = max(0, min(9, preset.kind.rawValue - 1))
            MetalShaderCanvasView(
                mode: MetalShaderCanvasView.ShaderMode(rawValue: modeIndex) ?? .liquidGlassRefraction,
                colors: colors,
                speed: speed,
                isPlaying: playing
            )
        case .spriteKit:
            let sceneIndex = max(0, min(8, preset.kind.rawValue - 11))
            SpriteKitPhysicsStageView(
                kind: SpriteKitPhysicsStageView.SceneKind(rawValue: sceneIndex) ?? .orbitalOrbs,
                colors: colors,
                speed: speed,
                isPlaying: playing
            )
        case .coreAnimation:
            let layerIndex = max(0, min(7, preset.kind.rawValue - 20))
            let layerPreset = CoreAnimationLayerStageView.LayerPreset(rawValue: layerIndex) ?? .replicatorPulseHalo
            CoreAnimationLayerStageView(
                preset: layerPreset,
                colors: colors,
                speed: speed,
                isPlaying: playing
            )
        case .realityKit:
            let spatialIndex = max(0, min(4, preset.kind.rawValue - 28))
            RealityKitSpatialStageView(
                preset: RealityKitSpatialStageView.SpatialPreset(rawValue: spatialIndex) ?? .glassTorusKnot,
                colors: colors,
                speed: speed,
                isPlaying: playing
            )
        case .swiftUICanvas:
            FullScreenProceduralCanvas(
                preset: preset,
                colors: colors,
                backgroundColor: stageBackgroundColor,
                speed: speed,
                isPlaying: playing
            )
            }
        }
    }

    private var animationLibraryCatalog: some View {
        StagePanel(padding: 0) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    HStack(spacing: DesignTokens.Spacing.md) {
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                            Text(L10n.stageString("animations.catalog_title", language: viewModel.language))
                                .font(.title3.bold())
                                .foregroundStyle(theme.textPrimary)
                            Text(L10n.stageString("animations.catalog_subtitle", language: viewModel.language))
                                .font(.caption)
                                .foregroundStyle(theme.textSecondary)
                        }
                        Spacer()
                        CatalogSearchField(
                            text: $searchText,
                            placeholder: L10n.stageString("animations.search", language: viewModel.language),
                            clearLabel: L10n.string("common.clear_search", language: viewModel.language)
                        )
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: DesignTokens.Spacing.sm) {
                            FilterChip(
                                title: L10n.stageString("animations.all_engines", language: viewModel.language),
                                isSelected: selectedEngine == nil
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedEngine = nil
                                }
                            }
                            ForEach(NativeEngineBadge.allCases) { engine in
                                FilterChip(
                                    title: engine.localizedTitle(language: viewModel.language),
                                    systemImage: engine.symbolName,
                                    isSelected: selectedEngine == engine
                                ) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedEngine = engine
                                    }
                                }
                            }
                        }
                    }
                    .contentMargins(.horizontal, DesignTokens.Layout.chipScrollInset, for: .scrollContent)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: DesignTokens.Spacing.sm) {
                            FilterChip(
                                title: L10n.stageString("animations.all_categories", language: viewModel.language),
                                isSelected: selectedCategory == nil
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedCategory = nil
                                }
                            }
                            ForEach(FullScreenAnimationPreset.Category.allCases) { category in
                                FilterChip(
                                    title: category.localizedTitle(language: viewModel.language),
                                    isSelected: selectedCategory == category
                                ) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedCategory = category
                                    }
                                }
                            }
                        }
                    }
                    .contentMargins(.horizontal, DesignTokens.Layout.chipScrollInset, for: .scrollContent)
                }
                .catalogPanelHeaderInset()

                ScrollView(.vertical, showsIndicators: true) {
                    LazyVGrid(columns: DesignTokens.Layout.catalogColumns, spacing: DesignTokens.Layout.gridSpacing) {
                        ForEach(filteredPresets) { preset in
                            animationCard(preset)
                        }
                    }
                    .catalogGridContentInset()
                }
                .accessibilityIdentifier("animations.catalog.scroll")
                .overlay {
                    if filteredPresets.isEmpty {
                        Text(L10n.string("catalog.empty", language: viewModel.language))
                            .font(.subheadline)
                            .foregroundStyle(theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(DesignTokens.Spacing.xl)
                    }
                }
            }
        }
    }

    private func animationCard(_ preset: FullScreenAnimationPreset) -> some View {
        let isSelected = viewModel.selectedAnimation.id == preset.id
        return CatalogCard(isSelected: isSelected, minHeight: 112) {
            withAnimation(.easeInOut(duration: viewModel.animationDuration)) {
                viewModel.triggerAnimation(preset)
            }
        } content: {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                HStack(spacing: DesignTokens.Spacing.sm) {
                    BadgeChip(title: String(format: "#%02d", preset.id), isProminent: isSelected)
                    Spacer()
                    BadgeChip(
                        title: preset.engine.localizedTitle(language: viewModel.language),
                        systemImage: preset.engine.symbolName
                    )
                }

                Text(preset.localizedTitle(language: viewModel.language))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)

                Text(preset.localizedSubtitle(language: viewModel.language))
                    .font(.caption2)
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
        }
        .accessibilityIdentifier("animations.preset.\(preset.id)")
    }


    struct FullScreenProceduralCanvas: View {
        let preset: FullScreenAnimationPreset
        let colors: [Color]
        let backgroundColor: Color
        let speed: Double
        let isPlaying: Bool

        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @State private var startDate: Date? = nil

        var body: some View {
            TimelineView(.animation(paused: !isPlaying || reduceMotion)) { timeline in
                let clampedSpeed: Double = max(0.05, speed)
                let elapsed: TimeInterval = startDate.map { timeline.date.timeIntervalSince($0) } ?? 0
                let time: Double = elapsed * clampedSpeed
                Canvas { context, size in
                    drawOrbs(in: &context, size: size, time: time)
                }
            }
            .onAppear {
                if startDate == nil {
                    startDate = Date()
                }
            }
        }

        private func drawOrbs(in context: inout GraphicsContext, size: CGSize, time: Double) {
            let palette: [Color] = colors.isEmpty ? [.blue, .cyan, .purple, .orange] : colors
            let fullRect = CGRect(origin: .zero, size: size)
            context.fill(Path(fullRect), with: .color(backgroundColor))

            let centerX: Double = size.width * 0.5
            let centerY: Double = size.height * 0.5
            let phase: Double = Double(preset.kind.rawValue) * 0.75

            for i in 0..<6 {
                let indexDouble = Double(i)
                let rateMultiplier: Double = 0.9 + Double(i % 3) * 0.35
                let stepAngle: Double = indexDouble * (.pi / 3.0)
                let angle: Double = time * rateMultiplier + phase + stepAngle

                let waveOffset: Double = sin(time * 2.2 + indexDouble + phase) * 14.0
                let radius: Double = max(4.0, 36.0 + indexDouble * 24.0 + waveOffset)
                let orbitSpread: Double = 14.0 + indexDouble * 4.0

                let orbX: Double = centerX + cos(angle) * orbitSpread
                let orbY: Double = centerY + sin(angle) * orbitSpread
                let orbRect = CGRect(
                    x: orbX - radius,
                    y: orbY - radius,
                    width: radius * 2.0,
                    height: radius * 2.0
                )

                let baseColor: Color = palette[i % palette.count]
                let strokedColor: Color = baseColor.opacity(0.8)
                let strokeStyle = StrokeStyle(lineWidth: 2.5)
                context.stroke(Path(ellipseIn: orbRect), with: .color(strokedColor), style: strokeStyle)
            }
        }
    }
}

