import SwiftUI

enum TokenMatchMorphPhase: Equatable {
    case before
    case after
}

struct TokenMatchMorphDemoView: View {
    let preset: TransitionPreset
    let phase: TokenMatchMorphPhase
    let originColor: Color
    let destinationColor: Color
    let theme: WindowChromeTheme
    let language: AppLanguage
    let isOrigin: Bool
    let reduceMotion: Bool

    private let tokenFlightSpring = Animation.spring(response: 0.55, dampingFraction: 0.82)

    private struct TokenSpec: Identifiable {
        enum Role {
            case matched
            case entering
            case leaving
        }

        let id: String
        let text: String
        let role: Role

        var width: CGFloat {
            CGFloat(text.count) * 9 + 20
        }
    }

    private static let tokens: [TokenSpec] = [
        TokenSpec(id: "total", text: "total", role: .matched),
        TokenSpec(id: "equals", text: "=", role: .matched),
        TokenSpec(id: "preco", text: "preco", role: .matched),
        TokenSpec(id: "times", text: "*", role: .matched),
        TokenSpec(id: "quantidade", text: "quantidade", role: .matched),
        TokenSpec(id: "minus", text: "-", role: .leaving),
        TokenSpec(id: "desconto", text: "desconto", role: .leaving),
        TokenSpec(id: "plus", text: "+", role: .entering),
        TokenSpec(id: "frete", text: "frete", role: .entering)
    ]

    private static let rowsBefore: [[String]] = [
        ["total", "equals", "preco", "times"],
        ["quantidade", "minus", "desconto"]
    ]

    private static let rowsAfter: [[String]] = [
        ["total", "equals", "preco"],
        ["times", "quantidade"],
        ["plus", "frete"]
    ]

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text(L10n.stageString(isOrigin ? "transitions.screen_a" : "transitions.screen_b", language: language))
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background((isOrigin ? originColor : destinationColor).opacity(0.22), in: Capsule())
                Spacer()
                Text(String(format: "#%02d", preset.id))
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.textSecondary)
            }

            Spacer()

            Text(preset.localizedTitle(language: language))
                .font(.headline.bold())
                .foregroundStyle(theme.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            formulaCard

            legendRow

            Spacer()

            Label(
                L10n.stageString(isOrigin ? "transitions.tap_to_b" : "transitions.tap_to_a", language: language),
                systemImage: isOrigin ? "hand.tap.fill" : "arrow.uturn.backward"
            )
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(theme.textSecondary)
            .padding(.bottom, 10)
        }
        .padding(.horizontal, 16)
        .padding(.top, 38)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var formulaCard: some View {
        GeometryReader { geometry in
            ZStack {
                if reduceMotion {
                    tokenLayer(phase: .before, width: geometry.size.width)
                        .opacity(phase == .before ? 1 : 0)
                    tokenLayer(phase: .after, width: geometry.size.width)
                        .opacity(phase == .after ? 1 : 0)
                } else {
                    tokenLayer(phase: phase, width: geometry.size.width)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .frame(height: 196)
        .background(theme.card.opacity(0.72), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(theme.border, lineWidth: 1)
        )
        .shadow(color: destinationColor.opacity(0.20), radius: 14, y: 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(preset.localizedSubtitle(language: language))
    }

    private func tokenLayer(phase: TokenMatchMorphPhase, width: CGFloat) -> some View {
        let positions = tokenPositions(phase: phase, width: width)
        return ZStack {
            ForEach(Self.tokens) { token in
                tokenChip(token, phase: phase)
                    .position(positions[token.id] ?? CGPoint(x: width / 2, y: 98))
                    .animation(animation(for: token), value: phase)
            }
        }
    }

    private func tokenChip(_ token: TokenSpec, phase: TokenMatchMorphPhase) -> some View {
        let isVisible = visibility(of: token, phase: phase)
        return Text(token.text)
            .font(.system(size: 15, weight: .semibold, design: .monospaced))
            .foregroundStyle(token.role == .leaving ? theme.textSecondary : theme.textPrimary)
            .lineLimit(1)
            .frame(width: token.width, height: 36)
            .background(chipFill(for: token), in: Capsule())
            .overlay(
                Capsule()
                    .stroke(chipBorder(for: token), lineWidth: 1.2)
            )
            .opacity(isVisible ? 1 : 0)
            .blur(radius: isVisible ? 0 : 4)
            .scaleEffect(isVisible ? 1 : 0.92)
            .offset(y: hiddenOffsetY(for: token, phase: phase))
    }

    private var legendRow: some View {
        HStack(spacing: 12) {
            legendItem(color: originColor, key: "transition.101.legend.matched")
            legendItem(color: destinationColor, key: "transition.101.legend.entering")
            legendItem(color: theme.textSecondary, key: "transition.101.legend.leaving")
        }
    }

    private func legendItem(color: Color, key: String) -> some View {
        HStack(spacing: 5) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
            Text(L10n.stageString(key, language: language))
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(theme.textSecondary)
                .lineLimit(1)
        }
    }

    private func visibility(of token: TokenSpec, phase: TokenMatchMorphPhase) -> Bool {
        switch token.role {
        case .matched:
            return true
        case .entering:
            return phase == .after
        case .leaving:
            return phase == .before
        }
    }

    private func hiddenOffsetY(for token: TokenSpec, phase: TokenMatchMorphPhase) -> CGFloat {
        if visibility(of: token, phase: phase) {
            return 0
        }
        return token.role == .entering ? 12 : -8
    }

    private func animation(for token: TokenSpec) -> Animation {
        switch token.role {
        case .matched:
            return tokenFlightSpring
        case .entering:
            return tokenFlightSpring.delay(0.14)
        case .leaving:
            return .easeOut(duration: 0.28)
        }
    }

    private func chipFill(for token: TokenSpec) -> Color {
        switch token.role {
        case .matched:
            return originColor.opacity(0.16)
        case .entering:
            return destinationColor.opacity(0.20)
        case .leaving:
            return theme.well.opacity(0.65)
        }
    }

    private func chipBorder(for token: TokenSpec) -> Color {
        switch token.role {
        case .matched:
            return originColor.opacity(0.65)
        case .entering:
            return destinationColor.opacity(0.80)
        case .leaving:
            return theme.border
        }
    }

    private func tokenPositions(phase: TokenMatchMorphPhase, width: CGFloat) -> [String: CGPoint] {
        let rows = phase == .before ? Self.rowsBefore : Self.rowsAfter
        let rowYs: [CGFloat] = phase == .before ? [73, 123] : [48, 98, 148]
        let otherRows = phase == .before ? Self.rowsAfter : Self.rowsBefore
        let otherRowYs: [CGFloat] = phase == .before ? [48, 98, 148] : [73, 123]
        let gap: CGFloat = 6
        let specByID = Dictionary(uniqueKeysWithValues: Self.tokens.map { ($0.id, $0) })
        var positions: [String: CGPoint] = [:]
        for (rowIndex, row) in rows.enumerated() {
            place(row: row, y: rowYs[rowIndex], width: width, gap: gap, specByID: specByID, into: &positions)
        }
        for (rowIndex, row) in otherRows.enumerated() {
            var fallback: [String: CGPoint] = [:]
            place(row: row, y: otherRowYs[rowIndex], width: width, gap: gap, specByID: specByID, into: &fallback)
            for (tokenID, point) in fallback where positions[tokenID] == nil {
                positions[tokenID] = point
            }
        }
        return positions
    }

    private func place(row: [String], y: CGFloat, width: CGFloat, gap: CGFloat, specByID: [String: TokenSpec], into positions: inout [String: CGPoint]) {
        let rowWidth = row.reduce(CGFloat(0)) { $0 + (specByID[$1]?.width ?? 0) } + gap * CGFloat(max(row.count - 1, 0))
        var cursorX = (width - rowWidth) / 2
        for tokenID in row {
            guard let spec = specByID[tokenID] else { continue }
            positions[tokenID] = CGPoint(x: cursorX + spec.width / 2, y: y)
            cursorX += spec.width + gap
        }
    }
}
