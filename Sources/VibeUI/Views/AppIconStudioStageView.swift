import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct AppIconStudioStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @State private var isImporterPresented = false
    @State private var isTargetedForDrop = false
    @State private var generatedVariants: GeneratedIconVariants?
    @State private var validationErrorMessage: String?
    @State private var isPlatformDialogPresented = false
    @State private var isProcessingIcon = false
    @State private var isExportingIconSet = false
    @State private var processingRequestID: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerSection

            if let error = validationErrorMessage {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                    Text(error)
                        .font(.subheadline.weight(.medium))
                    Spacer()
                }
                .padding(14)
                .background(Color.red.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.red.opacity(0.4), lineWidth: 1))
            }

            if let variants = generatedVariants {
                HStack(spacing: 18) {
                    iconPreviewCard(
                        title: L10n.string("icon.variant.original", language: viewModel.language),
                        subtitle: "1024 × 1024 px • PNG • sRGB",
                        image: variants.originalImage,
                        pngData: nil
                    )
                    iconPreviewCard(
                        title: L10n.string("icon.variant.dark", language: viewModel.language),
                        subtitle: L10n.string("icon.variant.dark.subtitle", language: viewModel.language),
                        image: variants.darkImage,
                        pngData: variants.darkPNGData,
                        suggestedFileName: "AppIcon-Dark-1024.png"
                    )
                    iconPreviewCard(
                        title: L10n.string("icon.variant.tinted", language: viewModel.language),
                        subtitle: L10n.string("icon.variant.tinted.subtitle", language: viewModel.language),
                        image: variants.tintedImage,
                        pngData: variants.tintedPNGData,
                        suggestedFileName: "AppIcon-Tinted-1024.png"
                    )
                }
                .frame(maxHeight: .infinity)
                iconSetExportControls
            } else if isProcessingIcon {
                ProgressView(L10n.string("icon.processing", language: viewModel.language))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                emptyDropZone
            }
        }
        .padding(18)
        .neumorphicSurface(cornerRadius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    isTargetedForDrop ? WorkspaceColors.accent : Color.primary.opacity(0.1),
                    lineWidth: isTargetedForDrop ? 2 : 1
                )
        )
        .dropDestination(for: URL.self) { urls, _ in
            handleDroppedURLs(urls)
        } isTargeted: { targeted in
            withAnimation(.easeInOut(duration: 0.15)) {
                isTargetedForDrop = targeted
            }
        }
        .dropDestination(for: Data.self) { items, _ in
            guard let data = items.first else { return false }
            return processSelectedData(data, fileExtension: "png")
        }
        .fileImporter(
            isPresented: $isImporterPresented,
            allowedContentTypes: [.png],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                processSelectedFile(url)
            }
        }
        .confirmationDialog(
            L10n.string("icon.export_platform", language: viewModel.language),
            isPresented: $isPlatformDialogPresented,
            titleVisibility: .visible
        ) {
            if let variants = generatedVariants {
                Button("macOS") { saveIconSet(variants, platform: .macOS) }
                Button("iOS") { saveIconSet(variants, platform: .iOS) }
            }
            Button(L10n.string("common.cancel", language: viewModel.language), role: .cancel) {}
        }
    }

    private var headerSection: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(L10n.string("icon.studio.title", language: viewModel.language))
                    .font(.title3.bold())
                    .accessibilityIdentifier("icons.studio-title")
                Text(L10n.string("icon.studio.subtitle", language: viewModel.language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                isImporterPresented = true
            } label: {
                Label(L10n.string("icon.select_file", language: viewModel.language), systemImage: "square.and.arrow.up")
                    .font(.caption.bold())
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(WorkspaceColors.accent, in: Capsule())
                    .foregroundStyle(WorkspaceColors.accentForeground)
            }
            .buttonStyle(.plain)
            .neumorphicSurface(cornerRadius: 18)
        }
    }

    private var emptyDropZone: some View {
        VStack(spacing: 14) {
            Image(systemName: isTargetedForDrop ? "arrow.down.doc.fill" : "app.badge.checkmark.fill")
                .font(.system(size: 52))
                .foregroundStyle(WorkspaceColors.accent)
                .scaleEffect(isTargetedForDrop ? 1.08 : 1.0)
            Text(L10n.string("icon.drop_zone.title", language: viewModel.language))
                .font(.headline)
                .accessibilityIdentifier("icons.drop-zone.title")
            Text(L10n.string("icon.drop_zone.subtitle", language: viewModel.language))
                .font(.caption)
                .foregroundStyle(.secondary)
            Button(L10n.string("icon.select_file", language: viewModel.language)) {
                isImporterPresented = true
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(WorkspaceColors.accent, in: Capsule())
            .foregroundStyle(WorkspaceColors.accentForeground)
            .neumorphicSurface(cornerRadius: 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            isTargetedForDrop ? WorkspaceColors.accent.opacity(0.10) : .clear,
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: isTargetedForDrop ? 2.2 : 1.5, dash: [8, 6])
                )
                .foregroundStyle(isTargetedForDrop ? WorkspaceColors.accent : Color.secondary.opacity(0.4))
        )
        .neumorphicSurface(cornerRadius: 18, inset: true)
    }

    private func iconPreviewCard(
        title: String,
        subtitle: String,
        image: NSImage,
        pngData: Data?,
        suggestedFileName: String = ""
    ) -> some View {
        VStack(spacing: 14) {
            Text(title)
                .font(.headline)

            Image(nsImage: image)
                .resizable()
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: 230, maxHeight: 230)
                .clipShape(RoundedRectangle(cornerRadius: 50, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 50, style: .continuous)
                        .stroke(.white.opacity(0.25), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.28), radius: 16, y: 8)

            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(.secondary)

            if let data = pngData {
                Button {
                    savePNG(data: data, defaultName: suggestedFileName)
                } label: {
                    Label(L10n.string("icon.save_png", language: viewModel.language), systemImage: "arrow.down.circle.fill")
                        .font(.caption.bold())
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(WorkspaceColors.accent, in: Capsule())
                        .foregroundStyle(WorkspaceColors.accentForeground)
                }
                .buttonStyle(.plain)
                .neumorphicSurface(cornerRadius: 16)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .neumorphicSurface(cornerRadius: 18)
    }

    private var iconSetExportControls: some View {
        HStack(spacing: 12) {
            Spacer()

            Button {
                isPlatformDialogPresented = true
            } label: {
                if isExportingIconSet {
                    ProgressView()
                } else {
                    Label(L10n.string("icon.export_set", language: viewModel.language), systemImage: "archivebox")
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(WorkspaceColors.accent, in: Capsule())
            .foregroundStyle(WorkspaceColors.accentForeground)
            .neumorphicSurface(cornerRadius: 16)
            .disabled(isExportingIconSet)
            .accessibilityIdentifier("icons.export-set")
        }
        .padding(.top, 4)
    }

    private func handleDroppedURLs(_ urls: [URL]) -> Bool {
        guard let pngURL = urls.first(where: { $0.pathExtension.lowercased() == "png" }) ?? urls.first else {
            validationErrorMessage = AppIconValidationError.notPNGFormat.message(for: viewModel.language)
            return false
        }
        processSelectedFile(pngURL)
        return true
    }

    private func processSelectedFile(_ url: URL) {
        let requestID = beginIconProcessing()
        DispatchQueue.global(qos: .userInitiated).async {
            let result = Result {
                let accessed = url.startAccessingSecurityScopedResource()
                defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                let data = try Data(contentsOf: url)
                let fileExtension = url.pathExtension.isEmpty ? "png" : url.pathExtension
                let variants = try AppIconVariantGenerator.validateAndGenerate(
                    from: data,
                    fileExtension: fileExtension
                )
                return variants
            }
            DispatchQueue.main.async {
                self.finishIconProcessing(result, requestID: requestID)
            }
        }
    }

    @discardableResult
    private func processSelectedData(_ data: Data, fileExtension: String) -> Bool {
        let requestID = beginIconProcessing()
        DispatchQueue.global(qos: .userInitiated).async {
            let result = Result {
                let variants = try AppIconVariantGenerator.validateAndGenerate(
                    from: data,
                    fileExtension: fileExtension
                )
                return variants
            }
            DispatchQueue.main.async {
                self.finishIconProcessing(result, requestID: requestID)
            }
        }
        return true
    }

    private func beginIconProcessing() -> UUID {
        let requestID = UUID()
        processingRequestID = requestID
        isProcessingIcon = true
        generatedVariants = nil
        validationErrorMessage = nil
        return requestID
    }

    private func finishIconProcessing(
        _ result: Result<GeneratedIconVariants, Error>,
        requestID: UUID
    ) {
        guard processingRequestID == requestID else { return }
        processingRequestID = nil
        isProcessingIcon = false

        switch result {
        case .success(let variants):
            generatedVariants = variants
            viewModel.showToast(L10n.string("icon.toast.generated", language: viewModel.language))
        case .failure(let error):
            validationErrorMessage = localizedMessage(for: error)
        }
    }

    private func localizedMessage(for error: Error) -> String {
        if let validationError = error as? AppIconValidationError {
            return validationError.message(for: viewModel.language)
        }
        return error.localizedDescription
    }

    private func savePNG(data: Data, defaultName: String) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.nameFieldStringValue = defaultName
        if panel.runModal() == .OK, let dest = panel.url {
            do {
                try data.write(to: dest, options: .atomic)
                viewModel.showToast(
                    L10n.format("icon.toast.saved", language: viewModel.language, defaultName)
                )
            } catch {
                validationErrorMessage = error.localizedDescription
            }
        }
    }

    private func saveIconSet(_ variants: GeneratedIconVariants, platform: AppIconSetPlatform) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.zip]
        panel.nameFieldStringValue = "icons.zip"
        guard panel.runModal() == .OK, let destination = panel.url else { return }

        isExportingIconSet = true
        DispatchQueue.global(qos: .userInitiated).async {
            let result = Result {
                let archive = try AppIconVariantGenerator.archiveData(for: variants, platform: platform)
                try archive.write(to: destination, options: .atomic)
            }
            DispatchQueue.main.async {
                self.isExportingIconSet = false
                switch result {
                case .success:
                    self.viewModel.showToast(L10n.string("icon.toast.zip_saved", language: self.viewModel.language))
                case .failure(let error):
                    self.validationErrorMessage = self.localizedMessage(for: error)
                }
            }
        }
    }
}

