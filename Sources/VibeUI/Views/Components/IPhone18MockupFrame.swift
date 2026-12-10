import SwiftUI

enum IPhonePreviewLayout {
    static let baseFrameSize = CGSize(width: 346, height: 702)
    static let preferredScale: CGFloat = 1.2
    static let standardScale: CGFloat = 0.72
    static let standardFrameSize = CGSize(
        width: baseFrameSize.width * standardScale,
        height: baseFrameSize.height * standardScale
    )

    static func fittingScale(in availableSize: CGSize) -> CGFloat {
        guard !availableSize.width.isNaN, !availableSize.height.isNaN else { return 0 }
        let widthScale = availableSize.width == .infinity
            ? preferredScale
            : max(0, availableSize.width / baseFrameSize.width)
        let heightScale = availableSize.height == .infinity
            ? preferredScale
            : max(0, availableSize.height / baseFrameSize.height)
        return min(
            preferredScale,
            widthScale,
            heightScale
        )
    }
}

struct AdaptiveIPhone18Preview<Content: View>: View {
    let isDarkScreen: Bool
    let showSystemOverlay: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack(alignment: .top) {
            Color.clear
            IPhone18MockupFrame(
                isDarkScreen: isDarkScreen,
                showSystemOverlay: showSystemOverlay,
                content: content
            )
            .frame(
                width: IPhonePreviewLayout.baseFrameSize.width,
                height: IPhonePreviewLayout.baseFrameSize.height,
                alignment: .top
            )
            .scaleEffect(IPhonePreviewLayout.standardScale, anchor: .top)
            .frame(
                width: IPhonePreviewLayout.standardFrameSize.width,
                height: IPhonePreviewLayout.standardFrameSize.height,
                alignment: .top
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(
                String(
                    format: "iPhone preview, %.0f by %.0f points",
                    IPhonePreviewLayout.standardFrameSize.width,
                    IPhonePreviewLayout.standardFrameSize.height
                )
            )
            .accessibilityIdentifier("iphone-preview.frame")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

struct IPhone18MockupFrame<Content: View>: View {
    let isDarkScreen: Bool
    let showSystemOverlay: Bool
    @ViewBuilder let content: () -> Content

    private let screenWidth: CGFloat = 312
    private let screenHeight: CGFloat = 676
    private let screenCornerRadius: CGFloat = 50
    private let bezelThickness: CGFloat = 11

    var body: some View {
        ZStack {
            hardwareSideButtons

            RoundedRectangle(cornerRadius: screenCornerRadius + bezelThickness, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.34, green: 0.36, blue: 0.40),
                            Color(red: 0.16, green: 0.17, blue: 0.20),
                            Color(red: 0.28, green: 0.30, blue: 0.34),
                            Color(red: 0.12, green: 0.13, blue: 0.16)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(
                    width: screenWidth + bezelThickness * 2 + 4,
                    height: screenHeight + bezelThickness * 2 + 4
                )
                .shadow(color: .black.opacity(0.45), radius: 28, x: 0, y: 18)

            RoundedRectangle(cornerRadius: screenCornerRadius + bezelThickness - 2, style: .continuous)
                .fill(Color.black)
                .frame(
                    width: screenWidth + bezelThickness * 2,
                    height: screenHeight + bezelThickness * 2
                )

            ZStack {
                (isDarkScreen ? Color(red: 0.04, green: 0.05, blue: 0.08) : Color(red: 0.96, green: 0.97, blue: 0.99))

                content()
                    .frame(width: screenWidth, height: screenHeight)

                VStack(spacing: 0) {
                    statusBarAndDynamicIsland
                    Spacer()
                    if showSystemOverlay {
                        homeIndicatorBar
                    }
                }
            }
            .frame(width: screenWidth, height: screenHeight)
            .clipShape(RoundedRectangle(cornerRadius: screenCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: screenCornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.28), .white.opacity(0.05), .white.opacity(0.18)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
        }
        .frame(
            width: screenWidth + bezelThickness * 2 + 12,
            height: screenHeight + bezelThickness * 2 + 4
        )
    }

    private var hardwareSideButtons: some View {
        HStack {
            VStack(spacing: 14) {
                Capsule()
                    .fill(Color(red: 0.28, green: 0.30, blue: 0.34))
                    .frame(width: 3, height: 24)
                Capsule()
                    .fill(Color(red: 0.28, green: 0.30, blue: 0.34))
                    .frame(width: 3, height: 46)
                Capsule()
                    .fill(Color(red: 0.28, green: 0.30, blue: 0.34))
                    .frame(width: 3, height: 46)
                Spacer()
            }
            .padding(.top, 118)

            Spacer()

            VStack {
                Capsule()
                    .fill(Color(red: 0.28, green: 0.30, blue: 0.34))
                    .frame(width: 3, height: 74)
                Spacer()
            }
            .padding(.top, 165)
        }
        .frame(
            width: screenWidth + bezelThickness * 2 + 10,
            height: screenHeight + bezelThickness * 2
        )
    }

    private var statusBarAndDynamicIsland: some View {
        HStack(spacing: 0) {
            Text("9:41")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isDarkScreen ? .white : .black)
                .frame(width: 64, alignment: .center)

            Spacer()

            Capsule()
                .fill(Color.black)
                .frame(width: 96, height: 27)
                .overlay(
                    HStack {
                        Spacer()
                        Circle()
                            .fill(Color(red: 0.08, green: 0.12, blue: 0.24))
                            .frame(width: 11, height: 11)
                            .overlay(
                                Circle()
                                    .fill(Color.blue.opacity(0.45))
                                    .frame(width: 4, height: 4)
                            )
                            .padding(.trailing, 8)
                    }
                )
                .overlay(
                    Capsule()
                        .stroke(.white.opacity(0.08), lineWidth: 0.6)
                )

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: "cellularbars")
                    .font(.system(size: 10, weight: .semibold))
                Image(systemName: "wifi")
                    .font(.system(size: 10, weight: .semibold))
                Image(systemName: "battery.100percent")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(isDarkScreen ? .white : .black)
            .frame(width: 64, alignment: .center)
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
    }

    private var homeIndicatorBar: some View {
        Capsule()
            .fill((isDarkScreen ? Color.white : Color.black).opacity(0.75))
            .frame(width: 116, height: 4.5)
            .padding(.bottom, 8)
    }
}
