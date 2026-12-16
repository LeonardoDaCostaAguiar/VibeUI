import SwiftUI

struct PlayPauseReplaceView: View {
    var palette: SymbolPalette = .midnightMint

    @State private var isPlaying = false

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(.smooth(duration: 0.35)) { isPlaying = true }
            }
    }

    private var previewContent: some View {
        Button {
            withAnimation(.smooth(duration: 0.35)) {
                isPlaying.toggle()
            }
        } label: {
            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: 62, weight: .semibold))
                .foregroundStyle(palette.primary)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 120, height: 110)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isPlaying ? "Pausar" : "Reproduzir")
    }
}
