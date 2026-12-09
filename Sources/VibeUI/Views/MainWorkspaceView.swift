import SwiftUI
#if os(macOS)
import AppKit
#endif
import UniformTypeIdentifiers

struct MainWorkspaceView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @State private var isImporterPresented = false
    @State private var searchText = ""
    @State private var fontSample = ""
    @State private var fontSize = 15.0
    @State private var windowWidth: CGFloat = 1440

    private var showsPhoneDock: Bool {
        viewModel.selectedMode == .fonts
            || (windowWidth >= 1320 && viewModel.selectedMode == .palette)
    }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                titlebar
                HStack(spacing: 0) {
                    navigationSidebar
                        .frame(width: 218)

                    stageContent
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(WorkspaceColors.background)

                    if showsPhoneDock {
                        PalettePhoneDock(
                            fontPreviewText: String(fontSample.prefix(40)),
                            fontPreviewSize: fontSize
                        )
                            .frame(width: 286)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background(WorkspaceColors.background)
            .onAppear {
                windowWidth = geometry.size.width
                if fontSample.isEmpty {
                    fontSample = L10n.string("fonts.sample", language: viewModel.language)
                }
                viewModel.workspaceDidAppear()
            }
            .onChange(of: viewModel.language) { oldLanguage, newLanguage in
                if fontSample == L10n.string("fonts.sample", language: oldLanguage) {
                    fontSample = L10n.string("fonts.sample", language: newLanguage)
                }
            }
            .onChange(of: geometry.size.width) { _, value in windowWidth = value }
        }
        .frame(minWidth: 1120, minHeight: 720)
        .tint(WorkspaceColors.accent)
        .preferredColorScheme(viewModel.forceDarkAppearance ? .dark : .light)
        .fileImporter(
            isPresented: $isImporterPresented,
            allowedContentTypes: [.image],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
        .onChange(of: viewModel.project.stateSignature) { _, _ in
            viewModel.scheduleAutosave()
        }
        .overlay(alignment: .bottom) {
            if let toast = viewModel.copiedToastMessage {
                Label(toast, systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .neumorphicSurface(cornerRadius: 24)
                    .shadow(color: .black.opacity(0.25), radius: 12, y: 5)
                    .padding(.bottom, 18)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.84), value: viewModel.copiedToastMessage)
    }

    private var titlebar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(viewModel.project.title).font(.system(size: 12, weight: .bold))
                Text(L10n.string("workspace.project_caption", language: viewModel.language))
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 6) {
                Circle()
                    .fill(viewModel.saveState.isFailed ? .red : (viewModel.saveState.isSaving ? .orange : .green))
                    .frame(width: 7, height: 7)
                Text(viewModel.saveStatus)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            .padding(.leading, 14)

            Spacer(minLength: 10)

            HStack(spacing: 3) {
                colorModeButton(title: "Light", isDark: false)
                    .accessibilityIdentifier("workspace.color-mode.light")
                colorModeButton(title: "Dark", isDark: true)
                    .accessibilityIdentifier("workspace.color-mode.dark")
            }
            .padding(3)
            .background(WorkspaceColors.panelRaised, in: RoundedRectangle(cornerRadius: 8))
            .neumorphicSurface(cornerRadius: 8)

            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField(L10n.string("workspace.search", language: viewModel.language), text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 11))
                Text("⌘K")
                    .font(.system(size: 9, design: .default))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 9)
            .frame(width: 190, height: 31)
            .background(WorkspaceColors.panelRaised, in: RoundedRectangle(cornerRadius: 8))
            .neumorphicSurface(cornerRadius: 8)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(WorkspaceColors.line))
        }
        .padding(.horizontal, 14)
        .frame(height: 58)
        .background(WorkspaceColors.panelRaised)
        .overlay(alignment: .bottom) { Rectangle().fill(WorkspaceColors.line).frame(height: 1) }
    }

    private func colorModeButton(title: String, isDark: Bool) -> some View {
        Button {
            viewModel.forceDarkAppearance = isDark
            viewModel.iphoneDarkWallpaper = isDark
        } label: {
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(
                    viewModel.forceDarkAppearance == isDark
                        ? WorkspaceColors.accentForeground
                        : Color.secondary
                )
                .padding(.horizontal, 11)
                .padding(.vertical, 5)
                .background(
                    viewModel.forceDarkAppearance == isDark ? WorkspaceColors.accent : .clear,
                    in: RoundedRectangle(cornerRadius: 6)
                )
        }
        .buttonStyle(.plain)
    }

    private var navigationSidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    ForEach(StudioMode.SectionGroup.allCases, id: \.rawValue) { group in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(group.localizedTitle(language: viewModel.language))
                                .font(.system(size: 9, weight: .bold))
                                .tracking(1)
                                .foregroundStyle(WorkspaceColors.muted)
                                .padding(.horizontal, 9)
                                .padding(.bottom, 3)
                            ForEach(StudioMode.allCases.filter { $0.sectionGroup == group }) { mode in
                                navigationButton(mode)
                            }
                        }
                    }
                }
                .padding(.vertical, 14)
            }

            if viewModel.selectedMode == .palette {
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.project.title)
                        .font(.system(size: 12, weight: .bold))
                    Text(L10n.string("workspace.active_palette", language: viewModel.language))
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 4) {
                        ForEach(viewModel.visiblePaletteTokens.prefix(8)) { token in
                            RoundedRectangle(cornerRadius: 4)
                                .fill(token.color(forDarkMode: viewModel.forceDarkAppearance))
                                .frame(width: 19, height: 18)
                        }
                    }
                    .padding(.top, 2)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(WorkspaceColors.panelRaised, in: RoundedRectangle(cornerRadius: 11))
                .neumorphicSurface(cornerRadius: 11)
                .padding(.horizontal, 10)
                .padding(.bottom, 8)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("workspace.active-palette")
            }

        }
        .background(WorkspaceColors.panel)
        .overlay(alignment: .trailing) { Rectangle().fill(WorkspaceColors.line).frame(width: 1) }
    }

    private func navigationButton(_ mode: StudioMode) -> some View {
        let isSelected = viewModel.selectedMode == mode
        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                viewModel.selectedMode = mode
            }
        } label: {
            HStack(spacing: 9) {
                Image(systemName: mode.systemImage)
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: 19)
                Text(mode.localizedTitle(language: viewModel.language))
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
                Spacer(minLength: 0)
                Text(modeCount(mode))
                    .font(.system(size: 9, design: .default))
                    .foregroundStyle(isSelected ? WorkspaceColors.accentForeground.opacity(0.86) : WorkspaceColors.muted)
            }
            .foregroundStyle(
                isSelected ? WorkspaceColors.accentForeground : Color.primary.opacity(0.78)
            )
            .padding(.horizontal, 9)
            .frame(height: 34)
            .background(isSelected ? WorkspaceColors.accent : .clear, in: RoundedRectangle(cornerRadius: 8))
            .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("workspace.mode.\(mode.rawValue)")
        .padding(.horizontal, 7)
        .help(mode.localizedSubtitle(language: viewModel.language))
    }

    private func modeCount(_ mode: StudioMode) -> String {
        switch mode {
        case .palette: return "\(viewModel.visiblePaletteTokens.count)"
        case .colorMeter: return "HEX"
        case .fullScreenAnimations: return "\(FullScreenAnimationPreset.allPresets.count)"
        case .microInteractions: return "\(MicroInteractionPreset.allPresets.count)"
        case .transitions: return "\(TransitionPreset.all.count)"
        case .imageExtraction: return "K-Means"
        case .fonts: return L10n.string(viewModel.loadedCustomFont == nil ? "fonts.count.zero" : "fonts.count.one", language: viewModel.language)
        case .mapKit: return "MapKit"
        case .appIcons: return "Studio"
        }
    }

    @ViewBuilder
    private var stageContent: some View {
        switch viewModel.selectedMode {
        case .palette:
            PaletteWCAGStageView(externalSearchQuery: searchText)
        case .colorMeter:
            ColorMeterStageView()
        case .mapKit:
            MapKit3DStageView()
        case .fullScreenAnimations:
            FullScreenAnimationsStageView()
        case .microInteractions:
            MicroInteractionsStageView()
        case .transitions:
            TransitionsLibraryView()
        case .imageExtraction:
            ImageExtractionWorkspace { isImporterPresented = true }
        case .fonts:
            FontsWorkspace(sampleText: $fontSample, size: $fontSize, handleFontDrop: handleFontDrop)
        case .appIcons:
            AppIconStudioStageView()
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: url)
                _ = viewModel.importPalette(fromImageData: data)
            } catch {
                viewModel.showToast(L10n.format("image.read_failed", language: viewModel.language, error.localizedDescription))
            }
        case .failure(let error):
            viewModel.showToast(L10n.format("file.import_failed", language: viewModel.language, error.localizedDescription))
        }
    }

    private func handleFontDrop(_ providers: [NSItemProvider]) -> Bool {
        guard viewModel.selectedMode == .fonts,
              let provider = providers.first(where: { $0.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) }) else { return false }
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, error in
            guard error == nil else {
                let message = error?.localizedDescription ?? ""
                Task { @MainActor in
                    viewModel.showToast(L10n.format("fonts.drop_receive_failed", language: viewModel.language, message))
                }
                return
            }
            let url: URL?
            if let value = item as? URL { url = value }
            else if let data = item as? Data { url = URL(dataRepresentation: data, relativeTo: nil) }
            else { url = nil }
            guard let url else {
                Task { @MainActor in
                    viewModel.showToast(L10n.string("fonts.drop_register_failed", language: viewModel.language))
                }
                return
            }
            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }
            guard let font = VariableFontLoader.loadFont(from: url) else {
                Task { @MainActor in
                    viewModel.showToast(L10n.string("fonts.apply_failed", language: viewModel.language))
                }
                return
            }
            Task { @MainActor in
                viewModel.applyCustomFont(font)
                viewModel.showToast(L10n.format("fonts.applied", language: viewModel.language, font.displayName))
            }
        }
        return true
    }
}
