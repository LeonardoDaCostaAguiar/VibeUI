import SwiftUI
import AppKit
import UniformTypeIdentifiers

enum WorkspaceColors {
    static let lightSurface: UInt32 = 0xCDD8E1
    static let darkSurface: UInt32 = 0x1B2631
    static let lightShadow: UInt32 = 0x95A7B5
    static let darkShadow: UInt32 = 0x0C151E
    static let lightHighlight: UInt32 = 0xF3F8FC
    static let darkHighlight: UInt32 = 0x405363

    static let background = adaptive(light: lightSurface, dark: darkSurface)
    static let panel = adaptive(light: lightSurface, dark: darkSurface)
    static let panelRaised = adaptive(light: 0xC8D4DD, dark: 0x253442)
    static let line = adaptive(light: 0xB4C3CF, dark: 0x3A4C5C)
    static let muted = adaptive(light: 0x526576, dark: 0xB1C1CF)
    static let accent = adaptive(light: 0x087481, dark: 0x6BDCD7)
    static let accentForeground = adaptive(light: 0xFFFFFF, dark: darkSurface)
    static let shadow = adaptive(light: lightShadow, dark: darkShadow)
    static let highlight = adaptive(light: lightHighlight, dark: darkHighlight)

    static func color(_ hex: UInt32) -> Color {
        Color(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let hex = isDark ? dark : light
            return NSColor(
                srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}

private struct NeumorphicSurfaceModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    let cornerRadius: CGFloat
    let inset: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let isDark = colorScheme == .dark
        let base = WorkspaceColors.color(isDark ? WorkspaceColors.darkSurface : WorkspaceColors.lightSurface)
        let shadow = WorkspaceColors.color(isDark ? WorkspaceColors.darkShadow : WorkspaceColors.lightShadow)
        let highlight = WorkspaceColors.color(isDark ? WorkspaceColors.darkHighlight : WorkspaceColors.lightHighlight)
        content
            .background {
                shape
                    .fill(base)
                    .shadow(
                        color: shadow.opacity(inset ? 0 : 0.75),
                        radius: 8,
                        x: 5,
                        y: 5
                    )
                    .shadow(
                        color: highlight.opacity(inset ? 0 : (isDark ? 0.32 : 0.95)),
                        radius: 8,
                        x: -5,
                        y: -5
                    )
                    .overlay {
                        if inset {
                            shape.fill(base.shadow(.inner(color: shadow.opacity(0.65), radius: 4, x: 3, y: 3)))
                                .overlay {
                                    shape.stroke(highlight.opacity(isDark ? 0.22 : 0.8), lineWidth: 1)
                                        .offset(x: 1, y: 1)
                                        .clipShape(shape)
                                }
                        }
                    }
            }
            .overlay {
                shape.stroke(
                    LinearGradient(
                        colors: [
                            highlight.opacity(isDark ? 0.17 : 0.65),
                            shadow.opacity(isDark ? 0.35 : 0.15)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
            }
    }
}

extension View {
    func neumorphicSurface(cornerRadius: CGFloat = 18, inset: Bool = false) -> some View {
        modifier(NeumorphicSurfaceModifier(cornerRadius: cornerRadius, inset: inset))
    }

    @ViewBuilder
    func workspaceWindowBackground(_ color: Color) -> some View {
        if #available(macOS 15.0, *) {
            containerBackground(color, for: .window)
                .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        } else {
            toolbarBackground(color, for: .windowToolbar)
                .toolbarBackground(.visible, for: .windowToolbar)
        }
    }
}

struct WorkspaceNeumorphicButtonStyle: ButtonStyle {
    var background: Color = WorkspaceColors.panelRaised
    var foreground: Color = .primary

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 9, style: .continuous)
        configuration.label
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background {
                shape
                    .fill(background)
                    .shadow(
                        color: WorkspaceColors.shadow.opacity(configuration.isPressed ? 0.25 : 0.65),
                        radius: configuration.isPressed ? 3 : 5,
                        x: configuration.isPressed ? 2 : 4,
                        y: configuration.isPressed ? 2 : 4
                    )
                    .shadow(
                        color: WorkspaceColors.highlight.opacity(configuration.isPressed ? 0.18 : 0.55),
                        radius: configuration.isPressed ? 3 : 5,
                        x: configuration.isPressed ? -2 : -4,
                        y: configuration.isPressed ? -2 : -4
                    )
            }
            .overlay {
                shape.stroke(WorkspaceColors.line.opacity(0.45), lineWidth: 1)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct PalettePhoneDock: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @State private var activeTab = "home"
    var fontPreviewText: String = "Olá, Marina"
    var fontPreviewSize: Double = 14

    private func color(_ role: ColorToken.TokenRole) -> Color {
        viewModel.resolvedSurfaceColor(for: role, isDark: viewModel.forceDarkAppearance)
    }

    private func previewFont(size: CGFloat, weight: Font.Weight = .medium) -> Font {
        VariableFontLoader.makeFont(
            loadedFont: viewModel.loadedCustomFont,
            size: size,
            fallbackWeight: weight
        )
    }

    private var fontPreviewIdentity: String {
        "\(viewModel.loadedCustomFont?.postScriptName ?? "system")-\(viewModel.loadedCustomFont?.sourceURL.standardizedFileURL.absoluteString ?? "system")-\(fontPreviewSize)-\(fontPreviewText)"
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(L10n.string("phone.preview_title", language: viewModel.language)).font(.subheadline.weight(.bold))
                Spacer()
                Text(L10n.string(viewModel.forceDarkAppearance ? "variant.dark" : "variant.light", language: viewModel.language))
                    .font(.system(size: 10, weight: .bold, design: .default))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)

            AdaptiveIPhone18Preview(
                isDarkScreen: viewModel.forceDarkAppearance,
                showSystemOverlay: true
            ) {
                phoneScreen
            }
            .id(fontPreviewIdentity)
            .transition(.opacity.combined(with: .scale(scale: 0.96)))
            .animation(.spring(response: 0.4, dampingFraction: 0.82), value: fontPreviewIdentity)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .background(WorkspaceColors.panel)
        .overlay(alignment: .leading) { Rectangle().fill(WorkspaceColors.line).frame(width: 1) }
    }

    private var phoneScreen: some View {
        let primaryText = color(.textPrimary)
        let secondaryText = color(.textSecondary)
        let card = color(.card)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 9) {
                Circle().fill(color(.accent2)).frame(width: 34, height: 34)
                    .overlay(Text("M").font(previewFont(size: 12, weight: .bold)).foregroundStyle(.white))
                VStack(alignment: .leading, spacing: 1) {
                    Text(fontPreviewText)
                        .font(previewFont(size: CGFloat(fontPreviewSize), weight: .bold))
                        .foregroundStyle(primaryText)
                        .id(fontPreviewIdentity)
                        .accessibilityIdentifier("phone.font-preview")
                    Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: viewModel.language.rawValue))))
                        .font(previewFont(size: 10))
                        .foregroundStyle(secondaryText)
                }
                Spacer()
                Image(systemName: "bell").foregroundStyle(primaryText)
            }
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                Text(L10n.string("phone.transactions.search", language: viewModel.language))
                Spacer()
            }
            .font(previewFont(size: 10))
            .foregroundStyle(secondaryText)
            .padding(10)
            .background(color(.surface), in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(L10n.string("phone.savings_goal", language: viewModel.language))
                        .font(previewFont(size: 10, weight: .semibold))
                    Spacer()
                    Text("+12%")
                        .font(previewFont(size: 9, weight: .bold))
                        .padding(4)
                        .background(color(.accent).opacity(0.3), in: Capsule())
                }
                Text("R$ 4.280,00").font(previewFont(size: 23, weight: .bold))
                Text(L10n.string("phone.savings_detail", language: viewModel.language)).font(previewFont(size: 9))
                ProgressView(value: 0.68).tint(color(.accent))
                Button(L10n.string("phone.view_details", language: viewModel.language)) {
                    viewModel.showToast(L10n.string("phone.toast.feature_card", language: viewModel.language))
                }
                    .font(previewFont(size: 10, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(8)
                    .background(card, in: RoundedRectangle(cornerRadius: 8))
                    .foregroundStyle(color(.accent))
            }
            .foregroundStyle(.white)
            .padding(13)
            .background(LinearGradient(colors: [color(.accent), color(.accent2)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 16))

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(L10n.string("phone.monthly_spending", language: viewModel.language))
                        .font(previewFont(size: 12, weight: .bold))
                        .foregroundStyle(primaryText)
                    Spacer()
                    Text("68%").font(previewFont(size: 12, weight: .bold)).foregroundStyle(primaryText)
                }
                GeometryReader { proxy in
                    HStack(spacing: 2) {
                        color(.accent).frame(width: proxy.size.width * 0.42)
                        color(.secondary).frame(width: proxy.size.width * 0.26)
                        color(.accent).frame(width: proxy.size.width * 0.18)
                        color(.border)
                    }
                    .clipShape(Capsule())
                }
                .frame(height: 8)
                legendRow(L10n.string("phone.housing", language: viewModel.language), value: "42%", role: .accent)
                legendRow(L10n.string("phone.groceries", language: viewModel.language), value: "26%", role: .secondary)
                legendRow(L10n.string("phone.leisure", language: viewModel.language), value: "18%", role: .accent)
            }
            .padding(12)
            .background(card, in: RoundedRectangle(cornerRadius: 14))

            HStack {
                Text(L10n.string("phone.recent_activity", language: viewModel.language))
                    .font(previewFont(size: 12, weight: .bold))
                    .foregroundStyle(primaryText)
                Spacer()
                Text(L10n.string("phone.view_all", language: viewModel.language))
                    .font(previewFont(size: 9, weight: .semibold))
                    .foregroundStyle(color(.accent2))
            }
            transactionRow(L10n.string("phone.salary", language: viewModel.language), detail: L10n.string("phone.salary_detail", language: viewModel.language), amount: "+ R$ 6.200", role: .success)
            transactionRow(L10n.string("phone.supermarket", language: viewModel.language), detail: L10n.string("phone.supermarket_detail", language: viewModel.language), amount: "− R$ 412", role: .warning)

            Spacer(minLength: 0)
            HStack {
                ForEach(["home", "statement", "add", "cards", "profile"], id: \.self) { tab in
                    Button {
                        activeTab = tab
                        viewModel.showToast(L10n.format("phone.toast.tab_color", language: viewModel.language, L10n.string("phone.tab.\(tab)", language: viewModel.language)))
                    } label: {
                        VStack(spacing: 3) {
                            Image(systemName: tab == "home" ? "house.fill" : (tab == "add" ? "plus.circle.fill" : "circle.grid.2x2"))
                            Text(L10n.string("phone.tab.\(tab)", language: viewModel.language))
                        }
                        .font(previewFont(size: 8, weight: activeTab == tab ? .bold : .regular))
                        .foregroundStyle(activeTab == tab ? color(.accent) : secondaryText)
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 8)
            .overlay(alignment: .top) { Rectangle().fill(color(.border)).frame(height: 1) }
        }
        .font(previewFont(size: CGFloat(fontPreviewSize)))
        .padding(.horizontal, 17)
        .padding(.top, 48)
        .padding(.bottom, 20)
        .frame(width: 312, height: 676)
        .background(color(.background))
    }

    private func legendRow(_ title: String, value: String, role: ColorToken.TokenRole) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color(role)).frame(width: 7, height: 7)
            Text(title).font(previewFont(size: 9)).foregroundStyle(color(.textSecondary))
            Spacer()
            Text(value).font(previewFont(size: 9, weight: .semibold)).foregroundStyle(color(.textPrimary))
        }
    }

    private func transactionRow(_ title: String, detail: String, amount: String, role: ColorToken.TokenRole) -> some View {
        HStack(spacing: 7) {
            Circle().fill(color(role).opacity(0.2)).frame(width: 28, height: 28)
                .overlay(Image(systemName: role == .success ? "arrow.down.left" : "cart").font(.system(size: 10)).foregroundStyle(color(role)))
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(previewFont(size: 9, weight: .semibold)).foregroundStyle(color(.textPrimary))
                Text(detail).font(previewFont(size: 8)).foregroundStyle(color(.textSecondary))
            }
            Spacer(minLength: 2)
            Text(amount).font(previewFont(size: 9, weight: .bold)).foregroundStyle(color(role))
        }
        .padding(8)
        .background(color(.card), in: RoundedRectangle(cornerRadius: 10))
    }
}

struct ImageDropPanel: View {
    let chooseImage: () -> Void
    @EnvironmentObject private var viewModel: StudioViewModel
    @State private var isTargeted = false
    @State private var revealed = false

    private var image: NSImage? {
        viewModel.extractedImageData.flatMap { NSImage(data: $0) }
    }

    var body: some View {
        Button(action: chooseImage) {
            ZStack {
                if let image {
                    Image(nsImage: image)
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .padding(12)
                        .opacity(revealed ? 1 : 0)
                        .scaleEffect(revealed ? 1 : 0.9)
                        .blur(radius: revealed ? 0 : 14)
                        .accessibilityLabel(L10n.string("image.choose", language: viewModel.language))
                        .accessibilityIdentifier("image.preview")
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: "photo.badge.plus").font(.system(size: 32)).foregroundStyle(WorkspaceColors.accent)
                        Text(L10n.string("image.choose", language: viewModel.language)).font(.headline)
                        Text(L10n.string("image.formats", language: viewModel.language)).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: image == nil ? 190 : 320)
            .neumorphicSurface(cornerRadius: 14)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(WorkspaceColors.accent, lineWidth: isTargeted ? 2 : 0)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("image.drop-panel")
        .animation(.easeInOut(duration: 0.3), value: image == nil)
        .dropDestination(for: URL.self) { urls, _ in
            guard let url = urls.first else { return false }
            return viewModel.importPalette(fromImageURL: url)
        } isTargeted: { targeted in
            withAnimation(.easeInOut(duration: 0.15)) { isTargeted = targeted }
        }
        .onChange(of: viewModel.extractedImageData) { _, _ in
            revealed = false
            withAnimation(.easeOut(duration: 0.7).delay(0.05)) { revealed = true }
        }
        .onAppear { revealed = true }
    }
}

struct ImageExtractionWorkspace: View {
    let chooseImage: () -> Void
    @EnvironmentObject private var viewModel: StudioViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(L10n.string("image.extract_title", language: viewModel.language)).font(.system(size: 23, weight: .bold))
            Text(L10n.string("image.extract_description", language: viewModel.language))
                .font(.callout).foregroundStyle(.secondary)
            ImageDropPanel(chooseImage: chooseImage)

            if viewModel.extractedImageColors.isEmpty {
                ContentUnavailableView(
                    L10n.string("image.no_image.title", language: viewModel.language),
                    systemImage: "photo",
                    description: Text(L10n.string("image.no_image.description", language: viewModel.language))
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                HStack {
                    Text(L10n.string("image.extracted_palette", language: viewModel.language)).font(.subheadline.weight(.bold))
                    Spacer()
                    Text(L10n.format("image.extracted_count", language: viewModel.language, viewModel.extractedImageColors.count))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 8)], spacing: 8) {
                    ForEach(viewModel.extractedImageColors) { color in
                        HStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 5).fill(ColorHexConverter.color(from: color.hex)).frame(width: 32, height: 32)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(L10n.format("image.color_number", language: viewModel.language, color.number)).font(.caption.weight(.semibold))
                                Text(color.hex).font(.system(size: 9, design: .default)).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(8)
                        .neumorphicSurface(cornerRadius: 9)
                    }
                }
            }
            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WorkspaceColors.background)
    }
}

struct FontsWorkspace: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Binding var sampleText: String
    @Binding var size: Double
    let handleFontDrop: ([NSItemProvider]) -> Bool
    @State private var isFontDropTargeted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(L10n.string("fonts.title", language: viewModel.language)).font(.system(size: 23, weight: .bold))
                Spacer()
                Text("CoreText").font(.system(size: 11, design: .default)).foregroundStyle(.tertiary)
                if viewModel.loadedCustomFont != nil {
                    Button(L10n.string("common.remove", language: viewModel.language)) {
                        viewModel.removeCustomFont()
                    }
                    .buttonStyle(.bordered)
                }
            }
            VStack(spacing: 9) {
                Image(systemName: viewModel.loadedCustomFont == nil ? "text.badge.plus" : "textformat")
                    .font(.system(size: 25, weight: .medium))
                    .foregroundStyle(WorkspaceColors.accent)
                    .symbolEffect(.bounce, value: viewModel.loadedCustomFont?.postScriptName)
                Text(viewModel.loadedCustomFont.map {
                    L10n.format("fonts.loaded", language: viewModel.language, $0.displayName)
                } ?? L10n.string("fonts.drop_here", language: viewModel.language))
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .truncationMode(.middle)
                Text(L10n.string("fonts.drop_supported", language: viewModel.language))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 148)
            .contentShape(RoundedRectangle(cornerRadius: 12))
            .background(
                isFontDropTargeted ? WorkspaceColors.accent.opacity(0.13) : Color.primary.opacity(0.045),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        isFontDropTargeted ? WorkspaceColors.accent : WorkspaceColors.line,
                        style: StrokeStyle(lineWidth: isFontDropTargeted ? 2 : 1.5, dash: [7, 5])
                    )
            }
            .scaleEffect(isFontDropTargeted ? 1.015 : 1)
            .animation(.spring(response: 0.32, dampingFraction: 0.76), value: isFontDropTargeted)
            .onDrop(of: [UTType.fileURL], isTargeted: $isFontDropTargeted, perform: handleFontDrop)
            .accessibilityIdentifier("fonts.drop-target")
            HStack {
                Text(L10n.string("fonts.text_size", language: viewModel.language)).font(.caption.weight(.semibold))
                Slider(value: $size, in: 12...32, step: 1)
                Text("\(Int(size)) px").font(.system(size: 10, design: .default)).frame(width: 42)
            }
            TextEditor(text: $sampleText)
                .font(VariableFontLoader.makeFont(loadedFont: viewModel.loadedCustomFont, size: CGFloat(size)))
                .scrollContentBackground(.hidden)
                .padding(8)
                .frame(minHeight: 110, maxHeight: 165)
                .neumorphicSurface(cornerRadius: 12)
            Spacer(minLength: 0)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WorkspaceColors.background)
    }
}
