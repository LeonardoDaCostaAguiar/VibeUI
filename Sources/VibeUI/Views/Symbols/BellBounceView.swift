import SwiftUI

struct BellBounceView: View {
    var palette: SymbolPalette = .midnightMint

    @State private var notificationCount = 0

    var body: some View {
        previewContent
            .previewAutoDemo {
        notificationCount += 1
            }
    }

    private var previewContent: some View {
        Button {
            notificationCount += 1
        } label: {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 64, weight: .semibold))
                    .foregroundStyle(palette.accent)
                    .symbolEffect(.bounce, value: notificationCount)
                if notificationCount > 0 {
                    Text("\(notificationCount)")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(.red, in: Capsule())
                        .offset(x: 14, y: -8)
                }
            }
            .frame(width: 120, height: 110)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.string("demo.a11y.bell", language: AppLanguage.detectFromSystem()))
    }
}
