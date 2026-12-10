import Foundation

enum SavedContentType: String, CaseIterable, Codable {
    case palette
    case animation
    case transition
    case interaction
    case map

    func localizedName(_ language: AppLanguage) -> String {
        L10n.string("save.content.\(rawValue)", language: language)
    }

    static func suggested(for mode: StudioMode) -> SavedContentType {
        switch mode {
        case .fullScreenAnimations: return .animation
        case .microInteractions: return .interaction
        case .transitions: return .transition
        case .mapKit: return .map
        default: return .palette
        }
    }
}

struct SavedWorkspace: Codable {
    static let formatName = "VibeUI.Workspace"
    static let currentVersion = 1

    let format: String
    let version: Int
    let palette: PaletteProject
    let forceDarkAppearance: Bool
    let iphoneDarkWallpaper: Bool
    let content: Content

    enum Content: Codable {
        case animation(presetID: Int, duration: Double, speed: Double)
        case transition(presetID: Int, duration: Double, reduceMotion: Bool)
        case interaction(presetID: Int)
        case map(configuration: StudioMapConfiguration)
    }

    init(palette: PaletteProject, forceDarkAppearance: Bool, iphoneDarkWallpaper: Bool, content: Content) {
        format = Self.formatName
        version = Self.currentVersion
        self.palette = palette
        self.forceDarkAppearance = forceDarkAppearance
        self.iphoneDarkWallpaper = iphoneDarkWallpaper
        self.content = content
    }
}

enum SavedWorkspaceError: LocalizedError {
    case invalidContent
    case unsupportedVersion

    var errorDescription: String? {
        switch self {
        case .invalidContent: return L10n.string("save.invalid_content", language: .detectFromSystem())
        case .unsupportedVersion: return L10n.string("save.unsupported_version", language: .detectFromSystem())
        }
    }
}
