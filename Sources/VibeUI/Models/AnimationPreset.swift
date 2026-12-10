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

    enum SectionGroup: String, CaseIterable {
        case studio
        case origins
        case stages

        func localizedTitle(language: AppLanguage) -> String {
            switch self {
            case .studio:
                return L10n.string("workspace.section.studio", language: language)
            case .origins:
                return L10n.string("workspace.section.origins", language: language)
            case .stages:
                return L10n.string("workspace.section.stages", language: language)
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
        case .mapKit, .appIcons:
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
            return L10n.stageString("transitions.catalog_subtitle", language: language)
        case .imageExtraction:
            return L10n.string("mode.image_extraction.subtitle", language: language)
        case .fonts:
            return L10n.string("mode.fonts.subtitle", language: language)
        case .mapKit:
            return L10n.string("mode.map_kit.subtitle", language: language)
        case .appIcons:
            return L10n.string("mode.app_icons.subtitle", language: language)
        }
    }

    var title: String {
        localizedTitle(language: .ptBR)
    }

    var subtitle: String {
        localizedSubtitle(language: .ptBR)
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
        }
    }
}

