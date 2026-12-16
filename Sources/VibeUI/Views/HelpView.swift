import SwiftUI

struct HelpView: View {
    @EnvironmentObject private var viewModel: StudioViewModel

    private var theme: WindowChromeTheme {
        viewModel.windowChromeTheme
    }

    private let sections: [(String, String, String)] = [
        ("help.palette", "help.palette.detail", "paintpalette.fill"),
        ("help.color_meter", "help.color_meter.detail", "eyedropper"),
        ("help.image", "help.image.detail", "photo.on.rectangle.angled"),
        ("help.fonts", "help.fonts.detail", "textformat"),
        ("help.animations", "help.animations.detail", "play.fill"),
        ("help.interactions", "help.interactions.detail", "sparkles"),
        ("help.transitions", "help.transitions.detail", "arrow.left.arrow.right"),
        ("help.map", "help.map.detail", "map.fill"),
        ("help.icons", "help.icons.detail", "square.grid.2x2.fill"),
        ("help.export", "help.export.detail", "curlybraces"),
        ("help.projects", "help.projects.detail", "folder.fill"),
        ("help.updates", "help.updates.detail", "arrow.triangle.2.circlepath")
    ]

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(L10n.string("help.title", language: viewModel.language))
                        .font(.title2.bold())
                        .foregroundStyle(theme.textPrimary)
                    Text(L10n.string("help.subtitle", language: viewModel.language))
                        .font(.callout)
                        .foregroundStyle(theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, DesignTokens.Spacing.xs)

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 260, maximum: 340), spacing: DesignTokens.Spacing.md, alignment: .top)],
                    alignment: .leading,
                    spacing: DesignTokens.Spacing.md
                ) {
                    ForEach(sections, id: \.0) { titleKey, detailKey, systemImage in
                        CatalogCard {
                            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                                HStack(spacing: DesignTokens.Spacing.sm) {
                                    Image(systemName: systemImage)
                                        .font(.system(size: 13, weight: .semibold))
                                        .frame(width: DesignTokens.HitTarget.minimum, height: DesignTokens.HitTarget.minimum)
                                        .background(
                                            theme.accent.opacity(DesignTokens.FillOpacity.medium),
                                            in: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous)
                                        )
                                        .foregroundStyle(theme.accentText)
                                    Text(L10n.string(titleKey, language: viewModel.language))
                                        .font(.headline)
                                        .foregroundStyle(theme.textPrimary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Text(L10n.string(detailKey, language: viewModel.language))
                                    .font(.callout)
                                    .foregroundStyle(theme.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .topLeading)
                        }
                    }
                }
            }
            .padding(DesignTokens.Layout.panelPadding)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(theme.background.ignoresSafeArea())
        .environment(\.windowChromeTheme, theme)
        .frame(minWidth: 560, minHeight: 560)
        .accessibilityIdentifier("help.content")
    }
}
