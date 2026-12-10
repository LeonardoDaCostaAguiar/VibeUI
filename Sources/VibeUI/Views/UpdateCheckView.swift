import SwiftUI

struct UpdateCheckView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @EnvironmentObject private var updateChecker: AppUpdateChecker
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 20) {
            statusContent
                .padding(16)
                .frame(maxWidth: .infinity)
                .neumorphicSurface(cornerRadius: 16, inset: true)

            Button {
                Task {
                    await updateChecker.checkForUpdates(language: viewModel.language)
                }
            } label: {
                if case .checking = updateChecker.state {
                    ProgressView()
                        .controlSize(.small)
                        .frame(maxWidth: .infinity)
                } else {
                    Label(L10n.string(updateChecker.state == .idle ? "updates.check_now" : "updates.check_again", language: viewModel.language), systemImage: "arrow.clockwise")
                        .font(.system(size: 13, weight: .semibold))
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.plain)
            .frame(height: 38)
            .contentShape(RoundedRectangle(cornerRadius: 12))
            .neumorphicSurface(cornerRadius: 12)
            .disabled(isChecking)
        }
        .padding(24)
        .frame(width: 380)
        .background(WorkspaceColors.background)
        .accessibilityIdentifier("updates.content")
    }

    @ViewBuilder
    private var statusContent: some View {
        switch updateChecker.state {
        case .idle:
            Label(L10n.string("updates.idle", language: viewModel.language), systemImage: "arrow.triangle.2.circlepath")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 72)
        case .checking:
            ProgressView(L10n.string("updates.checking", language: viewModel.language))
                .frame(maxWidth: .infinity, minHeight: 72)
        case .noUpdateAvailable:
            Label(L10n.string("updates.none", language: viewModel.language), systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .frame(maxWidth: .infinity, minHeight: 72)
        case let .upToDate(currentVersion, latestVersion):
            Label(
                L10n.format("updates.up_to_date", language: viewModel.language, currentVersion, latestVersion),
                systemImage: "checkmark.circle.fill"
            )
            .foregroundStyle(.green)
            .frame(maxWidth: .infinity, minHeight: 72)
        case let .updateAvailable(currentVersion, latestVersion, downloadURL):
            VStack(spacing: 10) {
                Label(
                    L10n.format("updates.available", language: viewModel.language, currentVersion, latestVersion),
                    systemImage: "arrow.down.circle.fill"
                )
                .foregroundStyle(WorkspaceColors.accent)
                Button(L10n.string("updates.download", language: viewModel.language)) {
                    openURL(downloadURL)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(WorkspaceColors.accent, in: Capsule())
                .foregroundStyle(WorkspaceColors.accentForeground)
                .neumorphicSurface(cornerRadius: 16)
            }
            .frame(maxWidth: .infinity, minHeight: 72)
        case let .failed(message):
            Label(
                L10n.format("updates.failed", language: viewModel.language, message),
                systemImage: "exclamationmark.triangle.fill"
            )
            .foregroundStyle(.orange)
            .frame(maxWidth: .infinity, minHeight: 72)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var isChecking: Bool {
        if case .checking = updateChecker.state {
            return true
        }
        return false
    }
}
