import SwiftUI

struct IPhone18MockupFrame<Content: View>: View {
    let isDarkScreen: Bool
    let showSystemOverlay: Bool
    var scale: CGFloat = 1
    @ViewBuilder let content: () -> Content

    private var screenWidth: CGFloat { 312 * scale }
    private var screenHeight: CGFloat { 676 * scale }
    private var screenCornerRadius: CGFloat { 50 * scale }
    private var bezelThickness: CGFloat { 11 * scale }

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
                    width: screenWidth + bezelThickness * 2 + 4 * scale,
                    height: screenHeight + bezelThickness * 2 + 4 * scale
                )
                .shadow(color: .black.opacity(0.45), radius: 28 * scale, x: 0, y: 18 * scale)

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
                        lineWidth: max(0.5, scale)
                    )
            )
        }
        .frame(
            width: screenWidth + bezelThickness * 2 + 12 * scale,
            height: screenHeight + bezelThickness * 2 + 4 * scale
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("iphone-preview.frame")
    }

    private static var sideButtonColor: Color { Color(red: 0.28, green: 0.30, blue: 0.34) }

    private var hardwareSideButtons: some View {
        HStack {
            VStack(spacing: 14 * scale) {
                Capsule()
                    .fill(Self.sideButtonColor)
                    .frame(width: 3 * scale, height: 24 * scale)
                Capsule()
                    .fill(Self.sideButtonColor)
                    .frame(width: 3 * scale, height: 46 * scale)
                Capsule()
                    .fill(Self.sideButtonColor)
                    .frame(width: 3 * scale, height: 46 * scale)
                Spacer()
            }
            .padding(.top, 118 * scale)

            Spacer()

            VStack {
                Capsule()
                    .fill(Self.sideButtonColor)
                    .frame(width: 3 * scale, height: 74 * scale)
                Spacer()
            }
            .padding(.top, 165 * scale)
        }
        .frame(
            width: screenWidth + bezelThickness * 2 + 10 * scale,
            height: screenHeight + bezelThickness * 2
        )
    }

    private var statusBarAndDynamicIsland: some View {
        HStack(spacing: 0) {
            Text("9:41")
                .font(.system(size: 13 * scale, weight: .semibold, design: .rounded))
                .foregroundStyle(isDarkScreen ? .white : .black)
                .frame(width: 64 * scale, alignment: .center)

            Spacer()

            Capsule()
                .fill(Color.black)
                .frame(width: 96 * scale, height: 27 * scale)
                .overlay(
                    HStack {
                        Spacer()
                        Circle()
                            .fill(Color(red: 0.08, green: 0.12, blue: 0.24))
                            .frame(width: 11 * scale, height: 11 * scale)
                            .overlay(
                                Circle()
                                    .fill(Color.blue.opacity(0.45))
                                    .frame(width: 4 * scale, height: 4 * scale)
                            )
                            .padding(.trailing, 8 * scale)
                    }
                )
                .overlay(
                    Capsule()
                        .stroke(.white.opacity(0.08), lineWidth: max(0.4, 0.6 * scale))
                )

            Spacer()

            HStack(spacing: 4 * scale) {
                Image(systemName: "cellularbars")
                    .font(.system(size: 10 * scale, weight: .semibold))
                Image(systemName: "wifi")
                    .font(.system(size: 10 * scale, weight: .semibold))
                Image(systemName: "battery.100percent")
                    .font(.system(size: 12 * scale, weight: .semibold))
            }
            .foregroundStyle(isDarkScreen ? .white : .black)
            .frame(width: 64 * scale, alignment: .center)
        }
        .padding(.horizontal, 14 * scale)
        .padding(.top, 12 * scale)
    }

    private var homeIndicatorBar: some View {
        Capsule()
            .fill((isDarkScreen ? Color.white : Color.black).opacity(0.75))
            .frame(width: 116 * scale, height: 4.5 * scale)
            .padding(.bottom, 8 * scale)
    }
}
