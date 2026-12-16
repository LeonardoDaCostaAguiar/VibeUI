enum RecipeTransitionExports {
    static func snippet(for id: Int) -> String? {
        switch id {
        case 102:
            return #"""
            import SwiftUI

            struct GridStaggerFromCenterView: View {
                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var shown = false
                private let icons = [
                    "photo.fill", "music.note", "heart.fill",
                    "star.fill", "bolt.fill", "leaf.fill",
                    "moon.fill", "sun.max.fill", "cloud.fill",
                    "flame.fill", "drop.fill", "snowflake"
                ]
                private let tileSpring = Animation.spring(response: 0.44, dampingFraction: 0.72)

                var body: some View {
                    VStack(spacing: 24) {
                        VStack(spacing: 12) {
                            ForEach(0..<4, id: \.self) { row in
                                HStack(spacing: 12) {
                                    ForEach(0..<3, id: \.self) { column in
                                        tile(index: row * 3 + column, row: row, column: column)
                                    }
                                }
                            }
                        }
                        Button(shown ? "Hide the grid" : "Show the grid") {
                            shown.toggle()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(24)
                    .onAppear {
                        shown = true
                    }
                }

                private func tile(index: Int, row: Int, column: Int) -> some View {
                    let distance = hypot(Double(row) - 1.5, Double(column) - 1)
                    let delay = reduceMotion ? 0 : distance * 0.07
                    return ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.primary.opacity(0.07))
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(LinearGradient(colors: [.indigo, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .opacity(shown ? 1 : 0)
                        Image(systemName: icons[index])
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(.white)
                            .opacity(shown ? 1 : 0.25)
                    }
                    .frame(width: 58, height: 58)
                    .scaleEffect(shown || reduceMotion ? 1 : 0.55)
                    .opacity(shown || reduceMotion ? 1 : 0.35)
                    .animation(reduceMotion ? .easeInOut(duration: 0.2) : tileSpring.delay(delay), value: shown)
                }
            }
            """#
        case 103:
            return #"""
            import SwiftUI

            struct ScrambleTextRevealView: View {
                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var settledCount = 0
                @State private var tick = 0
                @State private var runID = 0
                private let target = "Headline Decoding Letter by Letter"
                private let glyphs = Array("ABCDEFGHJKLMNPQRSTUVWXYZ0123456789#%&@$")

                var body: some View {
                    VStack(spacing: 24) {
                        Text(displayText)
                            .font(.system(size: 21, weight: .heavy, design: .monospaced))
                            .multilineTextAlignment(.center)
                            .frame(minHeight: 84)
                        Button("Replay the decode") {
                            runID += 1
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(24)
                    .task(id: runID) {
                        await runScramble()
                    }
                }

                private var displayText: String {
                    if reduceMotion {
                        return target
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
                    if reduceMotion {
                        settledCount = target.count
                        return
                    }
                    settledCount = 0
                    tick = 0
                    while settledCount < target.count {
                        try? await Task.sleep(for: .milliseconds(42))
                        guard !Task.isCancelled else { return }
                        tick += 1
                        if tick % 2 == 0 {
                            settledCount = min(settledCount + 1, target.count)
                        }
                    }
                }
            }
            """#
        case 104:
            return #"""
            import SwiftUI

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

            struct MotionPathFlightView: View {
                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var flown = false
                private let flightSpring = Animation.spring(response: 0.72, dampingFraction: 0.84)

                var body: some View {
                    VStack(spacing: 24) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color.primary.opacity(0.05))
                            pathTrail
                            flyingCard
                        }
                        .frame(width: 232, height: 300)
                        .clipped()
                        Button(flown ? "Fly back down" : "Fly to the top") {
                            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : flightSpring) {
                                flown.toggle()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(24)
                    .onAppear {
                        withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : flightSpring.delay(0.3)) {
                            flown = true
                        }
                    }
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
                    .stroke(Color.teal.opacity(flown ? 0.5 : 0.18), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [1, 7]))
                }

                private var flyingCard: some View {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(LinearGradient(colors: [.indigo, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
                        Image(systemName: "photo.fill")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 84, height: 52)
                    .shadow(color: Color.teal.opacity(0.45), radius: 12, y: 6)
                    .modifier(
                        MotionPathModifier(
                            progress: flown ? 1 : 0,
                            start: CGPoint(x: 32, y: 188),
                            controlA: CGPoint(x: 190, y: 180),
                            controlB: CGPoint(x: 24, y: 110),
                            end: CGPoint(x: 116, y: 74),
                            startScale: 0.5,
                            endScale: 2
                        )
                    )
                }
            }
            """#
        case 105:
            return #"""
            import SwiftUI

            struct OriginStaggerMenuView: View {
                @Environment(\.accessibilityReduceMotion) private var reduceMotion
                @State private var open = false
                private let labels = ["New photo", "New note", "New event", "New folder"]
                private let icons = ["photo.fill", "note.text", "calendar", "folder.fill"]
                private let rowSpring = Animation.spring(response: 0.46, dampingFraction: 0.78)

                var body: some View {
                    ZStack(alignment: .bottomTrailing) {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(Color.primary.opacity(0.05))
                            .frame(width: 232, height: 300)
                        menuRows
                        fab
                    }
                    .frame(width: 232, height: 300)
                    .padding(24)
                    .onAppear {
                        open = true
                    }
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
                    let distanceFromOrigin = Double(labels.count - index)
                    let delay = reduceMotion ? 0 : distanceFromOrigin * 0.055
                    return HStack(spacing: 10) {
                        Text(labels[index])
                            .font(.system(size: 12, weight: .semibold))
                        Image(systemName: icons[index])
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(index % 2 == 0 ? Color.indigo : Color.teal, in: Circle())
                    }
                    .padding(.leading, 14)
                    .padding(.trailing, 5)
                    .frame(height: 44)
                    .background(Color.primary.opacity(0.06), in: Capsule())
                    .opacity(open || reduceMotion ? 1 : 0)
                    .scaleEffect(open || reduceMotion ? 1 : 0.6, anchor: .bottomTrailing)
                    .offset(x: open || reduceMotion ? 0 : 34, y: open || reduceMotion ? 0 : 42 + CGFloat(distanceFromOrigin) * 8)
                    .animation(reduceMotion ? .easeInOut(duration: 0.2) : rowSpring.delay(delay), value: open)
                }

                private var fab: some View {
                    Button {
                        open.toggle()
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 56, height: 56)
                            .background(LinearGradient(colors: [.indigo, .teal], startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
                            .shadow(color: Color.teal.opacity(0.45), radius: 13, y: 7)
                            .rotationEffect(.degrees(open && !reduceMotion ? 45 : 0))
                            .animation(reduceMotion ? .easeInOut(duration: 0.2) : rowSpring, value: open)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(open ? "Close the menu" : "Open the menu")
                    .padding(.trailing, 18)
                    .padding(.bottom, 18)
                }
            }
            """#
        default:
            return nil
        }
    }
}
