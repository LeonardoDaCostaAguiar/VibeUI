import SwiftUI
import AppKit

private enum AboutLinks {
    static let donation = URL(string: "https://ko-fi.com/T8K82BKSOF")!
    static let repository = URL(string: "https://github.com/LeonardoDaCostaAguiar/VibeUI")!
}

struct AboutView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isSupportHovered = false
    @State private var isRepositoryHovered = false
    @FocusState private var isSupportFocused: Bool
    @FocusState private var isRepositoryFocused: Bool

    private var theme: WindowChromeTheme {
        viewModel.windowChromeTheme
    }

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.lg) {
            Image("AboutArtwork", bundle: AppResourceBundle.bundle)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 112, height: 112)
                .shadow(color: theme.accent.opacity(DesignTokens.BorderOpacity.medium), radius: DesignTokens.Shadow.toastRadius, y: DesignTokens.Shadow.toastYOffset)
                .accessibilityHidden(true)

            VStack(spacing: DesignTokens.Spacing.xs) {
                Text("VibeUI")
                    .font(.system(size: 23, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)
                Text(L10n.string("about.tagline", language: viewModel.language))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.textPrimary)
                Text(L10n.format(
                    "about.version",
                    language: viewModel.language,
                    AppUpdateChecker.installedVersion ?? "2.0.0"
                ))
                    .font(.subheadline)
                    .foregroundStyle(theme.textSecondary)
            }

            VStack(spacing: DesignTokens.Spacing.sm) {
                Text(L10n.stageString("about.description", language: viewModel.language))
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
                .foregroundStyle(theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: DesignTokens.Spacing.xs) {
                    Text(L10n.string("about.created_by", language: viewModel.language))
                        .foregroundStyle(theme.textSecondary)
                    Text("Leonardo da Costa Aguiar")
                        .fontWeight(.bold)
                        .foregroundStyle(theme.textPrimary)
                }
                .font(.caption)
            }
            .frame(maxWidth: 390)

            VStack(spacing: DesignTokens.Spacing.sm) {
                Link(destination: AboutLinks.donation) {
                    HStack(spacing: DesignTokens.Spacing.sm) {
                        Image(systemName: "cup.and.saucer.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(theme.accentText)
                        Text(L10n.string("about.support", language: viewModel.language))
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                        Image(systemName: "heart.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(theme.errorText)
                    }
                    .foregroundStyle(theme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .padding(.horizontal, DesignTokens.Spacing.md)
                    .neumorphicSurface(
                        shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous),
                        fill: isSupportHovered ? theme.elevated : theme.card,
                        depth: .card,
                        borderColor: (isSupportHovered || isSupportFocused) ? theme.accent : theme.border,
                        borderWidth: isSupportFocused ? DesignTokens.Neumorphic.selectedBorderWidth : nil,
                        isLifted: isSupportHovered
                    )
                    .scaleEffect(reduceMotion ? 1 : (isSupportHovered ? 1.015 : 1))
                    .contentShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
                }
                .buttonStyle(MotionPressButtonStyle())
                .pointingHandCursorOnHover { hovering in
                    isSupportHovered = hovering
                }
                .focusable()
                .focused($isSupportFocused)
                .animation(reduceMotion ? nil : .spring(response: 0.26, dampingFraction: 0.78), value: isSupportHovered)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.15), value: isSupportFocused)
                .help(L10n.string("about.support", language: viewModel.language))
                .accessibilityLabel(L10n.string("about.support", language: viewModel.language))
                .accessibilityIdentifier("about.support")
                .onDisappear {
                    if isSupportHovered {
                        isSupportHovered = false
                        #if os(macOS)
                        NSCursor.pop()
                        #endif
                    }
                }

                Link(destination: AboutLinks.repository) {
                    HStack(spacing: DesignTokens.Spacing.sm) {
                        if let mark = AppResourceBundle.bundle.url(forResource: "github-mark", withExtension: "png"),
                           let image = NSImage(contentsOf: mark) {
                            Image(nsImage: image)
                                .renderingMode(.template)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 16, height: 16)
                                .foregroundStyle(theme.textPrimary)
                        }
                        Text("GitHub")
                    }
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(theme.textPrimary)
                        .neumorphicSurface(
                            shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous),
                            fill: isRepositoryHovered ? theme.elevated : theme.card,
                            depth: .control,
                            borderColor: (isRepositoryHovered || isRepositoryFocused) ? theme.accent : theme.border,
                            borderWidth: isRepositoryFocused ? DesignTokens.Neumorphic.selectedBorderWidth : nil,
                            isLifted: isRepositoryHovered
                        )
                        .contentShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
                }
                .buttonStyle(MotionPressButtonStyle())
                .pointingHandCursorOnHover { hovering in
                    isRepositoryHovered = hovering
                }
                .focusable()
                .focused($isRepositoryFocused)
                .accessibilityIdentifier("about.github")
                .onDisappear {
                    if isRepositoryHovered {
                        isRepositoryHovered = false
                        #if os(macOS)
                        NSCursor.pop()
                        #endif
                    }
                }
            }
            .frame(maxWidth: 280)
        }
        .padding(DesignTokens.Spacing.xxl)
        .frame(width: 450)
        .background(theme.background.ignoresSafeArea())
        .environment(\.windowChromeTheme, theme)
        .animation(reduceMotion ? nil : .easeInOut(duration: DesignTokens.Motion.themeTransitionDuration), value: theme)
    }
}


#Preview {
    AboutView()
        .environmentObject(StudioViewModel())
}
