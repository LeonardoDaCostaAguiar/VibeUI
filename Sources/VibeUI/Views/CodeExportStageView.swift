import SwiftUI

struct CodeExportStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.string("export.title", language: viewModel.language))
                        .font(.title3.bold())

                    Text(subtitleText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Picker(L10n.string("export.format", language: viewModel.language), selection: $viewModel.exportFormat) {
                    ForEach(ExportFormat.allCases) { format in
                        Text(format.rawValue).tag(format)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 320)

                Button {
                    viewModel.copyGeneratedCode()
                } label: {
                    Label(copyButtonTitle, systemImage: "doc.on.doc")
                        .font(.caption.bold())
                }
                .buttonStyle(WorkspaceNeumorphicButtonStyle(
                    background: WorkspaceColors.accent,
                    foreground: WorkspaceColors.accentForeground
                ))
                .accessibilityIdentifier("export.copy-code")
            }

            ScrollView([.vertical, .horizontal], showsIndicators: true) {
                Text(viewModel.generatedCode)
                    .font(CodeFont.make(size: NSFont.preferredFont(forTextStyle: .callout).pointSize))
                    .contentTransition(.opacity)
                    .animation(.easeInOut(duration: 0.2), value: viewModel.generatedCode)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(18)
                    .textSelection(.enabled)
            }
            .background(Color.black.opacity(0.82), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .foregroundStyle(Color(red: 0.90, green: 0.94, blue: 1.0))
            .codeUpdateAnimation(for: viewModel.generatedCode, cornerRadius: 16)
        }
        .padding(18)
        .neumorphicSurface(cornerRadius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.primary.opacity(0.1), lineWidth: 1)
        )
    }

    private var subtitleText: String {
        L10n.format(
            "export.subtitle",
            language: viewModel.language,
            viewModel.selectedAnimation.title,
            viewModel.selectedInteraction.title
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

