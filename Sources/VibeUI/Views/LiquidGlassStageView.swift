import SwiftUI

struct MicroInteractionsStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme
    @State private var selectedCategory: MicroInteractionPreset.Category?
    @State private var selectedEngine: NativeEngineBadge?
    @State private var searchText: String = ""

    private var filteredPresets: [MicroInteractionPreset] {
        MicroInteractionPreset.allPresets.filter { preset in
            let matchesCategory = selectedCategory == nil || preset.category == selectedCategory
            let matchesEngine = selectedEngine == nil || preset.engine == selectedEngine
            let matchesSearch = searchText.isEmpty
                || preset.title.localizedCaseInsensitiveContains(searchText)
                || preset.sourceReference.localizedCaseInsensitiveContains(searchText)
                || preset.subtitle.localizedCaseInsensitiveContains(searchText)
                || preset.localizedTitle(language: viewModel.language).localizedCaseInsensitiveContains(searchText)
                || preset.localizedSubtitle(language: viewModel.language).localizedCaseInsensitiveContains(searchText)
                || preset.engine.rawValue.localizedCaseInsensitiveContains(searchText)
                || preset.engine.localizedTitle(language: viewModel.language).localizedCaseInsensitiveContains(searchText)
                || preset.category.localizedTitle(language: viewModel.language).localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesEngine && matchesSearch
        }
    }

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            HStack(spacing: DesignTokens.Spacing.lg) {
                interactionsCatalog
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                iphoneInteractiveStage
                    .frame(
                        minWidth: DesignTokens.Layout.previewPanelMinWidth,
                        idealWidth: DesignTokens.Layout.previewPanelIdealWidth,
                        maxWidth: DesignTokens.Layout.previewPanelMaxWidth
                    )
                    .frame(maxHeight: .infinity)
            }

            SwiftUICodeInspectorSection(
                title: "\(L10n.stageString("micro.code_title", language: viewModel.language)) (#\(viewModel.selectedInteraction.id) • \(viewModel.selectedInteraction.localizedTitle(language: viewModel.language)))",
                subtitle: L10n.stageFormat("micro.code_subtitle", language: viewModel.language, viewModel.selectedInteraction.sourceReference),
                code: viewModel.swiftUIMicroInteractionCode,
                copyButtonLabel: L10n.stageString("micro.copy_code", language: viewModel.language),
                toastMessage: L10n.stageString("micro.toast_copied", language: viewModel.language),
                maxCodeHeight: 165
            )
        }
        .onAppear {
            viewModel.replayInteraction()
        }
        .sensoryFeedback(.selection, trigger: viewModel.selectedInteraction.id)
        .sensoryFeedback(.success, trigger: viewModel.isInteractionTriggered)
    }

    private var iphoneInteractiveStage: some View {
        StagePanel {
            VStack(spacing: DesignTokens.Spacing.md) {
                HStack(spacing: DesignTokens.Spacing.sm) {
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                        Text(L10n.stageString("preview.iphone18", language: viewModel.language))
                            .font(.headline)
                            .foregroundStyle(theme.textPrimary)
                        Text("\(viewModel.selectedInteraction.engine.localizedTitle(language: viewModel.language)) • \(viewModel.selectedInteraction.sourceReference)")
                            .font(.caption)
                            .foregroundStyle(theme.textSecondary)
                            .lineLimit(1)
                    }

                    Spacer()

                    FilterChip(
                        title: L10n.stageString(viewModel.iphoneDarkWallpaper ? "micro.theme.dark" : "micro.theme.light", language: viewModel.language),
                        systemImage: viewModel.iphoneDarkWallpaper ? "moon.fill" : "sun.max.fill",
                        isSelected: viewModel.iphoneDarkWallpaper
                    ) {
                        viewModel.iphoneDarkWallpaper.toggle()
                    }
                }

                ScaledIPhonePreview(maxScale: 0.84) {
                    IPhone18MockupFrame(isDarkScreen: viewModel.iphoneDarkWallpaper, showSystemOverlay: true) {
                        ZStack {
                            iphoneWallpaperBackground
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    viewModel.replayInteraction()
                                }

                            VStack(spacing: DesignTokens.Spacing.lg) {
                                Spacer()

                                MicroInteractionRenderer(
                                    preset: viewModel.selectedInteraction,
                                    colors: viewModel.activeColors,
                                    isDarkScreen: viewModel.iphoneDarkWallpaper,
                                    isTriggered: $viewModel.isInteractionTriggered,
                                    replayID: viewModel.interactionReplayID
                                )
                                .id("\(viewModel.selectedInteraction.id)-\(viewModel.iphoneDarkWallpaper)-\(viewModel.interactionReplayID)")

                                Spacer()

                                Text(L10n.stageString("micro.tap_hint", language: viewModel.language))
                                    .font(.system(size: DesignTokens.Typography.badgeSize, weight: .semibold))
                                    .foregroundStyle(theme.textPrimary)
                                    .padding(.horizontal, DesignTokens.Spacing.md)
                                    .padding(.vertical, DesignTokens.Spacing.sm)
                                    .background(theme.elevated.opacity(0.92), in: Capsule())
                                    .overlay(Capsule().stroke(theme.border, lineWidth: DesignTokens.Neumorphic.borderWidth))
                                    .padding(.bottom, DesignTokens.Spacing.xxl)
                            }
                            .padding(.horizontal, DesignTokens.Layout.cardPadding)
                        }
                    }
                }

                ChromeActionButton(
                    title: L10n.stageString("micro.replay", language: viewModel.language),
                    systemImage: "arrow.counterclockwise",
                    isProminent: true,
                    expands: true
                ) {
                    viewModel.replayInteraction()
                }
                .accessibilityIdentifier("interactions.replay")
            }
        }
    }

    @ViewBuilder
    private var iphoneWallpaperBackground: some View {
        if viewModel.project.useSolidBackground {
            ColorHexConverter.color(from: viewModel.project.customBackgroundHex)
        } else {
            let c1 = viewModel.activeColors.first ?? .blue
            let c2 = viewModel.activeColors.dropFirst().first ?? .cyan
            let bg = viewModel.windowChromeTheme(isDark: viewModel.iphoneDarkWallpaper).background
            ZStack {
                bg
                Circle()
                    .fill(c1.opacity(viewModel.iphoneDarkWallpaper ? 0.30 : 0.20))
                    .frame(width: 260, height: 260)
                    .blur(radius: 45)
                    .offset(x: -70, y: -150)
                Circle()
                    .fill(c2.opacity(viewModel.iphoneDarkWallpaper ? 0.25 : 0.18))
                    .frame(width: 240, height: 240)
                    .blur(radius: 45)
                    .offset(x: 80, y: 170)
            }
        }
    }

    private var interactionsCatalog: some View {
        StagePanel(padding: 0) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    HStack(spacing: DesignTokens.Spacing.md) {
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                            Text(L10n.stageFormat("micro.catalog_title", language: viewModel.language, MicroInteractionPreset.allPresets.count))
                                .font(.title3.bold())
                                .foregroundStyle(theme.textPrimary)
                            Text(L10n.stageString("micro.catalog_subtitle", language: viewModel.language))
                                .font(.caption)
                                .foregroundStyle(theme.textSecondary)
                        }
                        Spacer()
                        CatalogSearchField(
                            text: $searchText,
                            placeholder: L10n.stageString("micro.search", language: viewModel.language),
                            clearLabel: L10n.string("common.clear_search", language: viewModel.language)
                        )
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: DesignTokens.Spacing.sm) {
                            FilterChip(
                                title: L10n.stageString("micro.all_engines", language: viewModel.language),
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
                                title: L10n.stageFormat("micro.all_categories", language: viewModel.language, MicroInteractionPreset.allPresets.count),
                                isSelected: selectedCategory == nil
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedCategory = nil
                                }
                            }
                            ForEach(MicroInteractionPreset.Category.allCases) { category in
                                FilterChip(
                                    title: "\(category.localizedTitle(language: viewModel.language)) (\(MicroInteractionPreset.presets(in: category).count))",
                                    systemImage: category == .symbols ? "wand.and.stars" : nil,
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
                            interactionCard(preset)
                        }
                    }
                    .catalogGridContentInset()
                }
                .accessibilityIdentifier("interactions.catalog.scroll")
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

    private func interactionCard(_ preset: MicroInteractionPreset) -> some View {
        let isSelected = viewModel.selectedInteraction.id == preset.id
        return CatalogCard(isSelected: isSelected, minHeight: 128) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                viewModel.selectInteraction(preset)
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

                Text("\(preset.category.localizedTitle(language: viewModel.language)) • \(preset.sourceReference)")
                    .font(.system(size: DesignTokens.Typography.badgeSize, weight: .medium))
                    .foregroundStyle(theme.accentText)
                    .lineLimit(1)
            }
        }
        .accessibilityIdentifier("interactions.preset.\(preset.id)")
    }

}
