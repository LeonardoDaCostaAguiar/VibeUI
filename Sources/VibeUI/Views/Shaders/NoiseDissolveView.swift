import SwiftUI

struct NoiseDissolveView: View {
    var palette: MetalShaderPalette = .midnightMint
    var policy: PerformancePolicy = .current

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate = Date.now
    @State private var isDissolved = false
    @State private var isAnimating = false

    private let duration: Double = 0.9

    var body: some View {
        previewContent
            .previewAutoDemo {
        startDate = .now
                isDissolved = true
                isAnimating = !reduceMotion
            }
    }

    private var previewContent: some View {
        Button {
            startDate = .now
            isDissolved.toggle()
            isAnimating = !reduceMotion
        } label: {
            TimelineView(.animation(minimumInterval: policy.frameInterval, paused: !isAnimating)) { context in
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(palette.secondary)
                    .overlay {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 54, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .layerEffect(
                        VibeShaderLibrary.shared.noiseDissolve(
                            .float(progress(at: context.date)),
                            .float(7),
                            .color(palette.primary)
                        ),
                        maxSampleOffset: .zero,
                        isEnabled: !reduceMotion
                    )
                    .opacity(reduceMotion && isDissolved ? 0 : 1)
            }
        }
        .buttonStyle(.plain)
        .task(id: startDate) {
            guard isAnimating else { return }
            try? await Task.sleep(for: .seconds(duration + 0.1))
            isAnimating = false
        }
        .accessibilityLabel(L10n.string("demo.a11y.noise_dissolve", language: AppLanguage.detectFromSystem()))
    }

    private func progress(at date: Date) -> Float {
        let elapsed = min(max(date.timeIntervalSince(startDate) / duration, 0), 1)
        return Float(isDissolved ? elapsed : 1 - elapsed)
    }
}
