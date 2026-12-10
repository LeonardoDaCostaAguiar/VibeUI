import Foundation

enum ExportFormat: String, CaseIterable, Identifiable {
    case swiftUI = "SwiftUI"
    case metalAndPhysics = "Metal & Motion"
    case jsonTokens = "JSON OKLCH"
    case cssVariables = "CSS light-dark()"

    var id: String { rawValue }

    var fileExtension: String {
        switch self {
        case .swiftUI, .metalAndPhysics: return "swift"
        case .jsonTokens: return "json"
        case .cssVariables: return "css"
        }
    }

    func localizedTitle(language: AppLanguage) -> String {
        switch self {
        case .swiftUI:
            return L10n.string("export.format.swiftui", language: language)
        case .metalAndPhysics:
            return L10n.string("export.format.motion", language: language)
        case .jsonTokens:
            return L10n.string("export.format.json", language: language)
        case .cssVariables:
            return L10n.string("export.format.css", language: language)
        }
    }
}

enum MapStyleOption: String, CaseIterable, Identifiable, Hashable, Codable {
    case standard
    case imagery
    case hybrid

    var id: String { rawValue }

    func localizedTitle(language: AppLanguage) -> String {
        switch self {
        case .standard: return L10n.string("map.style.standard", language: language)
        case .imagery: return L10n.string("map.style.imagery", language: language)
        case .hybrid: return L10n.string("map.style.hybrid", language: language)
        }
    }
}

struct StudioMapConfiguration: Hashable, Codable {
    var latitude: Double = 37.33182
    var longitude: Double = -122.03118
    var style: MapStyleOption = .standard
    var is3D: Bool = true
    var showTraffic: Bool = false
    var showPOI: Bool = true
    var distance: Double = 950
    var pitch: Double = 58
    var heading: Double = 28

    init(
        latitude: Double = 37.33182,
        longitude: Double = -122.03118,
        style: MapStyleOption = .standard,
        is3D: Bool = true,
        showTraffic: Bool = false,
        showPOI: Bool = true,
        distance: Double = 950,
        pitch: Double = 58,
        heading: Double = 28
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.style = style
        self.is3D = is3D
        self.showTraffic = showTraffic
        self.showPOI = showPOI
        self.distance = distance
        self.pitch = pitch
        self.heading = heading
    }

    init(
        latitude: Double,
        longitude: Double,
        pitch: Double,
        heading: Double,
        distance: Double,
        elevation3D: Bool,
        showUserPin: Bool,
        styleName: String
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.style = MapStyleOption(rawValue: styleName) ?? .standard
        self.is3D = elevation3D
        self.showTraffic = false
        self.showPOI = showUserPin
        self.distance = distance
        self.pitch = pitch
        self.heading = heading
    }
}

enum CodeExportGenerator {
    static func generate(
        project: PaletteProject,
        format: ExportFormat,
        selectedAnimation: FullScreenAnimationPreset,
        selectedInteraction: MicroInteractionPreset
    ) -> String {
        switch format {
        case .swiftUI:
            return generateSwiftUI(
                project: project,
                animation: selectedAnimation,
                interaction: selectedInteraction
            )
        case .metalAndPhysics:
            return generateMetalAndMotion(
                project: project,
                animation: selectedAnimation,
                interaction: selectedInteraction
            )
        case .jsonTokens:
            return generateJSON(
                project: project,
                animation: selectedAnimation,
                interaction: selectedInteraction
            )
        case .cssVariables:
            return generateCSS(project: project)
        }
    }

    static func generateSwiftUIPaletteSnippet(project: PaletteProject) -> String {
        let colorLines = project.tokens.map { token -> String in
            let safeName = sanitizedIdentifier(token.name)
            let l = token.lightRgb
            let d = token.rgb
            return String(
                format: "    static let %@ = Color.adaptive(light: (%.4f, %.4f, %.4f), dark: (%.4f, %.4f, %.4f))",
                safeName, l.0, l.1, l.2, d.0, d.1, d.2
            )
        }.joined(separator: "\n")

        return """
        import SwiftUI

        enum VibeUIPalette {
            static let title = "\(escapeString(project.title))"

        \(colorLines)
        }

        \(adaptiveColorExtension)
        """
    }

    static func generateSwiftUIMapKitSnippet(
        project: PaletteProject,
        config: StudioMapConfiguration
    ) -> String {
        let primary = project.tokens.first(where: { $0.role == .primary }) ?? project.tokens.first
        let secondary = project.tokens.first(where: { $0.role == .secondary }) ?? project.tokens.dropFirst().first
        let pHex = primary?.darkHex ?? "#60A5FA"
        let sHex = secondary?.darkHex ?? "#22D3EE"
        let elevationLiteral = config.is3D ? ".realistic" : ".flat"
        let poiLiteral = config.showPOI ? ".all" : ".excludingAll"
        let styleLiteral: String
        switch config.style {
        case .standard:
            styleLiteral = ".standard(elevation: \(elevationLiteral), emphasis: .automatic, pointsOfInterest: \(poiLiteral), showsTraffic: \(config.showTraffic))"
        case .imagery:
            styleLiteral = ".imagery(elevation: \(elevationLiteral))"
        case .hybrid:
            styleLiteral = ".hybrid(elevation: \(elevationLiteral), pointsOfInterest: \(poiLiteral), showsTraffic: \(config.showTraffic))"
        }

        return String(
            format: """
            import SwiftUI
            import MapKit

            struct VibeUIAdaptiveMapView: View {
                @State private var cameraPosition: MapCameraPosition = .camera(
                    MapCamera(
                        centerCoordinate: CLLocationCoordinate2D(latitude: %.5f, longitude: %.5f),
                        distance: %.0f,
                        heading: %.0f,
                        pitch: %.0f
                    )
                )

                private let centerCoordinate = CLLocationCoordinate2D(latitude: %.5f, longitude: %.5f)

                var body: some View {
                    Map(position: $cameraPosition) {
                        MapCircle(center: centerCoordinate, radius: 220)
                            .foregroundStyle(Color(hex: "%@").opacity(0.20))
                            .stroke(Color(hex: "%@"), lineWidth: 2)

                        Annotation("Sede Principal", coordinate: centerCoordinate) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title2)
                                .foregroundStyle(Color(hex: "%@"))
                        }
                    }
                    .mapStyle(%@)
                    .mapControls {
                        MapCompass()
                        MapScaleView()
                        MapPitchToggle()
                        MapUserLocationButton()
                    }
                    .tint(Color(hex: "%@"))
                }
            }

            %@
            """,
            config.latitude, config.longitude,
            config.distance,
            config.heading,
            config.pitch,
            config.latitude, config.longitude,
            pHex,
            pHex,
            sHex,
            styleLiteral,
            pHex,
            colorHexExtension
        )
    }

    static func generateSwiftUIAnimationSnippet(
        project: PaletteProject,
        animation: FullScreenAnimationPreset,
        speed: Double
    ) -> String {
        let rgb = project.tokens.first?.rgb ?? (0.145, 0.388, 0.922)
        let tint = String(format: "Color(red: %.4f, green: %.4f, blue: %.4f)", rgb.0, rgb.1, rgb.2)
        let duration = String(format: "%.2f", 1 / max(0.05, speed))
        if animation.kind == .taskProgress {
            return """
            import SwiftUI

            struct TaskProgressView: View {
                @Environment(\\.accessibilityReduceMotion) private var reduceMotion
                let progress: Double
                private let tint = \(tint)

                var body: some View {
                    VStack(spacing: 18) {
                        Image(systemName: "arrow.triangle.2.circlepath.icloud")
                            .font(.system(size: 38, weight: .medium))
                            .foregroundStyle(tint)
                        Text("Syncing files").font(.headline)
                        ProgressView(value: min(max(progress, 0), 1)).tint(tint)
                        Text(min(max(progress, 0), 1).formatted(.percent.precision(.fractionLength(0))))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding(24)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
                    .animation(reduceMotion ? nil : .easeInOut(duration: \(duration)), value: progress)
                }
            }
            """
        }
        if animation.kind == .taskCompletion {
            return """
            import SwiftUI

            struct TaskCompletionView: View {
                @Environment(\\.accessibilityReduceMotion) private var reduceMotion
                let isCompleted: Bool
                private let tint = \(tint)

                var body: some View {
                    VStack(spacing: 18) {
                        Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle.dotted")
                            .font(.system(size: 54))
                            .foregroundStyle(tint)
                            .scaleEffect(isCompleted && !reduceMotion ? 1.08 : 1)
                        Text(isCompleted ? "Completed" : "Processing").font(.headline)
                    }
                    .padding(24)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
                    .animation(reduceMotion ? nil : .spring(response: \(duration), dampingFraction: 0.75), value: isCompleted)
                }
            }
            """
        }
        let colors = project.tokens.prefix(3).map { token -> String in
            let rgb = token.rgb
            return String(format: "Color(red: %.4f, green: %.4f, blue: %.4f)", rgb.0, rgb.1, rgb.2)
        }.joined(separator: ", ")

        return String(
            format: """
            import SwiftUI

            struct VibeUIFullScreenStage: View {
                let paletteColors: [Color] = [%@]
                let animationTitle = "%@"
                let engine = "%@"
                let presetID = %d
                let speed: Double = %.2f

                var body: some View {
                    TimelineView(.animation) { timeline in
                        let elapsed = timeline.date.timeIntervalSinceReferenceDate * speed
                        Canvas { context, size in
                            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                            for index in paletteColors.indices {
                                let phase = elapsed + Double(index) * 1.15
                                let radius = 84.0 + 26.0 * sin(phase)
                                let rect = CGRect(
                                    x: center.x - radius + cos(phase) * 32,
                                    y: center.y - radius + sin(phase) * 32,
                                    width: radius * 2,
                                    height: radius * 2
                                )
                                context.fill(Path(ellipseIn: rect), with: .color(paletteColors[index].opacity(0.45)))
                            }
                        }
                        .blur(radius: 28)
                    }
                    .ignoresSafeArea()
                }
            }
            """,
            colors,
            escapeString(animation.title),
            escapeString(animation.engine.rawValue),
            animation.id,
            speed
        )
    }

    static func generateSwiftUIMicroInteractionSnippet(
        project: PaletteProject,
        interaction: MicroInteractionPreset
    ) -> String {
        let p0 = project.tokens.first?.rgb ?? (0.145, 0.388, 0.922)
        let p1 = project.tokens.dropFirst().first?.rgb ?? (0.024, 0.714, 0.831)
        let tint = String(format: "Color(red: %.4f, green: %.4f, blue: %.4f)", p0.0, p0.1, p0.2)

        if interaction.kind == .expandableDetails {
            return """
            import SwiftUI

            struct ExpandableDetailsView: View {
                @Environment(\\.accessibilityReduceMotion) private var reduceMotion
                @State private var isExpanded = false
                private let tint = \(tint)

                var body: some View {
                    VStack(alignment: .leading, spacing: 12) {
                        Button {
                            withAnimation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.8)) {
                                isExpanded.toggle()
                            }
                        } label: {
                            HStack {
                                Image(systemName: "doc.text.fill").foregroundStyle(tint)
                                Text("Task details").font(.headline)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
                        if isExpanded {
                            Text("Review the information before continuing.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .padding(18)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
                }
            }
            """
        }
        if interaction.kind == .bookmarkToggle {
            return """
            import SwiftUI

            struct SaveForLaterButton: View {
                @Environment(\\.accessibilityReduceMotion) private var reduceMotion
                @Binding var isSaved: Bool
                private let tint = \(tint)

                var body: some View {
                    Button {
                        withAnimation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.8)) {
                            isSaved.toggle()
                        }
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                                .font(.title2)
                                .foregroundStyle(tint)
                                .scaleEffect(isSaved && !reduceMotion ? 1.12 : 1)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(isSaved ? "Saved for later" : "Save for later").font(.headline)
                                Text("Tap to change").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(18)
                        .contentShape(Rectangle())
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
                    }
                    .buttonStyle(.plain)
                    .accessibilityValue(isSaved ? "Saved" : "Not saved")
                }
            }
            """
        }

        return String(
            format: """
            import SwiftUI

            struct VibeUIMicroInteractionView: View {
                @State private var isTriggered = false

                var body: some View {
                    Button {
                        withAnimation(.spring(response: 0.38, dampingFraction: 0.68)) {
                            isTriggered.toggle()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: isTriggered ? "checkmark.circle.fill" : "sparkles")
                            Text("%@")
                                .font(.headline.bold())
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 13)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: %.4f, green: %.4f, blue: %.4f),
                                    Color(red: %.4f, green: %.4f, blue: %.4f)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: Capsule()
                        )
                        .scaleEffect(isTriggered ? 1.05 : 1.0)
                    }
                    .buttonStyle(.plain)
                }
            }
            """,
            escapeString(interaction.title),
            p0.0, p0.1, p0.2,
            p1.0, p1.1, p1.2
        )
    }

    private static func generateSwiftUI(
        project: PaletteProject,
        animation: FullScreenAnimationPreset,
        interaction: MicroInteractionPreset
    ) -> String {
        let colorLines = project.tokens.map { token -> String in
            let safeName = sanitizedIdentifier(token.name)
            let l = token.lightRgb
            let d = token.rgb
            return String(
                format: "    static let %@ = Color.adaptive(light: (%.4f, %.4f, %.4f), dark: (%.4f, %.4f, %.4f))",
                safeName, l.0, l.1, l.2, d.0, d.1, d.2
            )
        }.joined(separator: "\n")

        let bgHex = project.useSolidBackground
            ? project.customBackgroundHex
            : (project.tokens.first(where: { $0.role == .background })?.darkHex ?? "#0B0E14")

        return """
        import SwiftUI
        #if canImport(AppKit)
        import AppKit
        #elseif canImport(UIKit)
        import UIKit
        #endif

        enum VibeUITokens {
            static let paletteTitle = "\(escapeString(project.title))"
            static let useSolidBackground = \(project.useSolidBackground)
            static let canvasBackgroundHex = "\(escapeString(bgHex))"
            static let activeFullScreenPreset = "\(escapeString(animation.title))"
            static let activeFullScreenPresetID = \(animation.id)
            static let activeFullScreenEngine = "\(escapeString(animation.engine.rawValue))"
            static let activeMicroInteractionPreset = "\(escapeString(interaction.title))"
            static let activeMicroInteractionEngine = "\(escapeString(interaction.engine.rawValue))"

        \(colorLines)
        }

        \(adaptiveColorExtension)

        struct LiquidGlassModifier: ViewModifier {
            var cornerRadius: CGFloat = 22

            func body(content: Content) -> some View {
                content
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.55), .white.opacity(0.08), .white.opacity(0.32)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.2
                            )
                    )
            }
        }

        extension View {
            func liquidGlass(cornerRadius: CGFloat = 22) -> some View {
                modifier(LiquidGlassModifier(cornerRadius: cornerRadius))
            }
        }
        """
    }

    private static func generateMetalAndMotion(
        project: PaletteProject,
        animation: FullScreenAnimationPreset,
        interaction: MicroInteractionPreset
    ) -> String {
        let p0 = project.tokens.first?.rgb ?? (0.145, 0.388, 0.922)
        let p1 = project.tokens.dropFirst().first?.rgb ?? (0.024, 0.714, 0.831)
        let p2 = project.tokens.dropFirst(2).first?.rgb ?? (0.961, 0.620, 0.043)

        return String(
            format: """
            import SwiftUI
            import MetalKit
            import SpriteKit
            import QuartzCore

            enum VibeUIMotionConfig {
                static let activeFullScreen = "%@ (%@)"
                static let activeFullScreenPresetID = %d
                static let activeInteraction = "%@ (%@)"
                static let primaryVector = SIMD4<Float>(%.4f, %.4f, %.4f, 1.0)
                static let secondaryVector = SIMD4<Float>(%.4f, %.4f, %.4f, 1.0)
                static let accentVector = SIMD4<Float>(%.4f, %.4f, %.4f, 1.0)
            }

            struct LiquidGlassRefractiveButton: View {
                let title: String
                let action: () -> Void
                @State private var isPressed = false

                var body: some View {
                    Button(action: action) {
                        Text(title)
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color(red: %.4f, green: %.4f, blue: %.4f),
                                        Color(red: %.4f, green: %.4f, blue: %.4f)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                in: Capsule()
                            )
                            .overlay(
                                Capsule()
                                    .stroke(
                                        LinearGradient(
                                            colors: [.white.opacity(0.75), .white.opacity(0.12), .white.opacity(0.45)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1.5
                                    )
                            )
                            .scaleEffect(isPressed ? 0.96 : 1.0)
                    }
                    .buttonStyle(.plain)
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { _ in withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) { isPressed = true } }
                            .onEnded { _ in withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) { isPressed = false } }
                    )
                }
            }
            """,
            escapeString(animation.title),
            escapeString(animation.engine.rawValue),
            animation.id,
            escapeString(interaction.title),
            escapeString(interaction.engine.rawValue),
            p0.0, p0.1, p0.2,
            p1.0, p1.1, p1.2,
            p2.0, p2.1, p2.2,
            p0.0, p0.1, p0.2,
            p1.0, p1.1, p1.2
        )
    }

    private static func generateJSON(
        project: PaletteProject,
        animation: FullScreenAnimationPreset,
        interaction: MicroInteractionPreset
    ) -> String {
        let tokenEntries = project.tokens.map { token -> String in
            let lOklch = token.lightOklch
            let dOklch = token.darkOklch
            return String(
                format: """
                    "%@": {
                      "role": "%@",
                      "light": { "hex": "%@", "oklch": { "L": %.4f, "C": %.4f, "H": %.1f } },
                      "dark": { "hex": "%@", "oklch": { "L": %.4f, "C": %.4f, "H": %.1f } }
                    }
                """,
                escapeString(token.name),
                escapeString(token.role.rawValue),
                escapeString(token.lightHex), lOklch.l, lOklch.c, lOklch.h,
                escapeString(token.darkHex), dOklch.l, dOklch.c, dOklch.h
            )
        }.joined(separator: ",\n")

        return """
        {
          "project": "\(escapeString(project.title))",
          "colorSpace": "OKLCH + sRGB",
          "wcagTarget": "WCAG 2.2 AA",
          "solidBackground": {
            "enabled": \(project.useSolidBackground),
            "hex": "\(escapeString(project.customBackgroundHex))"
          },
          "motion": {
            "fullScreenAnimation": {
              "title": "\(escapeString(animation.title))",
              "id": \(animation.id),
              "engine": "\(escapeString(animation.engine.rawValue))",
              "category": "\(escapeString(animation.category.rawValue))"
            },
            "microInteraction": {
              "title": "\(escapeString(interaction.title))",
              "engine": "\(escapeString(interaction.engine.rawValue))",
              "category": "\(escapeString(interaction.category.rawValue))"
            }
          },
          "tokens": {
        \(tokenEntries)
          }
        }
        """
    }

    private static func generateCSS(project: PaletteProject) -> String {
        let vars = project.tokens.map { token in
            let slug = cssSlug(token.name)
            return "  --cc-\(slug): light-dark(\(token.lightHex), \(token.darkHex));"
        }.joined(separator: "\n")

        let bgLine: String
        if project.useSolidBackground {
            bgLine = "  --cc-canvas-bg: \(project.customBackgroundHex);"
        } else if let bgToken = project.tokens.first(where: { $0.role == .background }) {
            let bgSlug = cssSlug(bgToken.name)
            bgLine = "  --cc-canvas-bg: var(--cc-\(bgSlug), light-dark(\(bgToken.lightHex), \(bgToken.darkHex)));"
        } else {
            bgLine = "  --cc-canvas-bg: light-dark(#F8FAFC, #0B0E14);"
        }

        return """
        :root {
          color-scheme: light dark;
        \(bgLine)
        \(vars)
        }

        .liquid-glass-surface {
          background: rgba(255, 255, 255, 0.10);
          backdrop-filter: blur(24px) saturate(165%);
          -webkit-backdrop-filter: blur(24px) saturate(165%);
          border: 1px solid rgba(255, 255, 255, 0.24);
          border-radius: 22px;
        }
        """
    }

    private static func cssSlug(_ raw: String) -> String {
        let filtered = raw
            .lowercased()
            .map { $0.isLetter || $0.isNumber ? String($0) : "-" }
            .joined()
        let collapsed = filtered.replacingOccurrences(of: "-+", with: "-", options: .regularExpression)
        let trimmed = collapsed.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return trimmed.isEmpty ? "token-color" : trimmed
    }

    private static func sanitizedIdentifier(_ raw: String) -> String {
        let allowed = raw.filter { $0.isLetter || $0.isNumber }
        guard let first = allowed.first else { return "tokenColor" }
        if first.isNumber {
            return "color\(allowed)"
        }
        return allowed.prefix(1).lowercased() + allowed.dropFirst()
    }

    private static func escapeString(_ raw: String) -> String {
        raw
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }

    private static let adaptiveColorExtension = """
    extension Color {
        static func adaptive(
            light: (r: Double, g: Double, b: Double),
            dark: (r: Double, g: Double, b: Double)
        ) -> Color {
            #if canImport(UIKit)
            return Color(UIColor { traits in
                let c = traits.userInterfaceStyle == .dark ? dark : light
                return UIColor(red: c.r, green: c.g, blue: c.b, alpha: 1.0)
            })
            #elseif canImport(AppKit)
            return Color(NSColor(name: nil) { appearance in
                let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                let c = isDark ? dark : light
                return NSColor(srgbRed: c.r, green: c.g, blue: c.b, alpha: 1.0)
            })
            #else
            return Color(red: dark.r, green: dark.g, blue: dark.b)
            #endif
        }
    }
    """

    private static let colorHexExtension = """
    extension Color {
        init(hex: String) {
            let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
            var value: UInt64 = 0
            Scanner(string: cleaned).scanHexInt64(&value)
            let r = Double((value >> 16) & 0xFF) / 255.0
            let g = Double((value >> 8) & 0xFF) / 255.0
            let b = Double(value & 0xFF) / 255.0
            self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
        }
    }
    """
}
