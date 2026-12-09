import SwiftUI
import AppKit

enum AboutLinks {
    static let donation = URL(string: "https://ko-fi.com/T8K82BKSOF")!
    static let repository = URL(string: "https://github.com/LeonardoDaCostaAguiar/VibeUI")!
}

struct AboutView: View {
    @EnvironmentObject private var viewModel: StudioViewModel

    var body: some View {
        VStack(spacing: 18) {
            Image("AboutArtwork", bundle: AppResourceBundle.bundle)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 112, height: 112)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(color: .purple.opacity(0.22), radius: 18, y: 8)

            VStack(spacing: 5) {
                Text("VibeUI")
                    .font(.system(size: 23, weight: .bold))
                Text(L10n.string("about.tagline", language: viewModel.language))
                    .font(.subheadline.weight(.semibold))
                    .padding(.top, 5)
                Text(L10n.format(
                    "about.version",
                    language: viewModel.language,
                    AppUpdateChecker.installedVersion ?? "1.0"
                ))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text(L10n.stageString("about.description", language: viewModel.language))
                    .font(.system(size: 13))
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 4) {
                    Text(L10n.string("about.created_by", language: viewModel.language))
                        .foregroundStyle(.secondary)
                    Text("Leonardo da Costa Aguiar")
                        .fontWeight(.bold)
                }
                .font(.system(size: 12))
                .padding(.top, 10)
            }
            .padding(16)
            .neumorphicSurface(cornerRadius: 16, inset: true)
            .frame(maxWidth: 390, alignment: .leading)

            VStack(spacing: 10) {
                Link(destination: AboutLinks.donation) {
                    Label(L10n.string("about.support", language: viewModel.language), systemImage: "cup.and.saucer.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .contentShape(RoundedRectangle(cornerRadius: 12))
                        .neumorphicSurface(cornerRadius: 12)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("about.support-link")

                Link(destination: AboutLinks.repository) {
                    HStack(spacing: 8) {
                        Image(systemName: "chevron.left.forwardslash.chevron.right")
                        Text("GitHub")
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .contentShape(RoundedRectangle(cornerRadius: 12))
                    .neumorphicSurface(cornerRadius: 12)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("about.github-link")
            }
            .frame(maxWidth: 280)
        }
        .padding(28)
        .frame(width: 450)
        .background(WorkspaceColors.background)
    }

}

#Preview {
    AboutView()
        .environmentObject(StudioViewModel())
}

