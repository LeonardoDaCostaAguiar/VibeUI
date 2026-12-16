import SwiftUI

struct ProportionalIPhoneSurfacePreview: View {
    @ObservedObject var viewModel: StudioViewModel
    let isDark: Bool

    var body: some View {
        GeometryReader { geo in
            let scale = max(0.2, min(geo.size.width / 346, geo.size.height / 702))
            IPhone18MockupFrame(isDarkScreen: isDark, showSystemOverlay: true, scale: scale) {
                MiniThemeSurfaceMockView(viewModel: viewModel, isDark: isDark, scale: scale)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .frame(minWidth: 130, minHeight: 270)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(isDark ? "surface.phone.dark" : "surface.phone.light")
    }
}

private struct MiniThemeSurfaceMockView: View {
    @ObservedObject var viewModel: StudioViewModel
    let isDark: Bool
    var scale: CGFloat = 1

    private func surfaceFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        VariableFontLoader.makeFont(
            loadedFont: viewModel.loadedCustomFont,
            size: size,
            fallbackWeight: weight
        )
    }

    private func onColor(_ hexRole: SurfaceRole) -> Color {
        let theme = WindowChromeTheme(tokens: viewModel.project.tokens, isDark: isDark)
        switch hexRole {
        case .primary:
            return theme.onAccent
        case .secondary:
            return theme.onSecondaryAccent
        default:
            return theme.onAccent
        }
    }

    var body: some View {
        let bg = viewModel.project.useSolidBackground
            ? ColorHexConverter.color(from: viewModel.project.customBackgroundHex)
            : viewModel.resolvedSurfaceColor(for: .background, isDark: isDark)
        let surface = viewModel.resolvedSurfaceColor(for: .surface, isDark: isDark)
        let card = viewModel.resolvedSurfaceColor(for: .card, isDark: isDark)
        let elevated = viewModel.resolvedSurfaceColor(for: .elevatedSurface, isDark: isDark)
        let primary = viewModel.resolvedSurfaceColor(for: .primary, isDark: isDark)
        let secondary = viewModel.resolvedSurfaceColor(for: .secondary, isDark: isDark)
        let accent = viewModel.resolvedSurfaceColor(for: .accent, isDark: isDark)
        let textPri = viewModel.resolvedSurfaceColor(for: .textPrimary, isDark: isDark)
        let textSec = viewModel.resolvedSurfaceColor(for: .textSecondary, isDark: isDark)
        let border = viewModel.resolvedSurfaceColor(for: .border, isDark: isDark)
        let success = viewModel.resolvedSurfaceColor(for: .success, isDark: isDark)
        let language = viewModel.language

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(isDark ? L10n.string("surface.mode.dark_upper", language: language) : L10n.string("surface.mode.light_upper", language: language))
                        .font(surfaceFont(size: 8.5, weight: .bold))
                        .foregroundStyle(textSec)
                    Text(L10n.string("surface.nav_title", language: language))
                        .font(surfaceFont(size: 19, weight: .bold))
                        .foregroundStyle(textPri)
                }
                Spacer()
                Circle()
                    .fill(accent)
                    .frame(width: 30, height: 30)
                    .overlay {
                        Image(systemName: "person.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(onColor(.primary))
                    }
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(primary)
                        .frame(width: 30, height: 30)
                        .background(card, in: Circle())
                        .overlay(Circle().stroke(border, lineWidth: 0.8))
                    Circle()
                        .fill(accent)
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.top, 34)

            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(textSec)
                Text(L10n.string("surface.search_placeholder", language: language))
                    .font(surfaceFont(size: 11))
                    .foregroundStyle(textSec)
                Spacer()
                Image(systemName: "mic.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(secondary)
            }
            .padding(.horizontal, 10)
            .frame(height: 32)
            .background(elevated, in: Capsule())
            .overlay(Capsule().stroke(border, lineWidth: 0.8))

            HStack(spacing: 6) {
                chip(title: L10n.string("surface.tab_home", language: language), fill: primary, foreground: onColor(.primary))
                chip(title: L10n.string("surface.secondary_action", language: language), fill: secondary, foreground: onColor(.secondary))
                chip(title: L10n.string("surface.tab_favorites", language: language), fill: accent, foreground: onColor(.primary))
                Spacer(minLength: 0)
                Text(L10n.string("surface.ok_badge", language: language))
                    .font(surfaceFont(size: 8.5, weight: .bold))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(success.opacity(0.22), in: Capsule())
                    .foregroundStyle(success)
            }

            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text(L10n.string("surface.card_component", language: language))
                        .font(surfaceFont(size: 13, weight: .bold))
                        .foregroundStyle(textPri)
                    Spacer()
                    Text(L10n.string("surface.bg_plus_one", language: language))
                        .font(surfaceFont(size: 8.5, weight: .semibold))
                        .foregroundStyle(textSec)
                }
                Text(L10n.string("surface.card_body", language: language))
                    .font(surfaceFont(size: 10.5))
                    .foregroundStyle(textSec)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    Text(L10n.string("surface.action", language: language))
                        .font(surfaceFont(size: 11, weight: .bold))
                        .padding(.horizontal, 14)
                        .frame(height: 30)
                        .background(primary, in: Capsule())
                        .foregroundStyle(onColor(.primary))
                    Text(L10n.string("surface.secondary_action", language: language))
                        .font(surfaceFont(size: 11, weight: .semibold))
                        .padding(.horizontal, 12)
                        .frame(height: 30)
                        .background(card, in: Capsule())
                        .overlay(Capsule().stroke(secondary, lineWidth: 1.4))
                        .foregroundStyle(textPri)
                    Spacer()
                    Image(systemName: "heart.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(accent)
                }
            }
            .padding(12)
            .background(card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(border, lineWidth: 0.8))

            VStack(spacing: 0) {
                listRow(icon: "bell.badge.fill", iconColor: primary, title: L10n.string("surface.list_notifications", language: language), textPri: textPri, textSec: textSec, border: border, trailing: .toggleOn(primary))
                listRow(icon: "paintpalette.fill", iconColor: secondary, title: L10n.string("surface.list_appearance", language: language), textPri: textPri, textSec: textSec, border: border, trailing: .chevron)
                listRow(icon: "lock.shield.fill", iconColor: accent, title: L10n.string("surface.list_privacy", language: language), textPri: textPri, textSec: textSec, border: border, trailing: .toggleOff(border, card))
            }
            .background(surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(border, lineWidth: 0.8))

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label(L10n.string("surface.progress_label", language: language), systemImage: "sparkles")
                        .font(surfaceFont(size: 10.5, weight: .semibold))
                        .foregroundStyle(textPri)
                    Spacer()
                    Text("72%")
                        .font(surfaceFont(size: 10.5, weight: .bold))
                        .foregroundStyle(primary)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(elevated)
                        Capsule()
                            .fill(LinearGradient(colors: [primary, secondary, accent], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * 0.72)
                    }
                }
                .frame(height: 8)
                HStack(spacing: 5) {
                    ForEach(0..<5, id: \.self) { index in
                        Image(systemName: index < 4 ? "star.fill" : "star")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(index < 4 ? accent : textSec)
                    }
                    Spacer()
                    Text(L10n.string("surface.elevated_popover", language: language))
                        .font(surfaceFont(size: 9, weight: .medium))
                        .foregroundStyle(textSec)
                }
            }
            .padding(12)
            .background(elevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(border, lineWidth: 0.8))

            Spacer(minLength: 0)

            HStack(spacing: 0) {
                tabItem(icon: "house.fill", title: L10n.string("surface.tab_home", language: language), color: primary, isSelected: true, textSec: textSec)
                tabItem(icon: "magnifyingglass", title: L10n.string("surface.tab_search", language: language), color: secondary, isSelected: false, textSec: textSec)
                tabItem(icon: "heart.fill", title: L10n.string("surface.tab_favorites", language: language), color: accent, isSelected: false, textSec: textSec)
                tabItem(icon: "person.fill", title: L10n.string("surface.tab_profile", language: language), color: primary, isSelected: false, textSec: textSec)
            }
            .padding(.horizontal, 8)
            .padding(.top, 8)
            .padding(.bottom, 14)
            .background(surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(border, lineWidth: 0.8))
        }
        .padding(.horizontal, 14)
        .frame(width: 312, height: 676, alignment: .topLeading)
        .background(bg)
        .scaleEffect(scale)
        .frame(width: 312 * scale, height: 676 * scale)
    }

    private func chip(title: String, fill: Color, foreground: Color) -> some View {
        Text(title)
            .font(surfaceFont(size: 9.5, weight: .bold))
            .lineLimit(1)
            .padding(.horizontal, 9)
            .frame(height: 22)
            .background(fill, in: Capsule())
            .foregroundStyle(foreground)
    }

    private enum RowTrailing {
        case toggleOn(Color)
        case toggleOff(Color, Color)
        case chevron
    }

    private func listRow(icon: String, iconColor: Color, title: String, textPri: Color, textSec: Color, border: Color, trailing: RowTrailing) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: 28, height: 28)
                .background(iconColor.opacity(0.16), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            Text(title)
                .font(surfaceFont(size: 11.5, weight: .medium))
                .foregroundStyle(textPri)
                .lineLimit(1)
            Spacer()
            switch trailing {
            case .toggleOn(let color):
                Capsule()
                    .fill(color)
                    .frame(width: 38, height: 22)
                    .overlay(alignment: .trailing) {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 18, height: 18)
                            .padding(.trailing, 2)
                    }
            case .toggleOff(let track, let knob):
                Capsule()
                    .fill(track.opacity(0.45))
                    .frame(width: 38, height: 22)
                    .overlay(alignment: .leading) {
                        Circle()
                            .fill(knob)
                            .frame(width: 18, height: 18)
                            .padding(.leading, 2)
                    }
            case .chevron:
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(textSec)
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 42)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(border.opacity(0.55))
                .frame(height: 0.6)
                .padding(.leading, 47)
        }
    }

    private func tabItem(icon: String, title: String, color: Color, isSelected: Bool, textSec: Color) -> some View {
        VStack(spacing: 2) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
            Text(title)
                .font(surfaceFont(size: 8.5, weight: isSelected ? .bold : .medium))
                .lineLimit(1)
        }
        .foregroundStyle(isSelected ? color : textSec)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
        .background(isSelected ? color.opacity(0.16) : Color.clear, in: Capsule())
    }
}
