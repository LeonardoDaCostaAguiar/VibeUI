import SwiftUI

struct MetalShaderPalette {
    var background: Color
    var primary: Color
    var secondary: Color
    var accent: Color

    init(background: Color, primary: Color, secondary: Color, accent: Color) {
        self.background = background
        self.primary = primary
        self.secondary = secondary
        self.accent = accent
    }

    init(colors: [Color], background: Color) {
        self.background = background
        self.primary = colors.first ?? Color(red: 0.212, green: 0.839, blue: 0.639)
        self.secondary = colors.dropFirst().first ?? Color(red: 0.145, green: 0.388, blue: 0.921)
        self.accent = colors.dropFirst(2).first ?? Color(red: 0.949, green: 0.702, blue: 0.239)
    }

    static let midnightMint = MetalShaderPalette(
        background: Color(red: 0.063, green: 0.106, blue: 0.176),
        primary: Color(red: 0.212, green: 0.839, blue: 0.639),
        secondary: Color(red: 0.145, green: 0.388, blue: 0.921),
        accent: Color(red: 0.949, green: 0.702, blue: 0.239)
    )
}
