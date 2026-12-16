import SwiftUI

enum RecipeTransitionSpring {
    static var tile: Animation { .spring(response: 0.44, dampingFraction: 0.72) }
    static var flight: Animation { .spring(response: 0.72, dampingFraction: 0.84) }
    static var row: Animation { .spring(response: 0.46, dampingFraction: 0.78) }
    static var settle: Animation { .spring(response: 0.5, dampingFraction: 0.86) }
}

struct RecipeTransitionDemoView: View {
    let preset: TransitionPreset
    let phase: TokenMatchMorphPhase
    let originColor: Color
    let destinationColor: Color
    let theme: WindowChromeTheme
    let language: AppLanguage
    let isOrigin: Bool
    let reduceMotion: Bool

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
            stage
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
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(preset.localizedSubtitle(language: language))
    }

    @ViewBuilder
    private var stage: some View {
        switch preset.id {
        case 102:
            GridStaggerStage(phase: phase, originColor: originColor, destinationColor: destinationColor, theme: theme, reduceMotion: reduceMotion)
        case 103:
            ScrambleStage(preset: preset, phase: phase, originColor: originColor, destinationColor: destinationColor, theme: theme, language: language, reduceMotion: reduceMotion)
        case 104:
            MotionPathStage(phase: phase, originColor: originColor, destinationColor: destinationColor, theme: theme, reduceMotion: reduceMotion)
        default:
            OriginStaggerStage(phase: phase, originColor: originColor, destinationColor: destinationColor, theme: theme, language: language, reduceMotion: reduceMotion)
        }
    }
}

private struct GridStaggerStage: View {
    let phase: TokenMatchMorphPhase
    let originColor: Color
    let destinationColor: Color
    let theme: WindowChromeTheme
    let reduceMotion: Bool
    private let icons = [
        "photo.fill", "music.note", "heart.fill",
        "star.fill", "bolt.fill", "leaf.fill",
        "moon.fill", "sun.max.fill", "cloud.fill",
        "flame.fill", "drop.fill", "snowflake"
    ]
    private let columns = 3

    var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<4, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(0..<columns, id: \.self) { column in
                        tile(index: row * columns + column, row: row, column: column)
                    }
                }
            }
        }
        .padding(16)
        .background(theme.card.opacity(0.72), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(theme.border, lineWidth: 1)
        }
        .shadow(color: destinationColor.opacity(0.2), radius: 14, y: 6)
    }

    private func tile(index: Int, row: Int, column: Int) -> some View {
        let centerRow = 1.5
        let centerColumn = 1.0
        let distance = hypot(Double(row) - centerRow, Double(column) - centerColumn)
        let shown = phase == .after
        let delay = reduceMotion ? 0 : distance * 0.07
        return ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.well.opacity(0.55))
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(LinearGradient(colors: [originColor, destinationColor], startPoint: .topLeading, endPoint: .bottomTrailing))
                .opacity(shown ? 1 : 0)
            Image(systemName: icons[index])
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.white)
                .opacity(shown ? 1 : 0.25)
        }
        .frame(width: 58, height: 58)
        .scaleEffect(shown || reduceMotion ? 1 : 0.55)
        .opacity(shown || reduceMotion ? 1 : 0.35)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : RecipeTransitionSpring.tile.delay(delay), value: phase)
    }
}

private struct ScrambleStage: View {
    let preset: TransitionPreset
    let phase: TokenMatchMorphPhase
    let originColor: Color
    let destinationColor: Color
    let theme: WindowChromeTheme
    let language: AppLanguage
    let reduceMotion: Bool
    @State private var settledCount = 0
    @State private var tick = 0
    private let glyphs = Array("ABCDEFGHJKLMNPQRSTUVWXYZ0123456789#%&@$")

    private var target: String {
        preset.localizedTitle(language: language)
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(displayText)
                .font(.system(size: 21, weight: .heavy, design: .monospaced))
                .foregroundStyle(theme.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 84)
            Capsule()
                .fill(LinearGradient(colors: [originColor, destinationColor], startPoint: .leading, endPoint: .trailing))
                .frame(width: phase == .after ? 150 : 42, height: 6)
                .animation(reduceMotion ? .easeInOut(duration: 0.2) : RecipeTransitionSpring.settle, value: phase)
            Text(preset.localizedSubtitle(language: language))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(phase == .after ? 1 : 0.35)
                .animation(.easeInOut(duration: 0.35), value: phase)
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(theme.card.opacity(0.72), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(theme.border, lineWidth: 1)
        }
        .shadow(color: destinationColor.opacity(0.2), radius: 14, y: 6)
        .task(id: phase) {
            await runScramble()
        }
    }

    private var displayText: String {
        if reduceMotion {
            return target
        }
        if phase == .before {
            return String(target.map { character in
                character == " " ? " " : "·"
            })
        }
        var result = ""
        for (index, character) in target.enumerated() {
            if character == " " || index < settledCount {
                result.append(character)
            } else {
                let seed = (index * 31 + tick * 17 + 7) % glyphs.count
                result.append(glyphs[seed])
            }
        }
        return result
    }

    private func runScramble() async {
        guard phase == .after, !reduceMotion else {
            settledCount = phase == .after ? target.count : 0
            return
        }
        settledCount = 0
        tick = 0
        let total = target.count
        while settledCount < total {
            try? await Task.sleep(for: .milliseconds(42))
            guard !Task.isCancelled else { return }
            tick += 1
            if tick % 2 == 0 {
                settledCount = min(settledCount + 1, total)
            }
        }
    }
}

nonisolated struct MotionPathModifier: ViewModifier, Animatable {
    var progress: Double
    let start: CGPoint
    let controlA: CGPoint
    let controlB: CGPoint
    let end: CGPoint
    let startScale: Double
    let endScale: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        let point = cubicPoint(progress)
        let scale = startScale + (endScale - startScale) * progress
        let tilt = sin(progress * Double.pi) * -7
        return content
            .scaleEffect(scale)
            .rotationEffect(.degrees(tilt))
            .position(point)
    }

    private func cubicPoint(_ t: Double) -> CGPoint {
        let u = 1 - t
        let x = u * u * u * start.x + 3 * u * u * t * controlA.x + 3 * u * t * t * controlB.x + t * t * t * end.x
        let y = u * u * u * start.y + 3 * u * u * t * controlA.y + 3 * u * t * t * controlB.y + t * t * t * end.y
        return CGPoint(x: x, y: y)
    }
}

private struct MotionPathStage: View {
    let phase: TokenMatchMorphPhase
    let originColor: Color
    let destinationColor: Color
    let theme: WindowChromeTheme
    let reduceMotion: Bool
    private let stageWidth: CGFloat = 232
    private let stageHeight: CGFloat = 300

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.card.opacity(0.72))
            pathTrail
            heroSlot
            listRows
            flyingCard
        }
        .frame(width: stageWidth, height: stageHeight)
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(theme.border, lineWidth: 1)
        }
        .shadow(color: destinationColor.opacity(0.2), radius: 14, y: 6)
        .clipped()
    }

    private var pathTrail: some View {
        Path { path in
            path.move(to: CGPoint(x: 32, y: 188))
            path.addCurve(
                to: CGPoint(x: 116, y: 74),
                control1: CGPoint(x: 190, y: 180),
                control2: CGPoint(x: 24, y: 110)
            )
        }
        .stroke(destinationColor.opacity(phase == .after ? 0.5 : 0.18), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [1, 7]))
        .animation(.easeInOut(duration: 0.4), value: phase)
    }

    private var heroSlot: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .stroke(theme.border, style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
            .frame(width: 168, height: 104)
            .position(x: 116, y: 74)
            .opacity(phase == .after ? 0 : 1)
            .animation(.easeInOut(duration: 0.3), value: phase)
    }

    private var listRows: some View {
        VStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(row == 0 ? Color.clear : originColor.opacity(0.35))
                        .frame(width: 36, height: 36)
                    VStack(alignment: .leading, spacing: 6) {
                        Capsule().fill(theme.textSecondary.opacity(0.4)).frame(width: 104, height: 9)
                        Capsule().fill(theme.textSecondary.opacity(0.25)).frame(width: 72, height: 9)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 14)
            }
        }
        .frame(width: stageWidth)
        .position(x: stageWidth / 2, y: 232)
    }

    private var flyingCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(LinearGradient(colors: [originColor, destinationColor], startPoint: .topLeading, endPoint: .bottomTrailing))
            Image(systemName: "photo.fill")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(width: 84, height: 52)
        .shadow(color: destinationColor.opacity(0.45), radius: 12, y: 6)
        .modifier(
            MotionPathModifier(
                progress: phase == .after ? 1 : 0,
                start: CGPoint(x: 32, y: 188),
                controlA: CGPoint(x: 190, y: 180),
                controlB: CGPoint(x: 24, y: 110),
                end: CGPoint(x: 116, y: 74),
                startScale: 0.5,
                endScale: 2
            )
        )
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : RecipeTransitionSpring.flight, value: phase)
    }
}

private struct OriginStaggerStage: View {
    let phase: TokenMatchMorphPhase
    let originColor: Color
    let destinationColor: Color
    let theme: WindowChromeTheme
    let language: AppLanguage
    let reduceMotion: Bool

    private var labels: [String] {
        switch language {
        case .en:
            return ["New photo", "New note", "New event", "New folder"]
        case .es:
            return ["Foto nueva", "Nota nueva", "Evento nuevo", "Carpeta nueva"]
        case .ptBR:
            return ["Nova foto", "Nova nota", "Novo evento", "Nova pasta"]
        }
    }

    private let icons = ["photo.fill", "note.text", "calendar", "folder.fill"]

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.card.opacity(0.72))
                .frame(width: 232, height: 300)
            VStack(spacing: 10) {
                Capsule().fill(theme.textSecondary.opacity(0.3)).frame(width: 150, height: 11)
                Capsule().fill(theme.textSecondary.opacity(0.2)).frame(width: 110, height: 11)
                Spacer()
            }
            .padding(.top, 26)
            .frame(width: 232, height: 300, alignment: .top)
            menuRows
            fab
        }
        .frame(width: 232, height: 300)
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(theme.border, lineWidth: 1)
        }
        .shadow(color: destinationColor.opacity(0.2), radius: 14, y: 6)
    }

    private var menuRows: some View {
        VStack(alignment: .trailing, spacing: 10) {
            ForEach(labels.indices, id: \.self) { index in
                row(index: index)
            }
        }
        .padding(.trailing, 18)
        .padding(.bottom, 88)
    }

    private func row(index: Int) -> some View {
        let shown = phase == .after
        let distanceFromOrigin = Double(labels.count - index)
        let delay = reduceMotion ? 0 : distanceFromOrigin * 0.055
        return HStack(spacing: 10) {
            Text(labels[index])
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(theme.textPrimary)
            Image(systemName: icons[index])
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(index % 2 == 0 ? originColor : destinationColor, in: Circle())
        }
        .padding(.leading, 14)
        .padding(.trailing, 5)
        .frame(height: 44)
        .background(theme.elevated, in: Capsule())
        .overlay {
            Capsule().stroke(theme.border, lineWidth: 1)
        }
        .shadow(color: destinationColor.opacity(0.22), radius: 9, y: 4)
        .opacity(shown || reduceMotion ? 1 : 0)
        .scaleEffect(shown || reduceMotion ? 1 : 0.6, anchor: .bottomTrailing)
        .offset(x: shown || reduceMotion ? 0 : 34, y: shown || reduceMotion ? 0 : 42 + CGFloat(distanceFromOrigin) * 8)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : RecipeTransitionSpring.row.delay(delay), value: phase)
    }

    private var fab: some View {
        Image(systemName: "plus")
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 56, height: 56)
            .background(LinearGradient(colors: [originColor, destinationColor], startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
            .shadow(color: destinationColor.opacity(0.45), radius: 13, y: 7)
            .rotationEffect(.degrees(phase == .after && !reduceMotion ? 45 : 0))
            .animation(reduceMotion ? .easeInOut(duration: 0.2) : RecipeTransitionSpring.row, value: phase)
            .padding(.trailing, 18)
            .padding(.bottom, 18)
    }
}
