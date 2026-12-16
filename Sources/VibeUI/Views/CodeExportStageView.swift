import SwiftUI

struct CodeExportStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme

    var body: some View {
        StagePanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(L10n.string("export.title", language: viewModel.language))
                        .font(.title3.bold())
                        .foregroundStyle(theme.textPrimary)

                    Text(subtitleText)
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: DesignTokens.Spacing.md) {
                        formatSegmentedControl
                            .frame(width: 540)

                        Spacer(minLength: 0)

                        copyButton
                    }

                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                        formatSegmentedControl
                            .frame(maxWidth: .infinity)

                        copyButton
                    }
                }

                JetBrainsCodeBlock(code: viewModel.generatedCode)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private var formatSegmentedControl: some View {
        NeumorphicSegmentedControl(
            selection: $viewModel.exportFormat,
            options: ExportFormat.allCases.map { format in
                (value: format, title: format.rawValue)
            },
            accessibilityLabel: L10n.string("export.format", language: viewModel.language)
        )
        .accessibilityIdentifier("export.format-picker")
    }

    private var copyButton: some View {
        ChromeActionButton(
            title: copyButtonTitle,
            systemImage: "doc.on.doc",
            isProminent: true
        ) {
            viewModel.copyGeneratedCode()
        }
        .accessibilityIdentifier("export.copy-code")
    }

    private var subtitleText: String {
        L10n.format(
            "export.subtitle",
            language: viewModel.language,
            viewModel.project.title,
            viewModel.selectedAnimation.localizedTitle(language: viewModel.language),
            viewModel.selectedInteraction.localizedTitle(language: viewModel.language)
        )
    }

    private var copyButtonTitle: String {
        L10n.format(
            "export.copy_format",
            language: viewModel.language,
            viewModel.exportFormat.rawValue
        )
    }
}
