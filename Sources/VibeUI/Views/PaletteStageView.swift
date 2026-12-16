import SwiftUI

struct PaletteStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var externalSearchQuery: String = ""
    @State private var selectedCategoryFilter: TokenCategoryFilter = .all
    @State private var selectedPaletteCollection: PaletteCollection = .renewed

    private var filteredTokens: [ColorToken] {
        viewModel.project.tokens.filter { token in
            let matchesCat = selectedCategoryFilter.matches(token.role)
            let matchesQuery = externalSearchQuery.isEmpty
                || token.name.localizedCaseInsensitiveContains(externalSearchQuery)
                || token.localizedDisplayName(viewModel.language).localizedCaseInsensitiveContains(externalSearchQuery)
                || token.lightHex.localizedCaseInsensitiveContains(externalSearchQuery)
                || token.darkHex.localizedCaseInsensitiveContains(externalSearchQuery)
            return matchesCat && matchesQuery
        }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(spacing: DesignTokens.Spacing.lg) {
                topPaletteComparisonSection
                SwiftUICodeInspectorSection(
                    title: L10n.string("palette.code_title", language: viewModel.language),
                    subtitle: L10n.string("palette.code_subtitle", language: viewModel.language),
                    code: viewModel.swiftUIPaletteCode,
                    copyButtonLabel: L10n.string("palette.copy_palette", language: viewModel.language),
                    toastMessage: L10n.string("palette.toast_copied", language: viewModel.language),
                    maxCodeHeight: 240
                )
            }
            .padding(.bottom, DesignTokens.Spacing.lg)
        }
        .scrollClipDisabled()
        .onChange(of: viewModel.language) { _, _ in
            selectedCategoryFilter = .all
        }
        .onAppear {
            if let applied = appliedPreset {
                selectedPaletteCollection = applied.collection
            }
        }
    }

    private var topPaletteComparisonSection: some View {
        StagePanel(padding: 0) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    headerBar
                    quickPresetPalettesBar
                    categoryFilterBar
                }
                .catalogPanelHeaderInset()

                tokenGrid
            }
        }
    }

    private var headerBar: some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(viewModel.project.title)
                    .font(.title3.bold())
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityIdentifier("workspace.active-palette")
                Text(L10n.string("palette.subtitle", language: viewModel.language))
                    .font(.caption)
                    .foregroundStyle(theme.textSecondary)
            }

            Spacer()

            ChromeActionButton(
                title: L10n.string("palette.generate_dark", language: viewModel.language),
                systemImage: "moon.stars.fill",
                isProminent: true
            ) {
                viewModel.synthesizeDarkFromLight()
            }

            ChromeActionButton(
                title: L10n.string("palette.generate_light", language: viewModel.language),
                systemImage: "sun.max.fill"
            ) {
                viewModel.synthesizeLightFromDark()
            }
        }
    }

    private var appliedPreset: PresetPalette? {
        PresetPalettes.all.first { preset in
            preset.title == viewModel.project.title && preset.project.tokens == viewModel.project.tokens
        }
    }

    private func isApplied(_ preset: PresetPalette) -> Bool {
        appliedPreset?.id == preset.id
    }

    private var paletteCountLabel: String {
        let total = PresetPalettes.all.count
        let renewed = PresetPalettes.renewed.count
        let classic = PresetPalettes.classic.count
        switch viewModel.language {
        case .ptBR:
            return "\(total) paletas · \(renewed) novas + \(classic) clássicas"
        case .en:
            return "\(total) palettes · \(renewed) new + \(classic) classic"
        case .es:
            return "\(total) paletas · \(renewed) nuevas + \(classic) clásicas"
        }
    }

    private var quickPresetPalettesBar: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            HStack(alignment: .center, spacing: DesignTokens.Spacing.md) {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(L10n.string("palette.quick_palettes", language: viewModel.language))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(theme.textPrimary)
                    Text(paletteCountLabel)
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                }

                Spacer()

                paletteCollectionSegmentedControl
            }

            LazyVGrid(columns: DesignTokens.Layout.paletteColumns, spacing: DesignTokens.Spacing.md) {
                ForEach(PresetPalettes.palettes(in: selectedPaletteCollection)) { preset in
                    presetPaletteCard(preset)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("palette.presets-grid")
        }
    }

    private var paletteCollectionSegmentedControl: some View {
        HStack(spacing: DesignTokens.Spacing.xs) {
            ForEach(PaletteCollection.allCases) { collection in
                paletteCollectionSegment(collection)
            }
        }
        .padding(DesignTokens.Spacing.xs)
        .neumorphicSurface(shape: Capsule(), fill: theme.well, depth: .inset)
    }

    private func paletteCollectionSegment(_ collection: PaletteCollection) -> some View {
        let isSelected = selectedPaletteCollection == collection
        return Button {
            if reduceMotion {
                selectedPaletteCollection = collection
            } else {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                    selectedPaletteCollection = collection
                }
            }
        } label: {
            HStack(spacing: DesignTokens.Spacing.sm) {
                Text(collection.localizedTitle(language: viewModel.language))
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                Text("\(PresetPalettes.palettes(in: collection).count)")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(isSelected ? theme.accentText : theme.textSecondary)
                    .padding(.horizontal, DesignTokens.Spacing.sm)
                    .padding(.vertical, DesignTokens.Spacing.xs)
                    .neumorphicSurface(shape: Capsule(), fill: theme.well, depth: .inset)
            }
            .foregroundStyle(isSelected ? theme.textPrimary : theme.textSecondary)
            .padding(.horizontal, DesignTokens.Spacing.md)
            .frame(minWidth: DesignTokens.Layout.paletteSegmentMinWidth, minHeight: DesignTokens.Layout.paletteSegmentHeight)
            .background {
                if isSelected {
                    Capsule()
                        .fill(theme.card)
                        .shadow(color: theme.neumorphicShadow.opacity(theme.neumorphicShadowOpacity), radius: DesignTokens.Neumorphic.controlShadowRadius, x: DesignTokens.Neumorphic.controlShadowOffset, y: DesignTokens.Neumorphic.controlShadowOffset)
                        .shadow(color: theme.neumorphicHighlight.opacity(theme.neumorphicHighlightOpacity), radius: DesignTokens.Neumorphic.controlShadowRadius, x: -DesignTokens.Neumorphic.controlShadowOffset, y: -DesignTokens.Neumorphic.controlShadowOffset)
                }
            }
            .overlay {
                if isSelected {
                    Capsule()
                        .stroke(theme.border.opacity(0.35), lineWidth: DesignTokens.Neumorphic.borderWidth)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(MotionPressButtonStyle())
        .accessibilityIdentifier("palette.collection.\(collection.rawValue)")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private func presetPaletteCard(_ preset: PresetPalette) -> some View {
        let applied = isApplied(preset)
        return CatalogCard(isSelected: applied, minHeight: DesignTokens.Layout.paletteCardMinHeight, action: {
            if reduceMotion {
                viewModel.applyPresetPalette(preset)
            } else {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                    viewModel.applyPresetPalette(preset)
                }
            }
        }) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                paletteSwatchStrip(preset)

                HStack(spacing: DesignTokens.Spacing.sm) {
                    Text(preset.title)
                        .font(.system(size: DesignTokens.Typography.paletteNameSize, weight: .semibold))
                        .foregroundStyle(theme.textPrimary)
                        .lineLimit(1)

                    Spacer(minLength: DesignTokens.Spacing.xs)

                    if applied {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: DesignTokens.Typography.paletteNameSize, weight: .semibold))
                            .foregroundStyle(theme.accentText)
                    }
                }

                Text(preset.localizedDescription(language: viewModel.language))
                    .font(.caption2)
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, minHeight: DesignTokens.Typography.paletteDescriptionHeight, alignment: .topLeading)
            }
        }
        .help(preset.localizedDescription(language: viewModel.language))
        .accessibilityIdentifier("palette.preset.\(preset.id)")
        .accessibilityLabel("\(preset.title), \(preset.collection.localizedTitle(language: viewModel.language)), \(preset.localizedDescription(language: viewModel.language))")
    }

    private func paletteSwatchStrip(_ preset: PresetPalette) -> some View {
        let roles: [ColorToken.TokenRole] = [.primary, .secondary, .accent, .background]
        return HStack(spacing: 0) {
            ForEach(roles, id: \.self) { role in
                Rectangle()
                    .fill(preset.project.tokens.first { $0.role == role }?.color(forDarkMode: viewModel.forceDarkAppearance) ?? theme.card)
                    .frame(maxWidth: .infinity, minHeight: DesignTokens.Layout.paletteSwatchHeight, maxHeight: DesignTokens.Layout.paletteSwatchHeight)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous)
                .stroke(theme.border.opacity(0.35), lineWidth: DesignTokens.Neumorphic.borderWidth)
        )
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                ForEach(TokenCategoryFilter.allCases) { filter in
                    FilterChip(
                        title: filter.localizedTitle(viewModel.language),
                        isSelected: selectedCategoryFilter == filter
                    ) {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedCategoryFilter = filter
                        }
                    }
                }
            }
            .padding(.horizontal, DesignTokens.Layout.chipScrollInset)
        }
    }

    private var tokenGrid: some View {
        tokenCardGrid(filteredTokens)
            .catalogGridContentInset()
            .overlay {
                if filteredTokens.isEmpty {
                    Text(L10n.string("palette.empty", language: viewModel.language))
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                        .padding(.vertical, DesignTokens.Spacing.xxl)
                }
            }
    }

    private func tokenCardGrid(_ tokens: [ColorToken]) -> some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 280, maximum: 360), spacing: DesignTokens.Layout.gridSpacing)],
            spacing: DesignTokens.Layout.gridSpacing
        ) {
            ForEach(tokens) { token in
                DualThemeTokenCardView(
                    token: token,
                    categoryTitle: token.role.category.localizedTitle(viewModel.language),
                    language: viewModel.language,
                    isSelected: viewModel.selectedTokenID == token.id,
                    onSelect: { viewModel.selectedTokenID = token.id },
                    onSyncDark: { viewModel.synthesizeDarkFromLight(for: token.id) }
                )
            }
        }
    }

}

private struct DualThemeTokenCardView: View {
    @Environment(\.windowChromeTheme) private var theme
    let token: ColorToken
    let categoryTitle: String
    let language: AppLanguage
    let isSelected: Bool
    let onSelect: () -> Void
    let onSyncDark: () -> Void

    var body: some View {
        let lightOklch = token.lightOklch
        let darkOklch = token.darkOklch

        return CatalogCard(isSelected: isSelected) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                HStack(spacing: DesignTokens.Spacing.sm) {
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                        Text(token.localizedDisplayName(language))
                            .font(.subheadline.bold())
                            .foregroundStyle(theme.textPrimary)
                            .lineLimit(1)
                        Text(categoryTitle)
                            .font(.system(size: DesignTokens.Typography.badgeSize, weight: .semibold))
                            .foregroundStyle(theme.accentText)
                    }

                    Spacer()

                    IconButton(
                        systemImage: "arrow.triangle.2.circlepath",
                        label: L10n.string("palette.sync_dark", language: language)
                    ) {
                        onSyncDark()
                    }
                }

                HStack(spacing: 0) {
                    swatchHalf(
                        label: L10n.string("palette.column.light", language: language),
                        systemImage: "sun.max.fill",
                        hex: token.lightHex,
                        lightnessPercent: lightOklch.l * 100,
                        chroma: lightOklch.c,
                        background: token.lightColor
                    )

                    Rectangle()
                        .fill(theme.border)
                        .frame(width: 1, height: 92)

                    swatchHalf(
                        label: L10n.string("palette.column.dark", language: language),
                        systemImage: "moon.fill",
                        hex: token.darkHex,
                        lightnessPercent: darkOklch.l * 100,
                        chroma: darkOklch.c,
                        background: token.darkColor
                    )
                }
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous)
                        .stroke(theme.border, lineWidth: 1)
                )
            }
        }
        .onTapGesture(perform: onSelect)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private func swatchHalf(
        label: String,
        systemImage: String,
        hex: String,
        lightnessPercent: Double,
        chroma: Double,
        background: Color
    ) -> some View {
        let rgb = ColorHexConverter.rgb(from: hex)
        let luminance = 0.2126 * rgb.r + 0.7152 * rgb.g + 0.0722 * rgb.b
        let chipBackground = luminance > 0.6 ? Color.black.opacity(0.62) : Color.white.opacity(0.88)
        let chipForeground = luminance > 0.6 ? Color.white : Color.black

        return VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            HStack {
                Label(label, systemImage: systemImage)
                    .font(.system(size: DesignTokens.Typography.badgeSize, weight: .bold))
                    .padding(.horizontal, DesignTokens.Spacing.sm)
                    .padding(.vertical, DesignTokens.Spacing.xs)
                    .background(chipBackground, in: Capsule())
                    .foregroundStyle(chipForeground)
                Spacer()
            }
            Spacer()
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(hex)
                    .font(.system(size: DesignTokens.Typography.captionSize, weight: .bold, design: .monospaced))
                Text(L10n.format("surface.oklch_values", language: language, lightnessPercent, chroma))
                    .font(.system(size: DesignTokens.Typography.badgeSize, design: .monospaced))
            }
            .padding(.horizontal, DesignTokens.Spacing.sm)
            .padding(.vertical, DesignTokens.Spacing.xs)
            .background(chipBackground, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous))
            .foregroundStyle(chipForeground)
        }
        .padding(DesignTokens.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: 92)
        .background(background)
    }
}
