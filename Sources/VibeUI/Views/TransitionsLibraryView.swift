import SwiftUI

struct TransitionPreset: Identifiable, Hashable {
    enum Category: String, CaseIterable, Identifiable {
        case swiftUINative
        case perspective3D
        case geometric
        case physicsPortal

        var id: String { rawValue }

        func localizedTitle(language: AppLanguage) -> String {
            switch self {
            case .swiftUINative:
                return L10n.stageString("transitions.cat.native", language: language)
            case .perspective3D:
                return L10n.stageString("transitions.cat.perspective3d", language: language)
            case .geometric:
                return L10n.stageString("transitions.cat.geometric", language: language)
            case .physicsPortal:
                return L10n.stageString("transitions.cat.physics", language: language)
            }
        }
    }

    enum MotionType: String, CaseIterable, Hashable {
        case pushLeading
        case pushBottom
        case slideHorizontal
        case moveEdgeTrailing
        case moveEdgeBottom
        case opacityCrossfade
        case blurMaterialize
        case scaleCenterSpring
        case scaleBottomSheet
        case asymmetricNavigation
        case flip3DY
        case flip3DX
        case cubeRotate3D
        case doorSwing3D
        case cardDeckFan3D
        case coverFlow3D
        case foldOrigami3D
        case tiltWheelClockwise
        case splitVerticalDoors
        case irisCircleExpand
        case accordionVertical
        case accordionHorizontal
        case curtainRevealTop
        case zoomPortalBurst
        case dropGravityBounce
        case glideDiagonalNW
        case vortexSpiralSpin
        case parallaxDepthPush
        case bouncePopElastic
        case glassMorphDissolve
        case notificationBanner
        case contextualActions

        func localizedName(language: AppLanguage) -> String {
            switch self {
            case .pushLeading, .pushBottom: return L10n.stageString("transitions.motion.push", language: language)
            case .slideHorizontal, .moveEdgeTrailing, .moveEdgeBottom, .glideDiagonalNW:
                return L10n.stageString("transitions.motion.slide", language: language)
            case .opacityCrossfade: return L10n.stageString("transitions.motion.fade", language: language)
            case .blurMaterialize: return L10n.stageString("transitions.motion.blur", language: language)
            case .scaleCenterSpring, .scaleBottomSheet: return L10n.stageString("transitions.motion.scale", language: language)
            case .asymmetricNavigation: return L10n.stageString("transitions.motion.asymmetric", language: language)
            case .flip3DY, .flip3DX, .doorSwing3D: return L10n.stageString("transitions.motion.flip3D", language: language)
            case .cubeRotate3D: return L10n.stageString("transitions.motion.cube3D", language: language)
            case .cardDeckFan3D: return L10n.stageString("transitions.motion.cardsDeck", language: language)
            case .coverFlow3D: return L10n.stageString("transitions.motion.carousel3D", language: language)
            case .foldOrigami3D: return L10n.stageString("transitions.motion.natGeoFold", language: language)
            case .tiltWheelClockwise: return L10n.stageString("transitions.motion.panTilt", language: language)
            case .splitVerticalDoors: return L10n.stageString("transitions.motion.doorsSplit", language: language)
            case .irisCircleExpand: return L10n.stageString("transitions.motion.irisCircle", language: language)
            case .accordionVertical, .accordionHorizontal: return L10n.stageString("transitions.motion.accordionFold", language: language)
            case .curtainRevealTop: return L10n.stageString("transitions.motion.curtainRise", language: language)
            case .zoomPortalBurst: return L10n.stageString("transitions.motion.portalZoom", language: language)
            case .dropGravityBounce: return L10n.stageString("transitions.motion.gravityDrop", language: language)
            case .vortexSpiralSpin, .bouncePopElastic: return L10n.stageString("transitions.motion.pop", language: language)
            case .parallaxDepthPush: return L10n.stageString("transitions.motion.depthStack", language: language)
            case .glassMorphDissolve: return L10n.stageString("transitions.motion.liquidRipple", language: language)
            case .notificationBanner, .contextualActions:
                return L10n.stageString("transitions.motion.slide", language: language)
            }
        }

        func localizedBadge(language: AppLanguage) -> String {
            switch self {
            case .pushLeading, .pushBottom, .slideHorizontal, .moveEdgeTrailing, .moveEdgeBottom,
                 .opacityCrossfade, .blurMaterialize, .scaleCenterSpring, .scaleBottomSheet, .asymmetricNavigation,
                 .notificationBanner, .contextualActions:
                return L10n.stageString("transitions.badge.swiftui", language: language)
            case .flip3DY, .flip3DX, .cubeRotate3D, .doorSwing3D, .cardDeckFan3D, .coverFlow3D, .foldOrigami3D:
                return L10n.stageString("transitions.badge.transform3d", language: language)
            case .tiltWheelClockwise, .splitVerticalDoors, .irisCircleExpand, .accordionVertical, .accordionHorizontal, .curtainRevealTop:
                return L10n.stageString("transitions.badge.geometry", language: language)
            case .zoomPortalBurst, .dropGravityBounce, .glideDiagonalNW, .vortexSpiralSpin, .parallaxDepthPush, .bouncePopElastic, .glassMorphDissolve:
                return L10n.stageString("transitions.badge.physics", language: language)
            }
        }
    }

    let id: Int
    let category: Category
    let reference: String
    let motion: MotionType

    func localizedTitle(language: AppLanguage) -> String {
        L10n.stageString("transitions.preset.\(id).title", language: language)
    }

    func localizedSubtitle(language: AppLanguage) -> String {
        L10n.stageString("transitions.preset.\(id).subtitle", language: language)
    }

    var swiftUISnippet: String {
        switch motion {
        case .pushLeading:
            return """
            .transition(.push(from: .leading))
            """
        case .pushBottom:
            return """
            .transition(.push(from: .bottom))
            """
        case .slideHorizontal:
            return """
            .transition(.slide)
            """
        case .moveEdgeTrailing:
            return """
            .transition(.move(edge: .trailing).combined(with: .opacity))
            """
        case .moveEdgeBottom:
            return """
            .transition(.move(edge: .bottom).combined(with: .opacity))
            """
        case .opacityCrossfade:
            return """
            .transition(.opacity)
            """
        case .blurMaterialize:
            return """
            .transition(.opacity.combined(with: .scale(scale: 0.96)))
            """
        case .scaleCenterSpring:
            return """
            .transition(.scale(scale: 0.55, anchor: .center).combined(with: .opacity))
            """
        case .scaleBottomSheet:
            return """
            .transition(.scale(scale: 0.86, anchor: .bottom).combined(with: .move(edge: .bottom)))
            """
        case .asymmetricNavigation:
            return """
            .transition(.asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .scale(scale: 0.90).combined(with: .opacity)
            ))
            """
        case .flip3DY:
            return """
            .rotation3DEffect(.degrees(isPresented ? 0 : 90), axis: (x: 0, y: 1, z: 0), perspective: 0.52)
            """
        case .flip3DX:
            return """
            .rotation3DEffect(.degrees(isPresented ? 0 : -90), axis: (x: 1, y: 0, z: 0), perspective: 0.52)
            """
        case .cubeRotate3D:
            return """
            .rotation3DEffect(.degrees(isPresented ? 0 : 78), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: 0.52)
            """
        case .doorSwing3D:
            return """
            .rotation3DEffect(.degrees(isPresented ? 0 : -84), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: 0.52)
            """
        case .cardDeckFan3D:
            return """
            .rotation3DEffect(.degrees(isPresented ? 0 : 28), axis: (x: 1, y: -0.4, z: 0), anchor: .bottom, perspective: 0.52)
            """
        case .coverFlow3D:
            return """
            .rotation3DEffect(.degrees(isPresented ? 0 : -55), axis: (x: 0, y: 1, z: 0), perspective: 0.52)
            """
        case .foldOrigami3D:
            return """
            .rotation3DEffect(.degrees(isPresented ? 0 : 88), axis: (x: 1, y: 0, z: 0), anchor: .top, perspective: 0.52)
            """
        case .tiltWheelClockwise:
            return """
            .rotationEffect(.degrees(isPresented ? 0 : 18))
            .offset(x: isPresented ? 0 : 180, y: isPresented ? 0 : 60)
            """
        case .splitVerticalDoors:
            return """
            .mask(
                HStack(spacing: 0) {
                    Rectangle().scaleEffect(x: isPresented ? 1 : 0.001, y: 1, anchor: .leading)
                    Rectangle().scaleEffect(x: isPresented ? 1 : 0.001, y: 1, anchor: .trailing)
                }
            )
            """
        case .irisCircleExpand:
            return """
            .clipShape(Circle().scale(isPresented ? 1.48 : 0.001))
            """
        case .accordionVertical:
            return """
            .scaleEffect(x: 1.0, y: isPresented ? 1.0 : 0.04, anchor: .center)
            """
        case .accordionHorizontal:
            return """
            .scaleEffect(x: isPresented ? 1.0 : 0.04, y: 1.0, anchor: .center)
            """
        case .curtainRevealTop:
            return """
            .mask(Rectangle().scaleEffect(x: 1, y: isPresented ? 1 : 0.001, anchor: .bottom))
            """
        case .zoomPortalBurst:
            return """
            .transition(.scale(scale: 0.14).combined(with: .opacity))
            """
        case .dropGravityBounce:
            return """
            .transition(.offset(y: -260).combined(with: .scale(scale: 0.85)).combined(with: .opacity))
            """
        case .glideDiagonalNW:
            return """
            .transition(.offset(x: -180, y: -180).combined(with: .opacity))
            """
        case .vortexSpiralSpin:
            return """
            .rotationEffect(.degrees(isPresented ? 0 : 180))
            .scaleEffect(isPresented ? 1.0 : 0.12)
            """
        case .parallaxDepthPush:
            return """
            .transition(.asymmetric(
                insertion: .offset(x: 240).combined(with: .opacity),
                removal: .scale(scale: 0.86).combined(with: .offset(x: -80)).combined(with: .opacity)
            ))
            """
        case .bouncePopElastic:
            return """
            .transition(.scale(scale: 0.35).combined(with: .opacity))
            """
        case .glassMorphDissolve:
            return """
            .transition(.scale(scale: 1.08).combined(with: .opacity))
            """
        case .notificationBanner:
            return """
            .transition(.asymmetric(
                insertion: .offset(y: -24).combined(with: .opacity),
                removal: .opacity
            ))
            """
        case .contextualActions:
            return """
            .transition(.scale(scale: 0.92, anchor: .bottom).combined(with: .opacity))
            """
        }
    }

    var transition: AnyTransition {
        switch motion {
        case .pushLeading:
            return .push(from: .leading)
        case .pushBottom:
            return .push(from: .bottom)
        case .slideHorizontal:
            return .slide
        case .moveEdgeTrailing:
            return .move(edge: .trailing).combined(with: .opacity)
        case .moveEdgeBottom:
            return .move(edge: .bottom).combined(with: .opacity)
        case .opacityCrossfade:
            return .opacity
        case .blurMaterialize:
            return .modifier(
                active: BlurRevealModifier(blur: 18, opacity: 0),
                identity: BlurRevealModifier(blur: 0, opacity: 1)
            )
        case .scaleCenterSpring:
            return .scale(scale: 0.55, anchor: .center).combined(with: .opacity)
        case .scaleBottomSheet:
            return .scale(scale: 0.86, anchor: .bottom).combined(with: .move(edge: .bottom))
        case .asymmetricNavigation:
            return .asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .scale(scale: 0.90).combined(with: .opacity)
            )
        case .flip3DY:
            return .modifier(
                active: Perspective3DModifier(angle: 90, axis: (0, 1, 0), anchor: .center, offsetX: 0, offsetY: 0, scale: 0.94, opacity: 0.05),
                identity: Perspective3DModifier(angle: 0, axis: (0, 1, 0), anchor: .center, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
            )
        case .flip3DX:
            return .modifier(
                active: Perspective3DModifier(angle: -90, axis: (1, 0, 0), anchor: .center, offsetX: 0, offsetY: 0, scale: 0.94, opacity: 0.05),
                identity: Perspective3DModifier(angle: 0, axis: (1, 0, 0), anchor: .center, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
            )
        case .cubeRotate3D:
            return .asymmetric(
                insertion: .modifier(
                    active: Perspective3DModifier(angle: 78, axis: (0, 1, 0), anchor: .leading, offsetX: 140, offsetY: 0, scale: 0.96, opacity: 0.2),
                    identity: Perspective3DModifier(angle: 0, axis: (0, 1, 0), anchor: .leading, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
                ),
                removal: .modifier(
                    active: Perspective3DModifier(angle: -78, axis: (0, 1, 0), anchor: .trailing, offsetX: -140, offsetY: 0, scale: 0.96, opacity: 0.2),
                    identity: Perspective3DModifier(angle: 0, axis: (0, 1, 0), anchor: .trailing, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
                )
            )
        case .doorSwing3D:
            return .modifier(
                active: Perspective3DModifier(angle: -84, axis: (0, 1, 0), anchor: .leading, offsetX: -20, offsetY: 0, scale: 0.95, opacity: 0.0),
                identity: Perspective3DModifier(angle: 0, axis: (0, 1, 0), anchor: .leading, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
            )
        case .cardDeckFan3D:
            return .modifier(
                active: Perspective3DModifier(angle: 28, axis: (1, -0.4, 0), anchor: .bottom, offsetX: 90, offsetY: 160, scale: 0.84, opacity: 0.0),
                identity: Perspective3DModifier(angle: 0, axis: (1, -0.4, 0), anchor: .bottom, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
            )
        case .coverFlow3D:
            return .asymmetric(
                insertion: .modifier(
                    active: Perspective3DModifier(angle: -55, axis: (0, 1, 0), anchor: .center, offsetX: 160, offsetY: 0, scale: 0.78, opacity: 0.0),
                    identity: Perspective3DModifier(angle: 0, axis: (0, 1, 0), anchor: .center, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
                ),
                removal: .modifier(
                    active: Perspective3DModifier(angle: 55, axis: (0, 1, 0), anchor: .center, offsetX: -160, offsetY: 0, scale: 0.78, opacity: 0.0),
                    identity: Perspective3DModifier(angle: 0, axis: (0, 1, 0), anchor: .center, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
                )
            )
        case .foldOrigami3D:
            return .modifier(
                active: Perspective3DModifier(angle: 88, axis: (1, 0, 0), anchor: .top, offsetX: 0, offsetY: -60, scale: 0.90, opacity: 0.0),
                identity: Perspective3DModifier(angle: 0, axis: (1, 0, 0), anchor: .top, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
            )
        case .tiltWheelClockwise:
            return .modifier(
                active: TiltRotateModifier(degrees: 18, offsetX: 180, offsetY: 60, scale: 0.92, opacity: 0.0),
                identity: TiltRotateModifier(degrees: 0, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
            )
        case .splitVerticalDoors:
            return .modifier(
                active: SplitDoorsModifier(progress: 0.0),
                identity: SplitDoorsModifier(progress: 1.0)
            )
        case .irisCircleExpand:
            return .modifier(
                active: IrisCircleModifier(progress: 0.02),
                identity: IrisCircleModifier(progress: 1.0)
            )
        case .accordionVertical:
            return .modifier(
                active: AccordionScaleModifier(scaleX: 1.0, scaleY: 0.04, opacity: 0.0),
                identity: AccordionScaleModifier(scaleX: 1.0, scaleY: 1.0, opacity: 1.0)
            )
        case .accordionHorizontal:
            return .modifier(
                active: AccordionScaleModifier(scaleX: 0.04, scaleY: 1.0, opacity: 0.0),
                identity: AccordionScaleModifier(scaleX: 1.0, scaleY: 1.0, opacity: 1.0)
            )
        case .curtainRevealTop:
            return .modifier(
                active: CurtainClipModifier(progress: 0.0),
                identity: CurtainClipModifier(progress: 1.0)
            )
        case .zoomPortalBurst:
            return .scale(scale: 0.14).combined(with: .opacity)
        case .dropGravityBounce:
            return .offset(y: -260).combined(with: .scale(scale: 0.85)).combined(with: .opacity)
        case .glideDiagonalNW:
            return .offset(x: -180, y: -180).combined(with: .opacity)
        case .vortexSpiralSpin:
            return .modifier(
                active: TiltRotateModifier(degrees: 180, offsetX: 0, offsetY: 0, scale: 0.12, opacity: 0.0),
                identity: TiltRotateModifier(degrees: 0, offsetX: 0, offsetY: 0, scale: 1.0, opacity: 1.0)
            )
        case .parallaxDepthPush:
            return .asymmetric(
                insertion: .offset(x: 240).combined(with: .opacity),
                removal: .scale(scale: 0.86).combined(with: .offset(x: -80)).combined(with: .opacity)
            )
        case .bouncePopElastic:
            return .scale(scale: 0.35).combined(with: .opacity)
        case .glassMorphDissolve:
            return .modifier(
                active: BlurRevealModifier(blur: 24, opacity: 0.0),
                identity: BlurRevealModifier(blur: 0, opacity: 1.0)
            ).combined(with: .scale(scale: 1.08))
        case .notificationBanner:
            return .asymmetric(insertion: .offset(y: -24).combined(with: .opacity), removal: .opacity)
        case .contextualActions:
            return .scale(scale: 0.92, anchor: .bottom).combined(with: .opacity)
        }
    }

    static let all: [TransitionPreset] = [
        TransitionPreset(id: 1, category: .swiftUINative, reference: ".push(from: .leading)", motion: .pushLeading),
        TransitionPreset(id: 2, category: .swiftUINative, reference: ".push(from: .bottom)", motion: .pushBottom),
        TransitionPreset(id: 3, category: .swiftUINative, reference: ".slide", motion: .slideHorizontal),
        TransitionPreset(id: 4, category: .swiftUINative, reference: ".move(edge: .trailing)", motion: .moveEdgeTrailing),
        TransitionPreset(id: 5, category: .swiftUINative, reference: ".move(edge: .bottom)", motion: .moveEdgeBottom),
        TransitionPreset(id: 6, category: .swiftUINative, reference: ".opacity", motion: .opacityCrossfade),
        TransitionPreset(id: 7, category: .swiftUINative, reference: "BlurRadius + Opacity", motion: .blurMaterialize),
        TransitionPreset(id: 8, category: .swiftUINative, reference: ".scale(0.55)", motion: .scaleCenterSpring),
        TransitionPreset(id: 9, category: .swiftUINative, reference: "Bottom Sheet Scale", motion: .scaleBottomSheet),
        TransitionPreset(id: 10, category: .swiftUINative, reference: ".asymmetric(ins/rem)", motion: .asymmetricNavigation),
        TransitionPreset(id: 11, category: .perspective3D, reference: "rotation3DEffect Y 90°", motion: .flip3DY),
        TransitionPreset(id: 12, category: .perspective3D, reference: "rotation3DEffect X 90°", motion: .flip3DX),
        TransitionPreset(id: 13, category: .perspective3D, reference: "Cubic Face 3D", motion: .cubeRotate3D),
        TransitionPreset(id: 14, category: .perspective3D, reference: "Anchor .leading 3D", motion: .doorSwing3D),
        TransitionPreset(id: 15, category: .perspective3D, reference: "Card Deck Fan 3D", motion: .cardDeckFan3D),
        TransitionPreset(id: 16, category: .perspective3D, reference: "CoverFlow 3D", motion: .coverFlow3D),
        TransitionPreset(id: 17, category: .perspective3D, reference: "Origami Fold 3D", motion: .foldOrigami3D),
        TransitionPreset(id: 18, category: .geometric, reference: "rotationEffect + offset", motion: .tiltWheelClockwise),
        TransitionPreset(id: 19, category: .geometric, reference: "HStack Mask Split", motion: .splitVerticalDoors),
        TransitionPreset(id: 20, category: .geometric, reference: "Circle.scale ClipShape", motion: .irisCircleExpand),
        TransitionPreset(id: 21, category: .geometric, reference: "scaleEffect(y: 0.04)", motion: .accordionVertical),
        TransitionPreset(id: 22, category: .geometric, reference: "scaleEffect(x: 0.04)", motion: .accordionHorizontal),
        TransitionPreset(id: 23, category: .geometric, reference: "Bottom Anchor Mask", motion: .curtainRevealTop),
        TransitionPreset(id: 24, category: .physicsPortal, reference: ".scale(0.14) + Spring", motion: .zoomPortalBurst),
        TransitionPreset(id: 25, category: .physicsPortal, reference: ".offset(y: -260) Bounce", motion: .dropGravityBounce),
        TransitionPreset(id: 26, category: .physicsPortal, reference: "Diagonal Vector XY", motion: .glideDiagonalNW),
        TransitionPreset(id: 27, category: .physicsPortal, reference: "180° Spin + Scale", motion: .vortexSpiralSpin),
        TransitionPreset(id: 28, category: .physicsPortal, reference: "Parallax Depth Push", motion: .parallaxDepthPush),
        TransitionPreset(id: 29, category: .physicsPortal, reference: "Elastic Spring Pop", motion: .bouncePopElastic),
        TransitionPreset(id: 30, category: .physicsPortal, reference: "Blur 24pt + Scale 1.08", motion: .glassMorphDissolve),
        TransitionPreset(id: 31, category: .swiftUINative, reference: "Offset + Opacity", motion: .notificationBanner),
        TransitionPreset(id: 32, category: .swiftUINative, reference: "Bottom Scale + Opacity", motion: .contextualActions)
    ]
}

struct TransitionsLibraryView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var externalSearchQuery: String = ""

    private var selected: TransitionPreset { viewModel.selectedTransition }
    @State private var selectedCategory: TransitionPreset.Category?
    @State private var activeScreenIndex: Int = 0
    @State private var query = ""
    @State private var hoveredID: Int?
    @State private var showCodeSheet = false

    private var effectiveQuery: String {
        externalSearchQuery.isEmpty ? query : externalSearchQuery
    }

    private var filtered: [TransitionPreset] {
        let lang = viewModel.language
        return TransitionPreset.all.filter { preset in
            let title = preset.localizedTitle(language: lang)
            let subtitle = preset.localizedSubtitle(language: lang)
            let motionName = preset.motion.localizedName(language: lang)
            let matchesCat = selectedCategory == nil || preset.category == selectedCategory
            let matchesQuery = effectiveQuery.isEmpty
                || title.localizedCaseInsensitiveContains(effectiveQuery)
                || subtitle.localizedCaseInsensitiveContains(effectiveQuery)
                || preset.reference.localizedCaseInsensitiveContains(effectiveQuery)
                || motionName.localizedCaseInsensitiveContains(effectiveQuery)
            return matchesCat && matchesQuery
        }
    }

    private var transitionCodeIdentity: String {
        "\(selected.id)-\(viewModel.animationDuration)-\(viewModel.language.rawValue)"
    }

    private var inspectorTitle: String {
        let baseTitle = L10n.stageString("transitions.code_title", language: viewModel.language)
        let codeNumber = String(format: "%02d", selected.id)
        let title = selected.localizedTitle(language: viewModel.language)
        return "\(baseTitle) (#\(codeNumber) • \(title))"
    }

    private var inspectorSubtitle: String {
        let categoryTitle = selected.category.localizedTitle(language: viewModel.language)
        return L10n.stageFormat("transitions.code_subtitle", language: viewModel.language, selected.reference, categoryTitle)
    }

    private var generatedTransitionCode: String {
        let indentedSnippet = selected.swiftUISnippet.replacingOccurrences(of: "\n", with: "\n                    ")
        let toggleLabel = L10n.stageString("transitions.toggle_action", language: viewModel.language)
        let durationValue = String(format: "%.1f", viewModel.animationDuration)
        let structName = sanitizedTypeName(from: selected.motion.rawValue)
        return """
        import SwiftUI

        struct \(structName)TransitionPreview: View {
            @State private var isPresented = true
            private let duration: Double = \(durationValue)

            var body: some View {
                VStack(spacing: 16) {
                    if isPresented {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .frame(width: 220, height: 220)
                            \(indentedSnippet)
                    }

                    Button("\(toggleLabel)") {
                        withAnimation(.easeInOut(duration: duration)) {
                            isPresented.toggle()
                        }
                    }
                }
            }
        }
        """
    }

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            catalogPanel
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 8) {
                GeometryReader { proxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        iphoneStagePanel
                            .frame(height: max(proxy.size.height, 640), alignment: .topLeading)
                    }
                    .accessibilityIdentifier("transitions.preview.scroll")
                }

                replayButton
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
            }
            .frame(width: 392)
            .frame(maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(16)
        .sensoryFeedback(.selection, trigger: selected.id)
        .onAppear {
            if let first = filtered.first {
                viewModel.selectedTransition = first
            }
        }
        .sheet(isPresented: $showCodeSheet) {
            VStack(spacing: 16) {
                SwiftUICodeInspectorSection(
                    title: inspectorTitle,
                    subtitle: inspectorSubtitle,
                    code: generatedTransitionCode,
                    copyButtonLabel: L10n.stageString("transitions.copy_code", language: viewModel.language),
                    toastMessage: L10n.stageString("transitions.toast_copied", language: viewModel.language),
                    maxCodeHeight: 320
                )
                .id(transitionCodeIdentity)

                HStack {
                    Spacer()
                    Button("OK") {
                        showCodeSheet = false
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(20)
            .frame(width: 640)
        }
    }

    private var catalogPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.stageString("animations.tab.transitions", language: viewModel.language))
                        .font(.title2.bold())
                    Text(L10n.stageString("transitions.catalog_subtitle", language: viewModel.language))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 12)

                HStack(spacing: 8) {
                    Toggle(
                        L10n.stageString("transitions.reduce_motion", language: viewModel.language),
                        isOn: $viewModel.reduceTransitionMotion
                    )
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .font(.caption.weight(.medium))
                }
                .padding(.top, 4)
            }

            HStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        categoryChip(
                            title: "\(L10n.stageString("transitions.all_categories", language: viewModel.language)) • \(TransitionPreset.all.count)",
                            category: nil
                        )
                        ForEach(TransitionPreset.Category.allCases) { category in
                            categoryChip(title: category.localizedTitle(language: viewModel.language), category: category)
                        }
                    }
                }

                HStack(spacing: 7) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    TextField(L10n.stageString("transitions.search", language: viewModel.language), text: $query)
                        .textFieldStyle(.plain)
                        .font(.caption)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .frame(width: 210)
                .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            ScrollView(.vertical, showsIndicators: true) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 225, maximum: 300), spacing: 12)], spacing: 12) {
                    ForEach(filtered) { preset in
                        transitionCard(preset)
                    }
                }
                .padding(.trailing, 4)
                .padding([.top, .leading], 8)
            }
            .accessibilityIdentifier("transitions.catalog.scroll")
        }
        .padding(18)
        .neumorphicSurface(cornerRadius: 20)
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(.primary.opacity(0.1), lineWidth: 1))
    }

    private func categoryChip(title: String, category: TransitionPreset.Category?) -> some View {
        let isSelected = selectedCategory == category
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedCategory = category
            }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 13)
                .padding(.vertical, 6.5)
                .background(
                    isSelected
                        ? (viewModel.forceDarkAppearance ? Color.white : Color(red: 0.12, green: 0.12, blue: 0.14))
                        : Color.primary.opacity(0.06),
                    in: Capsule()
                )
                .foregroundStyle(
                    isSelected
                        ? (viewModel.forceDarkAppearance ? Color.black : Color.white)
                        : .primary
                )
                .overlay(
                    Capsule()
                        .stroke(Color.primary.opacity(0.1), lineWidth: isSelected ? 0 : 1)
                )
        }
        .buttonStyle(.plain)
    }

    private func transitionCard(_ preset: TransitionPreset) -> some View {
        let active = selected.id == preset.id
        let lang = viewModel.language

        return Button {
            viewModel.selectedTransition = preset
            replayTransition()
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(preset.localizedTitle(language: lang))
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)

                Text(preset.localizedSubtitle(language: lang))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(13)
            .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(active ? WorkspaceColors.accent.opacity(0.16) : Color.primary.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(active ? WorkspaceColors.accent : Color.primary.opacity(0.08), lineWidth: active ? 1.5 : 1)
            )
            .scaleEffect(hoveredID == preset.id ? 1.012 : 1)
            .shadow(color: active ? WorkspaceColors.accent.opacity(0.13) : .clear, radius: 12, y: 5)
        }
        .buttonStyle(MotionPressButtonStyle())
        .accessibilityIdentifier("transition.preset.\(preset.id)")
        .accessibilityAddTraits(active ? .isSelected : [])
        .onHover { hovering in
            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                hoveredID = hovering ? preset.id : nil
            }
        }
    }

    private var iphoneStagePanel: some View {
        let primaryToken = viewModel.project.tokens.first(where: { $0.role == .accent })
        let secondaryToken = viewModel.project.tokens.first(where: { $0.role == .secondary })
        let accentToken = viewModel.project.tokens.first(where: { $0.role == .accent2 })
        let primary = primaryToken?.color(forDarkMode: viewModel.iphoneDarkWallpaper) ?? .blue
        let secondary = secondaryToken?.color(forDarkMode: viewModel.iphoneDarkWallpaper) ?? .cyan
        let accent = accentToken?.color(forDarkMode: viewModel.iphoneDarkWallpaper) ?? .orange
        let primaryHex = primaryToken?.hex(forDarkMode: viewModel.iphoneDarkWallpaper) ?? "#0284C7"
        let secondaryHex = secondaryToken?.hex(forDarkMode: viewModel.iphoneDarkWallpaper) ?? "#2DD4BF"

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(L10n.stageString("transitions.iphone_preview", language: viewModel.language)) • \(selected.localizedTitle(language: viewModel.language))")
                        .font(.subheadline.bold())
                        .lineLimit(2)
                }

                Spacer(minLength: 6)

                Button {
                    showCodeSheet = true
                } label: {
                    Image(systemName: "curlybraces")
                        .font(.caption.bold())
                        .frame(width: 28, height: 28)
                        .background(.primary.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
                .help(L10n.stageString("transitions.code_title", language: viewModel.language))

                Button {
                    viewModel.iphoneDarkWallpaper.toggle()
                } label: {
                    Image(systemName: viewModel.iphoneDarkWallpaper ? "moon.fill" : "sun.max.fill")
                        .font(.caption.bold())
                        .frame(width: 28, height: 28)
                        .background(.primary.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
                .help(L10n.stageString("transitions.toggle_iphone_theme", language: viewModel.language))
            }

            AdaptiveIPhone18Preview(isDarkScreen: viewModel.iphoneDarkWallpaper, showSystemOverlay: true) {
                    ZStack {
                        if viewModel.project.useSolidBackground {
                            ColorHexConverter.color(from: viewModel.project.customBackgroundHex)
                        } else {
                            viewModel.canvasBackgroundColor
                        }

                        Circle()
                            .fill(primary.opacity(viewModel.iphoneDarkWallpaper ? 0.30 : 0.18))
                            .frame(width: 240, height: 240)
                            .blur(radius: 42)
                            .offset(x: -70, y: -150)

                        Circle()
                            .fill(secondary.opacity(viewModel.iphoneDarkWallpaper ? 0.25 : 0.16))
                            .frame(width: 220, height: 220)
                            .blur(radius: 42)
                            .offset(x: 80, y: 165)

                        ZStack {
                            if activeScreenIndex == 0 {
                                TransitionDemoScreenA(
                                    preset: selected,
                                    primary: primary,
                                    secondary: secondary,
                                    isDark: viewModel.iphoneDarkWallpaper,
                                    language: viewModel.language
                                )
                                .transition((reduceMotion || viewModel.reduceTransitionMotion) ? .opacity : selected.transition)
                                .zIndex(1)
                            } else {
                                TransitionDemoScreenB(
                                    preset: selected,
                                    primary: primary,
                                    accent: accent,
                                    isDark: viewModel.iphoneDarkWallpaper,
                                    language: viewModel.language
                                )
                                .transition((reduceMotion || viewModel.reduceTransitionMotion) ? .opacity : selected.transition)
                                .zIndex(2)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            replayTransition()
                        }
                    }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 8) {
                screenOriginBadgeCard(
                    tag: L10n.stageString("transitions.screen_a", language: viewModel.language),
                    hex: primaryHex,
                    color: primary
                )

                Image(systemName: "arrow.right")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

                screenOriginBadgeCard(
                    tag: L10n.stageString("transitions.screen_b", language: viewModel.language),
                    hex: secondaryHex,
                    color: secondary
                )
            }

            HStack(spacing: 8) {
                Image(systemName: "timer")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Slider(value: $viewModel.animationDuration, in: 0.1...1.0, step: 0.1)
                Text(String(format: "%.1fs", viewModel.animationDuration))
                    .font(.system(.caption, design: .default))
                    .frame(width: 36, alignment: .trailing)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(14)
        .neumorphicSurface(cornerRadius: 20)
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(.primary.opacity(0.1), lineWidth: 1))
    }

    private var replayButton: some View {
        Button {
            replayTransition()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "play.fill")
                    .font(.caption.bold())
                Text(L10n.stageString("transitions.replay", language: viewModel.language))
                    .font(.subheadline.weight(.bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 3)
        }
        .buttonStyle(WorkspaceNeumorphicButtonStyle(
            background: WorkspaceColors.accent,
            foreground: WorkspaceColors.accentForeground
        ))
        .accessibilityIdentifier("transition.replay")
        .accessibilityValue(Text(L10n.stageString(
            activeScreenIndex == 0 ? "transitions.screen_a" : "transitions.screen_b",
            language: viewModel.language
        )))
    }

    private func screenOriginBadgeCard(tag: String, hex: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(tag)
                .font(.system(size: 9, weight: .bold, design: .default))
                .lineLimit(1)
            Text(hex)
                .font(.system(size: 8.5, weight: .semibold, design: .default))
                .padding(.horizontal, 6)
                .padding(.vertical, 2.5)
                .background(Color.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                .lineLimit(1)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .foregroundStyle(.white)
    }

    private func replayTransition() {
        withAnimation(.easeInOut(duration: viewModel.animationDuration)) {
            activeScreenIndex = (activeScreenIndex == 0) ? 1 : 0
        }
    }

    private func badgeTint(_ category: TransitionPreset.Category) -> Color {
        switch category {
        case .swiftUINative: return .blue
        case .perspective3D: return .purple
        case .geometric: return .orange
        case .physicsPortal: return .pink
        }
    }

    private func sanitizedTypeName(from raw: String) -> String {
        let parts = raw.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
        let joined = parts.map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined()
        return joined.isEmpty ? "VibeUI" : joined
    }
}

private struct TransitionDemoScreenA: View {
    let preset: TransitionPreset
    let primary: Color
    let secondary: Color
    let isDark: Bool
    let language: AppLanguage

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text(L10n.stageString("transitions.screen_a", language: language))
                    .font(.system(size: 9, weight: .bold, design: .default))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(primary.opacity(0.22), in: Capsule())
                Spacer()
                Text(String(format: "#%02d", preset.id))
                    .font(.system(size: 9.5, weight: .bold, design: .default))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(width: 164, height: 164)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(.white.opacity(0.32), lineWidth: 1.2)
                    )
                    .shadow(color: primary.opacity(0.26), radius: 16, y: 8)

                Image(systemName: "square.stack.3d.up.fill")
                    .font(.system(size: 54, weight: .light))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(primary, secondary)
            }

            VStack(spacing: 4) {
                Text(preset.localizedTitle(language: language))
                    .font(.headline.bold())
                    .multilineTextAlignment(.center)
                Text(preset.reference)
                    .font(.system(size: 10, weight: .semibold, design: .default))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3)
                    .background(primary.opacity(0.18), in: Capsule())
            }

            Spacer()

            Label(L10n.stageString("transitions.tap_to_b", language: language), systemImage: "hand.tap.fill")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.bottom, 10)
        }
        .padding(.horizontal, 16)
        .padding(.top, 38)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(isDark ? .white : .primary)
    }
}

private struct TransitionDemoScreenB: View {
    let preset: TransitionPreset
    let primary: Color
    let accent: Color
    let isDark: Bool
    let language: AppLanguage

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text(L10n.stageString("transitions.screen_b", language: language))
                    .font(.system(size: 9, weight: .bold, design: .default))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(accent.opacity(0.24), in: Capsule())
                Spacer()
                Text(preset.motion.localizedBadge(language: language))
                    .font(.system(size: 9.5, weight: .bold, design: .default))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Circle()
                        .fill(accent.gradient)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "sparkles")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.white)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(preset.motion.localizedName(language: language))
                            .font(.subheadline.bold())
                        Text(preset.category.localizedTitle(language: language))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }

                Text(preset.localizedSubtitle(language: language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Capsule().fill(primary).frame(height: 5)
                    Capsule().fill(accent).frame(width: 42, height: 5)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.white.opacity(0.28), lineWidth: 1)
            )
            .shadow(color: accent.opacity(0.22), radius: 14, y: 6)

            Spacer()

            Label(L10n.stageString("transitions.tap_to_a", language: language), systemImage: "arrow.uturn.backward")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.bottom, 10)
        }
        .padding(.horizontal, 16)
        .padding(.top, 38)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(isDark ? .white : .primary)
    }
}

private struct BlurRevealModifier: ViewModifier {
    var blur: CGFloat
    var opacity: Double

    var animatableData: AnimatablePair<CGFloat, Double> {
        get { AnimatablePair(blur, opacity) }
        set {
            blur = newValue.first
            opacity = newValue.second
        }
    }

    func body(content: Content) -> some View {
        content
            .blur(radius: blur)
            .opacity(opacity)
    }
}

private struct Perspective3DModifier: ViewModifier {
    var angle: Double
    var axis: (CGFloat, CGFloat, CGFloat)
    var anchor: UnitPoint
    var offsetX: CGFloat
    var offsetY: CGFloat
    var scale: CGFloat
    var opacity: Double

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .rotation3DEffect(
                .degrees(angle),
                axis: axis,
                anchor: anchor,
                perspective: 0.52
            )
            .offset(x: offsetX, y: offsetY)
            .opacity(opacity)
    }
}

private struct TiltRotateModifier: ViewModifier {
    var degrees: Double
    var offsetX: CGFloat
    var offsetY: CGFloat
    var scale: CGFloat
    var opacity: Double

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .rotationEffect(.degrees(degrees))
            .offset(x: offsetX, y: offsetY)
            .opacity(opacity)
    }
}

private struct SplitDoorsModifier: ViewModifier {
    var progress: CGFloat

    func body(content: Content) -> some View {
        content
            .mask(
                HStack(spacing: 0) {
                    Rectangle()
                        .scaleEffect(x: max(0.001, progress), y: 1, anchor: .leading)
                    Rectangle()
                        .scaleEffect(x: max(0.001, progress), y: 1, anchor: .trailing)
                }
            )
            .opacity(Double(progress))
    }
}

private struct IrisCircleModifier: ViewModifier {
    var progress: CGFloat

    func body(content: Content) -> some View {
        content
            .clipShape(
                Circle()
                    .scale(max(0.001, progress * 1.48))
            )
            .opacity(progress > 0.02 ? 1 : 0)
    }
}

private struct AccordionScaleModifier: ViewModifier {
    var scaleX: CGFloat
    var scaleY: CGFloat
    var opacity: Double

    func body(content: Content) -> some View {
        content
            .scaleEffect(x: scaleX, y: scaleY, anchor: .center)
            .opacity(opacity)
    }
}

private struct CurtainClipModifier: ViewModifier {
    var progress: CGFloat

    func body(content: Content) -> some View {
        content
            .mask(
                Rectangle()
                    .scaleEffect(x: 1, y: max(0.001, progress), anchor: .bottom)
            )
            .opacity(Double(progress))
    }
}

struct MotionPressButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(reduceMotion ? 1 : (configuration.isPressed ? 0.975 : 1))
            .brightness(configuration.isPressed ? -0.025 : 0)
            .animation(reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.68), value: configuration.isPressed)
    }
}

