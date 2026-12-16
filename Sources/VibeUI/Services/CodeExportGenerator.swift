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
}

struct StudioMapConfiguration: Hashable, Codable {
    var latitude: Double = MapDefaults.latitude
    var longitude: Double = MapDefaults.longitude
    var style: MapStyleOption = .standard
    var is3D: Bool = true
    var showTraffic: Bool = false
    var showPOI: Bool = true
    var distance: Double = MapDefaults.distance
    var pitch: Double = MapDefaults.pitch
    var heading: Double = MapDefaults.heading
}

struct DerivedExportColor: Equatable {
    let name: String
    let lightHex: String
    let darkHex: String
}

enum DerivedExportColors {
    static func all(project: PaletteProject) -> [DerivedExportColor] {
        let brandRoles: [(role: ColorToken.TokenRole, baseName: String, onName: String)] = [
            (.primary, "primary", "onPrimary"),
            (.secondary, "secondary", "onSecondary"),
            (.accent, "accent", "onAccent")
        ]
        var derived: [DerivedExportColor] = []
        for brand in brandRoles {
            guard let token = project.tokens.first(where: { $0.role == brand.role }) else { continue }
            derived.append(DerivedExportColor(
                name: brand.onName,
                lightHex: onColorHex(for: token.lightHex),
                darkHex: onColorHex(for: token.darkHex)
            ))
            derived.append(DerivedExportColor(
                name: brand.baseName + "Hover",
                lightHex: lightnessShiftedHex(token.lightHex, delta: -0.045),
                darkHex: lightnessShiftedHex(token.darkHex, delta: 0.045)
            ))
            derived.append(DerivedExportColor(
                name: brand.baseName + "Active",
                lightHex: lightnessShiftedHex(token.lightHex, delta: -0.09),
                darkHex: lightnessShiftedHex(token.darkHex, delta: 0.09)
            ))
        }
        return derived
    }

    static func onColorHex(for hex: String) -> String {
        let blackContrast = WCAGAuditor.contrastRatio(hex1: "#000000", hex2: hex)
        let whiteContrast = WCAGAuditor.contrastRatio(hex1: "#FFFFFF", hex2: hex)
        return blackContrast >= whiteContrast ? "#000000" : "#FFFFFF"
    }

    static func lightnessShiftedHex(_ hex: String, delta: Double) -> String {
        var oklch = OKLCHConverter.oklch(from: hex)
        oklch.l = min(0.98, max(0.02, oklch.l + delta))
        return OKLCHConverter.hex(from: oklch)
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
        let colorLines = adaptiveColorLines(project: project)

        return """
        import SwiftUI

        enum VibeUIPalette {
            static let title = "\(escapeString(project.title))"

        \(colorLines)
        }

        \(adaptiveColorExtension)
        """
    }

    private static func adaptiveColorLines(project: PaletteProject) -> String {
        var usedNames = Set<String>()
        let tokenLines = project.tokens.map { token -> String in
            let safeName = uniqueSanitizedIdentifier(token.name, usedNames: &usedNames)
            let l = token.lightRgb
            let d = token.darkRgb
            return String(
                format: "    static let %@ = Color.adaptive(light: (%.4f, %.4f, %.4f), dark: (%.4f, %.4f, %.4f))",
                locale: Locale(identifier: "en_US_POSIX"),
                safeName, l.0, l.1, l.2, d.0, d.1, d.2
            )
        }
        let derivedLines = DerivedExportColors.all(project: project).map { derived -> String in
            let safeName = uniqueSanitizedIdentifier(derived.name, usedNames: &usedNames)
            let l = ColorHexConverter.rgb(from: derived.lightHex)
            let d = ColorHexConverter.rgb(from: derived.darkHex)
            return String(
                format: "    static let %@ = Color.adaptive(light: (%.4f, %.4f, %.4f), dark: (%.4f, %.4f, %.4f))",
                locale: Locale(identifier: "en_US_POSIX"),
                safeName, l.0, l.1, l.2, d.0, d.1, d.2
            )
        }
        return (tokenLines + derivedLines).joined(separator: "\n")
    }

    private static func roleDarkRgb(
        project: PaletteProject,
        role: ColorToken.TokenRole,
        fallback: (Double, Double, Double)
    ) -> (Double, Double, Double) {
        project.tokens.first(where: { $0.role == role })?.darkRgb ?? fallback
    }

    static func generateSwiftUIMapKitSnippet(
        project: PaletteProject,
        config: StudioMapConfiguration
    ) -> String {
        let primary = project.tokens.first(where: { $0.role == .primary }) ?? project.tokens.first
        let secondary = project.tokens.first(where: { $0.role == .secondary }) ?? primary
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

                        Annotation("Headquarters", coordinate: centerCoordinate) {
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
            locale: Locale(identifier: "en_US_POSIX"),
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
        let colors = [
            roleDarkRgb(project: project, role: .primary, fallback: (0.145, 0.388, 0.922)),
            roleDarkRgb(project: project, role: .secondary, fallback: (0.024, 0.714, 0.831)),
            roleDarkRgb(project: project, role: .accent, fallback: (0.961, 0.620, 0.043))
        ].map { rgb in
            String(format: "Color(red: %.4f, green: %.4f, blue: %.4f)", locale: Locale(identifier: "en_US_POSIX"), rgb.0, rgb.1, rgb.2)
        }.joined(separator: ", ")
        if let century = CenturyAnimationExports.snippet(for: animation.id, colorsLiteral: colors) {
            return century
        }
        if let renewed = RenewedAnimationExports.snippet(for: animation.id, colorsLiteral: colors) {
            return renewed
        }
        let shapeCount = 4 + (animation.id % 7)
        let baseRadius = 52.0 + Double(animation.id % 37) * 1.7
        let speedFactor = 0.55 + Double(animation.id) * 0.011
        let phaseStep = 0.83 + Double(animation.id % 29) * 0.037
        let blurRadius = 18.0 + Double(animation.id % 13)
        let usesFill = animation.id % 2 == 0
        let drawCall = usesFill
            ? "context.fill(Path(ellipseIn: rect), with: .color(paletteColors[index].opacity(0.45)))"
            : "context.stroke(Path(ellipseIn: rect), with: .color(paletteColors[index].opacity(0.8)), style: StrokeStyle(lineWidth: 2.5))"
        let approximationNote: String
        switch animation.engine {
        case .metalShader:
            approximationNote = "// NOTE: \(animation.title) is a Metal GPU shader (mode \(animation.id)) in VibeUI. This Canvas version is a visual approximation, not the shader."
        case .spriteKit:
            approximationNote = "// NOTE: \(animation.title) is a SpriteKit physics scene in VibeUI. This Canvas version approximates its motion without the physics simulation."
        case .realityKit:
            approximationNote = "// NOTE: \(animation.title) is a SceneKit 3D scene in VibeUI. This Canvas version approximates it in 2D."
        default:
            approximationNote = "// SwiftUI Canvas approximation of \(animation.title)."
        }

        return String(
            format: """
            import SwiftUI

            %@

            struct VibeUIFullScreenStage: View {
                @Environment(\\.accessibilityReduceMotion) private var reduceMotion
                let paletteColors: [Color] = [%@]
                let animationTitle = "%@"
                let animationKind = "%@"
                let animationCategory = "%@"
                let engine = "%@"
                let speed: Double = %.2f

                var body: some View {
                    TimelineView(.animation(paused: reduceMotion)) { timeline in
                        let elapsed = timeline.date.timeIntervalSinceReferenceDate * speed * %.2f
                        Canvas { context, size in
                            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                            for index in 0..<%d {
                                let phase = elapsed + Double(index) * %.2f
                                let radius = %.1f + 26.0 * sin(phase)
                                let rect = CGRect(
                                    x: center.x - radius + cos(phase) * 32,
                                    y: center.y - radius + sin(phase) * 32,
                                    width: radius * 2,
                                    height: radius * 2
                                )
                                %@
                            }
                        }
                        .blur(radius: %.0f)
                    }
                    .ignoresSafeArea()
                    .accessibilityLabel(animationTitle)
                }
            }
            """,
            locale: Locale(identifier: "en_US_POSIX"),
            approximationNote,
            colors,
            escapeString(animation.title),
            escapeString(String(describing: animation.kind)),
            escapeString(animation.category.rawValue),
            escapeString(animation.engine.rawValue),
            speed,
            speedFactor,
            shapeCount,
            phaseStep,
            baseRadius,
            drawCall,
            blurRadius
        )
    }

    static func generateSwiftUIMicroInteractionSnippet(
        project: PaletteProject,
        interaction: MicroInteractionPreset
    ) -> String {
        let p0 = roleDarkRgb(project: project, role: .primary, fallback: (0.145, 0.388, 0.922))
        let p1 = roleDarkRgb(project: project, role: .secondary, fallback: (0.024, 0.714, 0.831))
        let renewedColors = [p0, p1].map { rgb in
            String(format: "Color(red: %.4f, green: %.4f, blue: %.4f)", locale: Locale(identifier: "en_US_POSIX"), rgb.0, rgb.1, rgb.2)
        }.joined(separator: ", ")
        if let renewed = RenewedMicroExports.snippet(for: interaction.id, colorsLiteral: renewedColors) {
            return renewed
        }
        let response = 0.26 + Double(interaction.id) * 0.0045
        let damping = 0.55 + Double(interaction.id % 31) * 0.011
        let scale = 1.02 + Double(interaction.id % 17) * 0.006
        let horizontalPadding = 18 + (interaction.id % 9)
        let verticalPadding = 11 + (interaction.id % 5)
        let icon = interaction.category == .feedback ? "checkmark.circle.fill" : "sparkles"
        let approximationNote: String
        switch interaction.engine {
        case .swiftUICanvas, .coreAnimation:
            approximationNote = "// SwiftUI approximation of \(interaction.title) (\(interaction.engine.rawValue))."
        default:
            approximationNote = "// NOTE: \(interaction.title) uses \(interaction.engine.rawValue) in VibeUI. This is a SwiftUI approximation of its trigger and feedback, not the native engine."
        }

        return String(
            format: """
            import SwiftUI

            %@

            struct VibeUIMicroInteractionView: View {
                @Environment(\\.accessibilityReduceMotion) private var reduceMotion
                @State private var isTriggered = false
                let interactionTitle = "%@"
                let interactionKind = "%@"
                let interactionCategory = "%@"
                let engine = "%@"
                let sourceReference = "%@"

                var body: some View {
                    Button {
                        withAnimation(reduceMotion ? nil : .spring(response: %.3f, dampingFraction: %.3f)) {
                            isTriggered.toggle()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: isTriggered ? "checkmark.circle.fill" : "%@")
                            Text(interactionTitle)
                                .font(.headline.bold())
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, %d)
                        .padding(.vertical, %d)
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
                        .scaleEffect(isTriggered ? %.3f : 1.0)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(interactionTitle)
                }
            }
            """,
            locale: Locale(identifier: "en_US_POSIX"),
            approximationNote,
            escapeString(interaction.title),
            escapeString(String(describing: interaction.kind)),
            escapeString(interaction.category.rawValue),
            escapeString(interaction.engine.rawValue),
            escapeString(interaction.sourceReference),
            response,
            damping,
            icon,
            horizontalPadding,
            verticalPadding,
            p0.0, p0.1, p0.2,
            p1.0, p1.1, p1.2,
            scale
        )
    }

    private static func generateSwiftUI(
        project: PaletteProject,
        animation: FullScreenAnimationPreset,
        interaction: MicroInteractionPreset
    ) -> String {
        let colorLines = adaptiveColorLines(project: project)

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
        let p0 = roleDarkRgb(project: project, role: .primary, fallback: (0.145, 0.388, 0.922))
        let p1 = roleDarkRgb(project: project, role: .secondary, fallback: (0.024, 0.714, 0.831))
        let p2 = roleDarkRgb(project: project, role: .accent, fallback: (0.961, 0.620, 0.043))

        return String(
            format: """
            import SwiftUI
            import MetalKit
            import SpriteKit
            import QuartzCore

            enum VibeUIMotionConfig {
                static let activeFullScreen = "%@ (%@)"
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
            locale: Locale(identifier: "en_US_POSIX"),
            escapeString(animation.title),
            escapeString(animation.engine.rawValue),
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
                locale: Locale(identifier: "en_US_POSIX"),
                escapeString(token.name),
                escapeString(token.role.rawValue),
                escapeString(token.lightHex), lOklch.l, lOklch.c, lOklch.h,
                escapeString(token.darkHex), dOklch.l, dOklch.c, dOklch.h
            )
        }.joined(separator: ",\n")

        let derivedEntries = DerivedExportColors.all(project: project).map { derived -> String in
            String(
                format: """
                    "%@": { "light": "%@", "dark": "%@" }
                """,
                locale: Locale(identifier: "en_US_POSIX"),
                escapeString(derived.name),
                escapeString(derived.lightHex),
                escapeString(derived.darkHex)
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
              "engine": "\(escapeString(animation.engine.rawValue))",
              "category": "\(escapeString(animation.category.rawValue))"
            },
            "microInteraction": {
              "title": "\(escapeString(interaction.title))",
              "engine": "\(escapeString(interaction.engine.rawValue))",
              "reference": "\(escapeString(interaction.sourceReference))"
            }
          },
          "tokens": {
        \(tokenEntries)
          },
          "derived": {
        \(derivedEntries)
          }
        }
        """
    }

    private static func generateCSS(project: PaletteProject) -> String {
        var usedSlugs = Set<String>()
        let sluggedTokens = project.tokens.map { token in
            (token: token, slug: uniqueCssSlug(token.name, usedSlugs: &usedSlugs))
        }
        let tokenVars = sluggedTokens.map { pair in
            "  --cc-\(pair.slug): light-dark(\(pair.token.lightHex), \(pair.token.darkHex));"
        }
        let derivedVars = DerivedExportColors.all(project: project).map { derived in
            "  --cc-\(uniqueCssSlug(derived.name, usedSlugs: &usedSlugs)): light-dark(\(derived.lightHex), \(derived.darkHex));"
        }
        let vars = (tokenVars + derivedVars).joined(separator: "\n")

        let bgLine: String
        if project.useSolidBackground {
            bgLine = "  --cc-canvas-bg: \(project.customBackgroundHex);"
        } else if let bgPair = sluggedTokens.first(where: { $0.token.role == .background }) {
            bgLine = "  --cc-canvas-bg: var(--cc-\(bgPair.slug), light-dark(\(bgPair.token.lightHex), \(bgPair.token.darkHex)));"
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
        var kebab = ""
        var previous: Character? = nil
        for character in raw {
            if character.isUppercase, let previous, previous.isLowercase || previous.isNumber {
                kebab.append("-")
            }
            kebab.append(character)
            previous = character
        }
        let filtered = kebab
            .lowercased()
            .map { $0.isLetter || $0.isNumber ? String($0) : "-" }
            .joined()
        let collapsed = filtered.replacingOccurrences(of: "-+", with: "-", options: .regularExpression)
        let trimmed = collapsed.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return trimmed.isEmpty ? "token-color" : trimmed
    }

    private static func uniqueCssSlug(_ raw: String, usedSlugs: inout Set<String>) -> String {
        var slug = cssSlug(raw)
        var suffix = 2
        while usedSlugs.contains(slug) {
            slug = "\(cssSlug(raw))-\(suffix)"
            suffix += 1
        }
        usedSlugs.insert(slug)
        return slug
    }

    private static func uniqueSanitizedIdentifier(_ raw: String, usedNames: inout Set<String>) -> String {
        var name = sanitizedIdentifier(raw)
        if swiftKeywords.contains(name) {
            name += "Token"
        }
        var suffix = 2
        var candidate = name
        while usedNames.contains(candidate) {
            candidate = "\(name)\(suffix)"
            suffix += 1
        }
        usedNames.insert(candidate)
        return candidate
    }

    private static let swiftKeywords: Set<String> = [
        "associatedtype", "class", "deinit", "enum", "extension", "fileprivate",
        "func", "import", "init", "inout", "internal", "let", "open", "operator",
        "private", "precedencegroup", "protocol", "public", "rethrows", "static",
        "struct", "subscript", "typealias", "var", "break", "case", "catch",
        "continue", "default", "defer", "do", "else", "fallthrough", "for",
        "guard", "if", "in", "repeat", "return", "throw", "switch", "where",
        "while", "as", "any", "false", "is", "nil", "self", "Self", "super",
        "throws", "true", "try", "type", "Protocol"
    ]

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
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "\\r")
            .replacingOccurrences(of: "\t", with: "\\t")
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
