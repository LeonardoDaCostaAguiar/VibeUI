import SwiftUI
import CoreText
import UniformTypeIdentifiers
#if os(macOS)
import AppKit
#endif

struct PaletteWCAGStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    var externalSearchQuery: String = ""
    @State private var selectedCategoryFilter: TokenCategoryFilter = .all

    private var filteredTokens: [ColorToken] {
        viewModel.visiblePaletteTokens.filter { token in
            let matchesCat = selectedCategoryFilter.matches(token.role)
            let matchesQuery = externalSearchQuery.isEmpty
                || token.name.localizedCaseInsensitiveContains(externalSearchQuery)
                || token.lightHex.localizedCaseInsensitiveContains(externalSearchQuery)
                || token.darkHex.localizedCaseInsensitiveContains(externalSearchQuery)
            return matchesCat && matchesQuery
        }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(spacing: 16) {
                paletteHeader
                presetPaletteGrid
                randomPaletteAction
                tokenPaletteSection
                livePalettePreview
                SwiftUICodeInspectorSection(
                    title: L10n.string("palette.code_title", language: viewModel.language),
                    subtitle: L10n.string("palette.code_subtitle", language: viewModel.language),
                    code: viewModel.swiftUIPaletteCode,
                    copyButtonLabel: L10n.string("palette.copy_palette", language: viewModel.language),
                    toastMessage: L10n.string("palette.toast_copied", language: viewModel.language),
                    maxCodeHeight: 240
                )
            }
            .padding(18)
        }
        .onChange(of: viewModel.language) { _, _ in
            selectedCategoryFilter = .all
        }
    }

    private var paletteHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 3) {
                Text(L10n.string("palette.title", language: viewModel.language))
                    .font(.system(size: 23, weight: .bold))
                Text(viewModel.project.title + " · \(viewModel.visiblePaletteTokens.count) tokens")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    private var presetPaletteGrid: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(L10n.string("palette.presets_title", language: viewModel.language))
                .font(.subheadline.weight(.bold))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 9), count: 7), spacing: 9) {
                ForEach(StudioPalettePreset.all) { preset in
                    Button {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            viewModel.applyPresetPalette(preset)
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 7) {
                            HStack(spacing: 3) {
                                ForEach([ColorToken.TokenRole.secondary, .accent, .accent2, .background], id: \.self) { role in
                                    let hex = preset.colors[role]?.dark ?? "#30343B"
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(ColorHexConverter.color(from: hex))
                                        .frame(height: 17)
                                }
                            }
                            Text(preset.localizedName(viewModel.language))
                                .font(.caption.weight(.bold))
                                .lineLimit(2)
                                .minimumScaleFactor(0.8)
                            Text(preset.localizedDescription(viewModel.language))
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        .padding(9)
                        .frame(maxWidth: .infinity, minHeight: 102, maxHeight: 102, alignment: .topLeading)
                        .neumorphicSurface(cornerRadius: 11)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier(
                        "palette.preset.\(preset.name.lowercased().replacingOccurrences(of: " ", with: "-"))"
                    )
                }
            }
            .padding(.vertical, 1)
            .accessibilityIdentifier("palette.presets-grid")
        }
    }

    private var randomPaletteAction: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.randomizePalette()
                }
            } label: {
                Label(L10n.string("palette.randomize", language: viewModel.language), systemImage: "shuffle")
                    .font(.system(size: 14.3, weight: .bold))
                    .padding(.horizontal, 15)
                    .padding(.vertical, 9)
                    .foregroundStyle(.white)
                    .background(ColorHexConverter.color(from: viewModel.selectedToken?.darkHex ?? "#FF6B3D"), in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
        }
        .padding(11)
        .neumorphicSurface(cornerRadius: 12)
    }

    private var tokenPaletteSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(L10n.string("palette.tokens_title", language: viewModel.language))
                    .font(.subheadline.weight(.bold))
                Spacer()
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(TokenCategoryFilter.allCases) { filter in
                            CategoryFilterPill(
                                title: filter.localizedTitle(viewModel.language),
                                isSelected: selectedCategoryFilter == filter
                            ) {
                                selectedCategoryFilter = filter
                            }
                        }
                    }
                }
                .frame(maxWidth: 410)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 210, maximum: 340), spacing: 9)], spacing: 9) {
                ForEach(filteredTokens) { token in
                    DualThemeTokenCardView(
                        token: token,
                        categoryTitle: token.role.category.localizedTitle(viewModel.language),
                        isSelected: viewModel.selectedTokenID == token.id,
                        onSelect: { viewModel.selectedTokenID = token.id },
                        onSyncDark: { viewModel.synthesizeDarkFromLight(for: token.id) }
                    )
                }
            }
        }
    }

    private var livePalettePreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.string("palette.live_preview_title", language: viewModel.language))
                        .font(.subheadline.weight(.bold))
                    Text(L10n.string("palette.live_preview_description", language: viewModel.language))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Label(L10n.string("palette.new_badge", language: viewModel.language), systemImage: "sparkle")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(WorkspaceColors.accent.opacity(0.14), in: Capsule())
            }
            HStack(spacing: 9) {
                Button(L10n.string("palette.primary_action", language: viewModel.language)) {}
                    .buttonStyle(.borderedProminent)
                    .tint(viewModel.resolvedSurfaceColor(for: .accent, isDark: viewModel.forceDarkAppearance))
                Button(L10n.string("palette.secondary_action", language: viewModel.language)) {}
                    .buttonStyle(.bordered)
                ForEach([ColorToken.TokenRole.success, .warning, .error], id: \.self) { role in
                    Text(role.localizedName(viewModel.language))
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(viewModel.resolvedSurfaceColor(for: role, isDark: viewModel.forceDarkAppearance).opacity(0.18), in: Capsule())
                        .foregroundStyle(viewModel.resolvedSurfaceColor(for: role, isDark: viewModel.forceDarkAppearance))
                }
            }
            ProgressView(value: 0.68)
                .tint(viewModel.resolvedSurfaceColor(for: .accent2, isDark: viewModel.forceDarkAppearance))
        }
        .padding(14)
        .neumorphicSurface(cornerRadius: 14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.primary.opacity(0.10)))
    }

    private var topPaletteComparisonSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerBar
            quickPresetPalettesBar
            categoryFilterBar
            tokenGrid
        }
        .padding(16)
        .neumorphicSurface(cornerRadius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.primary.opacity(0.14), lineWidth: 1)
        )
    }

    private var headerBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.project.title)
                    .font(.title3.bold())
                Text(L10n.string("palette.subtitle", language: viewModel.language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                viewModel.synthesizeDarkFromLight()
            } label: {
                Label(L10n.string("palette.generate_dark", language: viewModel.language), systemImage: "moon.stars.fill")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(WorkspaceColors.accent.opacity(0.16), in: Capsule())
                    .foregroundStyle(WorkspaceColors.accent)
            }
            .buttonStyle(.plain)

            Button {
                viewModel.synthesizeLightFromDark()
            } label: {
                Label(L10n.string("palette.generate_light", language: viewModel.language), systemImage: "sun.max.fill")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.primary.opacity(0.08), in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var quickPresetPalettesBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Text(L10n.string("palette.quick_palettes", language: viewModel.language))
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)

                ForEach(StudioPalettePreset.all) { preset in
                    Button {
                        viewModel.applyPresetPalette(preset)
                    } label: {
                        HStack(spacing: 4) {
                            ForEach([ColorToken.TokenRole.secondary, .accent], id: \.self) { role in
                                Circle().fill(ColorHexConverter.color(from: preset.colors[role]?.dark ?? "#777777")).frame(width: 8, height: 8)
                            }
                            Text(preset.name).font(.caption2.weight(.semibold))
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(.primary.opacity(0.06), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func presetPaletteChip(title: String, seed: String, secondary: String, accent: String) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                viewModel.applyPresetPalette(title: title, seedHex: seed, secondaryHex: secondary, accentHex: accent)
            }
        } label: {
            HStack(spacing: 5) {
                Circle()
                    .fill(ColorHexConverter.color(from: seed))
                    .frame(width: 8, height: 8)
                Circle()
                    .fill(ColorHexConverter.color(from: secondary))
                    .frame(width: 8, height: 8)
                Text(title)
                    .font(.caption2.weight(.semibold))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.primary.opacity(0.06), in: Capsule())
            .overlay(Capsule().stroke(.primary.opacity(0.1), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TokenCategoryFilter.allCases) { filter in
                    CategoryFilterPill(
                        title: filter.localizedTitle(viewModel.language),
                        isSelected: selectedCategoryFilter == filter
                    ) {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedCategoryFilter = filter
                        }
                    }
                }
            }
        }
    }

    private var tokenGrid: some View {
        ScrollView(.vertical, showsIndicators: true) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 270, maximum: 360), spacing: 12)], spacing: 12) {
                ForEach(filteredTokens) { token in
                    DualThemeTokenCardView(
                        token: token,
                        categoryTitle: token.role.category.localizedTitle(viewModel.language),
                        isSelected: viewModel.selectedTokenID == token.id,
                        onSelect: { viewModel.selectedTokenID = token.id },
                        onSyncDark: { viewModel.synthesizeDarkFromLight(for: token.id) }
                    )
                }
            }
            .padding(.trailing, 4)
            .overlay {
                if filteredTokens.isEmpty {
                    Text(L10n.string("wcag.empty", language: viewModel.language))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 28)
                }
            }
        }
        .frame(minHeight: 160, maxHeight: 280)
    }

    private var hierarchyAndTypographySection: some View {
        surfaceHierarchyComparisonCard
            .frame(minHeight: 460, idealHeight: 540)
    }

    private var surfaceHierarchyComparisonCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(L10n.string("palette.surface_hierarchy", language: viewModel.language), systemImage: "square.3.layers.3d")
                    .font(.headline)
                Spacer()
                Text("Rev #\(viewModel.project.revision)")
                    .font(.system(size: 10, weight: .bold, design: .default))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(WorkspaceColors.accent.opacity(0.16), in: Capsule())
                    .foregroundStyle(WorkspaceColors.accent)
            }

            HStack(spacing: 12) {
                ProportionalIPhoneSurfacePreview(viewModel: viewModel, isDark: false)
                ProportionalIPhoneSurfacePreview(viewModel: viewModel, isDark: true)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .id("\(viewModel.project.stateSignature)-\(viewModel.loadedCustomFont?.postScriptName ?? "system")")
            .animation(.easeInOut(duration: 0.22), value: viewModel.project.stateSignature)
        }
        .padding(16)
        .neumorphicSurface(cornerRadius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.primary.opacity(0.14), lineWidth: 1)
        )
    }
}

private struct TypographyPrimaryTestCard: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @State private var fontSize: CGFloat = 24
    @State private var sampleText: String = L10n.string("typography.sample", language: .ptBR)
    @State private var lastValidText: String = L10n.string("typography.sample", language: .ptBR)
    @State private var statusMessage: String? = nil
    @State private var isTargetedForDrop: Bool = false

    private static let supportedFontExtensions: Set<String> = [
        "ttf", "otf", "ttc", "otc", "woff", "woff2", "dfont"
    ]

    private var defaultSamplePlaceholder: String {
        L10n.string("typography.sample", language: viewModel.language)
    }

    private var activePrimaryColor: Color {
        viewModel.resolvedSurfaceColor(for: .accent, isDark: viewModel.forceDarkAppearance)
    }

    private var contrastingTextColor: Color {
        #if os(macOS)
        guard let rgb = NSColor(activePrimaryColor).usingColorSpace(.deviceRGB) else { return .white }
        let luminance = 0.2126 * rgb.redComponent + 0.7152 * rgb.greenComponent + 0.0722 * rgb.blueComponent
        return luminance > 0.62 ? .black : .white
        #else
        return .white
        #endif
    }

    private var activeFont: Font {
        VariableFontLoader.makeFont(
            loadedFont: viewModel.loadedCustomFont,
            size: fontSize,
            fallbackWeight: .medium
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(L10n.string("typography.title", language: viewModel.language), systemImage: "textformat")
                    .font(.headline)

                Spacer()

                if let font = viewModel.loadedCustomFont {
                    Text(font.displayName)
                        .font(.system(size: 10, weight: .bold, design: .default))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(WorkspaceColors.accent.opacity(0.16), in: Capsule())
                        .foregroundStyle(WorkspaceColors.accent)
                }
            }

            if let statusMessage {
                Text(statusMessage)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(activePrimaryColor)

                #if os(macOS)
                MacFontTextEditor(
                    text: $sampleText,
                    placeholderText: defaultSamplePlaceholder,
                    nsFont: VariableFontLoader.makeNSFont(
                        loadedFont: viewModel.loadedCustomFont,
                        size: fontSize,
                        fallbackWeight: .medium
                    ),
                    textColor: contrastingTextColor,
                    onRejectPath: { _ in
                        sampleText = lastValidText
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(16)
                .onChange(of: sampleText) { _, newValue in
                    if MacFontTextEditor.containsFontFilePath(newValue) {
                        sampleText = lastValidText
                    } else {
                        lastValidText = newValue
                    }
                }

                FontDropZoneView(
                    isTargeted: $isTargetedForDrop,
                    onFileURL: { fileURL in
                        let preservedText = (containsFontFilePath(lastValidText) || lastValidText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            ? defaultSamplePlaceholder
                            : lastValidText
                        sampleText = preservedText
                        lastValidText = preservedText
                        applyDroppedFont(from: fileURL)
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .allowsHitTesting(false)
                #else
                TextEditor(text: $sampleText)
                    .font(activeFont)
                    .id(viewModel.loadedCustomFont?.postScriptName ?? "system-editor-font")
                    .foregroundStyle(contrastingTextColor)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .padding(16)
                    .onChange(of: sampleText) { _, newValue in
                        if containsFontFilePath(newValue) {
                            sampleText = lastValidText
                        } else {
                            lastValidText = newValue
                        }
                    }
                #endif
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        isTargetedForDrop ? Color.white : Color.primary.opacity(0.14),
                        lineWidth: isTargetedForDrop ? 2.5 : 1
                    )
            )
            #if !os(macOS)
            .onDrop(of: [.fileURL, .font], isTargeted: $isTargetedForDrop) { providers in
                handleDroppedFont(providers: providers)
            }
            #endif

            HStack(spacing: 10) {
                Text(L10n.string("typography.size", language: viewModel.language))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                Slider(value: $fontSize, in: 14...48, step: 1)
                Text("\(Int(fontSize)) pt")
                    .font(.system(.caption2, design: .default))
                    .frame(width: 42, alignment: .trailing)
            }
        }
        .padding(16)
        .neumorphicSurface(cornerRadius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.primary.opacity(0.14), lineWidth: 1)
        )
        .onAppear {
            if sampleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || containsFontFilePath(sampleText) {
                sampleText = defaultSamplePlaceholder
                lastValidText = defaultSamplePlaceholder
            }
        }
        .onChange(of: viewModel.language) { oldLanguage, newLanguage in
            let oldDefault = L10n.string("typography.sample", language: oldLanguage)
            let newDefault = L10n.string("typography.sample", language: newLanguage)
            if sampleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || sampleText == oldDefault {
                sampleText = newDefault
                lastValidText = newDefault
            }
        }
    }

    private func containsFontFilePath(_ value: String) -> Bool {
        let lower = value.lowercased()
        if lower.contains("file://") || lower.contains("/users/") || lower.contains("/volumes/") || lower.contains("/library/") {
            return true
        }
        for ext in Self.supportedFontExtensions where lower.contains(".\(ext)") {
            return true
        }
        return false
    }

    #if !os(macOS)
    private func handleDroppedFont(providers: [NSItemProvider]) -> Bool {
        let preservedText = (containsFontFilePath(lastValidText) || lastValidText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            ? defaultSamplePlaceholder
            : lastValidText
        sampleText = preservedText

        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                    let resolvedURL: URL?
                    if let url = item as? URL {
                        resolvedURL = url
                    } else if let data = item as? Data, let str = String(data: data, encoding: .utf8) {
                        let cleaned = str.trimmingCharacters(in: .whitespacesAndNewlines)
                        resolvedURL = URL(string: cleaned) ?? (cleaned.hasPrefix("/") ? URL(fileURLWithPath: cleaned) : nil)
                    } else if let nsString = item as? NSString {
                        let str = nsString as String
                        resolvedURL = URL(string: str) ?? URL(fileURLWithPath: str)
                    } else {
                        resolvedURL = nil
                    }

                    guard let fileURL = resolvedURL else { return }
                    Task { @MainActor in
                        sampleText = preservedText
                        lastValidText = preservedText
                        applyDroppedFont(from: fileURL)
                    }
                }
                return true
            }
        }
        return false
    }
    #endif

    private func applyDroppedFont(from url: URL) {
        guard let loadedFont = VariableFontLoader.loadFont(from: url) else {
            statusMessage = url.lastPathComponent
            return
        }
        viewModel.applyCustomFont(loadedFont)
        statusMessage = loadedFont.displayName
    }
}

#if os(macOS)
private struct FontDropZoneView: NSViewRepresentable {
    @Binding var isTargeted: Bool
    let onFileURL: (URL) -> Void

    func makeNSView(context: Context) -> DropReceiverNSView {
        let view = DropReceiverNSView()
        view.onTargetedChange = { targeted in
            DispatchQueue.main.async {
                self.isTargeted = targeted
            }
        }
        view.onFileURL = { url in
            DispatchQueue.main.async {
                self.onFileURL(url)
            }
        }
        return view
    }

    func updateNSView(_ nsView: DropReceiverNSView, context: Context) {
        nsView.onTargetedChange = { targeted in
            DispatchQueue.main.async {
                self.isTargeted = targeted
            }
        }
        nsView.onFileURL = { url in
            DispatchQueue.main.async {
                self.onFileURL(url)
            }
        }
    }

    final class DropReceiverNSView: NSView {
        var onTargetedChange: ((Bool) -> Void)?
        var onFileURL: ((URL) -> Void)?

        override init(frame frameRect: NSRect) {
            super.init(frame: frameRect)
            registerForDraggedTypes([.fileURL])
        }

        required init?(coder: NSCoder) {
            super.init(coder: coder)
            registerForDraggedTypes([.fileURL])
        }

        override func hitTest(_ point: NSPoint) -> NSView? {
            return nil
        }

        override func draggingEntered(_ sender: any NSDraggingInfo) -> NSDragOperation {
            guard extractFileURL(from: sender) != nil else { return [] }
            onTargetedChange?(true)
            return .copy
        }

        override func draggingUpdated(_ sender: any NSDraggingInfo) -> NSDragOperation {
            guard extractFileURL(from: sender) != nil else { return [] }
            return .copy
        }

        override func draggingExited(_ sender: (any NSDraggingInfo)?) {
            onTargetedChange?(false)
        }

        override func draggingEnded(_ sender: any NSDraggingInfo) {
            onTargetedChange?(false)
        }

        override func prepareForDragOperation(_ sender: any NSDraggingInfo) -> Bool {
            return extractFileURL(from: sender) != nil
        }

        override func performDragOperation(_ sender: any NSDraggingInfo) -> Bool {
            onTargetedChange?(false)
            guard let url = extractFileURL(from: sender) else { return false }
            onFileURL?(url)
            return true
        }

        private func extractFileURL(from info: NSDraggingInfo) -> URL? {
            if let urls = info.draggingPasteboard.readObjects(forClasses: [NSURL.self], options: [
                .urlReadingFileURLsOnly: true
            ]) as? [URL], let first = urls.first {
                return first
            }
            if let raw = info.draggingPasteboard.string(forType: .fileURL) {
                let cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                return URL(string: cleaned) ?? (cleaned.hasPrefix("/") ? URL(fileURLWithPath: cleaned) : nil)
            }
            return nil
        }
    }
}

private struct MacFontTextEditor: NSViewRepresentable {
    @Binding var text: String
    let placeholderText: String
    let nsFont: NSFont
    let textColor: Color
    let onRejectPath: (String) -> Void

    static func containsFontFilePath(_ value: String) -> Bool {
        let lower = value.lowercased()
        if lower.contains("file://") || lower.contains("/users/") || lower.contains("/volumes/") || lower.contains("/library/") {
            return true
        }
        let exts = ["ttf", "otf", "ttc", "otc", "woff", "woff2", "dfont"]
        return exts.contains { lower.contains(".\($0)") }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.unregisterDraggedTypes()
        scrollView.hasVerticalScroller = false
        scrollView.hasHorizontalScroller = false
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder

        let initialFrame = NSRect(x: 0, y: 0, width: 300, height: 200)
        let textView = NSTextView(frame: initialFrame)
        textView.unregisterDraggedTypes()
        textView.drawsBackground = false
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.isEditable = true
        textView.isSelectable = true
        textView.minSize = NSSize(width: 0, height: initialFrame.height)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: initialFrame.width, height: CGFloat.greatestFiniteMagnitude)
        textView.textContainerInset = NSSize(width: 4, height: 4)
        textView.delegate = context.coordinator

        let resolvedNSColor = NSColor(textColor)
        let effectiveText = text.isEmpty ? placeholderText : text
        textView.string = effectiveText
        textView.font = nsFont
        textView.textColor = resolvedNSColor
        textView.typingAttributes = [
            .font: nsFont,
            .foregroundColor: resolvedNSColor
        ]

        scrollView.documentView = textView
        context.coordinator.textView = textView
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }
        context.coordinator.parent = self

        let contentSize = scrollView.contentSize
        if contentSize.width > 0 && contentSize.height > 0 {
            textView.minSize = NSSize(width: contentSize.width, height: contentSize.height)
            textView.frame = NSRect(origin: .zero, size: contentSize)
            textView.textContainer?.containerSize = NSSize(width: contentSize.width, height: CGFloat.greatestFiniteMagnitude)
        }

        let targetText = text.isEmpty ? placeholderText : text
        if textView.string != targetText {
            textView.string = targetText
        }

        let resolvedNSColor = NSColor(textColor)
        textView.font = nsFont
        textView.textColor = resolvedNSColor
        textView.typingAttributes = [
            .font: nsFont,
            .foregroundColor: resolvedNSColor
        ]

        let fullRange = NSRange(location: 0, length: (textView.string as NSString).length)
        if fullRange.length > 0 {
            textView.textStorage?.setAttributes([
                .font: nsFont,
                .foregroundColor: resolvedNSColor
            ], range: fullRange)
        }
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: MacFontTextEditor
        weak var textView: NSTextView?

        init(_ parent: MacFontTextEditor) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            let current = textView.string
            if MacFontTextEditor.containsFontFilePath(current) {
                textView.string = parent.text
                parent.onRejectPath(current)
                return
            }
            parent.text = current
        }
    }
}
#endif

private struct CategoryFilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(isSelected ? WorkspaceColors.accent : Color.primary.opacity(0.07), in: Capsule())
                .foregroundStyle(isSelected ? WorkspaceColors.accentForeground : .primary)
        }
        .buttonStyle(.plain)
    }
}

private struct DualThemeTokenCardView: View {
    let token: ColorToken
    let categoryTitle: String
    let isSelected: Bool
    let onSelect: () -> Void
    let onSyncDark: () -> Void

    var body: some View {
        let lightOklch = token.lightOklch
        let darkOklch = token.darkOklch
        let cardFill = isSelected ? WorkspaceColors.accent.opacity(0.14) : Color.primary.opacity(0.04)
        let cardBorder = isSelected ? WorkspaceColors.accent : Color.primary.opacity(0.08)
        let borderWidth: CGFloat = isSelected ? 1.5 : 1

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(token.name)
                        .font(.subheadline.bold())
                        .lineLimit(1)
                    Text(categoryTitle)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(WorkspaceColors.accent)
                }

                Spacer()

                Button(action: onSyncDark) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.caption)
                        .padding(6)
                        .background(.primary.opacity(0.07), in: Circle())
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 0) {
                swatchHalf(
                    label: "Light",
                    systemImage: "sun.max.fill",
                    hex: token.lightHex,
                    lightnessPercent: lightOklch.l * 100,
                    chroma: lightOklch.c,
                    background: token.lightColor
                )

                Rectangle()
                    .fill(.white.opacity(0.28))
                    .frame(width: 1, height: 92)

                swatchHalf(
                    label: "Dark",
                    systemImage: "moon.fill",
                    hex: token.darkHex,
                    lightnessPercent: darkOklch.l * 100,
                    chroma: darkOklch.c,
                    background: token.darkColor
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(.primary.opacity(0.14), lineWidth: 1)
            )
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(cardFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(cardBorder, lineWidth: borderWidth)
        )
        .onTapGesture(perform: onSelect)
    }

    private func swatchHalf(
        label: String,
        systemImage: String,
        hex: String,
        lightnessPercent: Double,
        chroma: Double,
        background: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(label, systemImage: systemImage)
                    .font(.system(size: 9, weight: .bold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(.ultraThinMaterial, in: Capsule())
                Spacer()
            }
            Spacer()
            VStack(alignment: .leading, spacing: 1) {
                Text(hex)
                    .font(.system(size: 11, weight: .bold, design: .default))
                Text(String(format: "L %.0f%% • C %.2f", lightnessPercent, chroma))
                    .font(.system(size: 9, design: .default))
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: 92)
        .background(background)
    }
}

private struct ProportionalIPhoneSurfacePreview: View {
    @ObservedObject var viewModel: StudioViewModel
    let isDark: Bool

    private let iphoneAspectRatio: CGFloat = 393.0 / 852.0

    var body: some View {
        GeometryReader { geo in
            let availableH = max(geo.size.height, 260)
            let availableW = max(geo.size.width, 120)
            let frameW = min(availableW, availableH * iphoneAspectRatio)
            let frameH = frameW / iphoneAspectRatio
            let innerW = max(80, frameW - 10)
            let innerH = max(160, frameH - 10)

            ZStack {
                RoundedRectangle(cornerRadius: frameW * 0.16, style: .continuous)
                    .fill(Color.black)
                    .shadow(color: .black.opacity(0.30), radius: 12, y: 6)

                MiniThemeSurfaceMockView(viewModel: viewModel, isDark: isDark)
                    .frame(width: innerW, height: innerH)
                    .clipShape(RoundedRectangle(cornerRadius: frameW * 0.145, style: .continuous))
                    .clipped()

                VStack {
                    Capsule()
                        .fill(Color.black)
                        .frame(width: frameW * 0.30, height: frameW * 0.082)
                        .padding(.top, frameW * 0.045)
                    Spacer()
                }
                .allowsHitTesting(false)
            }
            .frame(width: frameW, height: frameH)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 130, minHeight: 270)
    }
}

private struct MiniThemeSurfaceMockView: View {
    @ObservedObject var viewModel: StudioViewModel
    let isDark: Bool

    private func surfaceFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        VariableFontLoader.makeFont(
            loadedFont: viewModel.loadedCustomFont,
            size: size,
            fallbackWeight: weight
        )
    }

    private func localized(_ pt: String, _ en: String, _ es: String) -> String {
        switch viewModel.language {
        case .ptBR: return pt
        case .en: return en
        case .es: return es
        }
    }

    var body: some View {
        let bg = viewModel.resolvedSurfaceColor(for: .background, isDark: isDark)
        let surface = viewModel.resolvedSurfaceColor(for: .surface, isDark: isDark)
        let card = viewModel.resolvedSurfaceColor(for: .card, isDark: isDark)
        let elevated = viewModel.resolvedSurfaceColor(for: .elevatedSurface, isDark: isDark)
        let primary = viewModel.resolvedSurfaceColor(for: .accent, isDark: isDark)
        let secondary = viewModel.resolvedSurfaceColor(for: .secondary, isDark: isDark)
        let textPri = viewModel.resolvedSurfaceColor(for: .textPrimary, isDark: isDark)
        let textSec = viewModel.resolvedSurfaceColor(for: .textSecondary, isDark: isDark)
        let border = viewModel.resolvedSurfaceColor(for: .border, isDark: isDark)
        let success = viewModel.resolvedSurfaceColor(for: .success, isDark: isDark)

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.string(isDark ? "surface.dark_mode" : "surface.light_mode", language: viewModel.language))
                    .font(surfaceFont(size: 9, weight: .bold))
                    .foregroundStyle(textSec)
                Spacer()
                HStack(spacing: 4) {
                    Circle().fill(primary).frame(width: 6, height: 6)
                    Circle().fill(secondary).frame(width: 6, height: 6)
                    Circle().fill(success).frame(width: 6, height: 6)
                }
            }
            .padding(.top, 18)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(localized("Camada de Superfície", "Surface Layer", "Capa de Superficie"))
                        .font(surfaceFont(size: 10.5, weight: .semibold))
                        .foregroundStyle(textPri)
                    Spacer()
                    Text("BG +1")
                        .font(surfaceFont(size: 8.5, weight: .regular))
                        .foregroundStyle(textSec)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(localized("Componente de Cartão", "Card Component", "Componente de Tarjeta"))
                        .font(surfaceFont(size: 10.5, weight: .bold))
                        .foregroundStyle(textPri)
                    Text(L10n.string("palette.oklch_surface", language: viewModel.language))
                        .font(surfaceFont(size: 9.5, weight: .regular))
                        .foregroundStyle(textSec)

                    HStack {
                        Text(localized("Ação", "Action", "Acción"))
                            .font(surfaceFont(size: 9.5, weight: .bold))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3.5)
                            .background(primary, in: Capsule())
                            .foregroundStyle(.white)
                        Spacer()
                        Text("OK")
                            .font(surfaceFont(size: 8.5, weight: .bold))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2.5)
                            .background(success.opacity(0.22), in: Capsule())
                            .foregroundStyle(success)
                    }
                }
                .padding(10)
                .background(card, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(border, lineWidth: 1))

                HStack {
                    Image(systemName: "sparkles")
                        .font(.system(size: 9.5))
                        .foregroundStyle(primary)
                    Text(localized("Popover Elevado", "Elevated Popover", "Popover Elevado"))
                        .font(surfaceFont(size: 9.5, weight: .medium))
                        .foregroundStyle(textPri)
                    Spacer()
                }
                .padding(8)
                .background(elevated, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(border, lineWidth: 0.8))

                Spacer(minLength: 0)
            }
            .padding(10)
            .background(surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(bg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(border, lineWidth: 1))
    }
}

