import Foundation

enum StudioMode: String, CaseIterable, Identifiable {
    case palette
    case colorMeter
    case fullScreenAnimations
    case microInteractions
    case transitions
    case imageExtraction
    case fonts
    case mapKit
    case appIcons
    case exportCode

    enum SectionGroup: String, CaseIterable {
        case studio
        case origins
        case stages

        func localizedTitle(language: AppLanguage) -> String {
            switch self {
            case .studio:
                return L10n.string("mode.group.studio", language: language)
            case .origins:
                return L10n.string("mode.group.origins", language: language)
            case .stages:
                return L10n.string("mode.group.stages", language: language)
            }
        }
    }

    var id: String { rawValue }

    var sectionGroup: SectionGroup {
        switch self {
        case .palette, .colorMeter, .fullScreenAnimations, .microInteractions, .transitions:
            return .studio
        case .imageExtraction, .fonts:
            return .origins
        case .mapKit, .appIcons, .exportCode:
            return .stages
        }
    }

    func localizedTitle(language: AppLanguage) -> String {
        switch self {
        case .palette:
            return L10n.string("mode.palette", language: language)
        case .colorMeter:
            return L10n.string("mode.color_meter", language: language)
        case .fullScreenAnimations:
            return L10n.string("mode.animations", language: language)
        case .microInteractions:
            return L10n.string("mode.micro", language: language)
        case .transitions:
            return L10n.stageString("animations.tab.transitions", language: language)
        case .imageExtraction:
            return L10n.string("image.extract_title", language: language)
        case .fonts:
            return L10n.string("fonts.title", language: language)
        case .mapKit:
            return L10n.string("mode.map_kit", language: language)
        case .appIcons:
            return L10n.string("mode.app_icons", language: language)
        case .exportCode:
            return L10n.string("mode.export", language: language)
        }
    }

    func localizedSubtitle(language: AppLanguage) -> String {
        switch self {
        case .palette:
            return L10n.string("mode.palette.subtitle", language: language)
        case .colorMeter:
            return L10n.string("mode.color_meter.subtitle", language: language)
        case .fullScreenAnimations:
            return L10n.string("mode.animations.subtitle", language: language)
        case .microInteractions:
            return L10n.string("mode.micro.subtitle", language: language)
        case .transitions:
            return L10n.string("mode.transitions.subtitle", language: language)
        case .imageExtraction:
            return L10n.string("mode.image_extraction.subtitle", language: language)
        case .fonts:
            return L10n.string("mode.fonts.subtitle", language: language)
        case .mapKit:
            return L10n.string("mode.map_kit.subtitle", language: language)
        case .appIcons:
            return L10n.string("mode.app_icons.subtitle", language: language)
        case .exportCode:
            return L10n.string("mode.export.subtitle", language: language)
        }
    }

    var systemImage: String {
        switch self {
        case .palette: return "paintpalette.fill"
        case .colorMeter: return "eyedropper"
        case .fullScreenAnimations: return "play.fill"
        case .microInteractions: return "sparkles"
        case .transitions: return "arrow.left.arrow.right"
        case .imageExtraction: return "photo.on.rectangle.angled"
        case .fonts: return "textformat"
        case .mapKit: return "map.fill"
        case .appIcons: return "square.grid.2x2.fill"
        case .exportCode: return "curlybraces"
        }
    }
}

struct FullScreenAnimationPreset: Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String
    let category: Category
    let engine: NativeEngineBadge
    let kind: AnimationKind

    func localizedTitle(language: AppLanguage) -> String {
        let key = "animations.preset.\(id).title"
        let localized = L10n.string(key, language: language)
        return localized == key ? title : localized
    }

    func localizedSubtitle(language: AppLanguage) -> String {
        let key = "animations.preset.\(id).subtitle"
        let localized = L10n.string(key, language: language)
        if localized != key {
            return localized
        }
        return PresetTranslations.animationDescription(id: id, language: language, fallback: subtitle)
    }

    enum Category: String, CaseIterable, Identifiable {
        case metalShaders = "Metal GPU Shaders"
        case spriteKitPhysics = "SpriteKit Physics"
        case coreAnimation = "Core Animation Layers"
        case realityKit3D = "SceneKit 3D Spatial"
        case aurora = "Aurora & Sky"
        case mesh = "Mesh & Fluid"
        case kinetic = "Kinetic & Spatial"
        case particles = "Particles & Editorial"

        var id: String { rawValue }

        func localizedTitle(language: AppLanguage) -> String {
            switch self {
            case .metalShaders:
                return L10n.string("animations.cat.metalShaders", language: language)
            case .spriteKitPhysics:
                return L10n.string("animations.cat.spriteKitPhysics", language: language)
            case .coreAnimation:
                return L10n.string("animations.cat.coreAnimation", language: language)
            case .realityKit3D:
                return L10n.string("animations.cat.realityKit3D", language: language)
            case .aurora:
                return L10n.string("animations.cat.aurora", language: language)
            case .mesh:
                return L10n.string("animations.cat.mesh", language: language)
            case .kinetic:
                return L10n.string("animations.cat.kinetic", language: language)
            case .particles:
                return L10n.string("animations.cat.particles", language: language)
            }
        }
    }

    enum AnimationKind: Int, CaseIterable, Hashable {
        case metalLiquidGlassRefraction = 1
        case renewedTopographicContours
        case renewedVoronoiCells
        case metalRaymarchedMetaballs
        case renewedSilkRibbons
        case metalCrystalCausticPrism
        case renewedCanvasMeshGradient
        case renewedGrainGradientField
        case metalCurlFluidTurbulence
        case renewedDotMatrixWave

        case renewedInterferenceRings
        case spriteKitStardustVortex
        case renewedConstellationNetwork
        case spriteKitConfettiCannon
        case renewedGentleRain
        case renewedAmbientEqualizer
        case renewedLissajousTrace
        case renewedPhyllotaxisBloom
        case renewedHoneycombPulse

        case coreAnimReplicatorHalo
        case renewedIsometricCubeField
        case renewedDiagonalLightBands
        case renewedPerspectiveGridFloor
        case coreAnimGlassCardStack
        case coreAnim3DCardCarousel
        case renewedDoubleHelixNodes
        case coreAnimBezierLiquidWave

        case renewedTorusKnotCurve
        case renewedSoftBokehDrift
        case renewedColumnSkyline
        case renewedRadialWaveform
        case realityKitHolographicGlobe

        case renewedDawnHorizonGlow
        case renewedMountainRidges
        case renewedArmillaryRings
        case renewedOceanCaustics
        case renewedPrismBeams
        case renewedStarfieldParallax
        case renewedClockTickRing
        case renewedOilWaterRings
        case renewedRiverDelta
        case renewedMoireGratings
        case renewedKaleidoscopeMandala
        case renewedIsometricTileRipple
        case renewedLowPolyFacets
        case renewedDipoleFieldLines
        case renewedUnderwaterLightRays
        case renewedStainedGlassPanels
        case renewedDataStreamColumns
        case renewedEclipseCorona
        case renewedWovenThreads
        case renewedStandingWaveStrings
        case renewedNodeGraphPulse
        case renewedFoldingPanels
        case renewedSymbolFieldDrift
        case renewedLiquidPillMorph
        case renewedShapeMorphSequence
        case renewedLayeredGlassPanes
        case renewedAccordionFoldStrip
        case renewedZoomTunnelFrames
        case renewedTravelingWaveBaseline
        case renewedNorthernLightsRays
        case shaderAuroraFlow
        case shaderHolographicSheen
        case renewedWaterSurfaceLight
        case renewedSpringGridWarp
        case renewedThinFilmIridescence
        case canvasFireflies
        case canvasSnowfall
        case renewedSparkBurstCelebration
        case canvasFlowField
        case canvasCursorSwarm
        case centuryTruchetArcTiles
        case centuryFibonacciSpiral
        case centuryCircuitTracePulses
        case centurySankeyFlowBands
        case centuryChladniPlate
        case centuryHypotrochoidGear
        case centurySunburstArcChart
        case centuryCityBlockGrid
        case centuryTransitRouteLines
        case centuryLighthouseBeam
        case centuryMoonPhaseCycle
        case centuryOrreryPlanetOrbits
        case centurySpectrogramWaterfall
        case centuryActivityHeatmapGrid
        case centuryCandlestickMarket
        case centuryGaussianClusterField
        case centuryBellCurveDistribution
        case centuryNeuralLayerActivations
        case centurySnowflakeCrystal
        case centuryLightningDischarge
        case centuryCurlingOceanWave
        case centuryDesertDuneRidges
        case centuryBambooGroveSway
        case centuryCherryBlossomPetals
        case centuryPaperPlaneFlight
        case centuryHotAirBalloons
        case centurySatelliteOrbitPass
        case centuryMilestoneTimeline
    }

    static let allPresets: [FullScreenAnimationPreset] = [
        FullScreenAnimationPreset(id: 1, title: "Liquid Glass Refraction", subtitle: "Refração cáustica em vidro líquido com shader Metal", category: .metalShaders, engine: .metalShader, kind: .metalLiquidGlassRefraction),
        FullScreenAnimationPreset(id: 2, title: "Topographic Contour Lines", subtitle: "Linhas de nível reais extraídas de um campo de altura suave", category: .mesh, engine: .swiftUICanvas, kind: .renewedTopographicContours),
        FullScreenAnimationPreset(id: 3, title: "Drifting Voronoi Cells", subtitle: "Células reais por distância ao sítio mais próximo, com bordas suaves", category: .mesh, engine: .swiftUICanvas, kind: .renewedVoronoiCells),
        FullScreenAnimationPreset(id: 4, title: "Raymarched Metaballs", subtitle: "Esferas orgânicas fluidas com raymarching", category: .metalShaders, engine: .metalShader, kind: .metalRaymarchedMetaballs),
        FullScreenAnimationPreset(id: 5, title: "Silk Ribbons", subtitle: "Fitas largas com largura, dobra e brilho ao longo da curva", category: .mesh, engine: .swiftUICanvas, kind: .renewedSilkRibbons),
        FullScreenAnimationPreset(id: 6, title: "Crystal Caustic Prism", subtitle: "Padrão cáustico cristalino com dispersão", category: .metalShaders, engine: .metalShader, kind: .metalCrystalCausticPrism),
        FullScreenAnimationPreset(id: 7, title: "Canvas Mesh Gradient", subtitle: "Campo de cor bicúbico amostrado em grade, sem exigir sistema novo", category: .mesh, engine: .swiftUICanvas, kind: .renewedCanvasMeshGradient),
        FullScreenAnimationPreset(id: 8, title: "Grain Gradient Field", subtitle: "Gradiente suave com grão de filme sutil gerado na GPU", category: .metalShaders, engine: .metalShader, kind: .renewedGrainGradientField),
        FullScreenAnimationPreset(id: 9, title: "Curl Fluid Turbulence", subtitle: "Turbulência fluida por campo curl noise", category: .metalShaders, engine: .metalShader, kind: .metalCurlFluidTurbulence),
        FullScreenAnimationPreset(id: 10, title: "Dot Matrix Wave", subtitle: "Grade de pontos cujo raio segue uma onda radial lenta", category: .kinetic, engine: .swiftUICanvas, kind: .renewedDotMatrixWave),

        FullScreenAnimationPreset(id: 11, title: "Interference Rings", subtitle: "Anéis de duas fontes que se cruzam e criam padrão de interferência", category: .kinetic, engine: .swiftUICanvas, kind: .renewedInterferenceRings),
        FullScreenAnimationPreset(id: 12, title: "Stardust Vortex", subtitle: "Vórtice de partículas com gravidade e arrasto", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitStardustVortex),
        FullScreenAnimationPreset(id: 13, title: "Constellation Network", subtitle: "Pontos em deriva ligados quando estão perto, como um grafo vivo", category: .particles, engine: .swiftUICanvas, kind: .renewedConstellationNetwork),
        FullScreenAnimationPreset(id: 14, title: "Confetti Cannon", subtitle: "Disparo físico de fragmentos coloridos", category: .spriteKitPhysics, engine: .spriteKit, kind: .spriteKitConfettiCannon),
        FullScreenAnimationPreset(id: 15, title: "Gentle Rain Streaks", subtitle: "Fios de chuva inclinados com cabeça luminosa e rastro que apaga", category: .particles, engine: .swiftUICanvas, kind: .renewedGentleRain),
        FullScreenAnimationPreset(id: 16, title: "Ambient Equalizer Bars", subtitle: "Barras arredondadas com alturas somando senoides em ritmos distintos", category: .kinetic, engine: .swiftUICanvas, kind: .renewedAmbientEqualizer),
        FullScreenAnimationPreset(id: 17, title: "Lissajous Trace", subtitle: "Curva de Lissajous desenhada por uma cabeça luminosa com rastro", category: .kinetic, engine: .swiftUICanvas, kind: .renewedLissajousTrace),
        FullScreenAnimationPreset(id: 18, title: "Phyllotaxis Bloom", subtitle: "Pontos no ângulo áureo que abrem e respiram como uma flor", category: .particles, engine: .swiftUICanvas, kind: .renewedPhyllotaxisBloom),
        FullScreenAnimationPreset(id: 19, title: "Honeycomb Pulse", subtitle: "Grade hexagonal real com onda de brilho atravessando as células", category: .mesh, engine: .swiftUICanvas, kind: .renewedHoneycombPulse),

        FullScreenAnimationPreset(id: 20, title: "Replicator Halo", subtitle: "Anel replicado com fase escalonada", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimReplicatorHalo),
        FullScreenAnimationPreset(id: 21, title: "Isometric Cube Field", subtitle: "Cubos isométricos com três faces sombreadas e alturas em onda", category: .kinetic, engine: .swiftUICanvas, kind: .renewedIsometricCubeField),
        FullScreenAnimationPreset(id: 22, title: "Diagonal Light Bands", subtitle: "Faixas diagonais largas e suaves deslizando devagar", category: .mesh, engine: .swiftUICanvas, kind: .renewedDiagonalLightBands),
        FullScreenAnimationPreset(id: 23, title: "Perspective Grid Floor", subtitle: "Chão em grade com ponto de fuga e linhas avançando ao horizonte", category: .kinetic, engine: .swiftUICanvas, kind: .renewedPerspectiveGridFloor),
        FullScreenAnimationPreset(id: 24, title: "Glass Card Stack", subtitle: "Pilha de cartões translúcidos em profundidade", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimGlassCardStack),
        FullScreenAnimationPreset(id: 25, title: "3D Card Carousel", subtitle: "Carrossel espacial de cartões em perspectiva", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnim3DCardCarousel),
        FullScreenAnimationPreset(id: 26, title: "Double Helix Nodes", subtitle: "Duas fitas senoidais com nós e degraus, profundidade por escala", category: .kinetic, engine: .swiftUICanvas, kind: .renewedDoubleHelixNodes),
        FullScreenAnimationPreset(id: 27, title: "Bezier Liquid Wave", subtitle: "Ondas Bézier fluidas em camadas", category: .coreAnimation, engine: .coreAnimation, kind: .coreAnimBezierLiquidWave),

        FullScreenAnimationPreset(id: 28, title: "Torus Knot Curve", subtitle: "Projeção paramétrica real de um nó toroidal com espessura por profundidade", category: .kinetic, engine: .swiftUICanvas, kind: .renewedTorusKnotCurve),
        FullScreenAnimationPreset(id: 29, title: "Soft Bokeh Drift", subtitle: "Discos desfocados em camadas com parallax lento", category: .particles, engine: .swiftUICanvas, kind: .renewedSoftBokehDrift),
        FullScreenAnimationPreset(id: 30, title: "Column Skyline", subtitle: "Colunas verticais com alturas de ruído suave, como um gráfico vivo", category: .kinetic, engine: .swiftUICanvas, kind: .renewedColumnSkyline),
        FullScreenAnimationPreset(id: 31, title: "Radial Waveform", subtitle: "Barras radiais ao redor de um centro calmo, como um pulso de áudio", category: .kinetic, engine: .swiftUICanvas, kind: .renewedRadialWaveform),
        FullScreenAnimationPreset(id: 32, title: "Holographic Globe", subtitle: "Globo wireframe holográfico com anel orbital", category: .realityKit3D, engine: .realityKit, kind: .realityKitHolographicGlobe),

        FullScreenAnimationPreset(id: 33, title: "Dawn Horizon Glow", subtitle: "Disco solar subindo devagar sobre faixas de horizonte em camadas", category: .aurora, engine: .swiftUICanvas, kind: .renewedDawnHorizonGlow),
        FullScreenAnimationPreset(id: 34, title: "Layered Mountain Ridges", subtitle: "Silhuetas de montanhas com parallax e neve nos picos altos", category: .aurora, engine: .swiftUICanvas, kind: .renewedMountainRidges),
        FullScreenAnimationPreset(id: 35, title: "Armillary Rings", subtitle: "Três elipses inclinadas girando como um instrumento astronômico", category: .kinetic, engine: .swiftUICanvas, kind: .renewedArmillaryRings),
        FullScreenAnimationPreset(id: 36, title: "Ocean Caustics", subtitle: "Rede de luz de piscina por células de Voronoi na GPU", category: .metalShaders, engine: .metalShader, kind: .renewedOceanCaustics),
        FullScreenAnimationPreset(id: 37, title: "Prism Light Beams", subtitle: "Feixe entrando num prisma e abrindo em leque de cores da paleta", category: .mesh, engine: .swiftUICanvas, kind: .renewedPrismBeams),
        FullScreenAnimationPreset(id: 38, title: "Starfield Parallax", subtitle: "Estrelas em três camadas com cintilação e deriva lenta", category: .particles, engine: .swiftUICanvas, kind: .renewedStarfieldParallax),
        FullScreenAnimationPreset(id: 39, title: "Clock Tick Ring", subtitle: "Sessenta marcadores com arco de progresso e ponteiro varrendo", category: .kinetic, engine: .swiftUICanvas, kind: .renewedClockTickRing),
        FullScreenAnimationPreset(id: 40, title: "Oil on Water Rings", subtitle: "Gotas que nascem, expandem anéis finos e somem em ciclo", category: .particles, engine: .swiftUICanvas, kind: .renewedOilWaterRings),
        FullScreenAnimationPreset(id: 41, title: "River Delta Branches", subtitle: "Rio que se ramifica recursivamente até virar delta", category: .mesh, engine: .swiftUICanvas, kind: .renewedRiverDelta),
        FullScreenAnimationPreset(id: 42, title: "Moire Line Gratings", subtitle: "Duas grades de linhas em ângulos próximos gerando moiré real", category: .mesh, engine: .swiftUICanvas, kind: .renewedMoireGratings),
        FullScreenAnimationPreset(id: 43, title: "Kaleidoscope Mandala", subtitle: "Motivo de pétala repetido com rotação e espelho em doze setores", category: .kinetic, engine: .swiftUICanvas, kind: .renewedKaleidoscopeMandala),
        FullScreenAnimationPreset(id: 44, title: "Isometric Tile Ripple", subtitle: "Ladrilhos losango planos que sobem e acendem em ondulação", category: .kinetic, engine: .swiftUICanvas, kind: .renewedIsometricTileRipple),
        FullScreenAnimationPreset(id: 45, title: "Low Poly Facets", subtitle: "Malha triangular com sombreamento que muda como luz em papel dobrado", category: .mesh, engine: .swiftUICanvas, kind: .renewedLowPolyFacets),
        FullScreenAnimationPreset(id: 46, title: "Dipole Field Lines", subtitle: "Linhas de campo integradas de um dipolo com dois polos reais", category: .kinetic, engine: .swiftUICanvas, kind: .renewedDipoleFieldLines),
        FullScreenAnimationPreset(id: 47, title: "Underwater Light Rays", subtitle: "Feixes de luz descendo da superfície e balançando devagar", category: .aurora, engine: .swiftUICanvas, kind: .renewedUnderwaterLightRays),
        FullScreenAnimationPreset(id: 48, title: "Stained Glass Panels", subtitle: "Retângulos subdivididos recursivamente como vitral com chumbo", category: .mesh, engine: .swiftUICanvas, kind: .renewedStainedGlassPanels),
        FullScreenAnimationPreset(id: 49, title: "Data Stream Columns", subtitle: "Traços arredondados caindo em colunas com velocidades próprias", category: .particles, engine: .swiftUICanvas, kind: .renewedDataStreamColumns),
        FullScreenAnimationPreset(id: 50, title: "Eclipse Corona Glow", subtitle: "Disco escuro com coroa de raios finos pulsando devagar", category: .aurora, engine: .swiftUICanvas, kind: .renewedEclipseCorona),
        FullScreenAnimationPreset(id: 51, title: "Woven Threads", subtitle: "Fios horizontais e verticais ondulando e se cruzando como tecido", category: .mesh, engine: .swiftUICanvas, kind: .renewedWovenThreads),
        FullScreenAnimationPreset(id: 52, title: "Standing Wave Strings", subtitle: "Cordas horizontais vibrando com nós fixos, como instrumento", category: .kinetic, engine: .swiftUICanvas, kind: .renewedStandingWaveStrings),
        FullScreenAnimationPreset(id: 53, title: "Node Graph Pulse", subtitle: "Grafo fixo com pulsos viajando pelas arestas entre nós", category: .particles, engine: .swiftUICanvas, kind: .renewedNodeGraphPulse),
        FullScreenAnimationPreset(id: 54, title: "Folding Panels", subtitle: "Painéis verticais que giram em sequência com sombreamento de dobra", category: .kinetic, engine: .swiftUICanvas, kind: .renewedFoldingPanels),
        FullScreenAnimationPreset(id: 55, title: "Symbol Field Drift", subtitle: "Símbolos do sistema flutuando com onda de opacidade", category: .kinetic, engine: .swiftUICanvas, kind: .renewedSymbolFieldDrift),
        FullScreenAnimationPreset(id: 56, title: "Liquid Pill Morph", subtitle: "Forma de pílula grande cujos pontos de controle respiram", category: .kinetic, engine: .swiftUICanvas, kind: .renewedLiquidPillMorph),
        FullScreenAnimationPreset(id: 57, title: "Shape Morph Sequence", subtitle: "Polígono que se transforma entre círculo, quadrado e triângulo por interpolação", category: .kinetic, engine: .swiftUICanvas, kind: .renewedShapeMorphSequence),
        FullScreenAnimationPreset(id: 58, title: "Layered Glass Panes", subtitle: "Placas translúcidas diagonais deslizando com reflexo de borda", category: .mesh, engine: .swiftUICanvas, kind: .renewedLayeredGlassPanes),
        FullScreenAnimationPreset(id: 59, title: "Accordion Fold Strip", subtitle: "Tira em zigue-zague com faces claras e escuras de papel dobrado", category: .kinetic, engine: .swiftUICanvas, kind: .renewedAccordionFoldStrip),
        FullScreenAnimationPreset(id: 60, title: "Zoom Tunnel Frames", subtitle: "Molduras arredondadas nascendo no centro e expandindo em ciclo", category: .kinetic, engine: .swiftUICanvas, kind: .renewedZoomTunnelFrames),
        FullScreenAnimationPreset(id: 61, title: "Traveling Wave Baseline", subtitle: "Onda viajante com ponto surfando a crista e rastro atrás", category: .kinetic, engine: .swiftUICanvas, kind: .renewedTravelingWaveBaseline),
        FullScreenAnimationPreset(id: 62, title: "Northern Lights Rays", subtitle: "Cortinas verticais de luz com raios finos gerados na GPU", category: .aurora, engine: .metalShader, kind: .renewedNorthernLightsRays),
        FullScreenAnimationPreset(id: 63, title: "Aurora Flow Shader", subtitle: "Gradiente vivo gerado na GPU a partir da paleta", category: .aurora, engine: .metalShader, kind: .shaderAuroraFlow),
        FullScreenAnimationPreset(id: 64, title: "Holographic Sheen Shader", subtitle: "Brilho holográfico varrendo a superfície", category: .mesh, engine: .metalShader, kind: .shaderHolographicSheen),
        FullScreenAnimationPreset(id: 65, title: "Water Surface Light", subtitle: "Rede de luz refratada sobre água calma gerada na GPU", category: .metalShaders, engine: .metalShader, kind: .renewedWaterSurfaceLight),
        FullScreenAnimationPreset(id: 66, title: "Spring Grid Warp", subtitle: "Grade de linhas deformada por um foco que órbita devagar", category: .mesh, engine: .swiftUICanvas, kind: .renewedSpringGridWarp),
        FullScreenAnimationPreset(id: 67, title: "Thin Film Iridescence", subtitle: "Bandas de interferência de filme fino como bolha de sabão calma", category: .metalShaders, engine: .metalShader, kind: .renewedThinFilmIridescence),
        FullScreenAnimationPreset(id: 68, title: "Canvas Fireflies", subtitle: "Vagalumes ambientes com brilho pulsante", category: .particles, engine: .swiftUICanvas, kind: .canvasFireflies),
        FullScreenAnimationPreset(id: 69, title: "Canvas Snowfall", subtitle: "Neve contínua com balanço lateral", category: .particles, engine: .swiftUICanvas, kind: .canvasSnowfall),
        FullScreenAnimationPreset(id: 70, title: "Spark Burst Celebration", subtitle: "Faíscas radiais com gravidade em ciclos contidos de celebração", category: .particles, engine: .swiftUICanvas, kind: .renewedSparkBurstCelebration),
        FullScreenAnimationPreset(id: 71, title: "Flow Field Trails", subtitle: "Campo generativo com trilhas de movimento", category: .particles, engine: .swiftUICanvas, kind: .canvasFlowField),
        FullScreenAnimationPreset(id: 72, title: "Cursor Swarm", subtitle: "Enxame de partículas atraído pelo cursor", category: .particles, engine: .swiftUICanvas, kind: .canvasCursorSwarm),
        FullScreenAnimationPreset(id: 73, title: "Truchet Arc Tiles", subtitle: "Arcos de quarto de círculo em grade que se conectam em caminhos contínuos", category: .mesh, engine: .swiftUICanvas, kind: .centuryTruchetArcTiles),
        FullScreenAnimationPreset(id: 74, title: "Fibonacci Spiral Construction", subtitle: "Quadrados de Fibonacci com a espiral áurea desenhada por uma cabeça luminosa", category: .kinetic, engine: .swiftUICanvas, kind: .centuryFibonacciSpiral),
        FullScreenAnimationPreset(id: 75, title: "Circuit Trace Pulses", subtitle: "Trilhas ortogonais de placa com vias e pulsos dobrando as esquinas", category: .kinetic, engine: .swiftUICanvas, kind: .centuryCircuitTracePulses),
        FullScreenAnimationPreset(id: 76, title: "Sankey Flow Bands", subtitle: "Um fluxo que se divide em bandas proporcionais para quatro destinos", category: .mesh, engine: .swiftUICanvas, kind: .centurySankeyFlowBands),
        FullScreenAnimationPreset(id: 77, title: "Chladni Plate Patterns", subtitle: "Areia acumulada nas linhas nodais de uma placa vibrando, modos que evoluem", category: .kinetic, engine: .swiftUICanvas, kind: .centuryChladniPlate),
        FullScreenAnimationPreset(id: 78, title: "Hypotrochoid Gear Curve", subtitle: "Caneta numa engrenagem rolando dentro de um anel, traço completo e rastro", category: .kinetic, engine: .swiftUICanvas, kind: .centuryHypotrochoidGear),
        FullScreenAnimationPreset(id: 79, title: "Sunburst Arc Chart", subtitle: "Anéis concêntricos de segmentos proporcionais girando em sentidos opostos", category: .kinetic, engine: .swiftUICanvas, kind: .centurySunburstArcChart),
        FullScreenAnimationPreset(id: 80, title: "City Block Traffic Grid", subtitle: "Quarteirões, avenidas e carros fluindo nas duas direções da grade urbana", category: .kinetic, engine: .swiftUICanvas, kind: .centuryCityBlockGrid),
        FullScreenAnimationPreset(id: 81, title: "Transit Route Lines", subtitle: "Rotas coloridas com estações e trens viajando entre paradas", category: .kinetic, engine: .swiftUICanvas, kind: .centuryTransitRouteLines),
        FullScreenAnimationPreset(id: 82, title: "Lighthouse Beam Sweep", subtitle: "Farol listrado sobre o mar com feixe duplo varrendo a noite devagar", category: .aurora, engine: .swiftUICanvas, kind: .centuryLighthouseBeam),
        FullScreenAnimationPreset(id: 83, title: "Moon Phase Cycle", subtitle: "Terminador real da lua atravessando o disco em ciclo calmo de fases", category: .aurora, engine: .swiftUICanvas, kind: .centuryMoonPhaseCycle),
        FullScreenAnimationPreset(id: 84, title: "Orrery Planet Orbits", subtitle: "Cinco planetas em órbitas elípticas com velocidade menor quanto mais longe", category: .kinetic, engine: .swiftUICanvas, kind: .centuryOrreryPlanetOrbits),
        FullScreenAnimationPreset(id: 85, title: "Spectrogram Waterfall", subtitle: "Mapa de calor de frequências rolando, com harmônicos que sobem e descem", category: .kinetic, engine: .swiftUICanvas, kind: .centurySpectrogramWaterfall),
        FullScreenAnimationPreset(id: 86, title: "Activity Heatmap Grid", subtitle: "Semanas e dias em quadrados arredondados com uma varredura de destaque", category: .kinetic, engine: .swiftUICanvas, kind: .centuryActivityHeatmapGrid),
        FullScreenAnimationPreset(id: 87, title: "Candlestick Market Drift", subtitle: "Velas de abertura e fechamento rolando com linha de tendência", category: .kinetic, engine: .swiftUICanvas, kind: .centuryCandlestickMarket),
        FullScreenAnimationPreset(id: 88, title: "Gaussian Cluster Field", subtitle: "Quatro nuvens de pontos gaussianas respirando sobre eixos discretos", category: .particles, engine: .swiftUICanvas, kind: .centuryGaussianClusterField),
        FullScreenAnimationPreset(id: 89, title: "Bell Curve Distribution", subtitle: "Três gaussianas preenchidas com médias e larguras que derivam devagar", category: .kinetic, engine: .swiftUICanvas, kind: .centuryBellCurveDistribution),
        FullScreenAnimationPreset(id: 90, title: "Neural Layer Activations", subtitle: "Camadas de neurônios com uma onda de ativação atravessando a rede", category: .particles, engine: .swiftUICanvas, kind: .centuryNeuralLayerActivations),
        FullScreenAnimationPreset(id: 91, title: "Snowflake Crystal Growth", subtitle: "Seis braços dendríticos crescendo e recolhendo em ciclo de cristalização", category: .particles, engine: .swiftUICanvas, kind: .centurySnowflakeCrystal),
        FullScreenAnimationPreset(id: 92, title: "Lightning Branch Discharge", subtitle: "Raio principal com ramificações e clarão que decai a cada descarga", category: .aurora, engine: .swiftUICanvas, kind: .centuryLightningDischarge),
        FullScreenAnimationPreset(id: 93, title: "Curling Ocean Wave", subtitle: "Crista grande que enrola sobre si mesma com espuma na borda e borrifos", category: .aurora, engine: .swiftUICanvas, kind: .centuryCurlingOceanWave),
        FullScreenAnimationPreset(id: 94, title: "Desert Dune Ridges", subtitle: "Dunas suaves com face de sombra, crista iluminada e vento soprando areia", category: .aurora, engine: .swiftUICanvas, kind: .centuryDesertDuneRidges),
        FullScreenAnimationPreset(id: 95, title: "Bamboo Grove Sway", subtitle: "Colmos segmentados com nós e folhas que balançam em ventos diferentes", category: .aurora, engine: .swiftUICanvas, kind: .centuryBambooGroveSway),
        FullScreenAnimationPreset(id: 96, title: "Cherry Blossom Petals", subtitle: "Pétalas com entalhe tombando e girando enquanto caem devagar", category: .particles, engine: .swiftUICanvas, kind: .centuryCherryBlossomPetals),
        FullScreenAnimationPreset(id: 97, title: "Paper Plane Flight Path", subtitle: "Avião de papel fazendo uma volta numa rota tracejada entre nuvens", category: .kinetic, engine: .swiftUICanvas, kind: .centuryPaperPlaneFlight),
        FullScreenAnimationPreset(id: 98, title: "Hot Air Balloons Rise", subtitle: "Balões listrados com cestos subindo em profundidades diferentes", category: .aurora, engine: .swiftUICanvas, kind: .centuryHotAirBalloons),
        FullScreenAnimationPreset(id: 99, title: "Satellite Orbit Pass", subtitle: "Satélite com painéis cruzando sobre o arco do planeta e sinal pulsante", category: .kinetic, engine: .swiftUICanvas, kind: .centurySatelliteOrbitPass),
        FullScreenAnimationPreset(id: 100, title: "Milestone Timeline Path", subtitle: "Jornada com cinco marcos, progresso preenchendo e marca ao concluir cada um", category: .kinetic, engine: .swiftUICanvas, kind: .centuryMilestoneTimeline)
    ]
}

struct MicroInteractionPreset: Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String
    let sourceReference: String
    let category: Category
    let engine: NativeEngineBadge
    let kind: InteractionKind

    func localizedTitle(language: AppLanguage) -> String {
        let key = "micro.preset.\(id).title"
        let localized = L10n.string(key, language: language)
        return localized == key ? title : localized
    }

    func localizedSubtitle(language: AppLanguage) -> String {
        let key = "micro.preset.\(id).subtitle"
        let localized = L10n.string(key, language: language)
        if localized != key {
            return localized
        }
        return PresetTranslations.interactionDescription(id: id, language: language, fallback: subtitle)
    }

    var isSymbolEffect: Bool {
        sourceReference.hasPrefix("SF Symbols")
    }

    static var symbolPresets: [MicroInteractionPreset] {
        allPresets.filter { $0.category == .symbols }
    }

    static func presets(in category: Category) -> [MicroInteractionPreset] {
        allPresets.filter { $0.category == category }
    }

    enum Category: String, CaseIterable, Identifiable {
        case liquidGlass = "Liquid Glass"
        case navigation = "Navigation"
        case commerce = "Commerce & Media"
        case feedback = "Feedback & Physics"
        case controls = "Controls"
        case openSource = "Open Source Craft"
        case symbols = "Symbols"

        var id: String { rawValue }

        func localizedTitle(language: AppLanguage) -> String {
            switch self {
            case .liquidGlass:
                return L10n.string("micro.cat.liquidGlass", language: language)
            case .navigation:
                return L10n.string("micro.cat.navigation", language: language)
            case .commerce:
                return L10n.string("micro.cat.commerce", language: language)
            case .feedback:
                return L10n.string("micro.cat.feedback", language: language)
            case .controls:
                return L10n.string("micro.cat.controls", language: language)
            case .openSource:
                return L10n.string("micro.cat.openSource", language: language)
            case .symbols:
                return L10n.string("micro.cat.symbols", language: language)
            }
        }
    }

    enum InteractionKind: Int, CaseIterable, Hashable {
        case metalLiquidGlassPill = 1
        case renewedSearchFieldExpand
        case metalHolographicPassCard
        case renewedAsyncSubmitButton
        case coreAnimSpecularBorderButton
        case coreAnimPulseRadarBeacon
        case coreAnim3DFlipTicketPass
        case renewedUndoDeleteToast
        case renewedDragReorderList
        case renewedSwipeRowActions
        case renewedStarRatingScrub
        case renewedPriceRangeSlider
        case activityRouteElevationFlyover
        case renewedCheckoutStepProgress
        case mapPricePillMorph
        case renewedOTPCodeEntry
        case renewedPasswordStrengthMeter
        case renewedDragToggleSwitch
        case renewedFilterChipSelection
        case renewedCouponApplyFeedback
        case renewedOnboardingPageSwipe
        case glassBottomSheetDrawer
        case dynamicIslandLiveActivity
        case renewedLongPressContextMenu
        case driverEtaMorph
        case nowPlayingWave
        case biometricPaymentMorph
        case renewedHabitWeekCheckin
        case renewedCommandPaletteSearch
        case renewedSidebarCollapseToggle
        case slideToUnlockConfirm
        case renewedToolbarOverflowActions
        case skeletonShimmerLoader
        case renewedLoadMorePagination
        case tactileNeumorphicDial
        case floatingActionRadialMenu
        case holdToConfirmProgressRing
        case notificationStackExpand
        case voiceWaveformRecorder
        case renewedStorageQuotaSegments
        case passcodeDotShakeSuccess
        case renewedLongPressReactionPicker
        case smartDownloadMorphButton
        case renewedPhotoGalleryPager
        case volumeHudVerticalSlider
        case renewedAppearancePickerCards
        case renewedGoalProgressRing
        case renewedPressableDepthButton
        case renewedSegmentedDragControl
        case renewedExpandableReadMore
        case renewedBookmarkSaveToast
        case renewedCopyCodeFeedback
        case renewedWeekDayStripPicker
        case renewedPaywallBlurReveal
        case openSourceHeroZoomTransition
        case phaseSuccessSequence
        case renewedFocusTimerRing
        case phaseErrorShake
        case renewedAchievementBannerDrop
        case renewedRubberBandDragCard
        case keyframeCardDeal
        case canvasConfettiBurst
        case shaderNoiseDissolve
        case symbolBellBounce
        case renewedChatTypingIndicator
        case symbolWifiVariableColor
        case symbolPlayPauseReplace
        case renewedDoubleTapLikePhoto
        case symbolVariableValueGauge
        case renewedPermissionPrimerCard
        case physicsMagneticLean
        case physicsStretchingBottomBar
        case physicsGlidingTooltip
        case physicsSquashingSlider
        case physicsPullCordTheme
        case physicsMentionRise
        case physicsCharacterRing
        case physicsRollingPrice
        case physicsStretchingRefreshList
        case physicsCropFrameCorners
        case physicsGlidingValue
        case recipeSegmentIconScrub
        case recipeCometTrail
        case recipeThinkingPill
        case recipeChapterSeekBar
    }

    static let allPresets: [MicroInteractionPreset] = [
        MicroInteractionPreset(id: 1, title: "Liquid Glass Refractive Pill", subtitle: "Cápsula de vidro com shader Metal refrativo e borda especular", sourceReference: "Metal shader / refractive glass", category: .liquidGlass, engine: .metalShader, kind: .metalLiquidGlassPill),
        MicroInteractionPreset(id: 2, title: "Expanding Search Field", subtitle: "Ícone vira campo com cancelar e limpar", sourceReference: "SwiftUI matchedGeometry", category: .navigation, engine: .swiftUICanvas, kind: .renewedSearchFieldExpand),
        MicroInteractionPreset(id: 3, title: "Holographic Metal Membership", subtitle: "Cartão VIP com shader iridiscente de micro-ondulação", sourceReference: "Metal Shader / Fintech", category: .liquidGlass, engine: .metalShader, kind: .metalHolographicPassCard),
        MicroInteractionPreset(id: 4, title: "Async Submit Button States", subtitle: "Repouso, carregando, sucesso e erro com nova tentativa", sourceReference: "SwiftUI contentTransition", category: .feedback, engine: .swiftUICanvas, kind: .renewedAsyncSubmitButton),
        MicroInteractionPreset(id: 5, title: "Specular Rim Glass CTA", subtitle: "Botão de vidro com varredura luminosa CAGradientLayer", sourceReference: "Core Animation gradient border", category: .liquidGlass, engine: .coreAnimation, kind: .coreAnimSpecularBorderButton),
        MicroInteractionPreset(id: 6, title: "Replicator Sonar Beacon", subtitle: "Ondas concêntricas de localização via CAReplicatorLayer", sourceReference: "Core Animation / Radar", category: .feedback, engine: .coreAnimation, kind: .coreAnimPulseRadarBeacon),
        MicroInteractionPreset(id: 7, title: "3D Boarding Pass Flip", subtitle: "Cartão de embarque com rotação em perspectiva CATransformLayer", sourceReference: "Core Animation / Pass", category: .commerce, engine: .coreAnimation, kind: .coreAnim3DFlipTicketPass),
        MicroInteractionPreset(id: 8, title: "Undo Delete Toast with Countdown", subtitle: "Excluir, desfazer ou deixar expirar", sourceReference: "SwiftUI Task", category: .feedback, engine: .swiftUICanvas, kind: .renewedUndoDeleteToast),
        MicroInteractionPreset(id: 9, title: "Drag to Reorder List", subtitle: "Arraste pela alça, itens abrem espaço", sourceReference: "SwiftUI Gesture", category: .controls, engine: .swiftUICanvas, kind: .renewedDragReorderList),
        MicroInteractionPreset(id: 10, title: "Swipe Row Actions", subtitle: "Deslize para arquivar ou excluir", sourceReference: "SwiftUI Gesture", category: .controls, engine: .swiftUICanvas, kind: .renewedSwipeRowActions),
        MicroInteractionPreset(id: 11, title: "Star Rating Scrub", subtitle: "Arraste ou toque para avaliar", sourceReference: "SwiftUI Gesture", category: .commerce, engine: .swiftUICanvas, kind: .renewedStarRatingScrub),
        MicroInteractionPreset(id: 12, title: "Dual Thumb Price Range", subtitle: "Arraste os extremos, valores ao vivo", sourceReference: "SwiftUI Gesture", category: .commerce, engine: .swiftUICanvas, kind: .renewedPriceRangeSlider),

        MicroInteractionPreset(id: 13, title: "Route Trace Drawing Over Elevation", subtitle: "Telemetria GPS com traçado dinâmico, ritmo e ganho de altitude", sourceReference: "SwiftUI Shape trim", category: .commerce, engine: .swiftUICanvas, kind: .activityRouteElevationFlyover),
        MicroInteractionPreset(id: 14, title: "Checkout Step Progress", subtitle: "Etapas concluídas ganham marca, voltar é livre", sourceReference: "SwiftUI contentTransition", category: .commerce, engine: .swiftUICanvas, kind: .renewedCheckoutStepProgress),
        MicroInteractionPreset(id: 15, title: "Price Pill Expanding on the Map", subtitle: "Pin de preço que expande para o cartão fotográfico da estadia", sourceReference: "SwiftUI matchedGeometry", category: .commerce, engine: .swiftUICanvas, kind: .mapPricePillMorph),
        MicroInteractionPreset(id: 16, title: "One-Time Code Entry", subtitle: "As caixas se preenchem, o foco avança, o sucesso confirma", sourceReference: "SwiftUI FocusState", category: .controls, engine: .swiftUICanvas, kind: .renewedOTPCodeEntry),
        MicroInteractionPreset(id: 17, title: "Password Strength Meter", subtitle: "Critérios ao vivo enquanto digita", sourceReference: "SwiftUI State", category: .controls, engine: .swiftUICanvas, kind: .renewedPasswordStrengthMeter),
        MicroInteractionPreset(id: 18, title: "Draggable Toggle Switch", subtitle: "Arraste o botão ou toque, o ícone acompanha", sourceReference: "SwiftUI Gesture", category: .controls, engine: .swiftUICanvas, kind: .renewedDragToggleSwitch),

        MicroInteractionPreset(id: 19, title: "Multi-Select Filter Chips", subtitle: "Selecione vários, contador e limpar ao vivo", sourceReference: "SwiftUI State", category: .controls, engine: .swiftUICanvas, kind: .renewedFilterChipSelection),
        MicroInteractionPreset(id: 20, title: "Coupon Apply Feedback", subtitle: "O válido desconta; o inválido explica o motivo", sourceReference: "SwiftUI State", category: .commerce, engine: .swiftUICanvas, kind: .renewedCouponApplyFeedback),
        MicroInteractionPreset(id: 21, title: "Onboarding Page Swipe", subtitle: "Arraste as páginas, os pontos acompanham", sourceReference: "SwiftUI Gesture", category: .navigation, engine: .swiftUICanvas, kind: .renewedOnboardingPageSwipe),

        MicroInteractionPreset(id: 22, title: "Frosted Glass Detent Sheet", subtitle: "Gaveta translúcida multicamada com elevação dinâmica", sourceReference: "SwiftUI sheet detents / layered translucency", category: .liquidGlass, engine: .swiftUICanvas, kind: .glassBottomSheetDrawer),
        MicroInteractionPreset(id: 23, title: "Dynamic Island Live Activity", subtitle: "Expansão fluida da ilha com cronômetro e onda", sourceReference: "SwiftUI capsule expansion / live timer", category: .navigation, engine: .swiftUICanvas, kind: .dynamicIslandLiveActivity),
        MicroInteractionPreset(id: 24, title: "Long Press Context Menu", subtitle: "Segure o cartão, as ações surgem dele", sourceReference: "SwiftUI Gesture", category: .navigation, engine: .swiftUICanvas, kind: .renewedLongPressContextMenu),
        MicroInteractionPreset(id: 25, title: "Driver Pill Expanding as Arrival Nears", subtitle: "Cápsula expansível com placa, ETA e progresso", sourceReference: "SwiftUI contentTransition", category: .navigation, engine: .swiftUICanvas, kind: .driverEtaMorph),
        MicroInteractionPreset(id: 26, title: "Equalizer Bars Bouncing With the Music", subtitle: "Barra de reprodução com espectro e vinil giratório", sourceReference: "SwiftUI Animation", category: .commerce, engine: .swiftUICanvas, kind: .nowPlayingWave),
        MicroInteractionPreset(id: 27, title: "Biometric Payment Morph", subtitle: "Biometria vira selo de pagamento aprovado", sourceReference: "Biometric Payment", category: .commerce, engine: .swiftUICanvas, kind: .biometricPaymentMorph),
        MicroInteractionPreset(id: 28, title: "Weekly Habit Check-In", subtitle: "Toque nos dias, o anel da semana responde", sourceReference: "SwiftUI Shape trim", category: .feedback, engine: .swiftUICanvas, kind: .renewedHabitWeekCheckin),
        MicroInteractionPreset(id: 29, title: "Command Palette Search", subtitle: "Digite para filtrar, setas e Enter executam", sourceReference: "SwiftUI onKeyPress", category: .navigation, engine: .swiftUICanvas, kind: .renewedCommandPaletteSearch),
        MicroInteractionPreset(id: 30, title: "Collapsible Sidebar", subtitle: "Recolhe até virar ícones, e a seleção desliza", sourceReference: "SwiftUI matchedGeometry", category: .navigation, engine: .swiftUICanvas, kind: .renewedSidebarCollapseToggle),
        MicroInteractionPreset(id: 31, title: "Slide to Confirm Action", subtitle: "Botão deslizante contra erros com preenchimento", sourceReference: "SwiftUI Gesture / slide to confirm", category: .controls, engine: .swiftUICanvas, kind: .slideToUnlockConfirm),
        MicroInteractionPreset(id: 32, title: "Toolbar Overflow Actions", subtitle: "Menu de reticências abre em cascata", sourceReference: "SwiftUI Transition", category: .navigation, engine: .swiftUICanvas, kind: .renewedToolbarOverflowActions),
        MicroInteractionPreset(id: 33, title: "Skeleton Shimmer Placeholder", subtitle: "Carregamento editorial com feixe luminoso", sourceReference: "SwiftUI Mask Shimmer", category: .openSource, engine: .swiftUICanvas, kind: .skeletonShimmerLoader),
        MicroInteractionPreset(id: 34, title: "Load More Pagination", subtitle: "Novos itens entram em cascata, o fim fica claro", sourceReference: "SwiftUI Transition", category: .feedback, engine: .swiftUICanvas, kind: .renewedLoadMorePagination),
        MicroInteractionPreset(id: 35, title: "Precision Rotary Dial", subtitle: "Controle circular tátil com marcações de grau", sourceReference: "Audio Hardware / Rotary Control", category: .controls, engine: .swiftUICanvas, kind: .tactileNeumorphicDial),
        MicroInteractionPreset(id: 36, title: "Radial FAB Speed Dial", subtitle: "Botão flutuante que expande ações em leque", sourceReference: "SwiftUI radial menu", category: .navigation, engine: .swiftUICanvas, kind: .floatingActionRadialMenu),
        MicroInteractionPreset(id: 37, title: "Hold-to-Confirm Ring", subtitle: "Pressão contínua com anel de progresso", sourceReference: "SwiftUI Gesture / Haptics", category: .openSource, engine: .swiftUICanvas, kind: .holdToConfirmProgressRing),
        MicroInteractionPreset(id: 38, title: "Notification Stack Accordion", subtitle: "Pilha de alertas que expande em profundidade", sourceReference: "SwiftUI stacked alerts", category: .navigation, engine: .swiftUICanvas, kind: .notificationStackExpand),
        MicroInteractionPreset(id: 39, title: "Voice Note Waveform", subtitle: "Gravador de áudio com barras em tempo real", sourceReference: "SwiftUI Canvas Waveform", category: .commerce, engine: .swiftUICanvas, kind: .voiceWaveformRecorder),
        MicroInteractionPreset(id: 40, title: "Storage Quota Segments", subtitle: "Barra segmentada, toque para detalhar", sourceReference: "SwiftUI Layout", category: .feedback, engine: .swiftUICanvas, kind: .renewedStorageQuotaSegments),
        MicroInteractionPreset(id: 41, title: "PIN Pad Shake & Unlock", subtitle: "Validação de senha com vibração ou sucesso", sourceReference: "SwiftUI passcode feedback", category: .feedback, engine: .swiftUICanvas, kind: .passcodeDotShakeSuccess),
        MicroInteractionPreset(id: 42, title: "Long Press Reaction Picker", subtitle: "Segure para escolher a reação", sourceReference: "SwiftUI Gesture", category: .feedback, engine: .swiftUICanvas, kind: .renewedLongPressReactionPicker),
        MicroInteractionPreset(id: 43, title: "Morphing Download Button", subtitle: "Botão que vira círculo de progresso e marca de concluído", sourceReference: "SwiftUI contentTransition", category: .commerce, engine: .swiftUICanvas, kind: .smartDownloadMorphButton),
        MicroInteractionPreset(id: 44, title: "Photo Gallery Pager", subtitle: "Arraste entre fotos, toque duplo amplia", sourceReference: "SwiftUI Gesture", category: .controls, engine: .swiftUICanvas, kind: .renewedPhotoGalleryPager),
        MicroInteractionPreset(id: 45, title: "Control Center Volume Pill", subtitle: "Deslizador vertical espesso que expande ao toque", sourceReference: "SwiftUI vertical slider HUD", category: .controls, engine: .swiftUICanvas, kind: .volumeHudVerticalSlider),
        MicroInteractionPreset(id: 46, title: "Appearance Picker Cards", subtitle: "Sistema, claro ou escuro com prévia real", sourceReference: "SwiftUI matchedGeometry", category: .controls, engine: .swiftUICanvas, kind: .renewedAppearancePickerCards),
        MicroInteractionPreset(id: 47, title: "Goal Progress Ring", subtitle: "Some progresso: o anel e o percentual respondem", sourceReference: "SwiftUI Shape trim", category: .feedback, engine: .swiftUICanvas, kind: .renewedGoalProgressRing),

        MicroInteractionPreset(id: 48, title: "Pressable Depth Button", subtitle: "Pressionar afunda, soltar confirma", sourceReference: "SwiftUI ButtonStyle", category: .feedback, engine: .swiftUICanvas, kind: .renewedPressableDepthButton),
        MicroInteractionPreset(id: 49, title: "Draggable Segmented Control", subtitle: "Arraste o polegar entre períodos", sourceReference: "SwiftUI Gesture", category: .controls, engine: .swiftUICanvas, kind: .renewedSegmentedDragControl),
        MicroInteractionPreset(id: 50, title: "Expandable Read More Text", subtitle: "Expande no lugar, sem sair da lista", sourceReference: "SwiftUI Animation", category: .navigation, engine: .swiftUICanvas, kind: .renewedExpandableReadMore),
        MicroInteractionPreset(id: 51, title: "Bookmark Save Confirmation", subtitle: "O marcador se preenche e confirma onde foi parar", sourceReference: "SwiftUI contentTransition", category: .feedback, engine: .swiftUICanvas, kind: .renewedBookmarkSaveToast),
        MicroInteractionPreset(id: 52, title: "Copy Code Feedback", subtitle: "Copia de verdade e confirma no botão", sourceReference: "SwiftUI contentTransition", category: .feedback, engine: .swiftUICanvas, kind: .renewedCopyCodeFeedback),
        MicroInteractionPreset(id: 53, title: "Week Day Strip Picker", subtitle: "Círculo de seleção viaja entre os dias", sourceReference: "SwiftUI matchedGeometry", category: .navigation, engine: .swiftUICanvas, kind: .renewedWeekDayStripPicker),
        MicroInteractionPreset(id: 54, title: "Paywall Blur Reveal", subtitle: "Conteúdo borrado, planos claros, o desbloqueio é animado", sourceReference: "SwiftUI Animation", category: .commerce, engine: .swiftUICanvas, kind: .renewedPaywallBlurReveal),
        MicroInteractionPreset(id: 55, title: "Hero Matched Geometry Card", subtitle: "Expansão espacial contínua de miniatura para tela cheia", sourceReference: "SwiftUI matchedGeometry", category: .navigation, engine: .swiftUICanvas, kind: .openSourceHeroZoomTransition),
        MicroInteractionPreset(id: 56, title: "Success Sequence", subtitle: "Botão vira marca de concluído em três tempos com PhaseAnimator", sourceReference: "SwiftUI PhaseAnimator", category: .feedback, engine: .swiftUICanvas, kind: .phaseSuccessSequence),
        MicroInteractionPreset(id: 57, title: "Focus Timer Ring", subtitle: "Iniciar, pausar e retomar com anel ao vivo", sourceReference: "SwiftUI Task", category: .feedback, engine: .swiftUICanvas, kind: .renewedFocusTimerRing),
        MicroInteractionPreset(id: 58, title: "Error Shake", subtitle: "Tremida de erro com retorno elástico por fases", sourceReference: "SwiftUI PhaseAnimator", category: .controls, engine: .swiftUICanvas, kind: .phaseErrorShake),
        MicroInteractionPreset(id: 59, title: "Achievement Banner", subtitle: "Cai do topo, expande ao toque, some sozinho", sourceReference: "SwiftUI Transition", category: .feedback, engine: .swiftUICanvas, kind: .renewedAchievementBannerDrop),
        MicroInteractionPreset(id: 60, title: "Rubber Band Drag Card", subtitle: "Resistência cresce, soltar volta com mola", sourceReference: "SwiftUI Gesture", category: .controls, engine: .swiftUICanvas, kind: .renewedRubberBandDragCard),
        MicroInteractionPreset(id: 61, title: "Card Deal Entrance", subtitle: "Cartão entra girando e assenta com overshoot", sourceReference: "SwiftUI KeyframeAnimator", category: .navigation, engine: .swiftUICanvas, kind: .keyframeCardDeal),
        MicroInteractionPreset(id: 62, title: "Confetti Burst", subtitle: "Explosão de confetes com gravidade e esvoaço ao toque", sourceReference: "SwiftUI Canvas Particles", category: .feedback, engine: .swiftUICanvas, kind: .canvasConfettiBurst),
        MicroInteractionPreset(id: 63, title: "Noise Dissolve", subtitle: "Transição que dissolve em ruído com borda luminosa", sourceReference: "SwiftUI Metal Shader", category: .navigation, engine: .metalShader, kind: .shaderNoiseDissolve),
        MicroInteractionPreset(id: 64, title: "Bell Bounce", subtitle: "Sino salta a cada notificação nova", sourceReference: "SF Symbols Effect", category: .symbols, engine: .swiftUICanvas, kind: .symbolBellBounce),
        MicroInteractionPreset(id: 65, title: "Chat Typing Indicator", subtitle: "Pontos enquanto digita, mensagem ao chegar", sourceReference: "SwiftUI Task", category: .feedback, engine: .swiftUICanvas, kind: .renewedChatTypingIndicator),
        MicroInteractionPreset(id: 66, title: "Wi-Fi Variable Color", subtitle: "Camadas acendem em sequência como sinal buscando rede", sourceReference: "SF Symbols Effect", category: .symbols, engine: .swiftUICanvas, kind: .symbolWifiVariableColor),
        MicroInteractionPreset(id: 67, title: "Play Pause Replace", subtitle: "Troca de símbolo com transformação animada", sourceReference: "SF Symbols Effect", category: .symbols, engine: .swiftUICanvas, kind: .symbolPlayPauseReplace),
        MicroInteractionPreset(id: 68, title: "Double Tap to Like Photo", subtitle: "Coração nasce onde o dedo tocou", sourceReference: "SwiftUI Gesture", category: .feedback, engine: .swiftUICanvas, kind: .renewedDoubleTapLikePhoto),
        MicroInteractionPreset(id: 69, title: "Variable Value Gauge", subtitle: "Preenchimento do símbolo dirigido por valor contínuo", sourceReference: "SF Symbols Variable Value", category: .symbols, engine: .swiftUICanvas, kind: .symbolVariableValueGauge),
        MicroInteractionPreset(id: 70, title: "Permission Primer Card", subtitle: "Explica antes de pedir, respeita o não", sourceReference: "SwiftUI State", category: .feedback, engine: .swiftUICanvas, kind: .renewedPermissionPrimerCard),
        MicroInteractionPreset(id: 71, title: "Button Leaning Toward the Pointer", subtitle: "Botão segue o ponteiro com parallax e volta com mola", sourceReference: "SwiftUI spring physics", category: .controls, engine: .swiftUICanvas, kind: .physicsMagneticLean),
        MicroInteractionPreset(id: 72, title: "Bottom Bar Stretching Between Tabs", subtitle: "Pílula ativa estica com bordas em molas diferentes", sourceReference: "SwiftUI spring physics", category: .navigation, engine: .swiftUICanvas, kind: .physicsStretchingBottomBar),
        MicroInteractionPreset(id: 73, title: "Tooltip Gliding Between Triggers", subtitle: "Uma superfície só desliza e troca o texto em fusão cruzada", sourceReference: "SwiftUI spring physics", category: .navigation, engine: .swiftUICanvas, kind: .physicsGlidingTooltip),
        MicroInteractionPreset(id: 74, title: "Slider Squashing With Velocity", subtitle: "Botão achata conforme a velocidade do arrasto", sourceReference: "SwiftUI Gesture", category: .controls, engine: .swiftUICanvas, kind: .physicsSquashingSlider),
        MicroInteractionPreset(id: 75, title: "Pull Cord Toggling the Theme", subtitle: "Puxe a cordinha, solte e o tema vira com balanço", sourceReference: "SwiftUI Gesture", category: .feedback, engine: .swiftUICanvas, kind: .physicsPullCordTheme),
        MicroInteractionPreset(id: 76, title: "Mention List Rising From the Caret", subtitle: "Sugestões sobem em cascata a partir do campo", sourceReference: "SwiftUI Transition", category: .controls, engine: .swiftUICanvas, kind: .physicsMentionRise),
        MicroInteractionPreset(id: 77, title: "Character Ring Filling to the Limit", subtitle: "O anel enche, muda de cor e treme ao estourar", sourceReference: "SwiftUI Shape trim", category: .controls, engine: .swiftUICanvas, kind: .physicsCharacterRing),
        MicroInteractionPreset(id: 78, title: "Price Rolling Between Plans", subtitle: "Preço rola como odômetro ao trocar o período", sourceReference: "SwiftUI numericText", category: .commerce, engine: .swiftUICanvas, kind: .physicsRollingPrice),
        MicroInteractionPreset(id: 79, title: "List Stretching Down to Refresh", subtitle: "Puxe, o anel enche e itens novos entram em cascata", sourceReference: "SwiftUI Gesture", category: .feedback, engine: .swiftUICanvas, kind: .physicsStretchingRefreshList),
        MicroInteractionPreset(id: 80, title: "Crop Frame Corners Resizing the Photo", subtitle: "Arraste os cantos, grade de terços e proporção ao toque", sourceReference: "SwiftUI Gesture", category: .controls, engine: .swiftUICanvas, kind: .physicsCropFrameCorners),
        MicroInteractionPreset(id: 81, title: "Value Gliding to a Moving Target Without a Kink", subtitle: "Alvo muda no meio do caminho e o valor herda a velocidade, sem tranco", sourceReference: "SwiftUI spring physics", category: .controls, engine: .swiftUICanvas, kind: .physicsGlidingValue),
        MicroInteractionPreset(id: 82, title: "Menu Icon Morphing by Segments", subtitle: "Arraste para transformar o ícone, solte e ele assenta no estado mais perto", sourceReference: "SwiftUI Gesture + segment interpolation", category: .controls, engine: .swiftUICanvas, kind: .recipeSegmentIconScrub),
        MicroInteractionPreset(id: 83, title: "Comet Trail Orbiting the Card Border", subtitle: "Janela de traço deslizante com cabeça brilhante e cauda que apaga", sourceReference: "SwiftUI Shape trim window", category: .feedback, engine: .swiftUICanvas, kind: .recipeCometTrail),
        MicroInteractionPreset(id: 84, title: "Thinking Pill With Expandable Steps", subtitle: "Status que brilha, etapas ao vivo e conclusão com tempo", sourceReference: "SwiftUI TimelineView + mask shimmer", category: .feedback, engine: .swiftUICanvas, kind: .recipeThinkingPill),
        MicroInteractionPreset(id: 85, title: "Chapter Seek Bar With Magnetic Snap", subtitle: "Arraste para buscar: os capítulos atraem o dedo e mostram prévia", sourceReference: "SwiftUI Gesture + chapter snap", category: .commerce, engine: .swiftUICanvas, kind: .recipeChapterSeekBar),
    ]
}

