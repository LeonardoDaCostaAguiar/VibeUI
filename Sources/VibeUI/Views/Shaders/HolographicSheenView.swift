import SwiftUI

struct HolographicSheenView: View {
    var palette: MetalShaderPalette = .midnightMint
    var policy: PerformancePolicy = .current

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.previewIsPlaying) private var previewIsPlaying
    @State private var startDate = Date.now

    var body: some View {
        TimelineView(.animation(minimumInterval: policy.frameInterval, paused: reduceMotion || !previewIsPlaying)) { context in
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(palette.background)
                .overlay {
                    Image(systemName: "sparkles")
                        .font(.system(size: 54, weight: .semibold))
                        .foregroundStyle(palette.primary)
                }
                .colorEffect(
                    VibeShaderLibrary.shared.holographicSheen(
                        .boundingRect,
                        .float(VibeShaderLibrary.time(at: context.date, since: startDate)),
                        .float(0.55)
                    ),
                    isEnabled: !reduceMotion
                )
        }
        .accessibilityLabel(L10n.string("demo.a11y.holographic", language: AppLanguage.detectFromSystem()))
    }
}
