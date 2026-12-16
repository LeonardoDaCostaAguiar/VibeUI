import SwiftUI
import UniformTypeIdentifiers
#if os(macOS)
import AppKit
#endif

enum ImagePreviewLayout {
    static let minimumPanelHeight: CGFloat = 190
    static let squarePanelHeight: CGFloat = 320
    static let portraitPanelHeight: CGFloat = 592
    static let containedPadding: CGFloat = 12
    static let squareTolerance: CGFloat = 0.05

    static func isSquare(width: CGFloat, height: CGFloat) -> Bool {
        guard width > 0, height > 0 else { return false }
        return abs(width / height - 1) <= squareTolerance
    }

    static func fillsPanelWidth(width: CGFloat, height: CGFloat) -> Bool {
        guard width > 0, height > 0 else { return false }
        return width / height > 1 + squareTolerance
    }

    static func containedPanelHeight(width: CGFloat, height: CGFloat) -> CGFloat {
        isSquare(width: width, height: height) ? squarePanelHeight : portraitPanelHeight
    }

    static func displayedSize(panelWidth: CGFloat, imageWidth: CGFloat, imageHeight: CGFloat) -> CGSize {
        guard panelWidth > 0, imageWidth > 0, imageHeight > 0 else { return .zero }
        if fillsPanelWidth(width: imageWidth, height: imageHeight) {
            let scale = panelWidth / imageWidth
            return CGSize(width: panelWidth, height: imageHeight * scale)
        }
        let maximumHeight = containedPanelHeight(width: imageWidth, height: imageHeight) - containedPadding * 2
        let scale = min((panelWidth - containedPadding * 2) / imageWidth, maximumHeight / imageHeight)
        return CGSize(width: imageWidth * scale, height: imageHeight * scale)
    }

    static func panelHeight(panelWidth: CGFloat, imageWidth: CGFloat, imageHeight: CGFloat) -> CGFloat {
        guard imageWidth > 0, imageHeight > 0 else { return minimumPanelHeight }
        if fillsPanelWidth(width: imageWidth, height: imageHeight) {
            return max(minimumPanelHeight, displayedSize(panelWidth: panelWidth, imageWidth: imageWidth, imageHeight: imageHeight).height)
        }
        return containedPanelHeight(width: imageWidth, height: imageHeight)
    }
}

struct ImageExtractionStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isImporterPresented = false
    @State private var isDropTargeted = false
    @State private var isExtractingImage = false

    private var extractedImage: Image? {
        #if os(macOS)
        guard let data = viewModel.extractedImageData, let image = NSImage(data: data) else { return nil }
        return Image(nsImage: image)
        #else
        return nil
        #endif
    }

    private var extractedImageSize: CGSize? {
        #if os(macOS)
        guard let data = viewModel.extractedImageData,
              let image = NSImage(data: data),
              image.size.width > 0,
              image.size.height > 0 else { return nil }
        return image.size
        #else
        return nil
        #endif
    }

    private var extractedImageFillsPanelWidth: Bool {
        guard let size = extractedImageSize else { return false }
        return ImagePreviewLayout.fillsPanelWidth(width: size.width, height: size.height)
    }

    private var extractedImagePanelHeight: CGFloat? {
        guard let size = extractedImageSize else { return ImagePreviewLayout.minimumPanelHeight }
        guard !extractedImageFillsPanelWidth else { return nil }
        return ImagePreviewLayout.containedPanelHeight(width: size.width, height: size.height)
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                header
                dropPanel
                extractedSection
            }
            .frame(maxWidth: 920, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(.bottom, DesignTokens.Spacing.lg)
        }
        .scrollClipDisabled()
        .overlay {
            if isExtractingImage {
                ZStack {
                    theme.background.opacity(0.55)
                    NeumorphicLoadingCard(
                        title: L10n.string("image.extracting", language: viewModel.language)
                    )
                }
                .transition(.opacity)
                .accessibilityIdentifier("image.extracting-overlay")
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: isExtractingImage)
        .fileImporter(
            isPresented: $isImporterPresented,
            allowedContentTypes: [.image],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                importImage(from: url)
            } else if case .failure(let error) = result {
                viewModel.showToast(L10n.format("file.import_failed", language: viewModel.language, error.localizedDescription))
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
            Text(L10n.string("image.extract_title", language: viewModel.language))
                .font(.title2.bold())
                .foregroundStyle(theme.textPrimary)
            Text(L10n.string("image.extract_description", language: viewModel.language))
                .font(.caption)
                .foregroundStyle(theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, DesignTokens.Spacing.xs)
    }

    private var dropPanel: some View {
        StagePanel {
            Button {
                isImporterPresented = true
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                        .fill((isDropTargeted ? theme.accent.opacity(DesignTokens.FillOpacity.medium) : theme.well)
                            .shadow(.inner(color: theme.neumorphicShadow.opacity(theme.neumorphicShadowOpacity), radius: DesignTokens.Neumorphic.insetShadowRadius, x: DesignTokens.Neumorphic.insetShadowOffset, y: DesignTokens.Neumorphic.insetShadowOffset))
                            .shadow(.inner(color: theme.neumorphicHighlight.opacity(theme.neumorphicInsetHighlightOpacity), radius: DesignTokens.Neumorphic.insetShadowRadius, x: -DesignTokens.Neumorphic.insetShadowOffset, y: -DesignTokens.Neumorphic.insetShadowOffset)))

                    if let extractedImage {
                        if extractedImageFillsPanelWidth, let size = extractedImageSize {
                            extractedImage
                                .resizable()
                                .interpolation(.high)
                                .aspectRatio(size.width / size.height, contentMode: .fit)
                                .frame(maxWidth: .infinity)
                                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                                        .fill(Color.clear.shadow(.inner(color: theme.neumorphicShadow.opacity(theme.neumorphicShadowOpacity), radius: DesignTokens.Neumorphic.insetShadowRadius, x: DesignTokens.Neumorphic.insetShadowOffset, y: DesignTokens.Neumorphic.insetShadowOffset)))
                                        .allowsHitTesting(false)
                                }
                                .accessibilityLabel(L10n.string("image.choose", language: viewModel.language))
                        } else {
                            extractedImage
                                .resizable()
                                .interpolation(.high)
                                .aspectRatio(contentMode: .fit)
                                .padding(DesignTokens.Spacing.md)
                                .accessibilityLabel(L10n.string("image.choose", language: viewModel.language))
                        }
                    } else {
                        VStack(spacing: DesignTokens.Spacing.sm) {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 32, weight: .medium))
                                .foregroundStyle(theme.accentText)
                            Text(L10n.string("image.choose", language: viewModel.language))
                                .font(.headline)
                                .foregroundStyle(theme.textPrimary)
                            Text(L10n.string("image.formats", language: viewModel.language))
                                .font(.caption)
                                .foregroundStyle(theme.textSecondary)
                        }
                        .padding(DesignTokens.Spacing.lg)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: extractedImage != nil && extractedImageFillsPanelWidth ? ImagePreviewLayout.minimumPanelHeight : nil)
                .frame(height: extractedImagePanelHeight)
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                        .strokeBorder(
                            isDropTargeted ? theme.accent : theme.border,
                            style: StrokeStyle(lineWidth: isDropTargeted ? 2 : 1, dash: extractedImage == nil ? [7, 5] : [])
                        )
                )
                .contentShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(isExtractingImage)
            .accessibilityIdentifier("image.drop-panel")
            .dropDestination(for: URL.self) { urls, _ in
                guard let url = urls.first else { return false }
                return importImage(from: url)
            } isTargeted: { targeted in
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.15)) {
                    isDropTargeted = targeted
                }
            }
        }
    }

    @ViewBuilder
    private var extractedSection: some View {
        if viewModel.extractedImageColors.isEmpty {
            StagePanel {
                VStack(spacing: DesignTokens.Spacing.sm) {
                    Image(systemName: "photo")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(theme.textSecondary)
                    Text(L10n.string("image.no_image.title", language: viewModel.language))
                        .font(.headline)
                        .foregroundStyle(theme.textPrimary)
                    Text(L10n.string("image.no_image.description", language: viewModel.language))
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, DesignTokens.Spacing.lg)
            }
        } else {
            StagePanel {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    HStack(spacing: DesignTokens.Spacing.md) {
                        Text(L10n.string("image.extracted_palette", language: viewModel.language))
                            .font(.headline)
                            .foregroundStyle(theme.textPrimary)
                        Spacer()
                        BadgeChip(
                            title: L10n.format("image.extracted_count", language: viewModel.language, viewModel.extractedImageColors.count),
                            tintText: theme.accentText
                        )
                    }

                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 150, maximum: 220), spacing: DesignTokens.Spacing.sm)],
                        alignment: .leading,
                        spacing: DesignTokens.Spacing.sm
                    ) {
                        ForEach(viewModel.extractedImageColors) { color in
                            HStack(spacing: DesignTokens.Spacing.sm) {
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous)
                                    .fill(ColorHexConverter.color(from: color.hex))
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous)
                                            .stroke(theme.border.opacity(0.35), lineWidth: DesignTokens.Neumorphic.borderWidth)
                                    )
                                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                                    Text(L10n.format("image.color_number", language: viewModel.language, color.number))
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(theme.textPrimary)
                                        .lineLimit(1)
                                    Text(color.hex)
                                        .font(CodeFont.make(size: DesignTokens.Typography.badgeSize))
                                        .foregroundStyle(theme.textSecondary)
                                        .lineLimit(1)
                                }
                                Spacer(minLength: DesignTokens.Spacing.xs)
                            }
                            .padding(DesignTokens.Spacing.sm)
                            .neumorphicSurface(shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous), fill: theme.card, depth: .card)
                        }
                    }

                    if viewModel.hasPendingExtractedPalette {
                        ChromeActionButton(
                            title: L10n.string("image.apply_palette", language: viewModel.language),
                            systemImage: "paintpalette.fill",
                            isProminent: true
                        ) {
                            viewModel.applyPendingExtractedPalette()
                        }
                        .accessibilityIdentifier("image.apply-palette")
                    }

                    ChromeActionButton(
                        title: L10n.string("mode.palette", language: viewModel.language),
                        systemImage: "paintpalette.fill",
                        isProminent: !viewModel.hasPendingExtractedPalette
                    ) {
                        viewModel.selectedMode = .palette
                    }
                }
            }
        }
    }

    @discardableResult
    private func importImage(from url: URL) -> Bool {
        guard !isExtractingImage else { return false }
        isExtractingImage = true
        Task { @MainActor in
            defer { isExtractingImage = false }
            let result = await Task.detached(priority: .userInitiated) { () -> ImageExtractionOutcome in
                let accessed = url.startAccessingSecurityScopedResource()
                defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                do {
                    let data = try Data(contentsOf: url)
                    guard let tokens = KMeansLabExtractor.extractPalette(from: data) else {
                        return .unreadableImage
                    }
                    return .extracted(tokens: tokens, imageData: data)
                } catch {
                    return .readFailed(error.localizedDescription)
                }
            }.value

            switch result {
            case .extracted(let tokens, let imageData):
                viewModel.previewExtractedImagePalette(tokens: tokens, imageData: imageData)
            case .unreadableImage:
                viewModel.showToast(L10n.string("image.error", language: viewModel.language))
            case .readFailed(let message):
                viewModel.showToast(L10n.format("image.read_failed", language: viewModel.language, message))
            }
        }
        return true
    }
}

private enum ImageExtractionOutcome: Sendable {
    case extracted(tokens: [ColorToken], imageData: Data)
    case unreadableImage
    case readFailed(String)
}

struct FontsStageView: View {
    private enum PreviewLayout {
        static let phoneScaleBoost: CGFloat = 1.05
        static let surfaceCardBaseWidth: CGFloat = 448
        static let surfaceCardChromeWidth: CGFloat = DesignTokens.Spacing.md * 3
        static let surfaceCardWidth: CGFloat = (surfaceCardBaseWidth - surfaceCardChromeWidth)
            * phoneScaleBoost + surfaceCardChromeWidth
        static let stackedSurfaceCardMaxWidth: CGFloat = 520 * phoneScaleBoost
        static let phonesBaseHeight: CGFloat = 420
        static let phonesHeight: CGFloat = phonesBaseHeight * phoneScaleBoost
        static let sampleEditorBaseMinWidth: CGFloat = 320
        static let sampleEditorMinWidth: CGFloat = sampleEditorBaseMinWidth
            - (surfaceCardWidth - surfaceCardBaseWidth)
        static let sampleEditorHeight: CGFloat = 470
            + phonesBaseHeight * (phoneScaleBoost - 1)
    }

    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sampleText = ""
    @State private var fontSize: Double = 24
    @State private var isDropTargeted = false
    @State private var isImporterPresented = false

    private var defaultSample: String {
        L10n.string("fonts.sample", language: viewModel.language)
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                header
                dropPanel
                previewCard
            }
            .frame(maxWidth: 1240, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(.bottom, DesignTokens.Spacing.lg)
        }
        .onAppear {
            if sampleText.isEmpty {
                sampleText = defaultSample
            }
        }
        .onChange(of: viewModel.language) { oldLanguage, newLanguage in
            if sampleText == L10n.string("fonts.sample", language: oldLanguage) || sampleText.isEmpty {
                sampleText = L10n.string("fonts.sample", language: newLanguage)
            }
        }
        .scrollClipDisabled()
        .fileImporter(
            isPresented: $isImporterPresented,
            allowedContentTypes: [.font],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                applyFont(from: url)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: DesignTokens.Spacing.md) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(L10n.string("fonts.title", language: viewModel.language))
                    .font(.title2.bold())
                    .foregroundStyle(theme.textPrimary)
                Text(L10n.string("mode.fonts.subtitle", language: viewModel.language))
                    .font(.caption)
                    .foregroundStyle(theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if viewModel.loadedCustomFont != nil {
                ChromeActionButton(
                    title: L10n.string("common.remove", language: viewModel.language),
                    systemImage: "trash"
                ) {
                    viewModel.removeCustomFont()
                }
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.xs)
    }

    private var dropPanel: some View {
        StagePanel {
            VStack(spacing: DesignTokens.Spacing.md) {
                VStack(spacing: DesignTokens.Spacing.sm) {
                    Image(systemName: viewModel.loadedCustomFont == nil ? "text.badge.plus" : "textformat")
                        .font(.system(size: 40, weight: .medium))
                        .foregroundStyle(theme.accentText)
                        .symbolEffect(.bounce, value: viewModel.loadedCustomFont?.postScriptName)
                    Text(viewModel.loadedCustomFont.map {
                        L10n.format("fonts.loaded", language: viewModel.language, $0.displayName)
                    } ?? L10n.string("fonts.drop_here", language: viewModel.language))
                        .font(.headline)
                        .foregroundStyle(theme.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .padding(.horizontal, DesignTokens.Spacing.md)
                .frame(height: DesignTokens.Layout.fontPanelHeight)
                .frame(maxWidth: .infinity)
                .neumorphicSurface(
                    shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous),
                    fill: isDropTargeted ? theme.accent.opacity(DesignTokens.FillOpacity.medium) : theme.well,
                    depth: .inset
                )
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                        .strokeBorder(
                            isDropTargeted ? theme.accent : theme.border,
                            style: StrokeStyle(lineWidth: isDropTargeted ? 2 : 1, dash: [7, 5])
                        )
                )
                .scaleEffect(reduceMotion ? 1 : (isDropTargeted ? 1.01 : 1))
                .animation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.76), value: isDropTargeted)
                .onDrop(of: [.fileURL], isTargeted: $isDropTargeted) { providers in
                    handleFontDrop(providers)
                }
                .accessibilityIdentifier("fonts.drop-target")

                ChromeActionButton(
                    title: L10n.string("fonts.choose", language: viewModel.language),
                    systemImage: "textformat",
                    isProminent: true
                ) {
                    isImporterPresented = true
                }
            }
        }
    }

    private var previewCard: some View {
        StagePanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                HStack(spacing: DesignTokens.Spacing.md) {
                    Text(L10n.string("fonts.text_size", language: viewModel.language))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.textSecondary)
                        .lineLimit(1)
                    NeumorphicSlider(
                        value: $fontSize,
                        range: 12...48,
                        step: 1,
                        accessibilityLabel: L10n.string("fonts.text_size", language: viewModel.language),
                        accessibilityValueText: "\(Int(fontSize)) pt"
                    )
                    .accessibilityIdentifier("fonts.text-size-slider")
                    Text("\(Int(fontSize)) pt")
                        .font(CodeFont.make(size: DesignTokens.Typography.codeSize))
                        .foregroundStyle(theme.textPrimary)
                        .frame(width: 52, alignment: .center)
                        .padding(.vertical, DesignTokens.Spacing.xs)
                        .neumorphicSurface(
                            shape: Capsule(),
                            fill: theme.well,
                            depth: .inset
                        )
                }
                .padding(.horizontal, DesignTokens.Spacing.md)
                .padding(.vertical, DesignTokens.Spacing.sm)
                .neumorphicSurface(
                    shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
                    fill: theme.well,
                    depth: .inset
                )

                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: DesignTokens.Spacing.lg) {
                        sampleEditor
                            .frame(minWidth: PreviewLayout.sampleEditorMinWidth, maxWidth: .infinity)
                        surfaceHierarchyCard
                            .frame(width: PreviewLayout.surfaceCardWidth)
                    }
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                        sampleEditor
                        surfaceHierarchyCard
                            .frame(maxWidth: PreviewLayout.stackedSurfaceCardMaxWidth)
                    }
                }
            }
        }
    }

    private var sampleEditor: some View {
        TextEditor(text: $sampleText)
            .font(VariableFontLoader.makeFont(loadedFont: viewModel.loadedCustomFont, size: CGFloat(fontSize)))
            .id(viewModel.loadedCustomFont?.postScriptName ?? "system-font")
            .foregroundStyle(theme.textPrimary)
            .scrollContentBackground(.hidden)
            .padding(DesignTokens.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(height: PreviewLayout.sampleEditorHeight)
            .neumorphicSurface(shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous), fill: theme.well, depth: .inset)
            .accessibilityIdentifier("fonts.sample-editor")
    }

    private var surfaceHierarchyCard: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            Label(L10n.string("surface.hierarchy_title", language: viewModel.language), systemImage: "square.3.layers.3d")
                .font(.headline)
                .foregroundStyle(theme.textPrimary)
            HStack(spacing: DesignTokens.Spacing.md) {
                ProportionalIPhoneSurfacePreview(viewModel: viewModel, isDark: false)
                ProportionalIPhoneSurfacePreview(viewModel: viewModel, isDark: true)
            }
            .frame(height: PreviewLayout.phonesHeight)
            .id(viewModel.loadedCustomFont?.postScriptName ?? "system")
            .animation(.easeInOut(duration: 0.22), value: viewModel.project.stateSignature)
        }
        .padding(DesignTokens.Spacing.md)
        .neumorphicSurface(shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous), fill: theme.card, depth: .card)
        .accessibilityIdentifier("fonts.surface-hierarchy")
    }

    private func handleFontDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first(where: { $0.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) }) else {
            return false
        }
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, error in
            if let error {
                Task { @MainActor in
                    viewModel.showToast(L10n.format("fonts.drop_receive_failed", language: viewModel.language, error.localizedDescription))
                }
                return
            }
            let url: URL?
            if let value = item as? URL {
                url = value
            } else if let data = item as? Data {
                url = URL(dataRepresentation: data, relativeTo: nil)
            } else {
                url = nil
            }
            guard let url else {
                Task { @MainActor in
                    viewModel.showToast(L10n.string("fonts.drop_register_failed", language: viewModel.language))
                }
                return
            }
            Task { @MainActor in
                applyFont(from: url)
            }
        }
        return true
    }

    private func applyFont(from url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        guard let font = VariableFontLoader.loadFont(from: url) else {
            viewModel.showToast(L10n.string("fonts.apply_failed", language: viewModel.language))
            return
        }
        viewModel.applyCustomFont(font)
        viewModel.showToast(L10n.format("fonts.applied", language: viewModel.language, font.displayName))
    }
}
