import SwiftUI
import CoreText
#if os(macOS)
import AppKit
#endif

struct LoadedCustomFont: Equatable {
    let displayName: String
    let postScriptName: String
    let descriptor: CTFontDescriptor
    let sourceURL: URL
    let registeredByLoader: Bool

    static func == (lhs: LoadedCustomFont, rhs: LoadedCustomFont) -> Bool {
        lhs.postScriptName == rhs.postScriptName
            && lhs.displayName == rhs.displayName
            && lhs.sourceURL.standardizedFileURL == rhs.sourceURL.standardizedFileURL
    }
}

enum VariableFontLoader {
    private static let supportedExtensions: Set<String> = [
        "ttf", "otf", "ttc", "otc", "woff", "woff2", "dfont"
    ]

    static func isSupportedFontURL(_ url: URL) -> Bool {
        supportedExtensions.contains(url.pathExtension.lowercased())
    }

    static func loadFont(from url: URL) -> LoadedCustomFont? {
        guard isSupportedFontURL(url) else { return nil }

        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed {
                url.stopAccessingSecurityScopedResource()
            }
        }

        var error: Unmanaged<CFError>?
        let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
        var registeredByLoader = registered

        if !registered {
            if let cfError = error?.takeRetainedValue() {
                let code = CFErrorGetCode(cfError)
                let domain = CFErrorGetDomain(cfError) as String
                let isAlreadyRegistered = domain == (kCTFontManagerErrorDomain as String)
                    && code == CTFontManagerError.alreadyRegistered.rawValue
                if !isAlreadyRegistered {
                    return nil
                }
                registeredByLoader = false
            } else {
                return nil
            }
        }

        guard let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
              let firstDescriptor = descriptors.first else {
            if registeredByLoader {
                var unregisterError: Unmanaged<CFError>?
                _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, &unregisterError)
                _ = unregisterError?.takeRetainedValue()
            }
            return nil
        }

        let probeFont = CTFontCreateWithFontDescriptor(firstDescriptor, 18, nil)
        let familyName = CTFontCopyFamilyName(probeFont) as String
        let postScriptName = CTFontCopyPostScriptName(probeFont) as String
        let displayName = !familyName.isEmpty ? familyName : (!postScriptName.isEmpty ? postScriptName : url.deletingPathExtension().lastPathComponent)
        let resolvedPS = !postScriptName.isEmpty ? postScriptName : displayName

        return LoadedCustomFont(
            displayName: displayName,
            postScriptName: resolvedPS,
            descriptor: firstDescriptor,
            sourceURL: url,
            registeredByLoader: registeredByLoader
        )
    }

    static func unregisterFont(_ font: LoadedCustomFont) -> Bool {
        guard font.registeredByLoader else { return true }
        var error: Unmanaged<CFError>?
        return CTFontManagerUnregisterFontsForURL(font.sourceURL as CFURL, .process, &error)
    }

    #if os(macOS)
    static func makeNSFont(loadedFont: LoadedCustomFont?, size: CGFloat, fallbackWeight: NSFont.Weight = .medium) -> NSFont {
        guard let loadedFont else {
            return NSFont.systemFont(ofSize: size, weight: fallbackWeight)
        }
        if let registeredFont = NSFont(name: loadedFont.postScriptName, size: size) {
            return registeredFont
        }
        let ctFont = CTFontCreateWithFontDescriptor(loadedFont.descriptor, size, nil)
        return ctFont as NSFont
    }
    #endif

    static func makeFont(loadedFont: LoadedCustomFont?, size: CGFloat, fallbackWeight: Font.Weight = .medium) -> Font {
        #if os(macOS)
        let nsWeight: NSFont.Weight = {
            switch fallbackWeight {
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

