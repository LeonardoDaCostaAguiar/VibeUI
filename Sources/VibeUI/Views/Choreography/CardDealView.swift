import SwiftUI

struct CardDealView: View {
    var palette: ChoreographyPalette = .midnightMint

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var trigger = 0

    private struct Values {
        var offsetX: Double = 0
        var offsetY: Double = 0
        var rotationDegrees: Double = 0
        var scale: Double = 1
        var opacity: Double = 1
    }

    var body: some View {
        previewContent
            .previewAutoDemo {
        trigger += 1
            }
    }

    private var previewContent: some View {
        Button {
            trigger += 1
        } label: {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(palette.background)
                .frame(width: 150, height: 96)
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(palette.primary, lineWidth: 2)
                }
                .overlay {
                    VStack(alignment: .leading, spacing: 8) {
                        Capsule()
                            .fill(palette.primary)
                            .frame(width: 72, height: 10)
                        Capsule()
                            .fill(palette.accent)
                            .frame(width: 46, height: 10)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(16)
                }
                .keyframeAnimator(initialValue: Values(), trigger: trigger) { [reduceMotion] content, value in
                    content
                        .offset(
                            x: reduceMotion ? 0 : value.offsetX,
                            y: reduceMotion ? 0 : value.offsetY
                        )
                        .rotationEffect(.degrees(reduceMotion ? 0 : value.rotationDegrees))
                        .scaleEffect(reduceMotion ? 1 : value.scale)
                        .opacity(value.opacity)
                } keyframes: { _ in
                    KeyframeTrack(\.offsetX) {
                        MoveKeyframe(-190)
                        CubicKeyframe(18, duration: 0.55)
                        CubicKeyframe(0, duration: 0.55)
                    }
                    KeyframeTrack(\.offsetY) {
                        MoveKeyframe(54)
                        CubicKeyframe(-10, duration: 0.55)
                        CubicKeyframe(0, duration: 0.55)
                    }
                    KeyframeTrack(\.rotationDegrees) {
                        MoveKeyframe(-16)
                        CubicKeyframe(4, duration: 0.55)
                        CubicKeyframe(0, duration: 0.55)
                    }
                    KeyframeTrack(\.scale) {
                        MoveKeyframe(0.82)
                        CubicKeyframe(1.04, duration: 0.55)
                        CubicKeyframe(1, duration: 0.55)
                    }
                    KeyframeTrack(\.opacity) {
                        MoveKeyframe(0)
                        LinearKeyframe(1, duration: 0.3)
                        LinearKeyframe(1, duration: 0.8)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.string("demo.a11y.card_deal", language: AppLanguage.detectFromSystem()))
    }
}
