import Foundation
import SwiftUI

enum VibeShaderLibrary {
    static let shared: ShaderLibrary = {
        if let url = AppResourceBundle.bundle.url(forResource: "default", withExtension: "metallib") {
            return ShaderLibrary(url: url)
        }
        #if DEBUG
        print("VibeUI: default.metallib ausente no resource bundle; usando ShaderLibrary.default, shaders stitchable podem nao renderizar.")
        assertionFailure("default.metallib ausente no resource bundle do VibeUI")
        #endif
        return ShaderLibrary.default
    }()

    static func time(at date: Date, since start: Date) -> Float {
        Float(date.timeIntervalSince(start).truncatingRemainder(dividingBy: 3600))
    }
}
