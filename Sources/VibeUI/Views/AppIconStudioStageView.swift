import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct AppIconStudioStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme
    @State private var isImporterPresented = false
    @State private var isTargetedForDrop = false
    @State private var generatedVariants: GeneratedIconVariants?
    @State private var validationErrorMessage: String?
    @State private var isExportConfirmationPresented = false

    var body: some View {
        StagePanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                headerSection

                if let error = validationErrorMessage {
                    HStack(spacing: DesignTokens.Spacing.md) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(theme.errorText)
                        Text(error)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(theme.textPrimary)
                        Spacer()
                    }
                    .padding(DesignTokens.Layout.cardPadding)
                    .neumorphicSurface(shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous), fill: theme.card, depth: .card, borderColor: theme.errorText.opacity(DesignTokens.BorderOpacity.strong), borderWidth: 1)
                }

                if let variants = generatedVariants {
                    HStack(spacing: DesignTokens.Spacing.lg) {
                        iconPreviewCard(
                            title: L10n.string("icon.variant.original", language: viewModel.language),
                            subtitle: "1024 × 1024 px • PNG • sRGB",
                            image: variants.originalImage,
                            pngData: variants.originalPNGData,
                            suggestedFileName: "AppIcon-Original-1024.png"
                        )
                        iconPreviewCard(
                            title: L10n.string("icon.variant.dark", language: viewModel.language),
                            subtitle: "#151515–#252525 • 1024×1024 • sRGB",
                            image: variants.darkImage,
                            pngData: variants.darkPNGData,
                            suggestedFileName: "AppIcon-Dark-1024.png"
                        )
                        iconPreviewCard(
                            title: L10n.string("icon.variant.tinted", language: viewModel.language),
                            subtitle: "Grayscale (#000 / #555 / #AAA / #FFF)",
                            image: variants.tintedImage,
                            pngData: variants.tintedPNGData,
                            suggestedFileName: "AppIcon-Tinted-1024.png"
                        )
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    emptyDropZone
                }
            }
        }
        .overlay {
            if isTargetedForDrop {
                RoundedRectangle(cornerRadius: DesignTokens.Radius.panel, style: .continuous)
                    .stroke(theme.accent, lineWidth: 2)
            }
        }
        .dropDestination(for: URL.self) { urls, _ in
            handleDroppedURLs(urls)
        } isTargeted: { targeted in
            withAnimation(.easeInOut(duration: 0.15)) {
                isTargetedForDrop = targeted
            }
        }
        .dropDestination(for: Data.self) { items, _ in
            guard let data = items.first else { return false }
            let pngSignature: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]
            guard [UInt8](data.prefix(8)) == pngSignature else {
                validationErrorMessage = AppIconValidationError.notPNGFormat.message(for: viewModel.language)
                return false
            }
            return processSelectedData(data, fileName: "DroppedIcon.png", fileExtension: "png")
        }
        .fileImporter(
            isPresented: $isImporterPresented,
            allowedContentTypes: [.png],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                processSelectedFile(url)
            } else if case .failure(let error) = result,
                      (error as NSError).code != NSUserCancelledError {
                validationErrorMessage = localizedMessage(for: error)
            }
        }
    }

    private var headerSection: some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(L10n.string("icon.studio.title", language: viewModel.language))
                    .font(.title3.bold())
                    .foregroundStyle(theme.textPrimary)
                Text(L10n.string("icon.studio.subtitle", language: viewModel.language))
                    .font(.caption)
                    .foregroundStyle(theme.textSecondary)
            }

            Spacer()

            ChromeActionButton(
                title: L10n.string("icon.export_set", language: viewModel.language),
                systemImage: "square.and.arrow.down.on.square",
                isProminent: generatedVariants != nil
            ) {
                isExportConfirmationPresented = true
            }
            .disabled(generatedVariants == nil)
            .opacity(generatedVariants == nil ? 0.55 : 1)
            .help(generatedVariants == nil ? L10n.string("icon.export_disabled_hint", language: viewModel.language) : L10n.string("icon.export_set", language: viewModel.language))
            .accessibilityIdentifier("icons.export-set")
            .confirmationDialog(
                L10n.string("icon.export_confirm.title", language: viewModel.language),
                isPresented: $isExportConfirmationPresented,
                titleVisibility: .visible
            ) {
                Button(L10n.string("icon.export_macos", language: viewModel.language)) {
                    exportIconSet(platform: .macOS)
                }
                .accessibilityIdentifier("icons.export-macos")
                Button(L10n.string("icon.export_ios", language: viewModel.language)) {
                    exportIconSet(platform: .iOS)
                }
                .accessibilityIdentifier("icons.export-ios")
                Button(L10n.string("common.cancel", language: viewModel.language), role: .cancel) {}
            } message: {
                Text(exportConfirmationMessage)
            }

            ChromeActionButton(
                title: L10n.string("icon.select_file", language: viewModel.language),
                systemImage: "square.and.arrow.up",
                isProminent: true
            ) {
                isImporterPresented = true
            }
        }
    }

    private var emptyDropZone: some View {
        VStack(spacing: DesignTokens.Spacing.lg) {
            Image(systemName: isTargetedForDrop ? "arrow.down.doc.fill" : "app.badge.checkmark.fill")
                .font(.system(size: 52))
                .foregroundStyle(theme.accentText)
                .scaleEffect(isTargetedForDrop ? 1.08 : 1.0)
            Text(L10n.string("icon.drop_zone.title", language: viewModel.language))
                .accessibilityIdentifier("icons.drop-zone.title")
                .font(.headline)
                .foregroundStyle(theme.textPrimary)
            Text(L10n.string("icon.drop_zone.subtitle", language: viewModel.language))
                .font(.caption)
                .foregroundStyle(theme.textSecondary)
            ChromeActionButton(
                title: L10n.string("icon.select_file", language: viewModel.language),
                systemImage: "square.and.arrow.up",
                isProminent: true
            ) {
                isImporterPresented = true
            }
        }
        .padding(DesignTokens.Spacing.xxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .neumorphicSurface(
            shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous),
            fill: isTargetedForDrop ? theme.accent.opacity(DesignTokens.FillOpacity.medium) : theme.well,
            depth: .inset
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: isTargetedForDrop ? 2 : 1, dash: [8, 6])
                )
                .foregroundStyle(isTargetedForDrop ? theme.accent : theme.border)
        )
    }

    private func iconPreviewCard(
        title: String,
        subtitle: String,
        image: NSImage,
        pngData: Data?,
        suggestedFileName: String = ""
    ) -> some View {
        CatalogCard {
            VStack(spacing: DesignTokens.Spacing.lg) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(theme.textPrimary)

                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: 230, maxHeight: 230)
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.panel, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: DesignTokens.Radius.panel, style: .continuous)
                            .stroke(theme.border.opacity(0.35), lineWidth: DesignTokens.Neumorphic.borderWidth)
                    )
                    .shadow(color: theme.neumorphicShadow.opacity(theme.neumorphicShadowOpacity), radius: DesignTokens.Neumorphic.cardShadowRadius, x: DesignTokens.Neumorphic.cardShadowOffset, y: DesignTokens.Neumorphic.cardShadowOffset)
                    .shadow(color: theme.neumorphicHighlight.opacity(theme.neumorphicHighlightOpacity), radius: DesignTokens.Neumorphic.cardShadowRadius, x: -DesignTokens.Neumorphic.cardShadowOffset, y: -DesignTokens.Neumorphic.cardShadowOffset)

                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(theme.textSecondary)
                    .multilineTextAlignment(.center)

                if let data = pngData {
                    ChromeActionButton(
                        title: L10n.string("icon.save_png", language: viewModel.language),
                        systemImage: "arrow.down.circle.fill",
                        isProminent: true
                    ) {
                        savePNG(data: data, defaultName: suggestedFileName)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func handleDroppedURLs(_ urls: [URL]) -> Bool {
        guard let pngURL = urls.first(where: { $0.pathExtension.lowercased() == "png" }) else {
            validationErrorMessage = AppIconValidationError.notPNGFormat.message(for: viewModel.language)
            return false
        }
        processSelectedFile(pngURL)
        return generatedVariants != nil
    }

    private func processSelectedFile(_ url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }

        do {
            let data = try Data(contentsOf: url)
            let ext = url.pathExtension.isEmpty ? "png" : url.pathExtension
            _ = processSelectedData(data, fileName: url.lastPathComponent, fileExtension: ext)
        } catch {
            generatedVariants = nil
            validationErrorMessage = localizedMessage(for: error)
        }
    }

    @discardableResult
    private func processSelectedData(_ data: Data, fileName: String, fileExtension: String) -> Bool {
        do {
            let variants = try AppIconVariantGenerator.validateAndGenerate(
                from: data,
                fileExtension: fileExtension
            )
            validationErrorMessage = nil
            generatedVariants = variants
            viewModel.showToast(L10n.string("icon.toast.generated", language: viewModel.language))
            return true
        } catch {
            generatedVariants = nil
            validationErrorMessage = localizedMessage(for: error)
            return false
        }
    }

    private func localizedMessage(for error: Error) -> String {
        if let validationError = error as? AppIconValidationError {
            return validationError.message(for: viewModel.language)
        }
        return error.localizedDescription
    }

    private var exportConfirmationMessage: String {
        let macOS = L10n.format(
            "icon.export_confirm.message",
            language: viewModel.language,
            AppIconExportPlatform.macOS.displayName,
            AppIconExportPlatform.macOS.entries.count
        )
        let iOS = L10n.format(
            "icon.export_confirm.message",
            language: viewModel.language,
            AppIconExportPlatform.iOS.displayName,
            AppIconExportPlatform.iOS.entries.count
        )
        return macOS + "\n" + iOS
    }

    private func exportIconSet(platform: AppIconExportPlatform) {
        guard let variants = generatedVariants else { return }
        do {
            let data = try AppIconVariantGenerator.exportSetData(platform: platform, variants: variants)
            let defaultName = "AppIcon-\(platform.displayName).zip"
            let panel = NSSavePanel()
            panel.allowedContentTypes = [.zip]
            panel.nameFieldStringValue = defaultName
            if panel.runModal() == .OK, let dest = panel.url {
                try data.write(to: dest)
                viewModel.showToast(L10n.format("icon.toast.saved", language: viewModel.language, defaultName))
            }
        } catch {
            validationErrorMessage = localizedMessage(for: error)
        }
    }

    private func savePNG(data: Data, defaultName: String) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.nameFieldStringValue = defaultName
        if panel.runModal() == .OK, let dest = panel.url {
            do {
                try data.write(to: dest)
                viewModel.showToast(
                    L10n.format("icon.toast.saved", language: viewModel.language, defaultName)
                )
            } catch {
                validationErrorMessage = localizedMessage(for: error)
            }
        }
    }
}

