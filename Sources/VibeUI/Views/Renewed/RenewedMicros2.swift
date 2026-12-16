import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct RenewedLoadMorePaginationView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var visible = 3
    @State private var loading = false
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let total = 9
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { loading = true }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { visible += 3; loading = false }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 8) {
            ForEach(0..<visible, id: \.self) { i in
                HStack(spacing: 12) {
                    Circle().fill([c0, c1, c2, c3][i % 4].opacity(0.2)).frame(width: 36, height: 36)
                        .overlay { Image(systemName: "doc.fill").font(.caption).foregroundStyle([c0, c1, c2, c3][i % 4]) }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Report \(i + 1)").font(.subheadline.bold())
                        Text("Updated \(i + 1) days ago").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 14)
                .frame(height: 50)
                .background(surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .transition(.move(edge: .bottom).combined(with: .opacity)
                    .animation(reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.4, dampingFraction: 0.85).delay(Double(i % 3) * 0.06)))
            }
            if visible < total {
                Button {
                    loading = true
                    Task { @MainActor in
                        try? await Task.sleep(for: .seconds(0.9))
                        withAnimation(anim) { visible = min(total, visible + 3); loading = false }
                    }
                } label: {
                    HStack(spacing: 8) {
                        if loading { ProgressView().controlSize(.small).tint(c0) }
                        Text(loading ? "Loading" : "Load more").font(.headline)
                    }
                    .foregroundStyle(c0)
                    .frame(width: 180, height: 48)
                    .background(c0.opacity(0.12), in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(loading)
                .accessibilityLabel(L10n.string("micro.a11y.load_more", language: AppLanguage.detectFromSystem()))
            } else {
                Label("All caught up", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.bold()).foregroundStyle(c0)
                    .frame(height: 48)
                    .transition(.opacity)
            }
            Text("\(visible) of \(total) shown").font(.caption).foregroundStyle(.secondary)
                .contentTransition(.numericText()).animation(anim, value: visible)
        }
    }
}

struct RenewedStorageQuotaSegmentsView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var selected = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var categories: [(String, Color, Double)] {
        [("Photos", c0, 42), ("Apps", c1, 28), ("Media", c2, 18), ("Other", c3, 12)]
    }
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { selected = 1 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { selected = 2 }
            }
    }

    private var previewContent: some View {

        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text("Storage").font(.headline)
                Spacer()
                Text("100 GB of 128 GB").font(.subheadline).foregroundStyle(.secondary)
            }
            HStack(spacing: 3) {
                ForEach(categories.indices, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(categories[i].1.opacity(selected == i ? 1 : 0.45))
                        .frame(width: 248 * categories[i].2 / 100 - 3, height: selected == i ? 26 : 16)
                }
            }
            .frame(width: 248, height: 26)
            .animation(anim, value: selected)
            ForEach(categories.indices, id: \.self) { i in
                Button {
                    withAnimation(anim) { selected = i }
                } label: {
                    HStack(spacing: 10) {
                        Circle().fill(categories[i].1).frame(width: 12, height: 12)
                        Text(categories[i].0).font(.subheadline.bold())
                        Spacer()
                        Text("\(Int(categories[i].2)) GB").font(.subheadline.monospacedDigit())
                            .foregroundStyle(selected == i ? c0 : .secondary)
                        if selected == i {
                            Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(c0)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 46)
                    .background(selected == i ? surface : Color.clear, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.format("micro.a11y.storage", language: AppLanguage.detectFromSystem(), categories[i].0, Int(categories[i].2)))
                .accessibilityAddTraits(selected == i ? [.isButton, .isSelected] : .isButton)
            }
            Text("\(categories[selected].0) uses \(Int(categories[selected].2)) percent of the plan.")
                .font(.caption).foregroundStyle(.secondary)
                .contentTransition(.opacity).animation(anim, value: selected)
        }
        .padding(20)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedLongPressReactionPickerView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var showPicker = false
    @State private var reaction: String? = nil
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let options = [("heart.fill", "Love"), ("hand.thumbsup.fill", "Like"), ("star.fill", "Star"), ("hands.clap.fill", "Applause"), ("lightbulb.fill", "Insightful")]
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { showPicker = true }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { reaction = "heart.fill"; showPicker = false }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 18) {
            ZStack {
                if showPicker {
                    HStack(spacing: 6) {
                        ForEach(options.indices, id: \.self) { i in
                            Button {
                                withAnimation(anim) { reaction = options[i].0; showPicker = false }
                            } label: {
                                Image(systemName: options[i].0)
                                    .font(.title3).foregroundStyle([c0, c1, c2, c3, c0][i])
                                    .frame(width: 48, height: 48)
                                    .background(surface, in: Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(L10n.format("micro.a11y.react_with", language: AppLanguage.detectFromSystem(), options[i].1))
                            .transition(.scale(scale: 0.4).combined(with: .opacity)
                                .animation(reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.35, dampingFraction: 0.7).delay(Double(i) * 0.04)))
                        }
                    }
                    .padding(8)
                    .background(backgroundColor, in: Capsule())
                    .shadow(color: .black.opacity(0.18), radius: 14, y: 6)
                }
            }
            .frame(height: 64)
            HStack(spacing: 12) {
                Circle().fill(c1.opacity(0.25)).frame(width: 44, height: 44)
                    .overlay { Text("AL").font(.caption.bold()).foregroundStyle(c1) }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ana Lima").font(.subheadline.bold())
                    Text("Shipped the new onboarding today.").font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(16)
            .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            HStack(spacing: 8) {
                    Image(systemName: reaction ?? "heart")
                        .foregroundStyle(reaction == nil ? .secondary : c0)
                        .contentTransition(.symbolEffect(.replace))
                        .symbolEffect(.bounce, value: reaction)
                    Text(reaction == nil ? "React" : "Reacted").font(.headline)
                        .foregroundStyle(reaction == nil ? .secondary : c0)
                }
                .frame(width: 150, height: 48)
                .background(reaction == nil ? surface : c0.opacity(0.14), in: Capsule())
            .contentShape(Capsule())
            .gesture(
                LongPressGesture(minimumDuration: 0.4)
                    .exclusively(before: TapGesture())
                    .onEnded { value in
                        withAnimation(anim) {
                            switch value {
                            case .first: showPicker = true
                            case .second: reaction = reaction == nil ? "heart.fill" : nil
                            }
                        }
                    }
            )
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(L10n.string("micro.a11y.react", language: AppLanguage.detectFromSystem()))
            .accessibilityHint(L10n.string("micro.a11y.long_press", language: AppLanguage.detectFromSystem()))
            .accessibilityAction(named: "Choose reaction") { withAnimation(anim) { showPicker = true } }
            Text("Tap for heart, hold for more").font(.caption).foregroundStyle(.secondary)
        }
    }
}

struct RenewedPhotoGalleryPagerView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var index = 0
    @State private var dragX: CGFloat = 0
    @State private var zoomed = false
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let photos = [("mountain.2.fill", "Andes at dawn"), ("water.waves", "Coastline"), ("tree.fill", "Forest trail"), ("building.2.fill", "Old town")]
    var photoColors: [Color] { [c0, c1, c2, c3] }
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { index = 1 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { index = 2 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 14) {
            ZStack(alignment: .topTrailing) {
                HStack(spacing: 0) {
                    ForEach(photos.indices, id: \.self) { i in
                        ZStack(alignment: .bottomLeading) {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(photoColors[i].opacity(0.28))
                            Image(systemName: photos[i].0)
                                .font(.system(size: 64)).foregroundStyle(photoColors[i])
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .scaleEffect(zoomed && i == index ? 1.7 : 1)
                            Text(photos[i].1).font(.headline)
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(.ultraThinMaterial, in: Capsule())
                                .padding(14)
                        }
                        .frame(width: 292, height: 210)
                    }
                }
                .offset(x: -CGFloat(index) * 292 + dragX)
                .frame(width: 292, height: 210)
                .clipped()
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 14)
                        .onChanged { value in if !zoomed { dragX = value.translation.width } }
                        .onEnded { value in
                            withAnimation(anim) {
                                if value.translation.width < -60 { index = min(3, index + 1) }
                                if value.translation.width > 60 { index = max(0, index - 1) }
                                dragX = 0
                            }
                        }
                )
                .simultaneousGesture(
                    TapGesture(count: 2).onEnded { withAnimation(anim) { zoomed.toggle() } }
                )
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(L10n.format("micro.a11y.photo_of", language: AppLanguage.detectFromSystem(), index + 1, photos[index].1))
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: withAnimation(anim) { index = min(3, index + 1); zoomed = false }
                    case .decrement: withAnimation(anim) { index = max(0, index - 1); zoomed = false }
                    @unknown default: break
                    }
                }
                Text("\(index + 1) / 4").font(.caption.bold().monospacedDigit())
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(12)
                    .contentTransition(.numericText()).animation(anim, value: index)
            }
            HStack(spacing: 16) {
                Button {
                    withAnimation(anim) { index = max(0, index - 1); zoomed = false }
                } label: {
                    Image(systemName: "chevron.left").frame(width: 44, height: 44)
                        .background(surface, in: Circle())
                }
                .buttonStyle(.plain).disabled(index == 0)
                .accessibilityLabel(L10n.string("micro.a11y.previous_photo", language: AppLanguage.detectFromSystem()))
                HStack(spacing: 7) {
                    ForEach(0..<4, id: \.self) { i in
                        Capsule().fill(i == index ? c0 : surface)
                            .frame(width: i == index ? 22 : 8, height: 8)
                    }
                }
                .animation(anim, value: index)
                Button {
                    withAnimation(anim) { index = min(3, index + 1); zoomed = false }
                } label: {
                    Image(systemName: "chevron.right").frame(width: 44, height: 44)
                        .background(surface, in: Circle())
                }
                .buttonStyle(.plain).disabled(index == 3)
                .accessibilityLabel(L10n.string("micro.a11y.next_photo", language: AppLanguage.detectFromSystem()))
            }
            Text(zoomed ? "Double tap to zoom out" : "Drag, or double tap to zoom")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

struct RenewedAppearancePickerCardsView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var selection = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let options = ["System", "Light", "Dark"]
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { selection = 1 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { selection = 2 }
            }
    }

    private var previewContent: some View {

        VStack(alignment: .leading, spacing: 16) {
            Text("Appearance").font(.headline)
            HStack(spacing: 12) {
                ForEach(options.indices, id: \.self) { i in
                    Button {
                        withAnimation(anim) { selection = i }
                    } label: {
                        VStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(i == 2 ? Color.black : Color.white)
                                    .frame(width: 82, height: 104)
                                if i == 0 {
                                    HStack(spacing: 0) {
                                        Color.white
                                        Color.black
                                    }
                                    .frame(width: 82, height: 104)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                                VStack(alignment: .leading, spacing: 6) {
                                    Capsule().fill(c0).frame(width: 34, height: 9)
                                    Capsule().fill(i == 1 ? Color.black.opacity(0.25) : (i == 0 ? Color.gray.opacity(0.55) : Color.white.opacity(0.4))).frame(width: 52, height: 7)
                                    Capsule().fill(i == 1 ? Color.black.opacity(0.15) : (i == 0 ? Color.gray.opacity(0.4) : Color.white.opacity(0.25))).frame(width: 44, height: 7)
                                    Spacer()
                                    Capsule().fill(c0).frame(width: 52, height: 16)
                                }
                                .padding(10)
                                .frame(width: 82, height: 104, alignment: .leading)
                                if selection == i {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(c0, lineWidth: 3)
                                        .frame(width: 82, height: 104)
                                        .matchedGeometryEffect(id: "appearanceRing", in: ns)
                                }
                            }
                            HStack(spacing: 5) {
                                if selection == i {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(c0)
                                        .transition(.scale.combined(with: .opacity))
                                }
                                Text(options[i]).font(.subheadline.bold())
                                    .foregroundStyle(selection == i ? c0 : .secondary)
                            }
                            .frame(height: 24)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.format("micro.a11y.appearance", language: AppLanguage.detectFromSystem(), options[i]))
                    .accessibilityAddTraits(selection == i ? [.isButton, .isSelected] : .isButton)
                }
            }
            Text(selection == 0 ? "Follows your system setting" : "Always \(options[selection].lowercased()) in this app")
                .font(.subheadline).foregroundStyle(.secondary)
                .contentTransition(.opacity).animation(anim, value: selection)
        }
        .padding(20)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedGoalProgressRingView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var steps = 6500
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let goal = 10000
    var fraction: Double { min(1, Double(steps) / Double(goal)) }
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { steps = 8500 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { steps = 10000 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 18) {
            ZStack {
                Circle().stroke(surface, lineWidth: 16)
                Circle().trim(from: 0, to: fraction)
                    .stroke(c0, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 2) {
                    if steps >= goal {
                        Image(systemName: "checkmark.seal.fill").font(.title).foregroundStyle(c0)
                            .transition(.scale.combined(with: .opacity))
                    }
                    Text("\(steps)").font(.title2.bold().monospacedDigit())
                        .contentTransition(.numericText())
                    Text("of \(goal) steps").font(.caption).foregroundStyle(.secondary)
                    Text("\(Int(fraction * 100))%").font(.subheadline.bold()).foregroundStyle(c0)
                        .contentTransition(.numericText())
                }
            }
            .frame(width: 170, height: 170)
            .animation(anim, value: steps)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L10n.string("micro.a11y.step_goal", language: AppLanguage.detectFromSystem()))
            .accessibilityValue(L10n.format("micro.a11y.steps_value", language: AppLanguage.detectFromSystem(), steps, goal, Int(fraction * 100)))
            HStack(spacing: 12) {
                Button("Add 500") {
                    withAnimation(anim) { steps = min(goal, steps + 500) }
                }
                .buttonStyle(.plain).font(.headline).foregroundStyle(backgroundColor)
                .frame(width: 130, height: 48)
                .background(c0, in: Capsule())
                .disabled(steps >= goal)
                .opacity(steps >= goal ? 0.5 : 1)
                .accessibilityLabel(L10n.string("micro.a11y.add_steps", language: AppLanguage.detectFromSystem()))
                Button("Reset") { withAnimation(anim) { steps = 0 } }
                    .buttonStyle(.plain).foregroundStyle(c0)
                    .frame(width: 90, height: 48)
                    .background(surface, in: Capsule())
                    .accessibilityLabel(L10n.string("micro.a11y.reset_steps", language: AppLanguage.detectFromSystem()))
            }
            Text(steps >= goal ? "Goal reached. Well done." : "\(goal - steps) steps to go")
                .font(.subheadline).foregroundStyle(.secondary)
                .contentTransition(.opacity).animation(anim, value: steps >= goal)
        }
    }
}

struct RenewedPressableDepthButtonView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var saved = false
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    struct DepthStyle: ButtonStyle {
        let fill: Color
        let label: Color
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .font(.headline)
                .foregroundStyle(label)
                .frame(width: 240, height: 56)
                .background(fill, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: fill.opacity(0.45), radius: configuration.isPressed ? 2 : 12, y: configuration.isPressed ? 1 : 7)
                .scaleEffect(configuration.isPressed ? 0.965 : 1)
                .offset(y: configuration.isPressed ? 3 : 0)
                .animation(.spring(response: 0.28, dampingFraction: 0.8), value: configuration.isPressed)
        }
    }
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { saved = true }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 18) {
            Image(systemName: saved ? "checkmark.circle.fill" : "tray.and.arrow.down.fill")
                .font(.system(size: 38)).foregroundStyle(c0)
                .contentTransition(.symbolEffect(.replace))
                .symbolEffect(.bounce, value: saved)
            Text(saved ? "Saved to your library" : "Save this article").font(.headline)
                .contentTransition(.opacity).animation(anim, value: saved)
            Button {
                withAnimation(anim) { saved.toggle() }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: saved ? "checkmark" : "bookmark.fill")
                        .contentTransition(.symbolEffect(.replace))
                    Text(saved ? "Saved" : "Save article")
                }
            }
            .buttonStyle(DepthStyle(fill: c0, label: backgroundColor))
            .accessibilityLabel(saved ? "Remove from library" : "Save article")
            Text("Hold the button to feel the depth").font(.caption).foregroundStyle(.secondary)
        }
        .padding(24)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedSegmentedDragControlView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var selection = 1
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let segments = ["Day", "Week", "Month"]
    let values = ["$1,240 today", "$8,930 this week", "$34,510 this month"]
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { selection = 2 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { selection = 0 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 20) {
            Text(values[selection]).font(.title3.bold().monospacedDigit())
                .contentTransition(.numericText()).animation(anim, value: selection)
            ZStack(alignment: .leading) {
                Capsule().fill(surface).frame(width: 270, height: 48)
                Capsule().fill(c0).frame(width: 86, height: 40)
                    .offset(x: 4 + CGFloat(selection) * 88)
                    .animation(anim, value: selection)
                HStack(spacing: 0) {
                    ForEach(segments.indices, id: \.self) { i in
                        Text(segments[i]).font(.subheadline.bold())
                            .foregroundStyle(i == selection ? backgroundColor : .secondary)
                            .frame(width: 90, height: 48)
                    }
                }
            }
            .frame(width: 270, height: 48)
            .contentShape(Capsule())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let next = min(2, max(0, Int(value.location.x / 90)))
                        if next != selection { withAnimation(anim) { selection = next } }
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L10n.string("micro.a11y.period", language: AppLanguage.detectFromSystem()))
            .accessibilityValue(segments[selection])
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: withAnimation(anim) { selection = min(2, selection + 1) }
                case .decrement: withAnimation(anim) { selection = max(0, selection - 1) }
                @unknown default: break
                }
            }
            Text("Drag or tap a period").font(.caption).foregroundStyle(.secondary)
        }
        .padding(22)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedExpandableReadMoreView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var expanded = false
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { expanded = true }
            }
    }

    private var previewContent: some View {

        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Circle().fill(c2.opacity(0.25)).frame(width: 40, height: 40)
                    .overlay { Text("MR").font(.caption.bold()).foregroundStyle(c2) }
                VStack(alignment: .leading, spacing: 1) {
                    Text("Marina Rocha").font(.subheadline.bold())
                    Text("Product notes, 2h ago").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
            Text("We rebuilt the checkout around one idea: the price you see first is the price you pay last. Taxes, fees and shipping now appear before the first tap, not after the last one. Early tests show fewer abandoned carts and, more importantly, fewer support tickets asking where a charge came from. The rollout reaches everyone next week, starting with annual plans.")
                .font(.subheadline)
                .lineLimit(expanded ? nil : 3)
                .animation(anim, value: expanded)
            if expanded {
                HStack(spacing: 8) {
                    ForEach(["Checkout", "Pricing", "Trust"], id: \.self) { tag in
                        Text(tag).font(.caption.bold()).foregroundStyle(c0)
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(c0.opacity(0.12), in: Capsule())
                    }
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            Button {
                withAnimation(anim) { expanded.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Text(expanded ? "Show less" : "Read more").font(.subheadline.bold())
                    Image(systemName: "chevron.down").font(.caption.bold())
                        .rotationEffect(.degrees(expanded ? 180 : 0))
                }
                .foregroundStyle(c0)
                .frame(height: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(expanded ? "Show less text" : "Read more text")
        }
        .padding(20)
        .frame(width: 300, alignment: .leading)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedBookmarkSaveToastView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var saved = false
    @State private var savedCount = 12
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { saved = true; savedCount += 1 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 16, style: .continuous).fill(c3.opacity(0.22))
                        .frame(height: 110)
                    Image(systemName: "newspaper.fill").font(.system(size: 36)).foregroundStyle(c3)
                        .frame(maxWidth: .infinity, maxHeight: 110)
                    Button {
                        withAnimation(anim) {
                            saved.toggle()
                            savedCount += saved ? 1 : -1
                        }
                    } label: {
                        Image(systemName: saved ? "bookmark.fill" : "bookmark")
                            .font(.title3).foregroundStyle(saved ? c0 : .secondary)
                            .contentTransition(.symbolEffect(.replace))
                            .symbolEffect(.bounce, value: saved)
                            .frame(width: 48, height: 48)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .padding(10)
                    .accessibilityLabel(saved ? "Remove bookmark" : "Bookmark article")
                }
                Text("Designing for slow networks").font(.headline)
                Text("Field notes from shipping to places where 3G is a good day.")
                    .font(.subheadline).foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    Image(systemName: "books.vertical.fill").font(.caption).foregroundStyle(c0)
                    Text("\(savedCount) in your reading list").font(.caption.bold()).foregroundStyle(.secondary)
                        .contentTransition(.numericText()).animation(anim, value: savedCount)
                }
            }
            .padding(16)
            .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            ZStack {
                if saved {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(c0)
                        Text("Saved to Reading List").font(.subheadline.bold())
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 46)
                    .background(backgroundColor, in: Capsule())
                    .shadow(color: .black.opacity(0.16), radius: 12, y: 5)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .frame(height: 46)
        }
    }
}

struct RenewedCopyCodeFeedbackView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var copied = false
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let code = "VIBE-2026-PRO"
    func copy() {
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(code, forType: .string)
        #else
        UIPasteboard.general.string = code
        #endif
        withAnimation(anim) { copied = true }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            withAnimation(anim) { copied = false }
        }
    }
    var body: some View {
        previewContent
            .previewAutoDemo {
        copy()
            }
    }

    private var previewContent: some View {

        VStack(spacing: 16) {
            Text("Your invite code").font(.headline)
            HStack(spacing: 0) {
                Text(code).font(.title3.bold().monospaced()).kerning(1)
                    .frame(maxWidth: .infinity)
                Button(action: copy) {
                    HStack(spacing: 7) {
                        Image(systemName: copied ? "checkmark" : "doc.on.doc.fill")
                            .contentTransition(.symbolEffect(.replace))
                        Text(copied ? "Copied" : "Copy").font(.headline)
                    }
                    .foregroundStyle(backgroundColor)
                    .frame(width: 118, height: 52)
                    .background(copied ? c1 : c0, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(copied ? "Code copied" : "Copy invite code")
            }
            .padding(6)
            .frame(width: 292)
            .background(surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(copied ? c1 : Color.clear, lineWidth: 2)
            }
            .animation(anim, value: copied)
            Text(copied ? "Paste it anywhere to invite your team" : "Anyone with this code can join")
                .font(.subheadline).foregroundStyle(.secondary)
                .contentTransition(.opacity).animation(anim, value: copied)
        }
        .padding(22)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedWeekDayStripPickerView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var selected = 2
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let days = [("Mon", "8"), ("Tue", "9"), ("Wed", "10"), ("Thu", "11"), ("Fri", "12"), ("Sat", "13"), ("Sun", "14")]
    let events = [
        ["Team standup, 9:00"],
        ["Design critique, 14:00", "Dentist, 17:30"],
        ["Sprint review, 10:00", "Lunch with Ana, 12:30", "Gym, 19:00"],
        ["Focus block, all morning"],
        ["Release checklist, 11:00", "Demo day, 16:00"],
        ["Farmers market, 8:00"],
        ["No events. Enjoy the day."]
    ]
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { selected = 3 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { selected = 4 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 16) {
            HStack(spacing: 2) {
                ForEach(days.indices, id: \.self) { i in
                    Button {
                        withAnimation(anim) { selected = i }
                    } label: {
                        VStack(spacing: 5) {
                            Text(days[i].0).font(.caption.bold())
                                .foregroundStyle(i == selected ? c0 : .secondary)
                            ZStack {
                                if i == selected {
                                    Circle().fill(c0).frame(width: 40, height: 40)
                                        .matchedGeometryEffect(id: "dayCircle", in: ns)
                                }
                                Text(days[i].1).font(.headline.monospacedDigit())
                                    .foregroundStyle(i == selected ? backgroundColor : .primary)
                            }
                            .frame(width: 40, height: 40)
                            Circle().fill(events[i].count > 1 ? c2 : Color.clear).frame(width: 5, height: 5)
                        }
                        .frame(width: 40, height: 76)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.format("micro.a11y.day_events", language: AppLanguage.detectFromSystem(), days[i].0, days[i].1, events[i].count))
                    .accessibilityAddTraits(i == selected ? [.isButton, .isSelected] : .isButton)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                ForEach(events[selected], id: \.self) { event in
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 3, style: .continuous).fill(c0)
                            .frame(width: 5, height: 30)
                        Text(event).font(.subheadline)
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 46)
                    .background(surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .id(selected)
            .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            .frame(width: 292, alignment: .leading)
        }
        .padding(16)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedPaywallBlurRevealView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var unlocked = false
    @State private var yearly = true
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { unlocked = true }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 16) {
            ZStack {
                VStack(spacing: 8) {
                    ForEach(["Advanced analytics", "Unlimited projects", "Priority support"], id: \.self) { row in
                        HStack(spacing: 10) {
                            Image(systemName: "chart.line.uptrend.xyaxis").foregroundStyle(c0)
                            Text(row).font(.subheadline.bold())
                            Spacer()
                            Image(systemName: "checkmark").foregroundStyle(c0)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 46)
                        .background(surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
                .blur(radius: unlocked ? 0 : 7)
                .animation(anim, value: unlocked)
                if !unlocked {
                    VStack(spacing: 6) {
                        Image(systemName: "lock.fill").font(.title2).foregroundStyle(c0)
                        Text("Pro features").font(.headline)
                    }
                    .padding(.horizontal, 20).padding(.vertical, 14)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
                }
            }
            .frame(width: 292)
            HStack(spacing: 10) {
                ForEach([true, false], id: \.self) { isYearly in
                    Button {
                        withAnimation(anim) { yearly = isYearly }
                    } label: {
                        VStack(spacing: 3) {
                            Text(isYearly ? "Yearly" : "Monthly").font(.subheadline.bold())
                            Text(isYearly ? "$49 / year" : "$6.99 / month").font(.caption).foregroundStyle(.secondary)
                            if isYearly {
                                Text("Save 42%").font(.caption2.bold()).foregroundStyle(backgroundColor)
                                    .padding(.horizontal, 8).padding(.vertical, 3)
                                    .background(c2, in: Capsule())
                            }
                        }
                        .frame(width: 138, height: 78)
                        .background(yearly == isYearly ? c0.opacity(0.12) : surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(yearly == isYearly ? c0 : Color.clear, lineWidth: 2)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isYearly ? "Yearly plan, 49 dollars per year" : "Monthly plan, 6 dollars 99 per month")
                    .accessibilityAddTraits(yearly == isYearly ? [.isButton, .isSelected] : .isButton)
                }
            }
            Button {
                withAnimation(anim) { unlocked.toggle() }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: unlocked ? "lock.open.fill" : "lock.fill")
                        .contentTransition(.symbolEffect(.replace))
                    Text(unlocked ? "Pro unlocked, tap to reset demo" : "Unlock Pro")
                }
                .font(.headline).foregroundStyle(backgroundColor)
                .frame(width: 292, height: 52)
                .background(c0, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(unlocked ? "Reset paywall demo" : "Unlock Pro")
            Text("Cancel anytime. Price shown before purchase.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

struct RenewedFocusTimerRingView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var secondsLeft = 90
    @State private var running = false
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let total = 90
    var timeLabel: String { "\(secondsLeft / 60):\(String(format: "%02d", secondsLeft % 60))" }
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { running = true }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 18) {
            ZStack {
                Circle().stroke(surface, lineWidth: 14)
                Circle().trim(from: 0, to: CGFloat(secondsLeft) / CGFloat(total))
                    .stroke(secondsLeft == 0 ? c1 : c0, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 3) {
                    Text(timeLabel).font(.system(size: 40, weight: .bold, design: .rounded).monospacedDigit())
                        .contentTransition(.numericText())
                    Text(secondsLeft == 0 ? "Session complete" : (running ? "Focusing" : "Ready when you are"))
                        .font(.caption.bold()).foregroundStyle(.secondary)
                        .contentTransition(.opacity)
                }
            }
            .frame(width: 176, height: 176)
            .animation(.linear(duration: 0.4), value: secondsLeft)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L10n.string("micro.a11y.focus_timer", language: AppLanguage.detectFromSystem()))
            .accessibilityValue(L10n.format("micro.a11y.time_remaining", language: AppLanguage.detectFromSystem(), timeLabel))
            HStack(spacing: 12) {
                Button {
                    if secondsLeft == 0 { secondsLeft = total }
                    withAnimation(anim) { running.toggle() }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: running ? "pause.fill" : "play.fill")
                            .contentTransition(.symbolEffect(.replace))
                        Text(running ? "Pause" : (secondsLeft < total && secondsLeft > 0 ? "Resume" : "Start"))
                    }
                    .font(.headline).foregroundStyle(backgroundColor)
                    .frame(width: 150, height: 50)
                    .background(c0, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(running ? "Pause timer" : "Start timer")
                Button("Reset") {
                    withAnimation(anim) { running = false; secondsLeft = total }
                }
                .buttonStyle(.plain).foregroundStyle(c0)
                .frame(width: 90, height: 50)
                .background(surface, in: Capsule())
                .accessibilityLabel(L10n.string("micro.a11y.reset_timer", language: AppLanguage.detectFromSystem()))
            }
        }
        .task(id: running) {
            guard running else { return }
            while running && secondsLeft > 0 {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
                secondsLeft -= 1
            }
            if secondsLeft == 0 { running = false }
        }
    }
}

struct RenewedAchievementBannerDropView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var show = false
    @State private var expanded = false
    @State private var showCount = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { show = true; showCount += 1 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { expanded = true }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 16) {
            ZStack(alignment: .top) {
                VStack(spacing: 8) {
                    Image(systemName: "book.fill").font(.system(size: 34)).foregroundStyle(c1)
                    Text("Lesson 12, Verb tenses").font(.headline)
                    Text("12 of 20 lessons complete").font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(22)
                .frame(width: 292)
                .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                if show {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle().fill(c2.opacity(0.25)).frame(width: 46, height: 46)
                                Image(systemName: "trophy.fill").foregroundStyle(c2)
                            }
                            VStack(alignment: .leading, spacing: 1) {
                                Text("Achievement unlocked").font(.caption.bold()).foregroundStyle(.secondary)
                                Text("Seven-day streak").font(.headline)
                            }
                            Spacer()
                            Button {
                                withAnimation(anim) { show = false; expanded = false }
                            } label: {
                                Image(systemName: "xmark").font(.caption.bold()).foregroundStyle(.secondary)
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(L10n.string("micro.a11y.dismiss_achievement", language: AppLanguage.detectFromSystem()))
                        }
                        if expanded {
                            Text("You studied every day this week. Streak freezes are now available in your profile.")
                                .font(.subheadline).foregroundStyle(.secondary)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .frame(width: 292)
                    .background(backgroundColor, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: .black.opacity(0.2), radius: 18, y: 8)
                    .offset(y: -14)
                    .onTapGesture { withAnimation(anim) { expanded.toggle() } }
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(L10n.string("micro.a11y.achievement", language: AppLanguage.detectFromSystem()))
                    .accessibilityAction(named: "Show details") { withAnimation(anim) { expanded.toggle() } }
                }
            }
            Button("Complete lesson") {
                withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.45, dampingFraction: 0.75)) {
                    show = true; expanded = false; showCount += 1
                }
            }
            .buttonStyle(.plain).font(.headline).foregroundStyle(backgroundColor)
            .frame(width: 200, height: 50)
            .background(c0, in: Capsule())
            .accessibilityLabel(L10n.string("micro.a11y.complete_lesson", language: AppLanguage.detectFromSystem()))
            Text("Tap the banner for details").font(.caption).foregroundStyle(.secondary)
        }
        .task(id: showCount) {
            guard showCount > 0 else { return }
            try? await Task.sleep(for: .seconds(5))
            if Task.isCancelled { return }
            withAnimation(anim) { show = false; expanded = false }
        }
    }
}

struct RenewedRubberBandDragCardView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var offset: CGSize = .zero
    @State private var dragging = false
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    func resist(_ value: CGFloat) -> CGFloat {
        let limit: CGFloat = 90
        let magnitude = abs(value)
        if magnitude <= limit { return value }
        return (value < 0 ? -1 : 1) * (limit + (magnitude - limit).squareRoot() * 6)
    }
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { offset = CGSize(width: 70, height: 26) }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(.spring(response: 0.55, dampingFraction: 0.55)) { offset = .zero }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(c0.opacity(0.35), style: StrokeStyle(lineWidth: 2, dash: [7, 6]))
                    .frame(width: 220, height: 150)
                VStack(spacing: 10) {
                    Image(systemName: "hand.draw.fill").font(.system(size: 32)).foregroundStyle(c0)
                    Text("Drag me").font(.headline)
                    Text(dragging ? "Release to snap back" : "Any direction")
                        .font(.caption).foregroundStyle(.secondary)
                        .contentTransition(.opacity).animation(anim, value: dragging)
                }
                .frame(width: 220, height: 150)
                .background(surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .shadow(color: .black.opacity(dragging ? 0.2 : 0.06), radius: dragging ? 16 : 6, y: dragging ? 10 : 3)
                .offset(offset)
                .scaleEffect(dragging ? 1.03 : 1)
                .gesture(
                    DragGesture(minimumDistance: 2)
                        .onChanged { value in
                            dragging = true
                            offset = CGSize(width: resist(value.translation.width), height: resist(value.translation.height))
                        }
                        .onEnded { _ in
                            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.45, dampingFraction: 0.62)) {
                                offset = .zero
                                dragging = false
                            }
                        }
                )
                .accessibilityLabel(L10n.string("micro.a11y.draggable", language: AppLanguage.detectFromSystem()))
                .accessibilityHint(L10n.string("micro.a11y.drag_hint", language: AppLanguage.detectFromSystem()))
            }
            .frame(height: 210)
            Text("Offset \(Int(offset.width)), \(Int(offset.height))")
                .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
        }
    }
}

struct RenewedChatTypingIndicatorView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var phase = 0
    @State private var dotPhase = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { phase = 1 }
            }
    }

    private var previewContent: some View {

        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Circle().fill(c1.opacity(0.25)).frame(width: 38, height: 38)
                    .overlay { Text("AL").font(.caption.bold()).foregroundStyle(c1) }
                VStack(alignment: .leading, spacing: 1) {
                    Text("Ana Lima").font(.subheadline.bold())
                    Text(phase == 1 ? "typing" : "online").font(.caption).foregroundStyle(phase == 1 ? c0 : .secondary)
                        .contentTransition(.opacity).animation(anim, value: phase)
                }
                Spacer()
            }
            HStack {
                Text("Did the build pass?").font(.subheadline)
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(c0, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .foregroundStyle(backgroundColor)
                Spacer()
            }
            ZStack(alignment: .leading) {
                if phase == 1 {
                    HStack(spacing: 5) {
                        ForEach(0..<3, id: \.self) { i in
                            Circle().fill(.secondary)
                                .frame(width: 8, height: 8)
                                .offset(y: reduceMotion ? 0 : (dotPhase % 3 == i ? -4 : 0))
                                .opacity(reduceMotion ? (dotPhase % 3 == i ? 1 : 0.4) : 1)
                        }
                    }
                    .padding(.horizontal, 14).padding(.vertical, 14)
                    .background(surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .transition(.scale(scale: 0.8, anchor: .bottomLeading).combined(with: .opacity))
                    .accessibilityLabel(L10n.string("micro.a11y.typing", language: AppLanguage.detectFromSystem()))
                } else if phase == 2 {
                    Text("It did. Ready to share now.")
                        .font(.subheadline)
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .frame(height: 48, alignment: .leading)
            .animation(anim, value: dotPhase)
            Button(phase == 0 ? "Simulate reply" : "Replay") {
                withAnimation(anim) { phase = 1 }
            }
            .buttonStyle(.plain).font(.headline).foregroundStyle(c0)
            .frame(height: 44)
            .disabled(phase == 1)
            .opacity(phase == 1 ? 0.4 : 1)
            .accessibilityLabel(L10n.string("micro.a11y.simulate_reply", language: AppLanguage.detectFromSystem()))
        }
        .padding(20)
        .frame(width: 300, alignment: .leading)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .task(id: phase) {
            guard phase == 1 else { return }
            for _ in 0..<8 {
                try? await Task.sleep(for: .milliseconds(240))
                if Task.isCancelled { return }
                dotPhase += 1
            }
            withAnimation(anim) { phase = 2 }
        }
    }
}

struct RenewedDoubleTapLikePhotoView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var liked = false
    @State private var likeCount = 248
    @State private var burstLocation: CGPoint = CGPoint(x: 146, y: 105)
    @State private var burstVisible = false
    @State private var burstCount = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    func toggleLike() {
        withAnimation(anim) {
            liked.toggle()
            likeCount += liked ? 1 : -1
        }
    }
    var body: some View {
        previewContent
            .previewAutoDemo {
        burstVisible = true; burstCount += 1
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                toggleLike()
            }
    }

    private var previewContent: some View {

        VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous).fill(c1.opacity(0.28))
                Image(systemName: "mountain.2.fill").font(.system(size: 72)).foregroundStyle(c1)
                if burstVisible {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 74)).foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.3), radius: 12, y: 5)
                        .position(burstLocation)
                        .transition(.scale(scale: 0.3).combined(with: .opacity))
                }
            }
            .frame(width: 292, height: 210)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture(count: 2)
                    .onEnded { value in
                        burstLocation = value.location
                        burstCount += 1
                        if !liked { toggleLike() }
                        withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.35, dampingFraction: 0.6)) {
                            burstVisible = true
                        }
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L10n.format("micro.a11y.mountain_photo", language: AppLanguage.detectFromSystem(), likeCount))
            .accessibilityAction(named: liked ? "Unlike" : "Like") { toggleLike() }
            HStack(spacing: 14) {
                Button(action: toggleLike) {
                    HStack(spacing: 7) {
                        Image(systemName: liked ? "heart.fill" : "heart")
                            .foregroundStyle(liked ? .red : .secondary)
                            .contentTransition(.symbolEffect(.replace))
                            .symbolEffect(.bounce, value: liked)
                        Text("\(likeCount)").font(.headline.monospacedDigit())
                            .contentTransition(.numericText())
                    }
                    .frame(height: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(liked ? "Unlike photo" : "Like photo")
                Spacer()
                Text("Double tap the photo").font(.caption).foregroundStyle(.secondary)
            }
            .frame(width: 292)
            .animation(anim, value: likeCount)
        }
        .task(id: burstCount) {
            guard burstCount > 0 else { return }
            try? await Task.sleep(for: .milliseconds(650))
            if Task.isCancelled { return }
            withAnimation(.easeOut(duration: 0.3)) { burstVisible = false }
        }
    }
}

struct RenewedPermissionPrimerCardView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var decision = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { decision = 1 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 16) {
            ZStack {
                Circle().fill(c0.opacity(0.14)).frame(width: 88, height: 88)
                Image(systemName: decision == 1 ? "bell.badge.fill" : (decision == 2 ? "bell.slash.fill" : "bell.fill"))
                    .font(.system(size: 36)).foregroundStyle(decision == 2 ? .secondary : c0)
                    .contentTransition(.symbolEffect(.replace))
                    .symbolEffect(.bounce, value: decision)
            }
            Text(decision == 1 ? "You are all set" : (decision == 2 ? "No problem" : "Never miss a reply"))
                .font(.title3.bold())
                .contentTransition(.opacity).animation(anim, value: decision)
            Text(decision == 1
                ? "We will notify you about replies and mentions. Nothing else, ever."
                : (decision == 2
                    ? "You can turn notifications on later in Settings, whenever it suits you."
                    : "Turn on notifications and we will only ping you about replies and mentions. No marketing, no noise."))
                .font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .contentTransition(.opacity).animation(anim, value: decision)
            if decision == 0 {
                VStack(spacing: 10) {
                    Button {
                        withAnimation(anim) { decision = 1 }
                    } label: {
                        Text("Turn on notifications").font(.headline).foregroundStyle(backgroundColor)
                            .frame(width: 262, height: 52)
                            .background(c0, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.string("micro.a11y.turn_notifications", language: AppLanguage.detectFromSystem()))
                    Button("Not now") {
                        withAnimation(anim) { decision = 2 }
                    }
                    .buttonStyle(.plain).foregroundStyle(.secondary)
                    .frame(width: 262, height: 48)
                    .accessibilityLabel(L10n.string("micro.a11y.not_now", language: AppLanguage.detectFromSystem()))
                }
                .transition(.opacity)
            } else {
                Button("Reset demo") { withAnimation(anim) { decision = 0 } }
                    .buttonStyle(.plain).foregroundStyle(c0)
                    .frame(height: 48)
                    .transition(.opacity)
                    .accessibilityLabel(L10n.string("micro.a11y.reset_permission", language: AppLanguage.detectFromSystem()))
            }
        }
        .padding(24)
        .frame(width: 300)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
