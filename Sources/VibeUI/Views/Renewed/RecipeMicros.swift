import SwiftUI

enum RecipeSpring {
    static var settle: Animation { .spring(response: 0.42, dampingFraction: 0.78) }
    static var pop: Animation { .spring(response: 0.34, dampingFraction: 0.62) }
    static var glide: Animation { .spring(response: 0.5, dampingFraction: 0.86) }
    static var snap: Animation { .spring(response: 0.3, dampingFraction: 0.72) }
}

struct RecipeMicroRenderer: View {
    let preset: MicroInteractionPreset
    let colors: [Color]
    let backgroundColor: Color

    var body: some View {
        Group {
            switch preset.id {
            case 82: SegmentIconScrubView(colors: colors)
            case 83: CometTrailView(colors: colors)
            case 84: ThinkingPillView(colors: colors)
            case 85: ChapterSeekBarView(colors: colors)
            default: SegmentIconScrubView(colors: colors)
            }
        }
        .frame(width: 300)
    }
}

private struct RecipeHeader: View {
    let title: String
    let subtitle: String
    let primary: Color
    let replay: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                replay()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(primary)
                    .frame(width: 32, height: 32)
                    .background(Color.primary.opacity(0.06), in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Reproduzir demonstração")
        }
        .frame(width: 272)
        .contentShape(Rectangle())
        .onTapGesture { replay() }
    }
}

private struct SegmentIconScrubView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: Double = 0
    @State private var demo = 0
    @State private var userInterrupted = false
    private var primary: Color { colors.first ?? .blue }
    private var secondary: Color { colors.dropFirst().first ?? .teal }

    var body: some View {
        VStack(spacing: 16) {
            RecipeHeader(
                title: "Arraste e o ícone vira outro",
                subtitle: "Três segmentos, progresso contínuo e reversível",
                primary: primary
            ) { replay() }
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
                    .overlay {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                    }
                icon
                VStack {
                    Spacer()
                    HStack {
                        Text(progress < 0.5 ? "menu" : "fechar")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(Int((progress * 100).rounded()))%")
                            .font(.caption.weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(primary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
                }
            }
            .frame(width: 272, height: 168)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        userInterrupted = true
                        progress = min(max(Double(drag.location.x / 272), 0), 1)
                    }
                    .onEnded { _ in
                        settle()
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Ícone de menu virando fechar por segmentos")
            .accessibilityValue("\(Int((progress * 100).rounded())) por cento")
            .accessibilityHint("Arraste para transformar, solte para assentar")
            scrubTrack
        }
        .task(id: demo) {
            await runDemo()
        }
    }

    private var icon: some View {
        ZStack {
            segment(rotation: 45 * progress, offsetY: -13 * (1 - progress), width: 44)
            segment(rotation: 0, offsetY: 0, width: 44 * (1 - progress))
                .opacity(1 - progress)
            segment(rotation: -45 * progress, offsetY: 13 * (1 - progress), width: 44)
        }
        .frame(width: 92, height: 92)
        .background(
            Circle().fill(primary.opacity(0.12 + 0.1 * progress))
        )
        .overlay {
            Circle().stroke(primary.opacity(0.35), lineWidth: 1.5)
        }
        .shadow(color: primary.opacity(0.3), radius: 12, y: 6)
        .offset(y: -8)
    }

    private func segment(rotation: Double, offsetY: Double, width: Double) -> some View {
        Capsule()
            .fill(LinearGradient(colors: [primary, secondary], startPoint: .leading, endPoint: .trailing))
            .frame(width: max(width, 0.1), height: 6)
            .rotationEffect(.degrees(rotation))
            .offset(y: offsetY)
    }

    private var scrubTrack: some View {
        ZStack(alignment: .leading) {
            Capsule().fill(Color.primary.opacity(0.09)).frame(width: 272, height: 8)
            Capsule().fill(primary).frame(width: max(8, 272 * progress), height: 8)
            Circle()
                .fill(.white)
                .frame(width: 20, height: 20)
                .overlay(Circle().stroke(primary, lineWidth: 2))
                .shadow(color: primary.opacity(0.35), radius: 5, y: 2)
                .offset(x: min(max(272 * progress - 10, 0), 252))
        }
        .frame(width: 272, height: 20)
    }

    private func settle() {
        let target: Double = progress < 0.5 ? 0 : 1
        if reduceMotion {
            progress = target
        } else {
            withAnimation(RecipeSpring.settle) { progress = target }
        }
    }

    private func replay() {
        userInterrupted = false
        progress = 0
        demo += 1
    }

    private func runDemo() async {
        if reduceMotion {
            progress = 1
            return
        }
        try? await Task.sleep(for: .milliseconds(400))
        for target in [1.0, 0.35, 1.0, 0.0] {
            guard !Task.isCancelled, !userInterrupted else { return }
            withAnimation(RecipeSpring.glide) { progress = target }
            try? await Task.sleep(for: .milliseconds(750))
        }
    }
}

private struct CometTrailView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var head: Double = 0.12
    @State private var running = true
    @State private var demo = 0
    @State private var scrubbing = false
    private var primary: Color { colors.first ?? .blue }
    private var secondary: Color { colors.dropFirst().first ?? .teal }
    private let trailLength: Double = 0.34
    private let slices = 14

    var body: some View {
        VStack(spacing: 16) {
            RecipeHeader(
                title: "Um cometa orbita a borda",
                subtitle: "Janela de traço deslizante, cabeça e cauda",
                primary: primary
            ) { replay() }
            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !running || scrubbing || reduceMotion)) { context in
                card
                    .onChange(of: context.date) { _, _ in
                        head = (head + 0.0038).truncatingRemainder(dividingBy: 1)
                    }
            }
            HStack(spacing: 10) {
                Button {
                    withAnimation(RecipeSpring.pop) { running.toggle() }
                } label: {
                    Label(running ? "Pausar" : "Retomar", systemImage: running ? "pause.fill" : "play.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(primary)
                        .padding(.horizontal, 14)
                        .frame(height: 34)
                        .background(primary.opacity(0.12), in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                Text("Arraste no cartão para girar o cometa")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .frame(width: 272)
        }
        .task(id: demo) {
            await runDemo()
        }
    }

    private var card: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.primary.opacity(0.05))
            VStack(spacing: 8) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(primary)
                    .rotationEffect(.degrees(head * 360))
                Text(running ? "Sincronizando" : "Pausado")
                    .font(.subheadline.weight(.semibold))
                Text("O traço nunca enche: ele viaja")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            ForEach(0..<slices, id: \.self) { slice in
                cometSlice(slice)
            }
        }
        .frame(width: 272, height: 168)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    scrubbing = true
                    let dx = Double(drag.location.x - 136)
                    let dy = Double(drag.location.y - 84)
                    var angle = atan2(dy, dx) / (2 * Double.pi) + 0.25
                    if angle < 0 { angle += 1 }
                    head = angle
                }
                .onEnded { _ in
                    scrubbing = false
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Cometa orbitando a borda do cartão")
        .accessibilityValue(running ? "Sincronizando" : "Pausado")
        .accessibilityHint("Toque para pausar ou retomar, arraste para girar")
    }

    private func cometSlice(_ slice: Int) -> some View {
        let fraction = Double(slice) / Double(slices)
        let sliceLength = trailLength / Double(slices)
        let start = head - trailLength + fraction * trailLength
        let end = start + sliceLength * 1.35
        let fade = fraction * fraction
        return Group {
            if start < 0 {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .trim(from: CGFloat(start + 1), to: 1)
                    .stroke(sliceColor(fade), style: StrokeStyle(lineWidth: 2 + 3 * fade, lineCap: .round))
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .trim(from: 0, to: CGFloat(max(end, 0)))
                    .stroke(sliceColor(fade), style: StrokeStyle(lineWidth: 2 + 3 * fade, lineCap: .round))
            } else {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .trim(from: CGFloat(start), to: CGFloat(min(end, 1)))
                    .stroke(sliceColor(fade), style: StrokeStyle(lineWidth: 2 + 3 * fade, lineCap: .round))
            }
        }
        .padding(3)
    }

    private func sliceColor(_ fade: Double) -> Color {
        fade > 0.72 ? secondary.opacity(0.25 + 0.75 * fade) : primary.opacity(0.08 + 0.72 * fade)
    }

    private func replay() {
        head = 0.12
        running = true
        demo += 1
    }

    private func runDemo() async {
        if reduceMotion {
            head = 0.3
            running = false
            return
        }
        try? await Task.sleep(for: .milliseconds(2600))
        guard !Task.isCancelled else { return }
        withAnimation(RecipeSpring.pop) { running = false }
        try? await Task.sleep(for: .milliseconds(700))
        guard !Task.isCancelled else { return }
        withAnimation(RecipeSpring.pop) { running = true }
    }
}

private struct ThinkingPillView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stage = 0
    @State private var expanded = false
    @State private var demo = 0
    @State private var userInterrupted = false
    private var primary: Color { colors.first ?? .blue }
    private var secondary: Color { colors.dropFirst().first ?? .teal }
    private let statuses = ["Lendo o contexto", "Planejando a resposta", "Escrevendo"]
    private let steps = ["Contexto lido", "Plano montado", "Resposta escrita"]
    private var done: Bool { stage >= 3 }

    var body: some View {
        VStack(spacing: 16) {
            RecipeHeader(
                title: "A pílula mostra o pensamento",
                subtitle: "Toque para abrir as etapas ao vivo",
                primary: primary
            ) { replay() }
            VStack(alignment: .leading, spacing: 12) {
                pill
                if expanded {
                    stepsList
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
                if done {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(secondary)
                        Text("Pronto em 3,2 s")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                    .transition(.opacity)
                }
            }
            .frame(width: 272, alignment: .leading)
            .padding(16)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.primary.opacity(0.08), lineWidth: 1)
            }
            .frame(width: 272)
            .contentShape(Rectangle())
            .onTapGesture {
                userInterrupted = true
                if done {
                    replay()
                } else {
                    withAnimation(reduceMotion ? nil : RecipeSpring.settle) { expanded.toggle() }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Pílula de pensamento com etapas")
            .accessibilityValue(done ? "Pronto" : statuses[min(stage, 2)])
            .accessibilityHint("Toque para abrir as etapas")
        }
        .task(id: demo) {
            await runDemo()
        }
    }

    private var pill: some View {
        HStack(spacing: 10) {
            if done {
                Image(systemName: "sparkles")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(secondary)
            } else {
                dots
            }
            shimmerText(done ? "Pensamento concluído" : statuses[min(stage, 2)])
            Spacer()
            Image(systemName: expanded ? "chevron.up" : "chevron.down")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
        .background(primary.opacity(0.1), in: Capsule())
        .overlay {
            Capsule().stroke(primary.opacity(0.3), lineWidth: 1)
        }
    }

    private var dots: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion || done)) { context in
            let tick = context.date.timeIntervalSinceReferenceDate
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { index in
                    let wave = reduceMotion ? 0.5 : 0.5 + 0.5 * sin(tick * 5 - Double(index) * 0.9)
                    Circle()
                        .fill(primary.opacity(0.35 + 0.65 * wave))
                        .frame(width: 7, height: 7)
                        .offset(y: CGFloat(-3 * wave))
                }
            }
        }
    }

    private func shimmerText(_ text: String) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion || done)) { context in
            let tick = context.date.timeIntervalSinceReferenceDate
            let sweep = reduceMotion || done ? 1.6 : (tick.truncatingRemainder(dividingBy: 1.8) / 1.8) * 2.2 - 0.6
            Text(text)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .overlay {
                    Text(text)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(primary)
                        .mask {
                            LinearGradient(
                                colors: [.clear, .white, .clear],
                                startPoint: UnitPoint(x: sweep - 0.35, y: 0.5),
                                endPoint: UnitPoint(x: sweep + 0.35, y: 0.5)
                            )
                        }
                }
                .lineLimit(1)
        }
    }

    private var stepsList: some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(steps.indices, id: \.self) { index in
                HStack(spacing: 9) {
                    Image(systemName: stage > index ? "checkmark.circle.fill" : "circle.dashed")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(stage > index ? secondary : Color.secondary.opacity(0.5))
                    Text(steps[index])
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(stage > index ? Color.primary : Color.secondary)
                    Spacer()
                    if stage == index, !done {
                        Text("agora")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(primary)
                    }
                }
            }
        }
        .padding(.horizontal, 6)
    }

    private func replay() {
        userInterrupted = false
        stage = 0
        expanded = false
        demo += 1
    }

    private func runDemo() async {
        if reduceMotion {
            stage = 3
            expanded = true
            return
        }
        try? await Task.sleep(for: .milliseconds(900))
        guard !Task.isCancelled, !userInterrupted else { return }
        withAnimation(RecipeSpring.settle) { expanded = true }
        for next in 1...3 {
            try? await Task.sleep(for: .milliseconds(950))
            guard !Task.isCancelled else { return }
            withAnimation(RecipeSpring.pop) { stage = next }
        }
    }
}

private struct ChapterSeekBarView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: Double = 0.08
    @State private var playing = false
    @State private var scrubbing = false
    @State private var demo = 0
    @State private var userInterrupted = false
    private var primary: Color { colors.first ?? .blue }
    private var secondary: Color { colors.dropFirst().first ?? .teal }
    private let chapters: [(name: String, start: Double)] = [
        ("Abertura", 0),
        ("O problema", 0.24),
        ("A virada", 0.52),
        ("Final", 0.8)
    ]
    private let duration: Double = 754
    private var currentChapter: Int {
        var index = 0
        for (offset, chapter) in chapters.enumerated() where progress >= chapter.start {
            index = offset
        }
        return index
    }

    var body: some View {
        VStack(spacing: 16) {
            RecipeHeader(
                title: "Arraste e encaixe no capítulo",
                subtitle: "Ímã nas fronteiras, prévia enquanto busca",
                primary: primary
            ) { replay() }
            VStack(spacing: 14) {
                screen
                seekBar
                HStack(spacing: 10) {
                    Button {
                        withAnimation(RecipeSpring.pop) { playing.toggle() }
                    } label: {
                        Image(systemName: playing ? "pause.fill" : "play.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(primary, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(playing ? "Pausar" : "Reproduzir")
                    VStack(alignment: .leading, spacing: 1) {
                        Text(chapters[currentChapter].name)
                            .font(.subheadline.weight(.semibold))
                        Text("\(timeText(progress * duration)) de \(timeText(duration))")
                            .font(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                chapterChips
            }
            .frame(width: 272)
        }
        .task(id: demo) {
            await runDemo()
        }
        .task(id: playing) {
            await advancePlayback()
        }
    }

    private var screen: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(LinearGradient(colors: [primary.opacity(0.75), secondary.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing))
            VStack(spacing: 6) {
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.white.opacity(0.9))
                Text(chapters[currentChapter].name)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
            }
            if scrubbing {
                VStack {
                    Text("\(chapters[currentChapter].name) · \(timeText(progress * duration))")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .frame(height: 30)
                        .background(Color.black.opacity(0.55), in: Capsule())
                    Spacer()
                }
                .padding(.top, 10)
                .transition(.opacity)
            }
        }
        .frame(width: 272, height: 128)
        .shadow(color: primary.opacity(0.3), radius: 14, y: 8)
    }

    private var seekBar: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            ZStack(alignment: .leading) {
                HStack(spacing: 3) {
                    ForEach(chapters.indices, id: \.self) { index in
                        let start = chapters[index].start
                        let end = index + 1 < chapters.count ? chapters[index + 1].start : 1
                        Capsule()
                            .fill(Color.primary.opacity(0.12))
                            .frame(width: max(width * (end - start) - 3, 4), height: scrubbing ? 10 : 7)
                    }
                }
                Capsule()
                    .fill(primary)
                    .frame(width: max(width * progress, 7), height: scrubbing ? 10 : 7)
                ForEach(chapters.dropFirst(), id: \.start) { chapter in
                    Circle()
                        .fill(.white)
                        .frame(width: 5, height: 5)
                        .offset(x: width * chapter.start - 2.5)
                }
                Circle()
                    .fill(.white)
                    .frame(width: scrubbing ? 24 : 18, height: scrubbing ? 24 : 18)
                    .overlay(Circle().stroke(primary, lineWidth: 2.5))
                    .shadow(color: primary.opacity(0.4), radius: 6, y: 2)
                    .offset(x: min(max(width * progress - 9, 0), width - 18))
            }
            .frame(height: 28)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        userInterrupted = true
                        scrubbing = true
                        playing = false
                        progress = snapped(min(max(Double(drag.location.x / width), 0), 1))
                    }
                    .onEnded { _ in
                        withAnimation(reduceMotion ? nil : RecipeSpring.snap) { scrubbing = false }
                    }
            )
        }
        .frame(width: 272, height: 28)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Barra de vídeo com capítulos")
        .accessibilityValue("\(chapters[currentChapter].name), \(timeText(progress * duration))")
        .accessibilityHint("Arraste para buscar, os capítulos atraem o dedo")
    }

    private var chapterChips: some View {
        HStack(spacing: 7) {
            ForEach(chapters.indices, id: \.self) { index in
                Button {
                    userInterrupted = true
                    withAnimation(reduceMotion ? nil : RecipeSpring.glide) {
                        progress = chapters[index].start + 0.001
                    }
                } label: {
                    Text(chapters[index].name)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(index == currentChapter ? Color.white : primary)
                        .padding(.horizontal, 10)
                        .frame(height: 28)
                        .background(index == currentChapter ? primary : primary.opacity(0.12), in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
    }

    private func snapped(_ value: Double) -> Double {
        for chapter in chapters where abs(value - chapter.start) < 0.025 {
            return chapter.start
        }
        return value
    }

    private func timeText(_ seconds: Double) -> String {
        let total = Int(seconds.rounded())
        return "\(total / 60):\(String(format: "%02d", total % 60))"
    }

    private func replay() {
        userInterrupted = false
        progress = 0.08
        playing = false
        scrubbing = false
        demo += 1
    }

    private func advancePlayback() async {
        guard playing, !reduceMotion else { return }
        while playing, !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(120))
            guard playing, !scrubbing else { continue }
            progress = min(progress + 0.004, 1)
            if progress >= 1 {
                playing = false
            }
        }
    }

    private func runDemo() async {
        if reduceMotion {
            progress = 0.52
            return
        }
        try? await Task.sleep(for: .milliseconds(400))
        guard !Task.isCancelled, !userInterrupted else { return }
        playing = true
        try? await Task.sleep(for: .milliseconds(1100))
        guard !Task.isCancelled, !userInterrupted else { return }
        playing = false
        scrubbing = true
        withAnimation(RecipeSpring.glide) { progress = 0.52 }
        try? await Task.sleep(for: .milliseconds(800))
        guard !Task.isCancelled else { return }
        withAnimation(RecipeSpring.snap) { scrubbing = false }
        playing = true
    }
}
