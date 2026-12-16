import SwiftUI
import CoreText
#if os(macOS)
import AppKit
#endif

enum CodeFont {
    static let postScriptName = "JetBrainsMono-Regular"

    static func make(size: CGFloat) -> Font {
        #if os(macOS)
        Font(makeNSFont(size: size))
        #else
        .system(size: size, design: .monospaced)
        #endif
    }

    #if os(macOS)
    static func makeNSFont(size: CGFloat) -> NSFont {
        if let url = AppResourceBundle.bundle.url(forResource: postScriptName, withExtension: "ttf"),
           let provider = CGDataProvider(url: url as CFURL),
           let font = CGFont(provider) {
            return CTFontCreateWithGraphicsFont(font, size, nil, nil) as NSFont
        }
        if let bundled = NSFont(name: postScriptName, size: size) {
            return bundled
        }
        return NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
    }
    #endif
}
