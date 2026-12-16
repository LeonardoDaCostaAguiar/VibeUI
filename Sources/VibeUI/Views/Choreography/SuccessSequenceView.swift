import SwiftUI

struct SuccessSequenceView: View {
    var palette: ChoreographyPalette = .midnightMint

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var trigger = 0

    private enum Phase: CaseIterable {
        case idle
        case compress
        case expand
        case settled

        var scale: Double {
            switch self {
            case .idle: return 1
            case .compress: return 0.82
            case .expand: return 1.18
            case .settled: return 1
            }
        }

        var showsCheck: Bool {
            self == .expand || self == .settled
        }

        var animation: Animation {
            switch self {
            case .idle: return .easeIn(duration: 0.18)
            case .compress: return .bouncy(duration: 0.45, extraBounce: 0.18)
            case .expand: return .spring(response: 0.42, dampingFraction: 0.72)
            case .settled: return .easeOut(duration: 0.2)
            }
        }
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
            ZStack {
                Circle()
                    .fill(palette.primary)
                    .frame(width: 92, height: 92)
                Image(systemName: "checkmark")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundStyle(palette.background)
            }
            .phaseAnimator(Phase.allCases, trigger: trigger) { [reduceMotion] content, phase in
                content
                    .scaleEffect(reduceMotion ? 1 : phase.scale)
                    .opacity(phase.showsCheck || trigger == 0 ? 1 : 0.55)
            } animation: { [reduceMotion] phase in
                reduceMotion ? .linear(duration: 0.01) : phase.animation
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.string("demo.a11y.success", language: AppLanguage.detectFromSystem()))
    }
}
