import SwiftUI

struct TransitionDemoScreenA: View {
    let preset: TransitionPreset
    let primary: Color
    let secondary: Color
    let isDark: Bool
    let language: AppLanguage

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text(L10n.stageString("transitions.screen_a", language: language))
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(primary.opacity(0.22), in: Capsule())
                Spacer()
                Text(String(format: "#%02d", preset.id))
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(width: 164, height: 164)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(.white.opacity(0.32), lineWidth: 1.2)
                    )
                    .shadow(color: primary.opacity(0.26), radius: 16, y: 8)

                Image(systemName: "square.stack.3d.up.fill")
                    .font(.system(size: 54, weight: .light))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(primary, secondary)
            }

            VStack(spacing: 4) {
                Text(preset.localizedTitle(language: language))
                    .font(.headline.bold())
                    .multilineTextAlignment(.center)
                Text(preset.reference)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3)
                    .background(primary.opacity(0.18), in: Capsule())
            }

            Spacer()

            Label(L10n.stageString("transitions.tap_to_b", language: language), systemImage: "hand.tap.fill")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.bottom, 10)
        }
        .padding(.horizontal, 16)
        .padding(.top, 38)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(isDark ? .white : .primary)
    }
}

struct TransitionDemoScreenB: View {
    let preset: TransitionPreset
    let primary: Color
    let accent: Color
    let isDark: Bool
    let language: AppLanguage

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text(L10n.stageString("transitions.screen_b", language: language))
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(accent.opacity(0.24), in: Capsule())
                Spacer()
                Text(preset.motion.localizedBadge(language: language))
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Circle()
                        .fill(accent.gradient)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "sparkles")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.white)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(preset.motion.localizedName(language: language))
                            .font(.subheadline.bold())
                        Text(preset.category.localizedTitle(language: language))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }

                Text(preset.localizedSubtitle(language: language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Capsule().fill(primary).frame(height: 5)
                    Capsule().fill(accent).frame(width: 42, height: 5)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.white.opacity(0.28), lineWidth: 1)
            )
            .shadow(color: accent.opacity(0.22), radius: 14, y: 6)

            Spacer()

            Label(L10n.stageString("transitions.tap_to_a", language: language), systemImage: "arrow.uturn.backward")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.bottom, 10)
        }
        .padding(.horizontal, 16)
        .padding(.top, 38)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(isDark ? .white : .primary)
    }
}

struct BlurRevealModifier: ViewModifier {
    var blur: CGFloat
    var opacity: Double

    var animatableData: AnimatablePair<CGFloat, Double> {
        get { AnimatablePair(blur, opacity) }
        set {
            blur = newValue.first
            opacity = newValue.second
        }
    }

    func body(content: Content) -> some View {
        content
            .blur(radius: blur)
            .opacity(opacity)
    }
}

struct IrisCircleModifier: ViewModifier {
    var progress: CGFloat

    func body(content: Content) -> some View {
        content
            .clipShape(
                Circle()
                    .scale(max(0.001, progress * 1.48))
            )
            .opacity(progress > 0.02 ? 1 : 0)
    }
}

struct CurtainClipModifier: ViewModifier {
    var progress: CGFloat

    func body(content: Content) -> some View {
        content
            .mask(
                Rectangle()
                    .scaleEffect(x: 1, y: max(0.001, progress), anchor: .bottom)
            )
            .opacity(Double(progress))
    }
}
