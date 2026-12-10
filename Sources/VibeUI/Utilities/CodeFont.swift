import SwiftUI
import CoreText
import AppKit

enum CodeFont {
    static let postScriptName = "JetBrainsMono-Regular"

    static func make(size: CGFloat) -> Font {
        Font(makeNSFont(size: size))
    }

    static func makeNSFont(size: CGFloat) -> NSFont {
        guard let url = AppResourceBundle.bundle.url(forResource: postScriptName, withExtension: "ttf"),
              let provider = CGDataProvider(url: url as CFURL),
              let font = CGFont(provider) else {
            preconditionFailure("Missing bundled JetBrains Mono font")
        }
        return CTFontCreateWithGraphicsFont(font, size, nil, nil) as NSFont
    }
}
