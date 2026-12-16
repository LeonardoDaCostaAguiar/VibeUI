import SwiftUI

struct AuroraFlowView: View {
    var palette: MetalShaderPalette = .midnightMint
    var policy: PerformancePolicy = .current

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.previewIsPlaying) private var previewIsPlaying
    @State private var startDate = Date.now

    var body: some View {
        TimelineView(.animation(minimumInterval: policy.frameInterval, paused: reduceMotion || !previewIsPlaying)) { context in
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.white)
                .colorEffect(
                    VibeShaderLibrary.shared.auroraFlow(
                        .boundingRect,
                        .float(VibeShaderLibrary.time(at: context.date, since: startDate)),
                        .color(palette.background),
                        .color(palette.secondary),
                        .color(palette.primary)
                    ),
                    isEnabled: !reduceMotion
                )
        }
        .accessibilityLabel(L10n.string("demo.a11y.aurora", language: AppLanguage.detectFromSystem()))
    }
}
