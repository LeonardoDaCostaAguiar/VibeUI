import SwiftUI

enum PhysicsSpring {
    static var follow: Animation { .spring(response: 0.21, dampingFraction: 0.83) }
    static var settle: Animation { .spring(response: 0.38, dampingFraction: 0.66) }
    static var soft: Animation { .spring(response: 0.39, dampingFraction: 0.74) }
    static var lead: Animation { .spring(response: 0.25, dampingFraction: 0.72) }
    static var trail: Animation { .spring(response: 0.46, dampingFraction: 0.69) }
    static var pop: Animation { .spring(response: 0.28, dampingFraction: 0.35) }
    static var fade: Animation { .spring(response: 0.31, dampingFraction: 0.78) }
}

struct PhysicsMicroRenderer: View {
    let preset: MicroInteractionPreset
    let colors: [Color]
    let backgroundColor: Color

    var body: some View {
        Group {
            switch preset.id {
            case 71: MagneticLeanView(colors: colors)
            case 72: StretchingBottomBarView(colors: colors)
            case 73: GlidingTooltipView(colors: colors)
            case 74: SquashingSliderView(colors: colors)
            case 75: PullCordThemeView(colors: colors)
            case 76: MentionRiseView(colors: colors)
            case 77: CharacterRingView(colors: colors)
            case 78: RollingPriceView(colors: colors)
            case 79: ListStretchRefreshView(colors: colors)
            case 80: CropFrameCornersView(colors: colors)
            case 81: GlidingValueView(colors: colors)
            default: CropFrameCornersView(colors: colors)
            }
        }
        .frame(width: 300)
    }
}

private struct MagneticLeanView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset = CGSize.zero
    @State private var demo = 0
    private var primary: Color { colors.first ?? .blue }

    var body: some View {
        VStack(spacing: 18) {
            Text("Move o ponteiro, o botão inclina")
                .font(.subheadline.weight(.semibold))
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
                    .frame(width: 272, height: 150)
                Capsule()
                    .fill(primary)
                    .frame(width: 168, height: 56)
                    .overlay {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.up.right")
                            Text("Continuar").fontWeight(.bold)
                        }
                        .foregroundStyle(.white)
                        .offset(x: offset.width * 0.43, y: offset.height * 0.43)
                    }
                    .offset(offset)
                    .shadow(color: primary.opacity(0.35), radius: 14, y: 8)
            }
            .onContinuousHover { phase in
                guard !reduceMotion else { return }
                switch phase {
                case .active(let point):
                    let dx = min(max(point.x - 136, -70), 70)
                    let dy = min(max(point.y - 75, -42), 42)
                    withAnimation(PhysicsSpring.follow) {
                        offset = CGSize(width: dx * 0.35, height: dy * 0.35)
                    }
                case .ended:
                    withAnimation(PhysicsSpring.settle) { offset = .zero }
                }
            }
            .onTapGesture { demo += 1 }
        }
        .task(id: demo) {
            guard !reduceMotion else { return }
            try? await Task.sleep(for: .milliseconds(350))
            withAnimation(PhysicsSpring.follow) { offset = CGSize(width: 24, height: -13) }
            try? await Task.sleep(for: .milliseconds(650))
            withAnimation(PhysicsSpring.follow) { offset = CGSize(width: -22, height: 12) }
            try? await Task.sleep(for: .milliseconds(650))
            withAnimation(PhysicsSpring.settle) { offset = .zero }
        }
    }
}

private struct StretchingBottomBarView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selected = 0
    @State private var leadX: CGFloat = 0
    @State private var trailX: CGFloat = 0
    @State private var demo = 0
    private let icons = ["house.fill", "magnifyingglass", "heart.fill", "person.fill"]
    private var primary: Color { colors.first ?? .blue }
    private var slot: CGFloat { 62 }

    var body: some View {
        VStack(spacing: 20) {
            Text("A pílula estica entre as abas")
                .font(.subheadline.weight(.semibold))
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.07)).frame(width: slot * 4 + 16, height: 64)
                Capsule()
                    .fill(primary.opacity(0.18))
                    .frame(width: slot + abs(leadX - trailX), height: 48)
                    .offset(x: 8 + min(leadX, trailX))
                HStack(spacing: 0) {
                    ForEach(icons.indices, id: \.self) { index in
                        Button {
                            select(index)
                        } label: {
                            Image(systemName: icons[index])
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(selected == index ? primary : Color.secondary)
                                .frame(width: slot, height: 64)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 8)
            }
        }
        .task(id: demo) {
            guard !reduceMotion else { return }
            for index in [2, 3, 1, 0] {
                try? await Task.sleep(for: .milliseconds(700))
                select(index)
            }
        }
    }

    private func select(_ index: Int) {
        selected = index
        let target = CGFloat(index) * slot
        if reduceMotion {
            leadX = target
            trailX = target
            return
        }
        withAnimation(PhysicsSpring.lead) { leadX = target }
        withAnimation(PhysicsSpring.trail) { trailX = target }
    }
}

private struct GlidingTooltipView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var active = 0
    @State private var demo = 0
    private let items = [("paintpalette.fill", "Paleta"), ("wand.and.stars", "Animar"), ("square.and.arrow.up", "Exportar")]
    private var primary: Color { colors.first ?? .blue }

    var body: some View {
        VStack(spacing: 14) {
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(primary)
                    .frame(width: 92, height: 34)
                    .overlay {
                        Text(items[active].1)
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .contentTransition(.opacity)
                    }
                    .offset(x: CGFloat(active) * 92)
            }
            .frame(width: 276, alignment: .leading)
            HStack(spacing: 0) {
                ForEach(items.indices, id: \.self) { index in
                    Button {
                        withAnimation(reduceMotion ? nil : PhysicsSpring.soft) { active = index }
                    } label: {
                        Image(systemName: items[index].0)
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(active == index ? primary : Color.secondary)
                            .frame(width: 92, height: 52)
                            .background(Color.primary.opacity(active == index ? 0.08 : 0.04), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            Text("Uma superfície só, deslizando")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .task(id: demo) {
            guard !reduceMotion else { return }
            for index in [1, 2, 0] {
                try? await Task.sleep(for: .milliseconds(750))
                withAnimation(PhysicsSpring.soft) { active = index }
            }
        }
        .onTapGesture { demo += 1 }
    }
}

private struct SquashingSliderView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var value: CGFloat = 0.32
    @State private var squash: CGFloat = 0
    @State private var demo = 0
    private var primary: Color { colors.first ?? .blue }
    private var secondary: Color { colors.dropFirst().first ?? .teal }

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Volume").font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(Int(value * 100))%")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(primary)
            }
            GeometryReader { geo in
                let width = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.09)).frame(height: 14)
                    Capsule()
                        .fill(LinearGradient(colors: [primary, secondary], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(14, width * value), height: 14)
                    Circle()
                        .fill(primary)
                        .frame(width: 34, height: 34)
                        .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 2))
                        .scaleEffect(x: 1 + squash, y: 1 - squash * 0.55)
                        .offset(x: width * value - 17)
                        .shadow(color: primary.opacity(0.35), radius: 8, y: 4)
                }
                .frame(height: 44)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            let next = min(max(drag.location.x / width, 0), 1)
                            squash = reduceMotion ? 0 : min(abs(next - value) * 2.4, 0.42)
                            value = next
                        }
                        .onEnded { _ in
                            withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { squash = 0 }
                        }
                )
            }
            .frame(height: 44)
            Text("Arraste rápido: o botão achata")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 8)
        .task(id: demo) {
            guard !reduceMotion else { return }
            try? await Task.sleep(for: .milliseconds(350))
            withAnimation(PhysicsSpring.follow) { value = 0.86; squash = 0.34 }
            try? await Task.sleep(for: .milliseconds(520))
            withAnimation(PhysicsSpring.settle) { squash = 0 }
            try? await Task.sleep(for: .milliseconds(650))
            withAnimation(PhysicsSpring.follow) { value = 0.32; squash = 0.3 }
            try? await Task.sleep(for: .milliseconds(520))
            withAnimation(PhysicsSpring.settle) { squash = 0 }
        }
    }
}

private struct PullCordThemeView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dark = false
    @State private var pull: CGFloat = 0
    @State private var demo = 0
    private var primary: Color { colors.first ?? .blue }

    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(dark ? Color.black.opacity(0.82) : Color.primary.opacity(0.05))
                .frame(width: 272, height: 190)
            VStack(spacing: 10) {
                Spacer()
                Image(systemName: dark ? "moon.fill" : "sun.max.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(dark ? Color.yellow : primary)
                    .contentTransition(.symbolEffect(.replace))
                Text(dark ? "Boa noite" : "Bom dia")
                    .font(.headline)
                    .foregroundStyle(dark ? Color.white : Color.primary)
                Text("Puxe a cordinha")
                    .font(.caption)
                    .foregroundStyle(dark ? Color.white.opacity(0.7) : Color.secondary)
                Spacer().frame(height: 18)
            }
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.secondary.opacity(0.55))
                    .frame(width: 2, height: 62 + pull)
                Circle()
                    .fill(primary)
                    .frame(width: 22, height: 22)
                    .overlay(Circle().stroke(.white.opacity(0.65), lineWidth: 2))
                    .shadow(color: primary.opacity(0.4), radius: 7, y: 3)
            }
            .offset(x: 96)
            .gesture(
                DragGesture()
                    .onChanged { drag in
                        pull = min(max(drag.translation.height, 0), 54)
                    }
                    .onEnded { _ in
                        if pull > 30 {
                            withAnimation(reduceMotion ? nil : PhysicsSpring.soft) { dark.toggle() }
                        }
                        withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { pull = 0 }
                    }
            )
        }
        .task(id: demo) {
            guard !reduceMotion else { return }
            try? await Task.sleep(for: .milliseconds(450))
            withAnimation(PhysicsSpring.follow) { pull = 46 }
            try? await Task.sleep(for: .milliseconds(420))
            withAnimation(PhysicsSpring.soft) { dark = true }
            withAnimation(PhysicsSpring.settle) { pull = 0 }
            try? await Task.sleep(for: .milliseconds(1100))
            withAnimation(PhysicsSpring.follow) { pull = 46 }
            try? await Task.sleep(for: .milliseconds(420))
            withAnimation(PhysicsSpring.soft) { dark = false }
            withAnimation(PhysicsSpring.settle) { pull = 0 }
        }
        .onTapGesture { demo += 1 }
    }
}

private struct MentionRiseView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false
    @State private var picked: String?
    @State private var demo = 0
    private let people = [("Ana Prado", "ana"), ("Bruno Reis", "bruno"), ("Cecília Melo", "cecilia")]
    private var primary: Color { colors.first ?? .blue }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if shown {
                VStack(spacing: 4) {
                    ForEach(Array(people.enumerated()), id: \.offset) { index, person in
                        Button {
                            withAnimation(reduceMotion ? nil : PhysicsSpring.settle) {
                                picked = person.1
                                shown = false
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(primary.opacity(0.16))
                                    .frame(width: 32, height: 32)
                                    .overlay(Text(String(person.0.prefix(1))).font(.caption.bold()).foregroundStyle(primary))
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(person.0).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                    Text("@\(person.1)").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 12)
                            .frame(height: 48)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .opacity(shown ? 1 : 0)
                        .offset(y: shown ? 0 : 10)
                        .animation(reduceMotion ? nil : PhysicsSpring.settle.delay(Double(index) * 0.045), value: shown)
                    }
                }
                .padding(6)
                .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
            HStack(spacing: 8) {
                Text(picked.map { "Oi @\($0), olha isso" } ?? "Oi @")
                    .font(.subheadline)
                Spacer()
                Image(systemName: "paperplane.fill").foregroundStyle(primary)
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background(Color.primary.opacity(0.07), in: Capsule())
            .onTapGesture {
                picked = nil
                withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { shown.toggle() }
            }
        }
        .task(id: demo) {
            guard !reduceMotion else { shown = true; return }
            try? await Task.sleep(for: .milliseconds(400))
            withAnimation(PhysicsSpring.settle) { shown = true }
        }
    }
}

private struct CharacterRingView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var count = 96
    @State private var shake: CGFloat = 0
    @State private var demo = 0
    private let limit = 140
    private var primary: Color { colors.first ?? .blue }
    private var fraction: CGFloat { min(CGFloat(count) / CGFloat(limit), 1) }
    private var ringColor: Color { fraction > 0.97 ? .red : (fraction > 0.85 ? .orange : primary) }

    var body: some View {
        VStack(spacing: 18) {
            Text("Escreva sem estourar o limite")
                .font(.subheadline.weight(.semibold))
            HStack(spacing: 18) {
                ZStack {
                    Circle().stroke(Color.primary.opacity(0.1), lineWidth: 9)
                    Circle()
                        .trim(from: 0, to: fraction)
                        .stroke(ringColor, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(limit - count)")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(ringColor)
                }
                .frame(width: 92, height: 92)
                .offset(x: shake)
                VStack(spacing: 10) {
                    Button("Digitar mais") {
                        add(18)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(primary)
                    Button("Apagar") {
                        withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { count = max(0, count - 24) }
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .task(id: demo) {
            guard !reduceMotion else { return }
            try? await Task.sleep(for: .milliseconds(450))
            add(30)
            try? await Task.sleep(for: .milliseconds(800))
            add(30)
            try? await Task.sleep(for: .milliseconds(1000))
            withAnimation(PhysicsSpring.settle) { count = 96 }
        }
        .onTapGesture { demo += 1 }
    }

    private func add(_ amount: Int) {
        if count + amount > limit {
            withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { count = limit }
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.05).repeatCount(5, autoreverses: true)) { shake = 5 }
            Task {
                try? await Task.sleep(for: .milliseconds(300))
                shake = 0
            }
        } else {
            withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { count += amount }
        }
    }
}

private struct RollingPriceView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var yearly = false
    @State private var demo = 0
    private var primary: Color { colors.first ?? .blue }

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Capsule().fill(Color.primary.opacity(0.07)).frame(width: 228, height: 48)
                Capsule()
                    .fill(primary)
                    .frame(width: 110, height: 38)
                    .offset(x: yearly ? 55 : -55)
                HStack(spacing: 0) {
                    Text("Mensal").frame(width: 110)
                    Text("Anual").frame(width: 110)
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)
            }
            .onTapGesture {
                withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { yearly.toggle() }
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("R$")
                    .font(.title3.bold())
                    .foregroundStyle(.secondary)
                Text(yearly ? "24" : "29")
                    .font(.system(size: 54, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: yearly ? 24 : 29))
                Text("/mês")
                    .foregroundStyle(.secondary)
            }
            Text(yearly ? "Economize 17% no plano anual" : "Cancele quando quiser")
                .font(.caption.weight(.semibold))
                .foregroundStyle(primary)
                .contentTransition(.opacity)
                .scaleEffect(yearly ? 1 : 0.94)
        }
        .animation(reduceMotion ? nil : PhysicsSpring.settle, value: yearly)
        .task(id: demo) {
            guard !reduceMotion else { return }
            try? await Task.sleep(for: .milliseconds(650))
            withAnimation(PhysicsSpring.settle) { yearly = true }
            try? await Task.sleep(for: .milliseconds(1300))
            withAnimation(PhysicsSpring.settle) { yearly = false }
        }
    }
}

private struct ListStretchRefreshView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pull: CGFloat = 0
    @State private var refreshing = false
    @State private var spin: Double = 0
    @State private var demo = 0
    @State private var nextID = 0
    @State private var poolIndex = 0
    @State private var entries: [Entry] = [
        Entry(id: 1, icon: "photo.fill", title: "Foto da Luna no parque", detail: "há 12 min"),
        Entry(id: 2, icon: "message.fill", title: "Ana Prado respondeu", detail: "há 32 min"),
        Entry(id: 3, icon: "paintpalette.fill", title: "Paleta Azul Névoa salva", detail: "há 1 h"),
        Entry(id: 4, icon: "bell.fill", title: "Lembrete de revisão", detail: "há 2 h")
    ]
    private let pool: [(String, String, String)] = [
        ("sparkles", "Novidade na sua lista", "agora"),
        ("heart.fill", "Alguém curtiu sua foto", "agora"),
        ("envelope.fill", "Mensagem nova chegou", "agora"),
        ("star.fill", "Item em destaque para você", "agora")
    ]
    private var primary: Color { colors.first ?? .blue }
    private var progress: CGFloat { min(pull / 48, 1) }

    private struct Entry: Identifiable {
        let id: Int
        let icon: String
        let title: String
        let detail: String
    }

    var body: some View {
        VStack(spacing: 14) {
            Text("Puxe a lista para atualizar")
                .font(.subheadline.weight(.semibold))
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
                VStack(spacing: 8) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        HStack(spacing: 10) {
                            Circle()
                                .fill(primary.opacity(0.16))
                                .frame(width: 32, height: 32)
                                .overlay {
                                    Image(systemName: entry.icon)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(primary)
                                }
                            VStack(alignment: .leading, spacing: 1) {
                                Text(entry.title)
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                Text(entry.detail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 12)
                        .frame(height: 44)
                        .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .transition(.asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .opacity))
                        .animation(reduceMotion ? nil : PhysicsSpring.settle.delay(Double(index) * 0.07), value: entries.map(\.id))
                    }
                }
                .padding(10)
                .offset(y: pull)
                ZStack {
                    Circle()
                        .stroke(Color.primary.opacity(0.12), lineWidth: 4)
                    Circle()
                        .trim(from: 0, to: refreshing ? 0.72 : progress)
                        .stroke(primary, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(refreshing ? spin : -90))
                    if !refreshing {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(primary)
                            .opacity(progress > 0.95 ? 0.25 : 1)
                    }
                }
                .frame(width: 32, height: 32)
                .opacity(min(pull / 22, 1))
                .offset(y: max(0, (pull - 36) / 2) + 6)
            }
            .frame(width: 272, height: 228)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 6)
                    .onChanged { drag in
                        guard !refreshing else { return }
                        let raw = max(drag.translation.height, 0)
                        pull = 88 * raw / (raw + 56)
                    }
                    .onEnded { _ in
                        guard !refreshing else { return }
                        if pull >= 48 {
                            refresh()
                        } else {
                            withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { pull = 0 }
                        }
                    }
            )
            .onTapGesture { demo += 1 }
        }
        .task(id: demo) {
            if reduceMotion {
                insertFresh()
                pull = 0
                return
            }
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled, !refreshing else { return }
            withAnimation(PhysicsSpring.follow) { pull = 64 }
            try? await Task.sleep(for: .milliseconds(550))
            guard !Task.isCancelled else { return }
            refresh()
        }
    }

    private func refresh() {
        guard !refreshing else { return }
        if reduceMotion {
            insertFresh()
            pull = 0
            return
        }
        refreshing = true
        withAnimation(PhysicsSpring.settle) { pull = 52 }
        withAnimation(.linear(duration: 0.75).repeatForever(autoreverses: false)) { spin = 360 }
        Task {
            try? await Task.sleep(for: .milliseconds(950))
            withAnimation(PhysicsSpring.settle) { insertFresh() }
            refreshing = false
            spin = 0
            withAnimation(PhysicsSpring.settle) { pull = 0 }
        }
    }

    private func insertFresh() {
        var fresh: [Entry] = []
        for _ in 0..<2 {
            let item = pool[poolIndex % pool.count]
            poolIndex += 1
            nextID -= 1
            fresh.append(Entry(id: nextID, icon: item.0, title: item.1, detail: item.2))
        }
        entries = Array((fresh + entries).prefix(4))
    }
}

private struct CropFrameCornersView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var crop = CGRect(x: 36, y: 28, width: 200, height: 148)
    @State private var mode = 0
    @State private var dragStart: CGRect?
    private let photoW: CGFloat = 272
    private let photoH: CGFloat = 204
    private let minSide: CGFloat = 72
    private let corners: [(dx: CGFloat, dy: CGFloat)] = [(-1, -1), (1, -1), (-1, 1), (1, 1)]
    private var primary: Color { colors.first ?? .blue }
    private var secondary: Color { colors.dropFirst().first ?? .teal }
    private var tertiary: Color { colors.dropFirst(2).first ?? .orange }
    private var modeLabel: String { mode == 1 ? "Quadrado" : (mode == 2 ? "4:5" : "Livre") }
    private var ratio: CGFloat? { mode == 1 ? 1 : (mode == 2 ? 0.8 : nil) }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                LinearGradient(colors: [secondary, primary], startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle()
                    .fill(Color.white.opacity(0.85))
                    .frame(width: 44, height: 44)
                    .position(x: 216, y: 48)
                Capsule()
                    .fill(Color.white.opacity(0.35))
                    .frame(width: 86, height: 20)
                    .position(x: 78, y: 44)
                Capsule()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 54, height: 14)
                    .position(x: 118, y: 66)
                Ellipse()
                    .fill(tertiary.opacity(0.55))
                    .frame(width: 300, height: 130)
                    .position(x: 56, y: 198)
                Ellipse()
                    .fill(primary.opacity(0.45))
                    .frame(width: 280, height: 120)
                    .position(x: 226, y: 210)
                Path { path in
                    path.addRect(CGRect(x: 0, y: 0, width: photoW, height: photoH))
                    path.addRect(crop)
                }
                .fill(Color.black.opacity(0.45), style: FillStyle(eoFill: true))
                Path { path in
                    path.move(to: CGPoint(x: crop.minX + crop.width / 3, y: crop.minY))
                    path.addLine(to: CGPoint(x: crop.minX + crop.width / 3, y: crop.maxY))
                    path.move(to: CGPoint(x: crop.minX + crop.width * 2 / 3, y: crop.minY))
                    path.addLine(to: CGPoint(x: crop.minX + crop.width * 2 / 3, y: crop.maxY))
                    path.move(to: CGPoint(x: crop.minX, y: crop.minY + crop.height / 3))
                    path.addLine(to: CGPoint(x: crop.maxX, y: crop.minY + crop.height / 3))
                    path.move(to: CGPoint(x: crop.minX, y: crop.minY + crop.height * 2 / 3))
                    path.addLine(to: CGPoint(x: crop.maxX, y: crop.minY + crop.height * 2 / 3))
                }
                .stroke(Color.white.opacity(0.55), lineWidth: 1)
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .stroke(Color.white, lineWidth: 2)
                    .frame(width: crop.width, height: crop.height)
                    .position(x: crop.midX, y: crop.midY)
                ForEach(corners.indices, id: \.self) { index in
                    bracketPath(dx: corners[index].dx, dy: corners[index].dy)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .shadow(color: Color.black.opacity(0.35), radius: 3, y: 1)
                }
                ForEach(corners.indices, id: \.self) { index in
                    Circle()
                        .fill(Color.white.opacity(0.001))
                        .frame(width: 46, height: 46)
                        .position(cornerPoint(dx: corners[index].dx, dy: corners[index].dy))
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { drag in
                                    dragCorner(dx: corners[index].dx, dy: corners[index].dy, translation: drag.translation)
                                }
                                .onEnded { _ in dragStart = nil }
                        )
                }
            }
            .frame(width: photoW, height: photoH)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .contentShape(Rectangle())
            .onTapGesture { cycleAspect() }
            HStack(spacing: 8) {
                Text(modeLabel)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(primary)
                    .contentTransition(.opacity)
                    .animation(reduceMotion ? nil : PhysicsSpring.fade, value: mode)
                Spacer()
                Text("Arraste os cantos, toque muda a proporção")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(width: photoW)
        }
        .task {
            if reduceMotion {
                crop = CGRect(x: 36, y: 28, width: 200, height: 148)
                return
            }
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            withAnimation(PhysicsSpring.follow) {
                crop = CGRect(x: 36, y: 28, width: 148, height: 108)
            }
            try? await Task.sleep(for: .milliseconds(750))
            guard !Task.isCancelled else { return }
            withAnimation(PhysicsSpring.settle) {
                crop = CGRect(x: 36, y: 28, width: 200, height: 148)
            }
        }
    }

    private func cornerPoint(dx: CGFloat, dy: CGFloat) -> CGPoint {
        CGPoint(x: dx < 0 ? crop.minX : crop.maxX, y: dy < 0 ? crop.minY : crop.maxY)
    }

    private func bracketPath(dx: CGFloat, dy: CGFloat) -> Path {
        let point = cornerPoint(dx: dx, dy: dy)
        return Path { path in
            path.move(to: CGPoint(x: point.x - dx * 15, y: point.y))
            path.addLine(to: point)
            path.addLine(to: CGPoint(x: point.x, y: point.y - dy * 15))
        }
    }

    private func dragCorner(dx: CGFloat, dy: CGFloat, translation: CGSize) {
        let start = dragStart ?? crop
        if dragStart == nil { dragStart = crop }
        let anchor = CGPoint(x: dx < 0 ? start.maxX : start.minX, y: dy < 0 ? start.maxY : start.minY)
        let moving = CGPoint(
            x: (dx < 0 ? start.minX : start.maxX) + translation.width,
            y: (dy < 0 ? start.minY : start.maxY) + translation.height
        )
        let maxW = dx < 0 ? anchor.x : photoW - anchor.x
        let maxH = dy < 0 ? anchor.y : photoH - anchor.y
        var width = min(max(abs(moving.x - anchor.x), minSide), maxW)
        var height = min(max(abs(moving.y - anchor.y), minSide), maxH)
        if let ratio {
            height = width / ratio
            if height > maxH {
                height = maxH
                width = height * ratio
            }
            if height < minSide {
                height = minSide
                width = min(height * ratio, maxW)
                height = width / ratio
            }
        }
        crop = CGRect(
            x: dx < 0 ? anchor.x - width : anchor.x,
            y: dy < 0 ? anchor.y - height : anchor.y,
            width: width,
            height: height
        )
    }

    private func cycleAspect() {
        mode = (mode + 1) % 3
        let center = CGPoint(x: crop.midX, y: crop.midY)
        var size = crop.size
        switch mode {
        case 1:
            let side = min(crop.width, crop.height)
            size = CGSize(width: side, height: side)
        case 2:
            let width = min(crop.width, crop.height * 0.8)
            size = CGSize(width: width, height: width / 0.8)
        default:
            size = CGSize(width: 216, height: 160)
        }
        let x = min(max(center.x - size.width / 2, 0), photoW - size.width)
        let y = min(max(center.y - size.height / 2, 0), photoH - size.height)
        withAnimation(reduceMotion ? nil : PhysicsSpring.settle) {
            crop = CGRect(x: x, y: y, width: size.width, height: size.height)
        }
    }
}

private struct GlidingValueView: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var axisX = SmoothValueState(value: 0.18)
    @State private var axisY = SmoothValueState(value: 0.72)
    @State private var trail: [CGPoint] = []
    @State private var lastFrame: Date?
    @State private var demo = 0
    @State private var userInterrupted = false
    private let fieldW: CGFloat = 272
    private let fieldH: CGFloat = 168
    private var primary: Color { colors.first ?? .blue }
    private var secondary: Color { colors.dropFirst().first ?? .teal }
    private var settled: Bool {
        SmoothValueMath.isSettled(axisX) && SmoothValueMath.isSettled(axisY)
    }
    private var point: CGPoint {
        CGPoint(x: CGFloat(axisX.value) * fieldW, y: CGFloat(axisY.value) * fieldH)
    }
    private var targetPoint: CGPoint {
        CGPoint(x: CGFloat(axisX.target) * fieldW, y: CGFloat(axisY.target) * fieldH)
    }
    private var speed: Double {
        min((axisX.velocity * axisX.velocity + axisY.velocity * axisY.velocity).squareRoot() / 2.4, 1)
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Mude o alvo no meio do caminho")
                        .font(.subheadline.weight(.semibold))
                    Text("Posição e velocidade são herdadas, sem tranco")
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
            .frame(width: fieldW)
            .contentShape(Rectangle())
            .onTapGesture { replay() }
            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: settled)) { context in
                field
                    .onChange(of: context.date) { _, date in
                        advance(to: date)
                    }
            }
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(Int((axisX.value * 100).rounded()))")
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(primary)
                    Text("valor, alvo \(Int((axisX.target * 100).rounded()))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 5) {
                    Text("velocidade")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.primary.opacity(0.09)).frame(width: 92, height: 8)
                        Capsule().fill(secondary).frame(width: CGFloat(max(8, 92 * speed)), height: 8)
                    }
                }
            }
            .frame(width: fieldW)
        }
        .task(id: demo) {
            await runDemo()
        }
    }

    private var field: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.primary.opacity(0.05))
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                }
            ForEach(Array(trail.enumerated()), id: \.offset) { index, past in
                let fade = Double(index + 1) / Double(max(trail.count, 1))
                Circle()
                    .fill(primary.opacity(0.05 + 0.22 * fade))
                    .frame(width: CGFloat(4 + 7 * fade), height: CGFloat(4 + 7 * fade))
                    .position(past)
            }
            Circle()
                .stroke(secondary, style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                .frame(width: 30, height: 30)
                .position(targetPoint)
            Circle()
                .fill(secondary)
                .frame(width: 6, height: 6)
                .position(targetPoint)
            Circle()
                .fill(primary)
                .frame(width: 24, height: 24)
                .overlay(Circle().stroke(.white.opacity(0.75), lineWidth: 2))
                .shadow(color: primary.opacity(0.45), radius: 10, y: 4)
                .position(point)
        }
        .frame(width: fieldW, height: fieldH)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    userInterrupted = true
                    retarget(to: drag.location)
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Valor deslizando até o alvo")
        .accessibilityValue("\(Int((axisX.value * 100).rounded())) de 100, alvo \(Int((axisX.target * 100).rounded()))")
        .accessibilityHint("Arraste ou toque para mudar o alvo")
    }

    private func replay() {
        userInterrupted = false
        trail = []
        axisX = SmoothValueState(value: 0.18)
        axisY = SmoothValueState(value: 0.72)
        lastFrame = nil
        demo += 1
    }

    private func retarget(to location: CGPoint) {
        let nextX = Double(min(max(location.x / fieldW, 0.04), 0.96))
        let nextY = Double(min(max(location.y / fieldH, 0.08), 0.92))
        if reduceMotion {
            axisX = SmoothValueMath.snapped(axisX, to: nextX)
            axisY = SmoothValueMath.snapped(axisY, to: nextY)
            trail = []
            return
        }
        axisX = SmoothValueMath.retargeted(axisX, to: nextX)
        axisY = SmoothValueMath.retargeted(axisY, to: nextY)
    }

    private func advance(to date: Date) {
        guard !reduceMotion, !settled else {
            lastFrame = date
            return
        }
        let dt = min(lastFrame.map { date.timeIntervalSince($0) } ?? (1.0 / 60.0), 1.0 / 30.0)
        lastFrame = date
        let before = point
        axisX = SmoothValueMath.stepped(axisX, dt: dt)
        axisY = SmoothValueMath.stepped(axisY, dt: dt)
        let moved = hypot(point.x - before.x, point.y - before.y)
        if moved > 1.5 {
            trail.append(before)
            if trail.count > 26 {
                trail.removeFirst(trail.count - 26)
            }
        }
        if settled {
            trail = []
        }
    }

    private func runDemo() async {
        if reduceMotion {
            axisX = SmoothValueMath.snapped(axisX, to: 0.5)
            axisY = SmoothValueMath.snapped(axisY, to: 0.45)
            return
        }
        let waypoints: [(CGFloat, CGFloat)] = [(0.85, 0.25), (0.3, 0.32), (0.8, 0.78), (0.5, 0.45)]
        try? await Task.sleep(for: .milliseconds(400))
        for waypoint in waypoints {
            guard !Task.isCancelled, !userInterrupted else { return }
            retarget(to: CGPoint(x: waypoint.0 * fieldW, y: waypoint.1 * fieldH))
            try? await Task.sleep(for: .milliseconds(300))
        }
    }
}
