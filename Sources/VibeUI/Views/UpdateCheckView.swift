import SwiftUI

struct UpdateCheckView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @EnvironmentObject private var updateChecker: AppUpdateChecker
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var theme: WindowChromeTheme {
        viewModel.windowChromeTheme
    }

    private var isChecking: Bool {
        if case .checking = updateChecker.state {
            return true
        }
        return false
    }

    private var hasResult: Bool {
        switch updateChecker.state {
        case .idle, .checking:
            return false
        case .noUpdateAvailable, .upToDate, .updateAvailable, .failed:
            return true
        }
    }

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.lg) {
            statusCard

            if !isChecking {
                ChromeActionButton(
                    title: L10n.string(updateChecker.state == .idle ? "updates.check_now" : "updates.check_again", language: viewModel.language),
                    systemImage: "arrow.clockwise",
                    isProminent: true,
                    expands: true
                ) {
                    Task {
                        await updateChecker.checkForUpdates(language: viewModel.language)
                    }
                }
                .accessibilityIdentifier("updates.check")
                .transition(.opacity)
            }

            if hasResult {
                ChromeActionButton(
                    title: L10n.string("updates.ok", language: viewModel.language),
                    systemImage: "checkmark",
                    expands: true
                ) {
                    dismiss()
                }
                .accessibilityIdentifier("updates.ok")
                .keyboardShortcut(.defaultAction)
                .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: isChecking)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: hasResult)
        .padding(DesignTokens.Layout.panelPadding)
        .frame(width: 420)
        .background(theme.background.ignoresSafeArea())
        .environment(\.windowChromeTheme, theme)
        .accessibilityIdentifier("updates.content")
    }

    private var statusCard: some View {
        StagePanel {
            VStack(spacing: DesignTokens.Spacing.md) {
                statusIcon
                statusText
                if case let .updateAvailable(_, _, downloadURL) = updateChecker.state {
                    ChromeActionButton(
                        title: L10n.string("updates.download", language: viewModel.language),
                        systemImage: "arrow.down.circle.fill",
                        isProminent: true
                    ) {
                        openURL(downloadURL)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 132)
            .padding(.vertical, DesignTokens.Spacing.sm)
        }
    }

    @ViewBuilder
    private var statusIcon: some View {
        ZStack {
            Circle()
                .fill(theme.well)
                .frame(width: 56, height: 56)
                .overlay(Circle().stroke(theme.border, lineWidth: 1))
            if isChecking {
                ProgressView()
                    .controlSize(.small)
            } else {
                Image(systemName: statusSymbol)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(statusColor)
            }
        }
        .accessibilityHidden(true)
    }

    private var statusSymbol: String {
        switch updateChecker.state {
        case .idle, .checking:
            return "arrow.triangle.2.circlepath"
        case .noUpdateAvailable, .upToDate:
            return "checkmark.circle.fill"
        case .updateAvailable:
            return "arrow.down.circle.fill"
        case .failed:
            return "exclamationmark.triangle.fill"
        }
    }

    private var statusColor: Color {
        switch updateChecker.state {
        case .idle, .checking:
            return theme.textSecondary
        case .noUpdateAvailable, .upToDate:
            return theme.successText
        case .updateAvailable:
            return theme.accentText
        case .failed:
            return theme.warningText
        }
    }

    @ViewBuilder
    private var statusText: some View {
        switch updateChecker.state {
        case .idle:
            statusLabel(L10n.string("updates.idle", language: viewModel.language))
        case .checking:
            statusLabel(L10n.string("updates.checking", language: viewModel.language))
        case .noUpdateAvailable:
            statusLabel(L10n.string("updates.none", language: viewModel.language))
        case let .upToDate(currentVersion, latestVersion):
            statusLabel(L10n.format("updates.up_to_date", language: viewModel.language, currentVersion, latestVersion))
        case let .updateAvailable(currentVersion, latestVersion, _):
            statusLabel(L10n.format("updates.available", language: viewModel.language, currentVersion, latestVersion))
        case let .failed(message):
            statusLabel(L10n.format("updates.failed", language: viewModel.language, message))
        }
    }

    private func statusLabel(_ text: String) -> some View {
        Text(text)
            .accessibilityLabel(text)
            .accessibilityIdentifier(isChecking ? "updates.checking" : "updates.status")
            .font(.callout.weight(.semibold))
            .foregroundStyle(theme.textPrimary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }
}
