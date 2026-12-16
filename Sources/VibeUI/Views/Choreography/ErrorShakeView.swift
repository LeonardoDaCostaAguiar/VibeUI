import SwiftUI

struct ErrorShakeView: View {
    var palette: ChoreographyPalette = .midnightMint

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var trigger = 0
    @State private var code = ""

    private enum Phase: CaseIterable {
        case center
        case left
        case right
        case leftSmall
        case rightSmall
        case settled

        var offsetX: Double {
            switch self {
            case .center: return 0
            case .left: return -14
            case .right: return 14
            case .leftSmall: return -7
            case .rightSmall: return 7
            case .settled: return 0
            }
        }

        var animation: Animation {
            switch self {
            case .settled: return .spring(response: 0.32, dampingFraction: 0.62)
            default: return .easeInOut(duration: 0.07)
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
        VStack(spacing: 14) {
            TextField(L10n.string("demo.error.code", language: AppLanguage.detectFromSystem()), text: $code)
                .textFieldStyle(.roundedBorder)
                .frame(width: 190)
                .phaseAnimator(Phase.allCases, trigger: trigger) { [reduceMotion] content, phase in
                    content
                        .offset(x: reduceMotion ? 0 : phase.offsetX)
                } animation: { [reduceMotion] phase in
                    reduceMotion ? .linear(duration: 0.01) : phase.animation
                }
            Button(L10n.string("demo.error.validate", language: AppLanguage.detectFromSystem())) {
                trigger += 1
            }
            .buttonStyle(.borderedProminent)
            .tint(palette.primary)
        }
    }
}
