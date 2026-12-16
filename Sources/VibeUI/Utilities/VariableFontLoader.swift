import SwiftUI
import CoreText
#if os(macOS)
import AppKit
#endif

struct LoadedCustomFont: Equatable {
    let displayName: String
    let postScriptName: String
    let descriptor: CTFontDescriptor

    static func == (lhs: LoadedCustomFont, rhs: LoadedCustomFont) -> Bool {
        lhs.postScriptName == rhs.postScriptName && lhs.displayName == rhs.displayName
    }
}

enum VariableFontLoadError: Error, LocalizedError {
    case unsupportedFormat(String)
    case registrationFailed(String)
    case noFontDescriptor

    var errorDescription: String? {
        switch self {
        case .unsupportedFormat:
            return L10n.string("font.error.unsupported_format", language: AppLanguage.detectFromSystem())
        case .registrationFailed(let detail):
            return L10n.format("font.error.registration_failed", language: AppLanguage.detectFromSystem(), detail)
        case .noFontDescriptor:
            return L10n.string("font.error.no_descriptor", language: AppLanguage.detectFromSystem())
        }
    }
}

enum VariableFontLoader {
    static let supportedExtensions: Set<String> = [
        "ttf", "otf", "ttc", "otc", "dfont"
    ]

    static func isSupportedFontURL(_ url: URL) -> Bool {
        supportedExtensions.contains(url.pathExtension.lowercased())
    }

    static func loadFontResult(from url: URL) -> Result<LoadedCustomFont, VariableFontLoadError> {
        guard isSupportedFontURL(url) else {
            return .failure(.unsupportedFormat(url.pathExtension.lowercased()))
        }

        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed {
                url.stopAccessingSecurityScopedResource()
            }
        }

        var error: Unmanaged<CFError>?
        let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)

        if !registered {
            if let cfError = error?.takeRetainedValue() {
                let code = CFErrorGetCode(cfError)
                let domain = CFErrorGetDomain(cfError) as String
                let isAlreadyRegistered = domain == (kCTFontManagerErrorDomain as String)
                    && code == CTFontManagerError.alreadyRegistered.rawValue
                if !isAlreadyRegistered {
                    return .failure(.registrationFailed(CFErrorCopyDescription(cfError) as String))
                }
            } else {
                return .failure(.registrationFailed(L10n.string("font.error.unknown", language: AppLanguage.detectFromSystem())))
            }
        }

        guard let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
              let firstDescriptor = descriptors.first else {
            return .failure(.noFontDescriptor)
        }

        let probeFont = CTFontCreateWithFontDescriptor(firstDescriptor, 18, nil)
        let familyName = (CTFontCopyFamilyName(probeFont) as String?) ?? ""
        let postScriptName = (CTFontCopyPostScriptName(probeFont) as String?) ?? ""
        let displayName = !familyName.isEmpty ? familyName : (!postScriptName.isEmpty ? postScriptName : url.deletingPathExtension().lastPathComponent)
        let resolvedPS = !postScriptName.isEmpty ? postScriptName : displayName

        return .success(LoadedCustomFont(
            displayName: displayName,
            postScriptName: resolvedPS,
            descriptor: firstDescriptor
        ))
    }

    static func loadFont(from url: URL) -> LoadedCustomFont? {
        try? loadFontResult(from: url).get()
    }

    static func unregisterFont(_ font: LoadedCustomFont) {
        CTFontManagerUnregisterFontDescriptors([font.descriptor] as CFArray, .process) { _, _ in true }
    }

    #if os(macOS)
    static func makeNSFont(loadedFont: LoadedCustomFont?, size: CGFloat, fallbackWeight: NSFont.Weight = .medium) -> NSFont {
        guard let loadedFont else {
            return NSFont.systemFont(ofSize: size, weight: fallbackWeight)
        }
        let ctFont = CTFontCreateWithFontDescriptor(loadedFont.descriptor, size, nil)
        return ctFont as NSFont
    }
    #endif

    static func makeFont(loadedFont: LoadedCustomFont?, size: CGFloat, fallbackWeight: Font.Weight = .medium) -> Font {
        #if os(macOS)
        let nsWeight: NSFont.Weight = {
            switch fallbackWeight {
            case .regular: return .regular
            case .medium: return .medium
            case .bold: return .bold
            case .semibold: return .semibold
            case .light: return .light
            case .thin: return .thin
            case .ultraLight: return .ultraLight
            case .heavy: return .heavy
            case .black: return .black
            default: return .medium
            }
        }()
        return Font(makeNSFont(loadedFont: loadedFont, size: size, fallbackWeight: nsWeight))
        #else
        guard let loadedFont else {
            return .system(size: size, weight: fallbackWeight)
        }
        return .custom(loadedFont.postScriptName, size: size)
        #endif
    }
}
