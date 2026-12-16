import SwiftUI

struct WifiVariableColorView: View {
    var palette: SymbolPalette = .midnightMint

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isSearching = true

    var body: some View {
        Button {
            isSearching.toggle()
        } label: {
            Image(systemName: "wifi")
                .font(.system(size: 64, weight: .semibold))
                .foregroundStyle(palette.primary)
                .symbolEffect(.variableColor.iterative.reversing, options: .repeating, isActive: isSearching && !reduceMotion)
                .frame(width: 120, height: 110)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isSearching ? "Parar busca de rede" : "Buscar rede")
    }
}
