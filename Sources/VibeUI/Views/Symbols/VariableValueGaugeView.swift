import SwiftUI

struct VariableValueGaugeView: View {
    var palette: SymbolPalette = .midnightMint

    @State private var level: Double = 0.65

    var body: some View {
        previewContent
            .previewAutoDemo {
        level = 0.15
                try? await Task.sleep(for: .milliseconds(500))
                if Task.isCancelled { return }
                withAnimation(.easeInOut(duration: 1.1)) { level = 0.92 }
            }
    }

    private var previewContent: some View {
        VStack(spacing: 14) {
            Image(systemName: "speaker.wave.3.fill", variableValue: level)
                .font(.system(size: 56, weight: .semibold))
                .foregroundStyle(palette.primary)
                .frame(height: 70)
            Slider(value: $level, in: 0...1)
                .frame(width: 150)
        }
        .accessibilityLabel(L10n.string("demo.a11y.gauge", language: AppLanguage.detectFromSystem()))
    }
}
