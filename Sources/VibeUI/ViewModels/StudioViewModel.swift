import Foundation
import Combine
import UniformTypeIdentifiers
#if os(macOS)
import AppKit
#endif
import SwiftUI

struct FullScreenAnimationPreset: Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String
    let category: Category
    let engine: NativeEngineBadge
    let kind: AnimationKind

    enum Category: String, CaseIterable, Identifiable {
        case metalShaders = "Metal GPU Shaders"
        case spriteKitPhysics = "SpriteKit Physics"
        case coreAnimation = "Core Animation Layers"
        case realityKit3D = "RealityKit 3D Spatial"
        case aurora = "Aurora & Sky"
        case mesh = "Mesh & Fluid"
        case kinetic = "Kinetic & Spatial"
        case particles = "Particles & Editorial"

        var id: String { rawValue }

        func localizedTitle(_ language: AppLanguage) -> String {
            let key: String
            switch self {
            case .metalShaders: key = "animations.category.metal"
            case .spriteKitPhysics: key = "animations.category.physics"
            case .coreAnimation: key = "animations.category.layers"
            case .realityKit3D: key = "animations.category.spatial"
            case .aurora: key = "animations.category.aurora"
            case .mesh: key = "animations.category.mesh"
            case .kinetic: key = "animations.category.kinetic"
            case .particles: key = "animations.category.particles"
            }
            return L10n.string(key, language: language)
        }
    }

    func localizedSubtitle(_ language: AppLanguage) -> String {
        PresetTranslations.animationDescription(id: id, language: language, fallback: subtitle)
    }

    enum AnimationKind: Int, CaseIterable, Hashable {
        case metalLiquidGlassRefraction = 1
        case metalPlasmaIridescence
        case metalHolographicFoil
        case metalRaymarchedMetaballs
        case metalMagneticAuroraFlow
        case metalCrystalCausticPrism
        case metalVolumetricNebula
        case metalChromaticTesseract
        case metalCurlFluidTurbulence
        case metalSupernovaHorizon

        case spriteKitOrbitalOrbs
        case spriteKitStardustVortex
        case spriteKitMagneticSwarm
        case spriteKitConfettiCannon
        case spriteKitLiquidBubbles
        case spriteKitNewtonsCradle
        case spriteKitSoftBodyJelly
        case spriteKitPendulumWave
        case spriteKitZeroGCrystalShatter

        case coreAnimReplicatorHalo
        case coreAnimPrismEmitter
        case coreAnimGradientSweep
        case coreAnimGyroscopic3D
        case coreAnimGlassCardStack
        case coreAnim3DCardCarousel
        case coreAnimDNAHelixReplicator
        case coreAnimBezierLiquidWave

        case realityKitGlassTorusKnot
        case realityKitVisionOSOrbs
        case realityKitCubeWaveMatrix
        case realityKitMetallicHelix
        case realityKitHolographicGlobe

        case nordicAuroraCurtain
        case solarisMeshGradient
        case orbitalGyroscopeRings
        case deepOceanCaustics
        case chromaticPrismBeams
        case nebulaStarfieldPulse
        case chronoPerspectiveGrid
        case liquidMercuryBlobs
        case topographicContourFlow
        case dnaDoubleHelix
        case kaleidoscopicMandala
        case isometricWaveBlocks
        case synthwaveHorizonSun
        case magneticFieldLines
        case bioluminescentPlankton
        case stainedGlassVoronoi
        case laserMatrixRain
        case solarFlareCorona
        case silkRibbonWeave
        case quantumWaveInterference
        case openSourceRiveStateMachineOrb
        case openSourceCardFlipTransition
        case openSourceRamotionFoldingTab
        case openSourceLiquidBacksplashPill
        case openSourcePathMorphShape
        case openSourceVibrancyBlurStack
        case openSourceFoldingCellTicket
        case openSourceHeroZoomTransition
        case openSourceFluidTabIndicator
        case horizonPulse
        case taskProgress
        case taskCompletion
        case metalTouchRipple
        case metalSkeletonShimmer
        case metalPrivacyScan
        case metalSignalStrength
        case metalFocusTarget
        case metalBatteryCharge
        case spriteKitUploadQueue
        case spriteKitNotificationStack
        case spriteKitDownloadFlow
        case spriteKitTapFeedback
        case spriteKitEmptyStateFlight
        case coreAnimProgressTrack
        case coreAnimToastEntrance
        case coreAnimSkeletonRows
        case coreAnimRadialMenu
        case coreAnimCountdownTimer
        case realityKitProductTurntable
        case realityKitDevicePairing
        case realityKitMapPin
        case realityKitProfileOrbit
        case realityKitSecureVault
        case canvasReadingProgress
        case canvasWorkflowSteps
        case canvasTimelineScrub
        case canvasPermissionStatus
        case canvasPagination
    }

    var nativeRendererIndex: Int? {
        switch engine {
        case .metalShader:
            return (1...10).contains(id) ? id - 1 : ((65...70).contains(id) ? id - 55 : nil)
        case .spriteKit:
            return (11...19).contains(id) ? id - 11 : ((71...75).contains(id) ? id - 62 : nil)
        case .coreAnimation:
            return (20...27).contains(id) ? id - 20 : ((76...80).contains(id) ? id - 68 : nil)
        case .realityKit:
            return (28...32).contains(id) ? id - 28 : ((81...85).contains(id) ? id - 76 : nil)
        case .swiftUICanvas:
            return nil
        }
    }

    static let allPresets: [FullScreenAnimationPreset] = [
        FullScreenAnimationPreset(id: 1, title: "Liquid Glass Refraction", subtitle: "Refracao caustica em vidro liquido com shader Metal", category: .metalShaders, engine: .metalShader, kind: .metalLiquidGlassRefraction),
        FullScreenAnimationPreset(id: 2, title: "Plasma Iridescence", subtitle: "Ondulacao cromatica iridiscente na GPU", category: .metalShaders, engine: .metalShader, kind: .metalPlasmaIridescence),
        FullScreenAnimationPreset(id: 3, title: "Holographic Foil", subtitle: "Reflexo metalico holografico em tempo real", category: .metalShaders, engine: .metalShader, kind: .metalHolographicFoil),
        FullScreenAnimationPreset(id: 4, title: "Raymarched Metaballs", subtitle: "Esferas organicas fluidas com raymarching", category: .metalShaders, engine: .metalShader, kind: .metalRaymarchedMetaballs),
        FullScreenAnimationPreset(id: 5, title: "Magnetic Aurora Flow", subtitle: "Correntes magneticas de aurora em shader", category: .metalShaders, engine: .metalShader, kind: .metalMagneticAuroraFlow),
        FullScreenAnimationPreset(id: 6, title: "Crystal Caustic Prism", subtitle: "Padrao caustico cristalino com dispersao", category: .metalShaders, engine: .metalShader, kind: .metalCrystalCausticPrism),
        FullScreenAnimationPreset(id: 7, title: "Volumetric Nebula", subtitle: "Nebulosa volumetrica em camadas de luz", category: .metalShaders, engine: .metalShader, kind: .metalVolumetricNebula),
        FullScreenAnimationPreset(id: 8, title: "Chromatic Tesseract", subtitle: "Hipercubo cromatico projetado em GPU", category: .metalShaders, engine: .metalShader, kind: .metalChromaticTesseract),
        FullScreenAnimationPreset(id: 9, title: "Curl Fluid Turbulence", subtitle: "Turbulencia fluida por campo curl noise", category: .metalShaders, engine: .metalShader, kind: .metalCurlFluidTurbulence),
        FullScreenAnimationPreset(id: 10, title: "Supernova Horizon", subtitle: "Horizonte de energia estelar em expansao", category: .metalShaders, engine: .metalShader, kind: .metalSupernovaHorizon),

        FullScreenAnimationPreset(id: 11, title: "Orbital Orbs", subtitle: "Corpos orbitais com fisica SpriteKit", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitOrbitalOrbs),
        FullScreenAnimationPreset(id: 12, title: "Stardust Vortex", subtitle: "Vortice de particulas com gravidade e arrasto", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitStardustVortex),
        FullScreenAnimationPreset(id: 13, title: "Magnetic Swarm", subtitle: "Enxame magnetico reagindo a campos", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitMagneticSwarm),
        FullScreenAnimationPreset(id: 14, title: "Confetti Cannon", subtitle: "Disparo fisico de fragmentos coloridos", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitConfettiCannon),
        FullScreenAnimationPreset(id: 15, title: "Liquid Bubbles", subtitle: "Bolhas fluidas com colisao elastica", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitLiquidBubbles),
        FullScreenAnimationPreset(id: 16, title: "Newton's Cradle", subtitle: "Pendulo de impulso em cadeia fisica", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitNewtonsCradle),
        FullScreenAnimationPreset(id: 17, title: "Soft Body Jelly", subtitle: "Malha gelatinosa com deformacao elastica", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitSoftBodyJelly),
        FullScreenAnimationPreset(id: 18, title: "Pendulum Wave", subtitle: "Onda sincronizada de pendulos harmonicos", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitPendulumWave),
        FullScreenAnimationPreset(id: 19, title: "Zero-G Crystal Shatter", subtitle: "Fragmentos cristalinos em gravidade zero", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitZeroGCrystalShatter),

        FullScreenAnimationPreset(id: 20, title: "Replicator Halo", subtitle: "Anel replicado com fase escalonada", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimReplicatorHalo),
        FullScreenAnimationPreset(id: 21, title: "Prism Emitter", subtitle: "Emissor de particulas com brilho aditivo", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimPrismEmitter),
        FullScreenAnimationPreset(id: 22, title: "Gradient Sweep", subtitle: "Varredura luminosa continua em gradiente", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimGradientSweep),
        FullScreenAnimationPreset(id: 23, title: "Gyroscopic 3D", subtitle: "Aros giroscopicos em transformacao 3D", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimGyroscopic3D),
        FullScreenAnimationPreset(id: 24, title: "Glass Card Stack", subtitle: "Pilha de cartoes translucidos em profundidade", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimGlassCardStack),
        FullScreenAnimationPreset(id: 25, title: "3D Card Carousel", subtitle: "Carrossel espacial de cartoes em perspectiva", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnim3DCardCarousel),
        FullScreenAnimationPreset(id: 26, title: "DNA Helix Replicator", subtitle: "Helice dupla replicada em camadas", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimDNAHelixReplicator),
        FullScreenAnimationPreset(id: 27, title: "Bezier Liquid Wave", subtitle: "Ondas bezier fluidas em camadas", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimBezierLiquidWave),

        FullScreenAnimationPreset(id: 28, title: "Glass Torus Knot", subtitle: "No toroidal translucido com iluminacao PBR", category: .realityKit3D, engine: .realityKit, kind: .realityKitGlassTorusKnot),
        FullScreenAnimationPreset(id: 29, title: "visionOS Orbs", subtitle: "Esferas espaciais em orbita tridimensional", category: .realityKit3D, engine: .realityKit, kind: .realityKitVisionOSOrbs),
        FullScreenAnimationPreset(id: 30, title: "Cube Wave Matrix", subtitle: "Matriz 3D de cubos com onda de pulso", category: .realityKit3D, engine: .realityKit, kind: .realityKitCubeWaveMatrix),
        FullScreenAnimationPreset(id: 31, title: "Metallic Helix", subtitle: "Estrutura helicoidal metalica em rotacao", category: .realityKit3D, engine: .realityKit, kind: .realityKitMetallicHelix),
        FullScreenAnimationPreset(id: 32, title: "Holographic Globe", subtitle: "Globo wireframe holografico com anel orbital", category: .realityKit3D, engine: .realityKit, kind: .realityKitHolographicGlobe),

        FullScreenAnimationPreset(id: 33, title: "Nordic Aurora Curtain", subtitle: "Cortinas luminosas inspiradas na aurora boreal", category: .aurora, engine: .swiftUICanvas, kind: .nordicAuroraCurtain),
        FullScreenAnimationPreset(id: 35, title: "Orbital Gyroscope Rings", subtitle: "Aneis concentricos em rotacao harmonica", category: .kinetic, engine: .swiftUICanvas, kind: .orbitalGyroscopeRings),
        FullScreenAnimationPreset(id: 38, title: "Nebula Starfield Pulse", subtitle: "Campo estelar pulsante em profundidade", category: .particles, engine: .swiftUICanvas, kind: .nebulaStarfieldPulse),
        FullScreenAnimationPreset(id: 40, title: "Liquid Mercury Blobs", subtitle: "Massas liquidas que se fundem e separam", category: .mesh, engine: .swiftUICanvas, kind: .liquidMercuryBlobs),
        FullScreenAnimationPreset(id: 63, title: "Task Progress", subtitle: "Progresso animado para sincronização e envio de arquivos", category: .kinetic, engine: .swiftUICanvas, kind: .taskProgress),
        FullScreenAnimationPreset(id: 64, title: "Task Completion", subtitle: "Confirmação visual para tarefas concluídas", category: .particles, engine: .swiftUICanvas, kind: .taskCompletion),
        FullScreenAnimationPreset(id: 65, title: "Touch Target Ripple", subtitle: "Ondas de toque para destacar áreas interativas", category: .metalShaders, engine: .metalShader, kind: .metalTouchRipple),
        FullScreenAnimationPreset(id: 66, title: "Skeleton Shimmer", subtitle: "Brilho de carregamento em blocos de conteúdo", category: .metalShaders, engine: .metalShader, kind: .metalSkeletonShimmer),
        FullScreenAnimationPreset(id: 67, title: "Privacy Face Scan", subtitle: "Varredura visual de autenticação segura", category: .metalShaders, engine: .metalShader, kind: .metalPrivacyScan),
        FullScreenAnimationPreset(id: 68, title: "Signal Strength", subtitle: "Ondas de sinal para estado de conexão", category: .metalShaders, engine: .metalShader, kind: .metalSignalStrength),
        FullScreenAnimationPreset(id: 69, title: "Focus Target", subtitle: "Alvo animado para orientar o foco de entrada", category: .metalShaders, engine: .metalShader, kind: .metalFocusTarget),
        FullScreenAnimationPreset(id: 70, title: "Battery Charge", subtitle: "Carga progressiva com fluxo de energia", category: .metalShaders, engine: .metalShader, kind: .metalBatteryCharge),
        FullScreenAnimationPreset(id: 71, title: "Upload Queue", subtitle: "Arquivos avançando em uma fila de envio", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitUploadQueue),
        FullScreenAnimationPreset(id: 72, title: "Notification Stack", subtitle: "Avisos organizados em uma pilha legível", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitNotificationStack),
        FullScreenAnimationPreset(id: 73, title: "Download Flow", subtitle: "Pacotes de dados descendo até o dispositivo", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitDownloadFlow),
        FullScreenAnimationPreset(id: 74, title: "Tap Feedback", subtitle: "Resposta física imediata ao toque", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitTapFeedback),
        FullScreenAnimationPreset(id: 75, title: "Empty State Flight", subtitle: "Avião de papel revelando uma tela vazia", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitEmptyStateFlight),
        FullScreenAnimationPreset(id: 76, title: "Progress Track", subtitle: "Progresso segmentado para tarefas longas", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimProgressTrack),
        FullScreenAnimationPreset(id: 77, title: "Toast Entrance", subtitle: "Confirmação que entra e sai sem ocultar conteúdo", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimToastEntrance),
        FullScreenAnimationPreset(id: 78, title: "Skeleton Rows", subtitle: "Linhas de conteúdo com carregamento escalonado", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimSkeletonRows),
        FullScreenAnimationPreset(id: 79, title: "Radial Quick Actions", subtitle: "Ações rápidas que se expandem ao redor do controle", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimRadialMenu),
        FullScreenAnimationPreset(id: 80, title: "Countdown Timer", subtitle: "Contagem visual circular com término claro", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimCountdownTimer),
        FullScreenAnimationPreset(id: 81, title: "Product Turntable", subtitle: "Produto 3D giratório para inspeção visual", category: .realityKit3D, engine: .realityKit, kind: .realityKitProductTurntable),
        FullScreenAnimationPreset(id: 82, title: "Device Pairing", subtitle: "Dispositivos aproximando-se para emparelhamento", category: .realityKit3D, engine: .realityKit, kind: .realityKitDevicePairing),
        FullScreenAnimationPreset(id: 83, title: "Map Pin Drop", subtitle: "Pino 3D que marca um local com precisão", category: .realityKit3D, engine: .realityKit, kind: .realityKitMapPin),
        FullScreenAnimationPreset(id: 84, title: "Profile Orbit", subtitle: "Perfis conectados ao redor de uma pessoa", category: .realityKit3D, engine: .realityKit, kind: .realityKitProfileOrbit),
        FullScreenAnimationPreset(id: 85, title: "Secure Vault", subtitle: "Cofre 3D que abre após autenticação", category: .realityKit3D, engine: .realityKit, kind: .realityKitSecureVault),
        FullScreenAnimationPreset(id: 86, title: "Reading Progress", subtitle: "Indicador de leitura acompanha o conteúdo", category: .kinetic, engine: .swiftUICanvas, kind: .canvasReadingProgress),
        FullScreenAnimationPreset(id: 87, title: "Workflow Steps", subtitle: "Etapas sequenciais com estado atual evidente", category: .kinetic, engine: .swiftUICanvas, kind: .canvasWorkflowSteps),
        FullScreenAnimationPreset(id: 88, title: "Timeline Scrubber", subtitle: "Controle de reprodução com posição e capítulos", category: .kinetic, engine: .swiftUICanvas, kind: .canvasTimelineScrub),
        FullScreenAnimationPreset(id: 89, title: "Permission Status", subtitle: "Estados de permissão em uma trilha de decisão", category: .kinetic, engine: .swiftUICanvas, kind: .canvasPermissionStatus),
        FullScreenAnimationPreset(id: 90, title: "Pagination", subtitle: "Navegação de páginas com posição selecionada", category: .kinetic, engine: .swiftUICanvas, kind: .canvasPagination)
    ]

    private static let legacyPresetIDAliases: [Int: Int] = [
        34: 40, 36: 40, 46: 40, 48: 40, 51: 40, 56: 40, 57: 40, 61: 40,
        37: 33, 45: 33, 50: 33, 58: 33, 62: 33,
        39: 35, 41: 35, 42: 35, 44: 35, 52: 35, 54: 35, 55: 35, 59: 35,
        43: 38, 47: 38, 49: 38, 53: 38, 60: 38
    ]

    static func preset(forID id: Int) -> FullScreenAnimationPreset? {
        let canonicalID = legacyPresetIDAliases[id] ?? id
        return allPresets.first { $0.id == canonicalID }
    }
}

struct MicroInteractionPreset: Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String
    let sourceReference: String
    let category: Category
    let engine: NativeEngineBadge
    let kind: InteractionKind

    enum Category: String, CaseIterable, Identifiable {
        case liquidGlass = "Glass Effects"
        case navigation = "Navigation"
        case commerce = "Commerce & Media"
        case feedback = "Feedback & Physics"
        case controls = "Controls"
        case reality3D = "RealityKit 3D"
        case openSource = "Open Source Craft"

        var id: String { rawValue }

        func localizedTitle(_ language: AppLanguage) -> String {
            let key: String
            switch self {
            case .liquidGlass: key = "micro.category.glass"
            case .navigation: key = "micro.category.navigation"
            case .commerce: key = "micro.category.commerce"
            case .feedback: key = "micro.category.feedback"
            case .controls: key = "micro.category.controls"
            case .reality3D: key = "micro.category.reality"
            case .openSource: key = "micro.category.opensource"
            }
            return L10n.string(key, language: language)
        }
    }

    func localizedSubtitle(_ language: AppLanguage) -> String {
        PresetTranslations.interactionDescription(id: id, language: language, fallback: subtitle)
    }

    enum InteractionKind: Int, CaseIterable, Hashable {
        case metalLiquidGlassPill = 1
        case metalRefractiveActionDock
        case metalHolographicPassCard
        case metalRippleTouchButton
        case coreAnimSpecularBorderButton
        case coreAnimPulseRadarBeacon
        case coreAnim3DFlipTicketPass
        case spriteKitPhysicsCoinBurst
        case spriteKitMagneticOrbSwitch
        case spriteKitPinballBumperButton
        case realityKitSpatialProductBadge
        case realityKit3DInteractiveTrophy
        case stravaActivityRouteFlyover
        case stravaSegmentEffortRing
        case airbnbMapPricePillMorph
        case netflixPreviewTrailerCard
        case spotifyLiveLyricsCard
        case shazamSoundwaveFingerprint
        case openSourceGooeyFabMenu
        case openSourceFlipClockCounter
        case openSourceLiquidSwipeDeck
        case glassBottomSheetDrawer
        case dynamicIslandLiveActivity
        case shazamAcousticPulse
        case uberDriverEtaMorph
        case spotifyNowPlayingWave
        case applePayBiometricMorph
        case duolingoStreakCelebration
        case stripeCard3DTilt
        case airbnbWishlistHeartPop
        case linearCommandPalette
        case arcBrowserTabMorph
        case slideToUnlockConfirm
        case elasticMorphingTabBar
        case skeletonShimmerLoader
        case liquidPullToRefresh
        case tactileNeumorphicDial
        case floatingActionRadialMenu
        case swipeableCardStack
        case holdToConfirmProgressRing
        case magneticPillSegmentedControl
        case notificationStackExpand
        case voiceWaveformRecorder
        case batteryChargingLiquidFill
        case passcodeDotShakeSuccess
        case stepperCounterSpring
        case reactionEmojiBurst
        case smartDownloadMorphButton
        case spatialVisionCardParallax
        case volumeHudVerticalSlider
        case toggleSwitchDayNightMorph
        case confettiSuccessBadge
        case openSourceSpringWobbleCard
        case openSourceRiveStateMachineOrb
        case openSourceCardFlipTransition
        case openSourceRamotionFoldingTab
        case openSourceLiquidBacksplashPill
        case openSourcePathMorphShape
        case openSourceVibrancyBlurStack
        case openSourceFoldingCellTicket
        case openSourceHeroZoomTransition
        case openSourceFluidTabIndicator
        case expandableDetails
        case bookmarkToggle
    }

    static let allPresets: [MicroInteractionPreset] = [
        MicroInteractionPreset(id: 1, title: "Refractive Glass Pill", subtitle: "Capsula translucida com shader refrativo e borda especular", sourceReference: "Apple iOS 26 / Metal", category: .liquidGlass, engine: .metalShader, kind: .metalLiquidGlassPill),
        MicroInteractionPreset(id: 2, title: "Refractive Glass Tab Dock", subtitle: "Dock flutuante com lente liquida e brilho caustico GPU", sourceReference: "Apple visionOS / Metal", category: .liquidGlass, engine: .metalShader, kind: .metalRefractiveActionDock),
        MicroInteractionPreset(id: 3, title: "Holographic Membership Card", subtitle: "Cartao VIP com shader iridiscente de micro-ondulacao", sourceReference: "Revolut Ultra / Metal", category: .liquidGlass, engine: .metalShader, kind: .metalHolographicPassCard),
        MicroInteractionPreset(id: 4, title: "Caustic Ripple Button", subtitle: "Botao interativo com ondulacao caustica em tempo real", sourceReference: "Metal GPU / iOS 26", category: .liquidGlass, engine: .metalShader, kind: .metalRippleTouchButton),
        MicroInteractionPreset(id: 5, title: "Specular Rim Glass CTA", subtitle: "Botao de vidro com varredura luminosa CAGradientLayer", sourceReference: "Core Animation / Apple", category: .liquidGlass, engine: .coreAnimation, kind: .coreAnimSpecularBorderButton),
        MicroInteractionPreset(id: 6, title: "Replicator Sonar Beacon", subtitle: "Ondas concentricas de localizacao via CAReplicatorLayer", sourceReference: "Core Animation / FindMy", category: .feedback, engine: .coreAnimation, kind: .coreAnimPulseRadarBeacon),
        MicroInteractionPreset(id: 7, title: "3D Boarding Pass Flip", subtitle: "Cartao de embarque com rotacao perspectiva CATransformLayer", sourceReference: "Core Animation / Wallet", category: .commerce, engine: .coreAnimation, kind: .coreAnim3DFlipTicketPass),
        MicroInteractionPreset(id: 8, title: "Physics Reward Particle Burst", subtitle: "Explosao de particulas com gravidade real SpriteKit", sourceReference: "SpriteKit / Duolingo", category: .openSource, engine: .spriteKit, kind: .spriteKitPhysicsCoinBurst),
        MicroInteractionPreset(id: 9, title: "Magnetic Orb Glass Toggle", subtitle: "Esfera fisica com campo de atracao SKFieldNode", sourceReference: "SpriteKit / Craft UI", category: .liquidGlass, engine: .spriteKit, kind: .spriteKitMagneticOrbSwitch),
        MicroInteractionPreset(id: 10, title: "Physics Bumper Action", subtitle: "Botao com colisoes elasticas e impulso gravitacional", sourceReference: "SpriteKit / Arcade UI", category: .openSource, engine: .spriteKit, kind: .spriteKitPinballBumperButton),
        MicroInteractionPreset(id: 11, title: "Spatial 3D Product Orb", subtitle: "Objeto 3D PBR interativo com iluminacao espacial", sourceReference: "RealityKit / Apple Store", category: .reality3D, engine: .realityKit, kind: .realityKitSpatialProductBadge),
        MicroInteractionPreset(id: 12, title: "3D Achievement Trophy", subtitle: "Trofeu metalico 3D rotativo com reflexo especular", sourceReference: "RealityKit / Fitness+", category: .reality3D, engine: .realityKit, kind: .realityKit3DInteractiveTrophy),

        MicroInteractionPreset(id: 13, title: "Animated Running Route", subtitle: "Telemetria GPS com tracado dinamico, ritmo e ganho de altitude", sourceReference: "Strava", category: .commerce, engine: .swiftUICanvas, kind: .stravaActivityRouteFlyover),
        MicroInteractionPreset(id: 14, title: "Activity Effort Ring", subtitle: "Anel de esforco cardiaco com explosao de recorde pessoal", sourceReference: "Strava", category: .feedback, engine: .swiftUICanvas, kind: .stravaSegmentEffortRing),
        MicroInteractionPreset(id: 15, title: "Expanding Map Price Card", subtitle: "Pin de preco que expande para card fotografico da estadia", sourceReference: "Airbnb", category: .commerce, engine: .swiftUICanvas, kind: .airbnbMapPricePillMorph),
        MicroInteractionPreset(id: 16, title: "Expanding Media Preview Card", subtitle: "Card expansivel com badge Top 10, match % e preview", sourceReference: "Netflix", category: .commerce, engine: .swiftUICanvas, kind: .netflixPreviewTrailerCard),
        MicroInteractionPreset(id: 17, title: "Synchronized Lyrics Card", subtitle: "Cartao sincronizado com letra em destaque e espectro", sourceReference: "Spotify", category: .commerce, engine: .swiftUICanvas, kind: .spotifyLiveLyricsCard),
        MicroInteractionPreset(id: 18, title: "Audio Spectrum Recognition", subtitle: "Analise de frequencia em tempo real com identificacao", sourceReference: "Shazam", category: .feedback, engine: .swiftUICanvas, kind: .shazamSoundwaveFingerprint),

        MicroInteractionPreset(id: 19, title: "Gooey Metaball Menu", subtitle: "Menu flutuante com fusao liquida estilo metaball", sourceReference: "awesome-swiftui / GooeyMenu", category: .openSource, engine: .swiftUICanvas, kind: .openSourceGooeyFabMenu),
        MicroInteractionPreset(id: 20, title: "Mechanical Flip Clock", subtitle: "Contador 3D bipartido com fisica de queda", sourceReference: "awesome-swiftui / FlipClock", category: .openSource, engine: .swiftUICanvas, kind: .openSourceFlipClockCounter),
        MicroInteractionPreset(id: 21, title: "Liquid Wave Onboarding", subtitle: "Transicao de pagina com curva bezier elastica", sourceReference: "awesome-swiftui / LiquidSwipe", category: .openSource, engine: .swiftUICanvas, kind: .openSourceLiquidSwipeDeck),

        MicroInteractionPreset(id: 22, title: "Frosted Glass Detent Sheet", subtitle: "Gaveta translucida multicamada com elevacao dinamica", sourceReference: "iOS 26 Sheet / HIG", category: .liquidGlass, engine: .swiftUICanvas, kind: .glassBottomSheetDrawer),
        MicroInteractionPreset(id: 23, title: "Expanding Activity Capsule", subtitle: "Expansao fluida da capsula com cronometro e onda", sourceReference: "Apple iOS 18", category: .navigation, engine: .swiftUICanvas, kind: .dynamicIslandLiveActivity),
        MicroInteractionPreset(id: 24, title: "Acoustic Recognition Pulse", subtitle: "Radar sonoro concentrico com batida haptica", sourceReference: "Shazam", category: .feedback, engine: .swiftUICanvas, kind: .shazamAcousticPulse),
        MicroInteractionPreset(id: 25, title: "Driver Arrival Telemetry", subtitle: "Capsula expansivel com placa, ETA e progresso", sourceReference: "Uber", category: .navigation, engine: .swiftUICanvas, kind: .uberDriverEtaMorph),
        MicroInteractionPreset(id: 26, title: "Mini Player Equalizer", subtitle: "Barra de reproducao com espectro e vinil giratorio", sourceReference: "Spotify", category: .commerce, engine: .swiftUICanvas, kind: .spotifyNowPlayingWave),
        MicroInteractionPreset(id: 27, title: "Biometric Payment Morph", subtitle: "Transicao da autenticacao facial para selo de pagamento aprovado", sourceReference: "Apple Pay", category: .commerce, engine: .swiftUICanvas, kind: .applePayBiometricMorph),
        MicroInteractionPreset(id: 28, title: "Streak Flame Celebration", subtitle: "Explosao de energia e contador de dias seguidos", sourceReference: "Duolingo", category: .feedback, engine: .swiftUICanvas, kind: .duolingoStreakCelebration),
        MicroInteractionPreset(id: 29, title: "Holographic Card 3D Tilt", subtitle: "Cartao metalico com reflexo especular dinamico", sourceReference: "Stripe / Revolut", category: .commerce, engine: .swiftUICanvas, kind: .stripeCard3DTilt),
        MicroInteractionPreset(id: 30, title: "Wishlist Heart Particle Pop", subtitle: "Curtida com mola elastica e particulas radiais", sourceReference: "Airbnb / Twitter", category: .feedback, engine: .swiftUICanvas, kind: .airbnbWishlistHeartPop),
        MicroInteractionPreset(id: 31, title: "Quick Command Search", subtitle: "Busca instantanea com filtragem e atalhos", sourceReference: "Linear / Raycast", category: .navigation, engine: .swiftUICanvas, kind: .linearCommandPalette),
        MicroInteractionPreset(id: 32, title: "Fluid Space Switcher", subtitle: "Alternancia de abas com indicador liquido", sourceReference: "Arc Browser", category: .navigation, engine: .swiftUICanvas, kind: .arcBrowserTabMorph),
        MicroInteractionPreset(id: 33, title: "Slide to Confirm Action", subtitle: "Botao deslizante anti-erro com preenchimento", sourceReference: "iOS Lock / Fintech", category: .controls, engine: .swiftUICanvas, kind: .slideToUnlockConfirm),
        MicroInteractionPreset(id: 34, title: "Morphing Bottom Tab Bar", subtitle: "Barra de abas com bolha ativa conectada", sourceReference: "Exyte / AnimatedTabBar", category: .openSource, engine: .swiftUICanvas, kind: .elasticMorphingTabBar),
        MicroInteractionPreset(id: 35, title: "Skeleton Shimmer Placeholder", subtitle: "Carregamento editorial com feixe luminoso", sourceReference: "SwiftUI-Shimmer", category: .openSource, engine: .swiftUICanvas, kind: .skeletonShimmerLoader),
        MicroInteractionPreset(id: 36, title: "Elastic Pull-to-Refresh", subtitle: "Gota elastica que se desprende ao atualizar", sourceReference: "awesome-swiftui / Refresh", category: .openSource, engine: .swiftUICanvas, kind: .liquidPullToRefresh),
        MicroInteractionPreset(id: 37, title: "Precision Rotary Dial", subtitle: "Controle circular tatil com marcacoes de grau", sourceReference: "Teenage Engineering / Audio", category: .controls, engine: .swiftUICanvas, kind: .tactileNeumorphicDial),
        MicroInteractionPreset(id: 38, title: "Radial FAB Speed Dial", subtitle: "Botao flutuante que expande acoes em leque", sourceReference: "Material & iOS Craft", category: .navigation, engine: .swiftUICanvas, kind: .floatingActionRadialMenu),
        MicroInteractionPreset(id: 39, title: "Swipeable Card Stack", subtitle: "Baralho interativo com inclinacao e carimbo", sourceReference: "awesome-swiftui / CardStack", category: .openSource, engine: .swiftUICanvas, kind: .swipeableCardStack),
        MicroInteractionPreset(id: 40, title: "Hold-to-Confirm Ring", subtitle: "Pressionamento continuo com anel de progresso", sourceReference: "Pow / Haptics", category: .openSource, engine: .swiftUICanvas, kind: .holdToConfirmProgressRing),
        MicroInteractionPreset(id: 41, title: "MatchedGeometry Pill Tabs", subtitle: "Seletor segmentado com deslize fisico suave", sourceReference: "Apple Design Awards", category: .controls, engine: .swiftUICanvas, kind: .magneticPillSegmentedControl),
        MicroInteractionPreset(id: 42, title: "Notification Stack Accordion", subtitle: "Pilha de alertas que expande em profundidade", sourceReference: "iOS Notification Center", category: .navigation, engine: .swiftUICanvas, kind: .notificationStackExpand),
        MicroInteractionPreset(id: 43, title: "Voice Note Waveform", subtitle: "Gravador de audio com barras em tempo real", sourceReference: "WhatsApp / Telegram", category: .commerce, engine: .swiftUICanvas, kind: .voiceWaveformRecorder),
        MicroInteractionPreset(id: 44, title: "Liquid Battery Gauge", subtitle: "Indicador de carga com onda interna fluida", sourceReference: "Tesla / iOS Widget", category: .feedback, engine: .swiftUICanvas, kind: .batteryChargingLiquidFill),
        MicroInteractionPreset(id: 45, title: "PIN Pad Shake & Unlock", subtitle: "Validacao de senha com vibracao ou sucesso", sourceReference: "iOS Security / Nubank", category: .feedback, engine: .swiftUICanvas, kind: .passcodeDotShakeSuccess),
        MicroInteractionPreset(id: 46, title: "Rolling Digit Stepper", subtitle: "Contador numerico com transicao vertical", sourceReference: "awesome-swiftui / NumericText", category: .openSource, engine: .swiftUICanvas, kind: .stepperCounterSpring),
        MicroInteractionPreset(id: 47, title: "Floating Reaction Burst", subtitle: "Reacoes flutuantes com trajetoria senoidal", sourceReference: "Instagram Live / Slack", category: .feedback, engine: .swiftUICanvas, kind: .reactionEmojiBurst),
        MicroInteractionPreset(id: 48, title: "Morphing Download Button", subtitle: "Botao que vira circulo de progresso e check", sourceReference: "App Store / Safari", category: .commerce, engine: .swiftUICanvas, kind: .smartDownloadMorphButton),
        MicroInteractionPreset(id: 49, title: "Spatial Glass Card", subtitle: "Cartao translucido com elevacao e brilho", sourceReference: "visionOS HIG", category: .liquidGlass, engine: .swiftUICanvas, kind: .spatialVisionCardParallax),
        MicroInteractionPreset(id: 50, title: "Expanding Volume Slider", subtitle: "Slider vertical espesso com expansao ao toque", sourceReference: "iOS Control Center", category: .controls, engine: .swiftUICanvas, kind: .volumeHudVerticalSlider),
        MicroInteractionPreset(id: 51, title: "Day / Night Celestial Switch", subtitle: "Interruptor animado com sol, lua e estrelas", sourceReference: "Lottie / Rive", category: .openSource, engine: .swiftUICanvas, kind: .toggleSwitchDayNightMorph),
        MicroInteractionPreset(id: 52, title: "Confetti Milestone Cannon", subtitle: "Celebracao vetorial multicor para conclusao", sourceReference: "ConfettiSwiftUI", category: .openSource, engine: .swiftUICanvas, kind: .confettiSuccessBadge),

        MicroInteractionPreset(id: 53, title: "Spring Squeeze & Pop Card", subtitle: "Mola encadeada squeezeDown + pop com amortecimento tatil", sourceReference: "MengTo/Spring (GitHub)", category: .openSource, engine: .swiftUICanvas, kind: .openSourceSpringWobbleCard),
        MicroInteractionPreset(id: 54, title: "Pulsing State Orb", subtitle: "Maquina de estados vetorial interativa com transicao de pulso", sourceReference: "rive-app/rive-ios (GitHub)", category: .openSource, engine: .swiftUICanvas, kind: .openSourceRiveStateMachineOrb),
        MicroInteractionPreset(id: 55, title: "3D Flip View Transition", subtitle: "Transicao de controlador com rotacao perspectiva e profundidade", sourceReference: "shu223/AnimatedTransitionGallery", category: .openSource, engine: .coreAnimation, kind: .openSourceCardFlipTransition),
        MicroInteractionPreset(id: 56, title: "Bouncing Tab Icons", subtitle: "Icones de barra com salto elastico e rotacao vetorial", sourceReference: "Ramotion/animated-tab-bar", category: .openSource, engine: .swiftUICanvas, kind: .openSourceRamotionFoldingTab),
        MicroInteractionPreset(id: 57, title: "Liquid Backsplash Pill", subtitle: "Fundo organico ondulado multicamada atras de botoes e arte", sourceReference: "maustinstar/liquid (GitHub)", category: .openSource, engine: .swiftUICanvas, kind: .openSourceLiquidBacksplashPill),
        MicroInteractionPreset(id: 58, title: "Interpolated Shape Morph", subtitle: "Transformacao continua de Path entre circulo e capsula", sourceReference: "adellibovi/SwiftUI-PathAnimations", category: .openSource, engine: .swiftUICanvas, kind: .openSourcePathMorphShape),
        MicroInteractionPreset(id: 59, title: "System Vibrancy Blur Stack", subtitle: "Camadas de material com vibrancy adaptativa em profundidade", sourceReference: "lucasbrown/swiftui-visual-effects", category: .liquidGlass, engine: .swiftUICanvas, kind: .openSourceVibrancyBlurStack),
        MicroInteractionPreset(id: 60, title: "Folding Cell Accordion Card", subtitle: "Cartao sanfonado em 3 dobras 3D revelando detalhes", sourceReference: "Ramotion/folding-cell", category: .openSource, engine: .swiftUICanvas, kind: .openSourceFoldingCellTicket),
        MicroInteractionPreset(id: 61, title: "Hero Matched Geometry Card", subtitle: "Expansao espacial continua de thumbnail para tela cheia", sourceReference: "HeroTransitions / SwiftUI", category: .navigation, engine: .swiftUICanvas, kind: .openSourceHeroZoomTransition),
        MicroInteractionPreset(id: 62, title: "Gooey Tab Indicator Bar", subtitle: "Indicador elastico que estica e contrai entre abas", sourceReference: "fluid-tabs / SwiftUI Craft", category: .controls, engine: .swiftUICanvas, kind: .openSourceFluidTabIndicator),
        MicroInteractionPreset(id: 63, title: "Expandable Details", subtitle: "Revela detalhes de uma tarefa sem sair da tela", sourceReference: "https://github.com/laiweiii/Unicro", category: .controls, engine: .swiftUICanvas, kind: .expandableDetails),
        MicroInteractionPreset(id: 64, title: "Save for Later", subtitle: "Alterna um item salvo com retorno visual imediato", sourceReference: "https://github.com/armondschneider/interactionkit-swift", category: .feedback, engine: .swiftUICanvas, kind: .bookmarkToggle)
    ]
}

@MainActor
final class StudioViewModel: ObservableObject {
    enum SaveState {
        case saved
        case saving
        case savedAt(Date)
        case failed

        var isSaving: Bool {
            if case .saving = self { return true }
            return false
        }

        var isFailed: Bool {
            if case .failed = self { return true }
            return false
        }
    }

    enum ColorVariant: String, CaseIterable, Identifiable {
        case light
        case dark
        var id: String { rawValue }
    }

    static let contrastAdjustedForegroundRoles: Set<ColorToken.TokenRole> = [
        .secondary, .accent, .textPrimary, .textSecondary,
        .success, .warning, .error, .info
    ]

    @Published var language: AppLanguage = .detectFromSystem()
    @Published var selectedMode: StudioMode = .palette
    @Published var project: PaletteProject = .defaultStudioPalette
    @Published var selectedTokenID: UUID?
    @Published var selectedColorVariant: ColorVariant = .dark
    @Published private(set) var saveState: SaveState = .saved
    @Published var forceDarkAppearance = true
    @Published var isAnimationPlaying = false
    @Published var animationDuration = 1.0
    @Published var animationSpeed = 1.0
    @Published var animationTriggerID = 0
    @Published var selectedAnimation: FullScreenAnimationPreset
    @Published var selectedInteraction: MicroInteractionPreset
    @Published var selectedTransition: TransitionPreset = TransitionPreset.all[0]
    @Published var reduceTransitionMotion = false
    @Published var selectedMapStyle: MapStyleOption = .standard
    @Published var mapLatitude = 37.3349
    @Published var mapLongitude = -122.0090
    @Published var mapPitch = 58.0
    @Published var mapHeading = 18.0
    @Published var mapDistance = 2200.0
    @Published var isMapElevation3DEnabled = true
    @Published var showMapUserPin = true
    @Published var iphoneDarkWallpaper = true
    @Published var exportFormat: ExportFormat = .swiftUI
    @Published var loadedCustomFont: LoadedCustomFont?
    @Published private(set) var extractedImageColors: [ExtractedImageColor] = []
    @Published private(set) var extractedImageData: Data?
    @Published var copiedToastMessage: String?
    @Published private(set) var startupLoadWarning: String?
    @Published var useSolidBackground = false
    @Published var customBackgroundHex = "#0F1117"
    private var autosaveTask: Task<Void, Never>?
    private var toastTask: Task<Void, Never>?
    private var shouldSaveInitialProject = false
    private let autosaveURL: URL

    static var defaultProjectURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/VibeUI/palette.json")
    }

    init(autosaveURL: URL? = nil) {
        let autosaveURL = autosaveURL ?? Self.defaultProjectURL
        self.autosaveURL = autosaveURL
        selectedAnimation = FullScreenAnimationPreset.allPresets.first!
        selectedInteraction = MicroInteractionPreset.allPresets.first!
        selectedTokenID = project.tokens.first(where: { $0.role == .secondary })?.id
        if FileManager.default.fileExists(atPath: autosaveURL.path) {
            do {
                let saved = try Data(contentsOf: autosaveURL)
                let loaded = try JSONDecoder().decode(PaletteProject.self, from: saved)
                project = loaded
                useSolidBackground = loaded.useSolidBackground
                customBackgroundHex = loaded.customBackgroundHex
                selectedTokenID = loaded.tokens.first(where: { $0.role == .secondary })?.id ?? loaded.tokens.first?.id
            } catch {
                startupLoadWarning = L10n.format("workspace.open.failed", language: language, error.localizedDescription)
            }
        } else {
            shouldSaveInitialProject = true
        }
    }

    var visiblePaletteTokens: [ColorToken] {
        project.tokens.filter { $0.role != .primary }
    }

    var saveStatus: String {
        switch saveState {
        case .saved:
            return L10n.string("workspace.save.saved", language: language)
        case .saving:
            return L10n.string("workspace.save.saving", language: language)
        case .savedAt(let date):
            var style = Date.FormatStyle(date: .omitted, time: .shortened)
            style.locale = Locale(identifier: language.rawValue)
            return L10n.format("workspace.save.saved_at", language: language, date.formatted(style))
        case .failed:
            return L10n.string("workspace.save.failed", language: language)
        }
    }

    var activeColors: [Color] {
        [ColorToken.TokenRole.primary, .secondary, .accent].compactMap { role in
            project.tokens.first(where: { $0.role == role })?.color(forDarkMode: forceDarkAppearance)
        }
    }

    var selectedToken: ColorToken? {
        visiblePaletteTokens.first(where: { $0.id == selectedTokenID }) ?? visiblePaletteTokens.first
    }

    var selectedTokenHex: String {
        guard let token = selectedToken else { return "#000000" }
        return token.hex(forDarkMode: selectedColorVariant == .dark)
    }

    var canvasBackgroundColor: Color {
        if useSolidBackground {
            return ColorHexConverter.color(from: customBackgroundHex)
        }
        return project.tokens.first(where: { $0.role == .background })?.color(forDarkMode: forceDarkAppearance) ?? .clear
    }

    var resolvedSurfaceColor: Color {
        project.tokens.first(where: { $0.role == .surface })?.color(forDarkMode: forceDarkAppearance)
            ?? project.tokens.first(where: { $0.role == .card })?.color(forDarkMode: forceDarkAppearance)
            ?? .clear
    }

    func resolvedSurfaceColor(for role: ColorToken.TokenRole, isDark: Bool) -> Color {
        project.tokens.first(where: { $0.role == role })?.color(forDarkMode: isDark) ?? .clear
    }

    var swiftUIPaletteCode: String {
        CodeExportGenerator.generate(
            project: project,
            format: .swiftUI,
            selectedAnimation: selectedAnimation,
            selectedInteraction: selectedInteraction
        )
    }

    var swiftUIAnimationCode: String {
        if selectedAnimation.kind == .taskProgress || selectedAnimation.kind == .taskCompletion {
            return CodeExportGenerator.generateSwiftUIAnimationSnippet(
                project: project,
                animation: selectedAnimation,
                speed: 1 / max(0.1, animationDuration)
            )
        }
        return CodeExportGenerator.generate(
            project: project,
            format: .swiftUI,
            selectedAnimation: selectedAnimation,
            selectedInteraction: selectedInteraction
        )
    }

    var swiftUIMicroInteractionCode: String {
        CodeExportGenerator.generateSwiftUIMicroInteractionSnippet(
            project: project,
            interaction: selectedInteraction
        )
    }

    var currentMapKitSwiftCode: String {
        CodeExportGenerator.generateSwiftUIMapKitSnippet(
            project: project,
            config: defaultMapConfiguration
        )
    }

    var generatedCode: String {
        CodeExportGenerator.generate(
            project: project,
            format: exportFormat,
            selectedAnimation: selectedAnimation,
            selectedInteraction: selectedInteraction
        )
    }

    private var defaultMapConfiguration: StudioMapConfiguration {
        StudioMapConfiguration(
            latitude: mapLatitude,
            longitude: mapLongitude,
            pitch: mapPitch,
            heading: mapHeading,
            distance: mapDistance,
            elevation3D: isMapElevation3DEnabled,
            showUserPin: showMapUserPin,
            styleName: selectedMapStyle.rawValue
        )
    }

    func randomizePalette() {
        randomizePalette(usingBaseHue: Double.random(in: 0...360))
    }

    func randomizePalette(usingBaseHue baseHue: Double) {
        let normalizedBaseHue = baseHue.isFinite
            ? baseHue.truncatingRemainder(dividingBy: 360) + (baseHue < 0 ? 360 : 0)
            : 0
        func hue(_ offset: Double) -> Double { (normalizedBaseHue + offset).truncatingRemainder(dividingBy: 360) }
        func color(_ lightness: Double, _ chroma: Double, _ colorHue: Double) -> String {
            OKLCHConverter.hex(from: OKLCHColor(l: lightness, c: chroma, h: colorHue))
        }
        func variedColor(_ hex: String, background: String, role: ColorToken.TokenRole, lighter: Bool) -> String {
            var varied = OKLCHConverter.oklch(from: hex)
            varied.l = varied.l >= 0.5
                ? max(0.05, varied.l - 0.02)
                : min(0.95, varied.l + 0.02)
            varied.h = (varied.h + 2).truncatingRemainder(dividingBy: 360)
            let candidate = OKLCHConverter.hex(from: varied)
            return Self.contrastAdjustedForegroundRoles.contains(role)
                ? accessible(candidate, background: background, lighter: lighter)
                : candidate
        }
        let lightBG = color(0.965, 0.012, normalizedBaseHue)
        let darkBG = color(0.145, 0.018, normalizedBaseHue)
        func accessible(_ candidate: String, background: String, lighter: Bool) -> String {
            OKLCHThemeSynthesizer.enforceWCAGContrast(
                foregroundHex: candidate,
                againstBackgroundHex: background,
                minimumRatio: 4.5,
                preferLighter: lighter
            )
        }
        for index in project.tokens.indices {
            let role = project.tokens[index].role
            let pair: (String, String)
            switch role {
            case .background: pair = (lightBG, darkBG)
            case .surface: pair = (color(0.995, 0.005, normalizedBaseHue), color(0.195, 0.018, normalizedBaseHue))
            case .card: pair = (color(0.995, 0.005, normalizedBaseHue), color(0.235, 0.020, normalizedBaseHue))
            case .elevatedSurface: pair = (color(0.98, 0.008, normalizedBaseHue), color(0.26, 0.018, normalizedBaseHue))
            case .overlay: pair = (color(0.22, 0.02, normalizedBaseHue), color(0.10, 0.02, normalizedBaseHue))
            case .textPrimary:
                pair = (accessible(color(0.20, 0.02, normalizedBaseHue), background: lightBG, lighter: false),
                        accessible(color(0.96, 0.008, normalizedBaseHue), background: darkBG, lighter: true))
            case .textSecondary, .muted:
                pair = (accessible(color(0.46, 0.022, normalizedBaseHue), background: lightBG, lighter: false),
                        accessible(color(0.72, 0.018, normalizedBaseHue), background: darkBG, lighter: true))
            case .border: pair = (color(0.88, 0.014, normalizedBaseHue), color(0.30, 0.018, normalizedBaseHue))
            case .primary, .secondary, .accent, .accent2:
                let offset = role == .primary ? 0.0 : (role == .secondary ? 32.0 : (role == .accent ? 180.0 : 328.0))
                pair = (accessible(color(0.52, 0.17, hue(offset)), background: lightBG, lighter: false),
                        accessible(color(0.74, 0.15, hue(offset)), background: darkBG, lighter: true))
            case .success, .warning, .error, .info:
                pair = (
                    accessible(project.tokens[index].lightHex, background: lightBG, lighter: false),
                    accessible(project.tokens[index].darkHex, background: darkBG, lighter: true)
                )
            }
            var lightHex = pair.0
            if lightHex == project.tokens[index].lightHex {
                lightHex = variedColor(lightHex, background: lightBG, role: role, lighter: false)
            }
            var darkHex = pair.1
            if darkHex == project.tokens[index].darkHex {
                darkHex = variedColor(darkHex, background: darkBG, role: role, lighter: true)
            }
            project.tokens[index].lightHex = lightHex
            project.tokens[index].darkHex = darkHex
        }
        project.revision += 1
    }

    func applyPresetPalette(title: String, seedHex: String, secondaryHex: String, accentHex: String) {
        project.title = title
        project.revision += 1
        for index in project.tokens.indices {
            switch project.tokens[index].role {
            case .primary: project.tokens[index].lightHex = seedHex
            case .secondary: project.tokens[index].lightHex = secondaryHex
            case .accent: project.tokens[index].lightHex = accentHex
            default: break
            }
            project.tokens[index].darkHex = OKLCHThemeSynthesizer.synthesizeDarkHex(
                fromLightHex: project.tokens[index].lightHex,
                role: project.tokens[index].role
            )
        }
    }

    func applyPresetPalette(_ preset: StudioPalettePreset) {
        project.title = preset.name + " Studio"
        for index in project.tokens.indices {
            guard let colors = preset.colors[project.tokens[index].role] else { continue }
            project.tokens[index].lightHex = colors.light
            project.tokens[index].darkHex = colors.dark
        }
        project.revision += 1
    }

    func importPalette(fromImageData: Data) -> Bool {
        guard !project.tokens.isEmpty,
              let colors = KMeansLabExtractor.extractPalette(from: fromImageData, k: min(6, project.tokens.count)),
              colors.count >= 3 else {
            showToast(L10n.string("image.error", language: language))
            return false
        }
        project.revision += 1
        for (index, color) in colors.enumerated() {
            guard index < project.tokens.count else { break }
            project.tokens[index].lightHex = color.lightHex
            project.tokens[index].darkHex = color.darkHex
        }
        extractedImageData = fromImageData
        let dominant = KMeansLabExtractor.dominantColorHexes(from: fromImageData) ?? []
        extractedImageColors = dominant.enumerated().map { ExtractedImageColor(number: $0.offset + 1, hex: $0.element) }
        showToast(L10n.format("image.imported", language: language, extractedImageColors.count))
        return true
    }

    @discardableResult
    func importPalette(fromImageURL url: URL) -> Bool {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        do {
            return importPalette(fromImageData: try Data(contentsOf: url))
        } catch {
            showToast(L10n.format("image.read_failed", language: language, error.localizedDescription))
            return false
        }
    }

    func updateTokenName(_ id: UUID, newName: String) {
        if let index = project.tokens.firstIndex(where: { $0.id == id }) {
            project.tokens[index].name = newName
            project.revision += 1
        }
    }

    func updateTokenRole(_ id: UUID, newRole: ColorToken.TokenRole) {
        if let index = project.tokens.firstIndex(where: { $0.id == id }) {
            project.tokens[index].role = newRole
            project.revision += 1
        }
    }

    func updateTokenColor(_ id: UUID, color: Color, isDark: Bool) {
        guard let index = project.tokens.firstIndex(where: { $0.id == id }) else { return }
        #if os(macOS)
        if let nsColor = NSColor(color).usingColorSpace(.sRGB) {
            let hex = ColorHexConverter.hex(r: Double(nsColor.redComponent), g: Double(nsColor.greenComponent), b: Double(nsColor.blueComponent))
            if isDark { project.tokens[index].darkHex = hex } else { project.tokens[index].lightHex = hex }
            project.revision += 1
        }
        #endif
    }

    func updateTokenHex(_ id: UUID, hex: String, isDark: Bool) {
        guard let index = project.tokens.firstIndex(where: { $0.id == id }) else { return }
        let normalized = ColorHexConverter.normalize(hex)
        if isDark {
            project.tokens[index].darkHex = normalized
        } else {
            project.tokens[index].lightHex = normalized
        }
        project.revision += 1
    }

    func addToken() {
        let token = ColorToken(name: "customToken", lightHex: "#64748B", darkHex: "#94A3B8", role: .surface)
        project.tokens.append(token)
        selectedTokenID = token.id
        project.revision += 1
    }

    func removeToken(_ id: UUID) {
        project.tokens.removeAll { $0.id == id }
        project.revision += 1
        if selectedTokenID == id { selectedTokenID = visiblePaletteTokens.first?.id }
    }

    func setSolidBackgroundEnabled(_ enabled: Bool) {
        useSolidBackground = enabled
        project.useSolidBackground = enabled
    }

    func setCustomBackgroundHex(_ hex: String) {
        customBackgroundHex = hex
        project.customBackgroundHex = hex
    }

    func synthesizeDarkFromLight(for id: UUID? = nil) {
        for index in project.tokens.indices {
            if let id, project.tokens[index].id != id { continue }
            project.tokens[index].darkHex = OKLCHThemeSynthesizer.synthesizeDarkHex(
                fromLightHex: project.tokens[index].lightHex,
                role: project.tokens[index].role
            )
        }
        project.revision += 1
    }

    func synthesizeLightFromDark(for id: UUID? = nil) {
        for index in project.tokens.indices {
            if let id, project.tokens[index].id != id { continue }
            project.tokens[index].lightHex = OKLCHThemeSynthesizer.synthesizeLightHex(
                fromDarkHex: project.tokens[index].darkHex,
                role: project.tokens[index].role
            )
        }
        project.revision += 1
    }

    func applyCustomFont(_ font: LoadedCustomFont?) {
        if let current = loadedCustomFont, current != font,
           !VariableFontLoader.unregisterFont(current) {
            showToast(L10n.format("fonts.release_failed", language: language, current.displayName))
            return
        }
        loadedCustomFont = font
    }

    func removeCustomFont() {
        guard let font = loadedCustomFont else { return }
        guard VariableFontLoader.unregisterFont(font) else {
            showToast(L10n.format("fonts.release_failed", language: language, font.displayName))
            return
        }
        loadedCustomFont = nil
        showToast(L10n.string("fonts.removed", language: language))
    }

    func triggerAnimation() {
        animationTriggerID += 1
        isAnimationPlaying = true
    }

    func triggerAnimation(_ preset: FullScreenAnimationPreset) {
        selectedAnimation = preset
        triggerAnimation()
    }

    func showToast(_ message: String) {
        toastTask?.cancel()
        copiedToastMessage = message
        toastTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .seconds(2))
            } catch {
                return
            }
            self?.copiedToastMessage = nil
        }
    }

    func scheduleAutosave() {
        shouldSaveInitialProject = false
        saveState = .saving
        autosaveTask?.cancel()
        autosaveTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 750_000_000)
            guard !Task.isCancelled, let self else { return }
            self.writeProject(to: self.autosaveURL)
        }
    }

    func saveProject() {
        #if os(macOS)
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "\(project.title).json"
        panel.title = L10n.string("save.palette_title", language: language)
        guard panel.runModal() == .OK, let url = panel.url else { return }
        saveContent(.palette, to: url)
        #endif
    }

    func saveProjectAs() {
        #if os(macOS)
        let alert = NSAlert()
        alert.messageText = L10n.string("save.choose_title", language: language)
        alert.informativeText = L10n.string("save.choose_message", language: language)
        alert.addButton(withTitle: L10n.string("file.save", language: language))
        alert.addButton(withTitle: L10n.string("common.cancel", language: language))
        let contentPicker = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: 250, height: 28), pullsDown: false)
        contentPicker.addItems(withTitles: SavedContentType.allCases.map { $0.localizedName(language) })
        let suggested = SavedContentType.suggested(for: selectedMode)
        contentPicker.selectItem(at: SavedContentType.allCases.firstIndex(of: suggested)!)
        alert.accessoryView = contentPicker
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let type = SavedContentType.allCases[contentPicker.indexOfSelectedItem]

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "\(project.title) - \(type.localizedName(language)).json"
        panel.title = L10n.format("save.panel_title", language: language, type.localizedName(language))
        guard panel.runModal() == .OK, let url = panel.url else { return }
        saveContent(type, to: url)
        #endif
    }

    @discardableResult
    func saveContent(_ type: SavedContentType, to url: URL) -> Bool {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            func snapshot(_ content: SavedWorkspace.Content) -> SavedWorkspace {
                SavedWorkspace(
                    palette: project,
                    forceDarkAppearance: forceDarkAppearance,
                    iphoneDarkWallpaper: iphoneDarkWallpaper,
                    content: content
                )
            }
            let data: Data
            switch type {
            case .palette:
                data = try encoder.encode(project)
            case .animation:
                data = try encoder.encode(snapshot(.animation(
                    presetID: selectedAnimation.id, duration: animationDuration, speed: animationSpeed
                )))
            case .transition:
                data = try encoder.encode(snapshot(.transition(
                    presetID: selectedTransition.id, duration: animationDuration, reduceMotion: reduceTransitionMotion
                )))
            case .interaction:
                data = try encoder.encode(snapshot(.interaction(presetID: selectedInteraction.id)))
            case .map:
                data = try encoder.encode(snapshot(.map(configuration: defaultMapConfiguration)))
            }
            try data.write(to: url, options: .atomic)
            showToast(L10n.format("save.success", language: language, type.localizedName(language)))
            return true
        } catch {
            showToast(L10n.format("save.failed", language: language, error.localizedDescription))
            return false
        }
    }

    func openProject() {
        #if os(macOS)
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.title = L10n.string("workspace.open.title", language: language)
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try loadContent(from: url)
            startupLoadWarning = nil
        } catch {
            showToast(L10n.format("workspace.open.failed", language: language, error.localizedDescription))
        }
        #endif
    }

    func loadContent(from url: URL) throws {
        let data = try Data(contentsOf: url)
        let root = try JSONSerialization.jsonObject(with: data)
        guard let object = root as? [String: Any] else { throw SavedWorkspaceError.invalidContent }
        if object["format"] != nil {
            let saved = try JSONDecoder().decode(SavedWorkspace.self, from: data)
            guard saved.format == SavedWorkspace.formatName else { throw SavedWorkspaceError.invalidContent }
            guard saved.version == SavedWorkspace.currentVersion else { throw SavedWorkspaceError.unsupportedVersion }
            switch saved.content {
            case let .animation(id, duration, speed):
                guard let preset = FullScreenAnimationPreset.preset(forID: id),
                      duration.isFinite, (0.1...1.0).contains(duration), speed.isFinite, speed > 0 else {
                    throw SavedWorkspaceError.invalidContent
                }
                selectedAnimation = preset
                animationDuration = duration
                animationSpeed = speed
                selectedMode = .fullScreenAnimations
                triggerAnimation()
            case let .transition(id, duration, reduceMotion):
                guard let preset = TransitionPreset.all.first(where: { $0.id == id }),
                      duration.isFinite, (0.1...1.0).contains(duration) else { throw SavedWorkspaceError.invalidContent }
                selectedTransition = preset
                animationDuration = duration
                reduceTransitionMotion = reduceMotion
                selectedMode = .transitions
            case let .interaction(id):
                guard let preset = MicroInteractionPreset.allPresets.first(where: { $0.id == id }) else {
                    throw SavedWorkspaceError.invalidContent
                }
                selectedInteraction = preset
                selectedMode = .microInteractions
            case let .map(configuration):
                guard (-90...90).contains(configuration.latitude), (-180...180).contains(configuration.longitude),
                      configuration.distance.isFinite, configuration.distance > 0,
                      configuration.pitch.isFinite, configuration.heading.isFinite else { throw SavedWorkspaceError.invalidContent }
                mapLatitude = configuration.latitude
                mapLongitude = configuration.longitude
                selectedMapStyle = configuration.style
                isMapElevation3DEnabled = configuration.is3D
                showMapUserPin = configuration.showPOI
                mapDistance = configuration.distance
                mapPitch = configuration.pitch
                mapHeading = configuration.heading
                selectedMode = .mapKit
            }
            project = saved.palette
            forceDarkAppearance = saved.forceDarkAppearance
            iphoneDarkWallpaper = saved.iphoneDarkWallpaper
        } else {
            project = try JSONDecoder().decode(PaletteProject.self, from: data)
            selectedMode = .palette
        }
        selectedTokenID = project.tokens.first(where: { $0.role == .secondary })?.id ?? project.tokens.first?.id
        useSolidBackground = project.useSolidBackground
        customBackgroundHex = project.customBackgroundHex
    }

    func workspaceDidAppear() {
        if let warning = consumeStartupLoadWarning() {
            showToast(warning)
        }
        if shouldSaveInitialProject {
            scheduleAutosave()
        }
    }

    private func consumeStartupLoadWarning() -> String? {
        defer { startupLoadWarning = nil }
        return startupLoadWarning
    }

    @discardableResult
    private func writeProject(to url: URL) -> Bool {
        do {
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            try encoder.encode(project).write(to: url, options: .atomic)
            saveState = .savedAt(.now)
            return true
        } catch {
            saveState = .failed
            showToast(L10n.format("workspace.save.failed_toast", language: language, error.localizedDescription))
            return false
        }
    }

    func copyGeneratedCode() {
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(generatedCode, forType: .string)
        #endif
        showToast(L10n.string("palette.toast_copied", language: language))
    }

    func copyCurrentMapKitSwiftCode() {
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(currentMapKitSwiftCode, forType: .string)
        #endif
        showToast(L10n.string("palette.toast_copied", language: language))
    }

    func copyCustomCode(_ code: String, label: String? = nil) {
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(code, forType: .string)
        #endif
        showToast(label ?? L10n.string("palette.toast_copied", language: language))
    }
}

