import SwiftUI

struct HelpView: View {
    @EnvironmentObject private var viewModel: StudioViewModel

    private let sections: [(String, String)] = [
        ("help.palette", "help.palette.detail"),
        ("help.color_meter", "help.color_meter.detail"),
        ("help.image", "help.image.detail"),
        ("help.fonts", "help.fonts.detail"),
        ("help.animations", "help.animations.detail"),
        ("help.interactions", "help.interactions.detail"),
        ("help.transitions", "help.transitions.detail"),
        ("help.map", "help.map.detail"),
        ("help.icons", "help.icons.detail"),
        ("help.export", "help.export.detail"),
        ("help.projects", "help.projects.detail"),
        ("help.updates", "help.updates.detail")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(L10n.string("help.title", language: viewModel.language))
                        .font(.system(size: 24, weight: .bold))
                    Text(L10n.string("help.subtitle", language: viewModel.language))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                ForEach(sections, id: \.0) { titleKey, detailKey in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L10n.string(titleKey, language: viewModel.language))
                            .font(.headline)
                        Text(L10n.string(detailKey, language: viewModel.language))
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .neumorphicSurface(cornerRadius: 12)
                }
            }
            .padding(22)
        }
        .background(WorkspaceColors.background)
        .frame(minWidth: 560, minHeight: 560)
        .accessibilityIdentifier("help.content")
    }
}
