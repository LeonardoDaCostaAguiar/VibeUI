import SwiftUI

struct ParticlePalette {
    var background: Color
    var colors: [Color]

    init(background: Color, colors: [Color]) {
        self.background = background
        self.colors = colors
    }

    init(colors: [Color], background: Color) {
        self.background = background
        self.colors = colors.isEmpty ? ParticlePalette.midnightMint.colors : colors
    }

    static let midnightMint = ParticlePalette(
        background: Color(red: 0.063, green: 0.106, blue: 0.176),
        colors: [
            Color(red: 0.212, green: 0.839, blue: 0.639),
            Color(red: 0.145, green: 0.388, blue: 0.921),
            Color(red: 0.949, green: 0.702, blue: 0.239),
            Color(red: 0.937, green: 0.949, blue: 0.973)
        ]
    )

    func color(at index: Int) -> Color {
        guard !colors.isEmpty else { return .white }
        return colors[((index % colors.count) + colors.count) % colors.count]
    }
}
