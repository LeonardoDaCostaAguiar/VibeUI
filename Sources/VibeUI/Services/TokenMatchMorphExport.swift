enum TokenMatchMorphExport {
    static let snippet = #"""
    import SwiftUI

    struct TokenMatchMorphView: View {
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @State private var showsAfter = false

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
            VStack(spacing: 20) {
                formulaCard
                Button(showsAfter ? "Show before" : "Show after") {
                    if reduceMotion {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showsAfter.toggle()
                        }
                    } else {
                        showsAfter.toggle()
                    }
                }
            }
            .padding(24)
        }

        private var formulaCard: some View {
            GeometryReader { geometry in
                ZStack {
                    if reduceMotion {
                        tokenLayer(showsAfter: false, width: geometry.size.width)
                            .opacity(showsAfter ? 0 : 1)
                        tokenLayer(showsAfter: true, width: geometry.size.width)
                            .opacity(showsAfter ? 1 : 0)
                    } else {
                        tokenLayer(showsAfter: showsAfter, width: geometry.size.width)
                    }
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
            .frame(width: 340, height: 220)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }

        private func tokenLayer(showsAfter: Bool, width: CGFloat) -> some View {
            let positions = tokenPositions(showsAfter: showsAfter, width: width)
            return ZStack {
                ForEach(Self.tokens) { token in
                    tokenChip(token, showsAfter: showsAfter)
                        .position(positions[token.id] ?? CGPoint(x: width / 2, y: 110))
                        .animation(animation(for: token), value: showsAfter)
                }
            }
        }

        private func tokenChip(_ token: TokenSpec, showsAfter: Bool) -> some View {
            let isVisible = visibility(of: token, showsAfter: showsAfter)
            return Text(token.text)
                .font(.system(size: 15, weight: .semibold, design: .monospaced))
                .foregroundStyle(token.role == .leaving ? Color.secondary : Color.primary)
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
                .offset(y: hiddenOffsetY(for: token, showsAfter: showsAfter))
        }

        private func visibility(of token: TokenSpec, showsAfter: Bool) -> Bool {
            switch token.role {
            case .matched:
                return true
            case .entering:
                return showsAfter
            case .leaving:
                return !showsAfter
            }
        }

        private func hiddenOffsetY(for token: TokenSpec, showsAfter: Bool) -> CGFloat {
            if visibility(of: token, showsAfter: showsAfter) {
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
                return Color.teal.opacity(0.16)
            case .entering:
                return Color.indigo.opacity(0.20)
            case .leaving:
                return Color.secondary.opacity(0.12)
            }
        }

        private func chipBorder(for token: TokenSpec) -> Color {
            switch token.role {
            case .matched:
                return Color.teal.opacity(0.65)
            case .entering:
                return Color.indigo.opacity(0.80)
            case .leaving:
                return Color.secondary.opacity(0.40)
            }
        }

        private func tokenPositions(showsAfter: Bool, width: CGFloat) -> [String: CGPoint] {
            let rows = showsAfter ? Self.rowsAfter : Self.rowsBefore
            let rowYs: [CGFloat] = showsAfter ? [55, 110, 165] : [82, 138]
            let otherRows = showsAfter ? Self.rowsBefore : Self.rowsAfter
            let otherRowYs: [CGFloat] = showsAfter ? [82, 138] : [55, 110, 165]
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
    """#
}
