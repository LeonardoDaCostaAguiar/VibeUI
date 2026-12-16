import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct RenewedSearchFieldExpandView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var expanded = false
    @State private var query = ""
    @FocusState private var focused: Bool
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
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { query = "Apollo" }
            }
    }

    private var previewContent: some View {

        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                if expanded {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").foregroundStyle(c0)
                        TextField("Search projects", text: $query)
                            .textFieldStyle(.plain)
                            .focused($focused)
                        if !query.isEmpty {
                            Button { query = "" } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                            .frame(width: 44, height: 44)
                            .accessibilityLabel(L10n.string("micro.a11y.clear_search", language: AppLanguage.detectFromSystem()))
                        }
                    }
                    .padding(.leading, 14)
                    .frame(height: 48)
                    .background { Capsule().fill(surface).matchedGeometryEffect(id: "searchBox", in: ns) }
                    Button("Cancel") {
                        withAnimation(anim) { expanded = false; query = "" }
                        focused = false
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(c0)
                    .frame(height: 44)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                } else {
                    Text("Projects").font(.title3.bold())
                    Spacer()
                    Button {
                        withAnimation(anim) { expanded = true }
                        focused = true
                    } label: {
                        Image(systemName: "magnifyingglass").font(.headline).foregroundStyle(c0)
                            .frame(width: 48, height: 48)
                            .background { Capsule().fill(surface).matchedGeometryEffect(id: "searchBox", in: ns) }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.string("micro.a11y.open_search", language: AppLanguage.detectFromSystem()))
                }
            }
            .frame(height: 48)
            ForEach(["Apollo redesign", "Billing flow", "Onboarding"], id: \.self) { item in
                if query.isEmpty || item.localizedCaseInsensitiveContains(query) {
                    HStack {
                        Image(systemName: "folder.fill").foregroundStyle(c1)
                        Text(item)
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .transition(.opacity)
                }
            }
            if !query.isEmpty && !["Apollo redesign", "Billing flow", "Onboarding"].contains(where: { $0.localizedCaseInsensitiveContains(query) }) {
                Text("No results for \(query)").foregroundStyle(.secondary).frame(height: 48)
            }
        }
        .animation(anim, value: query)
        .onChange(of: expanded) { _, isExpanded in
            if isExpanded { focused = true }
        }
    }
}

struct RenewedAsyncSubmitButtonView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var phase = 0
    @State private var attempts = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    func submit() {
        guard phase == 0 || phase == 3 else { return }
        attempts += 1
        let willFail = attempts % 2 == 0
        withAnimation(anim) { phase = 1 }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.2))
            withAnimation(anim) { phase = willFail ? 3 : 2 }
            if !willFail {
                try? await Task.sleep(for: .seconds(1.6))
                withAnimation(anim) { phase = 0 }
            }
        }
    }
    var body: some View {
        previewContent
            .previewAutoDemo {
        submit()
            }
    }

    private var previewContent: some View {

        VStack(spacing: 18) {
            Image(systemName: "paperplane.fill").font(.system(size: 34)).foregroundStyle(c0)
            Text("Send invitation").font(.headline)
            Text("The button reports its own progress, success and failure. Tap twice to see the error state.")
                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Button(action: submit) {
                HStack(spacing: 10) {
                    if phase == 1 {
                        ProgressView().controlSize(.small).tint(backgroundColor)
                    } else {
                        Image(systemName: phase == 2 ? "checkmark" : (phase == 3 ? "arrow.clockwise" : "paperplane.fill"))
                            .contentTransition(.symbolEffect(.replace))
                    }
                    Text(phase == 1 ? "Sending" : (phase == 2 ? "Sent" : (phase == 3 ? "Try again" : "Send")))
                        .contentTransition(.opacity)
                }
                .font(.headline)
                .foregroundStyle(backgroundColor)
                .frame(width: phase == 1 ? 150 : 220, height: 52)
                .background(phase == 3 ? Color.red : c0, in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(phase == 1 || phase == 2)
            .accessibilityLabel(phase == 3 ? "Sending failed, try again" : "Send invitation")
            Text(phase == 3 ? "Network error. Nothing was sent." : " ")
                .font(.caption).foregroundStyle(.red)
        }
        .padding(22)
        .background(surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedUndoDeleteToastView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var items = ["Design review", "Budget draft", "Release notes"]
    @State private var deleted: String? = nil
    @State private var remaining = 1.0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { deleted = items.first; items.removeFirst(); remaining = 1 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 10) {
            ForEach(items, id: \.self) { item in
                HStack {
                    Image(systemName: "doc.text.fill").foregroundStyle(c1)
                    Text(item)
                    Spacer()
                    Button {
                        withAnimation(anim) { items.removeAll { $0 == item }; deleted = item; remaining = 1 }
                    } label: {
                        Image(systemName: "trash").foregroundStyle(.red).frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.format("micro.a11y.delete_item", language: AppLanguage.detectFromSystem(), item))
                }
                .padding(.leading, 14)
                .frame(height: 52)
                .background(surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
            if items.isEmpty && deleted == nil {
                VStack(spacing: 8) {
                    Image(systemName: "tray").font(.title).foregroundStyle(.secondary)
                    Text("Nothing here").foregroundStyle(.secondary)
                    Button("Restore samples") { withAnimation(anim) { items = ["Design review", "Budget draft", "Release notes"] } }
                        .buttonStyle(.plain).foregroundStyle(c0).frame(height: 44)
                }
                .padding(.vertical, 12)
            }
            ZStack {
                if let deleted {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().stroke(Color.white.opacity(0.25), lineWidth: 3)
                            Circle().trim(from: 0, to: remaining)
                                .stroke(c2, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                        }
                        .frame(width: 26, height: 26)
                        Text("\(deleted) deleted").font(.subheadline).foregroundStyle(.white).lineLimit(1)
                        Spacer()
                        Button("Undo") {
                            withAnimation(anim) { items.append(deleted); self.deleted = nil }
                        }
                        .buttonStyle(.plain).font(.headline).foregroundStyle(c2)
                        .frame(height: 44)
                        .accessibilityLabel(L10n.string("micro.a11y.undo_delete", language: AppLanguage.detectFromSystem()))
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 56)
                    .background(Color.black.opacity(0.88), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .frame(height: 56)
        }
        .task(id: deleted) {
            guard deleted != nil else { return }
            while remaining > 0 && deleted != nil {
                try? await Task.sleep(for: .milliseconds(50))
                if Task.isCancelled { return }
                remaining = max(0, remaining - 0.0125)
            }
            if deleted != nil { withAnimation(anim) { deleted = nil } }
        }
    }
}

struct RenewedDragReorderListView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var items = ["Inbox zero", "Review pull requests", "Plan sprint", "Ship beta"]
    @State private var dragging: String? = nil
    @State private var startIndex = 0
    @State private var dragY: CGFloat = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    func move(_ item: String, by delta: Int) {
        guard let from = items.firstIndex(of: item) else { return }
        let to = min(max(from + delta, 0), items.count - 1)
        guard to != from else { return }
        withAnimation(anim) { items.move(fromOffsets: IndexSet(integer: from), toOffset: to > from ? to + 1 : to) }
    }
    var body: some View {
        previewContent
            .previewAutoDemo {
        move(items[0], by: 2)
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                move(items[0], by: 1)
            }
    }

    private var previewContent: some View {

        VStack(spacing: 8) {
            ForEach(items, id: \.self) { item in
                let index = items.firstIndex(of: item) ?? 0
                let isDragging = dragging == item
                HStack(spacing: 12) {
                    Text("\(index + 1)").font(.headline.monospacedDigit()).foregroundStyle(c0)
                        .contentTransition(.numericText()).animation(anim, value: index)
                    Text(item)
                    Spacer()
                    Image(systemName: "line.3.horizontal").foregroundStyle(.secondary)
                        .frame(width: 44, height: 44).contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 2)
                                .onChanged { value in
                                    if dragging == nil { dragging = item; startIndex = index }
                                    dragY = value.translation.height
                                    let target = min(max(startIndex + Int((dragY / 60).rounded()), 0), items.count - 1)
                                    if target != index {
                                        withAnimation(anim) {
                                            items.move(fromOffsets: IndexSet(integer: index), toOffset: target > index ? target + 1 : target)
                                        }
                                    }
                                }
                                .onEnded { _ in
                                    withAnimation(anim) { dragging = nil; dragY = 0 }
                                }
                        )
                        .accessibilityLabel(L10n.format("micro.a11y.reorder_item", language: AppLanguage.detectFromSystem(), item))
                }
                .padding(.leading, 16)
                .frame(height: 52)
                .background(isDragging ? c0.opacity(0.16) : surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: .black.opacity(isDragging ? 0.18 : 0), radius: 10, y: 5)
                .offset(y: isDragging ? dragY - CGFloat(index - startIndex) * 60 : 0)
                .zIndex(isDragging ? 1 : 0)
                .accessibilityElement(children: .combine)
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: move(item, by: 1)
                    case .decrement: move(item, by: -1)
                    @unknown default: break
                    }
                }
            }
            Text("Drag a handle to reorder").font(.caption).foregroundStyle(.secondary)
        }
    }
}

struct RenewedSwipeRowActionsView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var rows = ["Invoice paid", "Meeting moved", "Build finished"]
    @State private var offsets: [String: CGFloat] = [:]
    @State private var archived: Set<String> = []
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { offsets[rows[0]] = -96 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { _ = archived.insert(rows[0]); offsets[rows[0]] = 0 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 10) {
            ForEach(rows, id: \.self) { row in
                let offset = offsets[row] ?? 0
                ZStack(alignment: .trailing) {
                    HStack(spacing: 0) {
                        Button {
                            withAnimation(anim) { _ = archived.insert(row); offsets[row] = 0 }
                        } label: {
                            VStack(spacing: 3) {
                                Image(systemName: "archivebox.fill")
                                Text("Archive").font(.caption2)
                            }
                            .foregroundStyle(backgroundColor).frame(width: 72, height: 56)
                            .background(c1)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(L10n.format("micro.a11y.archive_item", language: AppLanguage.detectFromSystem(), row))
                        Button {
                            withAnimation(anim) { rows.removeAll { $0 == row } }
                        } label: {
                            VStack(spacing: 3) {
                                Image(systemName: "trash.fill")
                                Text("Delete").font(.caption2)
                            }
                            .foregroundStyle(.white).frame(width: 72, height: 56)
                            .background(Color.red)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(L10n.format("micro.a11y.delete_item", language: AppLanguage.detectFromSystem(), row))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    HStack(spacing: 12) {
                        Image(systemName: archived.contains(row) ? "archivebox.fill" : "bell.fill")
                            .foregroundStyle(archived.contains(row) ? c1 : c0)
                            .contentTransition(.symbolEffect(.replace))
                        Text(row).strikethrough(archived.contains(row))
                        Spacer()
                        Image(systemName: "chevron.left").font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 56)
                    .background(backgroundColor, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay { RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(surface, lineWidth: 1) }
                    .offset(x: offset)
                    .gesture(
                        DragGesture(minimumDistance: 8)
                            .onChanged { value in
                                offsets[row] = min(0, max(-144, value.translation.width))
                            }
                            .onEnded { value in
                                withAnimation(anim) {
                                    offsets[row] = value.translation.width < -60 ? -144 : 0
                                }
                            }
                    )
                }
                .frame(height: 56)
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
            if rows.isEmpty {
                Button("Restore rows") { withAnimation(anim) { rows = ["Invoice paid", "Meeting moved", "Build finished"]; archived = [] } }
                    .buttonStyle(.plain).foregroundStyle(c0).frame(height: 44)
            }
            Text("Swipe a row to the left").font(.caption).foregroundStyle(.secondary)
        }
    }
}

struct RenewedStarRatingScrubView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var rating = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var label: String {
        ["Tap to rate", "Poor", "Fair", "Good", "Great", "Excellent"][rating]
    }
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { rating = 3 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { rating = 5 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 16) {
            Text("Rate your delivery").font(.headline)
            HStack(spacing: 4) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .font(.system(size: 36))
                        .foregroundStyle(star <= rating ? c2 : Color.secondary.opacity(0.5))
                        .frame(width: 52, height: 52)
                        .scaleEffect(star == rating ? 1.12 : 1)
                        .symbolEffect(.bounce, value: rating)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let next = min(5, max(1, Int(value.location.x / 56) + 1))
                        if next != rating { withAnimation(anim) { rating = next } }
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L10n.string("micro.a11y.rating", language: AppLanguage.detectFromSystem()))
            .accessibilityValue(rating == 0 ? L10n.string("micro.a11y.not_rated", language: AppLanguage.detectFromSystem()) : L10n.format("micro.a11y.rating_value", language: AppLanguage.detectFromSystem(), rating, label))
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: rating = min(5, rating + 1)
                case .decrement: rating = max(0, rating - 1)
                @unknown default: break
                }
            }
            Text(label).font(.subheadline.bold()).foregroundStyle(rating == 0 ? .secondary : c0)
                .contentTransition(.opacity).animation(anim, value: rating)
        }
        .padding(22)
        .background(surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedPriceRangeSliderView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var low = 20.0
    @State private var high = 80.0
    @State private var activeHigh: Bool? = nil
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { low = 35; high = 65 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { low = 25; high = 90 }
            }
    }

    private var previewContent: some View {

        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Price range").font(.headline)
                Spacer()
                Text("$\(Int(low)) - $\(Int(high))").font(.headline.monospacedDigit()).foregroundStyle(c0)
                    .contentTransition(.numericText()).animation(anim, value: low + high)
            }
            ZStack(alignment: .leading) {
                Capsule().fill(surface).frame(width: 248, height: 8)
                Capsule().fill(c0)
                    .frame(width: max(8, (high - low) / 100 * 248), height: 8)
                    .offset(x: low / 100 * 248)
                Circle().fill(backgroundColor).overlay { Circle().strokeBorder(c0, lineWidth: 3) }
                    .frame(width: 28, height: 28).shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                    .offset(x: low / 100 * 248 - 14)
                    .accessibilityLabel(L10n.string("micro.a11y.min_price", language: AppLanguage.detectFromSystem()))
                    .accessibilityValue("$\(Int(low))")
                    .accessibilityAdjustableAction { direction in
                        switch direction {
                        case .increment: low = min(high - 5, low + 5)
                        case .decrement: low = max(0, low - 5)
                        @unknown default: break
                        }
                    }
                Circle().fill(backgroundColor).overlay { Circle().strokeBorder(c0, lineWidth: 3) }
                    .frame(width: 28, height: 28).shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                    .offset(x: high / 100 * 248 - 14)
                    .accessibilityLabel(L10n.string("micro.a11y.max_price", language: AppLanguage.detectFromSystem()))
                    .accessibilityValue("$\(Int(high))")
                    .accessibilityAdjustableAction { direction in
                        switch direction {
                        case .increment: high = min(100, high + 5)
                        case .decrement: high = max(low + 5, high - 5)
                        @unknown default: break
                        }
                    }
            }
            .frame(width: 248, height: 44)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let v = min(100, max(0, value.location.x / 248 * 100))
                        if activeHigh == nil { activeHigh = abs(v - high) < abs(v - low) }
                        if activeHigh == true { high = max(low + 5, v) } else { low = min(high - 5, v) }
                    }
                    .onEnded { _ in activeHigh = nil }
            )
            HStack {
                Text("$0").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text("$100").font(.caption).foregroundStyle(.secondary)
            }
            .frame(width: 248)
        }
        .padding(22)
        .background(surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedCheckoutStepProgressView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var step = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let steps = [("cart.fill", "Cart"), ("house.fill", "Address"), ("creditcard.fill", "Payment"), ("checkmark.seal.fill", "Done")]
    let details = ["3 items, free shipping unlocked", "Home, Rua das Flores 120", "Card ending in 4242", "Order confirmed, receipt sent"]
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { step = 1 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { step = 2 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { step = 3 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 20) {
            ZStack(alignment: .leading) {
                Capsule().fill(surface).frame(height: 6)
                Capsule().fill(c0).frame(width: 248 * CGFloat(step) / 3, height: 6)
            }
            .frame(width: 248)
            .animation(anim, value: step)
            HStack(spacing: 0) {
                ForEach(steps.indices, id: \.self) { i in
                    Button {
                        if i < step { withAnimation(anim) { step = i } }
                    } label: {
                        VStack(spacing: 6) {
                            ZStack {
                                Circle().fill(i <= step ? c0 : surface).frame(width: 44, height: 44)
                                Image(systemName: i < step ? "checkmark" : steps[i].0)
                                    .foregroundStyle(i <= step ? backgroundColor : .secondary)
                                    .contentTransition(.symbolEffect(.replace))
                            }
                            Text(steps[i].1).font(.caption.bold())
                                .foregroundStyle(i == step ? c0 : .secondary)
                        }
                        .frame(width: 62)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.format("micro.a11y.step_of", language: AppLanguage.detectFromSystem(), i + 1, steps[i].1) + (i < step ? L10n.string("micro.a11y.step_completed", language: AppLanguage.detectFromSystem()) : ""))
                }
            }
            Text(details[step]).font(.subheadline).foregroundStyle(.secondary)
                .id(step)
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            HStack(spacing: 12) {
                if step > 0 {
                    Button("Back") { withAnimation(anim) { step -= 1 } }
                        .buttonStyle(.plain).foregroundStyle(c0)
                        .frame(width: 90, height: 48)
                        .background(surface, in: Capsule())
                }
                Button(step == 3 ? "Start over" : "Continue") {
                    withAnimation(anim) { step = step == 3 ? 0 : step + 1 }
                }
                .buttonStyle(.plain).font(.headline).foregroundStyle(backgroundColor)
                .frame(width: 150, height: 48)
                .background(c0, in: Capsule())
            }
        }
        .padding(22)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedOTPCodeEntryView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var code = ""
    @FocusState private var focused: Bool
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { code = "42" }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { code = "4281" }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { code = "428190" }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 18) {
            Image(systemName: code.count == 6 ? "checkmark.shield.fill" : "lock.shield.fill")
                .font(.system(size: 36)).foregroundStyle(c0)
                .contentTransition(.symbolEffect(.replace))
                .symbolEffect(.bounce, value: code.count == 6)
            Text(code.count == 6 ? "Code verified" : "Enter the 6-digit code").font(.headline)
            ZStack {
                HStack(spacing: 6) {
                    ForEach(0..<6, id: \.self) { i in
                        let digit = i < code.count ? String(Array(code)[i]) : ""
                        Text(digit)
                            .font(.title2.bold().monospacedDigit())
                            .frame(width: 38, height: 54)
                            .background(surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(i == code.count && focused ? c0 : Color.clear, lineWidth: 2)
                            }
                            .scaleEffect(digit.isEmpty ? 1 : 1.05)
                    }
                }
                TextField("", text: $code)
                    .textFieldStyle(.plain)
                    .foregroundStyle(.clear)
                    .tint(.clear)
                    .focused($focused)
                    .frame(width: 280, height: 54)
                    .accessibilityLabel(L10n.string("micro.a11y.verification", language: AppLanguage.detectFromSystem()))
            }
            .animation(anim, value: code)
            .onTapGesture { focused = true }
            Button(code.count == 6 ? "Continue" : "Resend code") {
                if code.count == 6 { withAnimation(anim) { code = "" } }
                focused = true
            }
            .buttonStyle(.plain).foregroundStyle(c0).frame(height: 44)
            .accessibilityLabel(code.count == 6 ? "Continue" : "Resend verification code")
        }
        .padding(22)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .onChange(of: code) { _, new in
            let filtered = String(new.filter { $0.isNumber }.prefix(6))
            if filtered != new { code = filtered }
        }
    }
}

struct RenewedPasswordStrengthMeterView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var password = ""
    @State private var visible = false
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var criteria: [(String, Bool)] {
        [
            ("At least 8 characters", password.count >= 8),
            ("One uppercase letter", password.contains { $0.isUppercase }),
            ("One number", password.contains { $0.isNumber }),
            ("One symbol", password.contains { !$0.isLetter && !$0.isNumber })
        ]
    }
    var score: Int { criteria.filter { $0.1 }.count }
    var scoreLabel: String { ["Too weak", "Weak", "Fair", "Good", "Strong"][score] }
    var scoreColor: Color { [Color.red, .red, .orange, c2, c0][score] }
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { password = "correct" }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { password = "correct-horse-42!" }
            }
    }

    private var previewContent: some View {

        VStack(alignment: .leading, spacing: 14) {
            Text("Create password").font(.headline)
            HStack(spacing: 8) {
                Group {
                    if visible {
                        TextField("Password", text: $password)
                    } else {
                        SecureField("Password", text: $password)
                    }
                }
                .textFieldStyle(.plain)
                Button { visible.toggle() } label: {
                    Image(systemName: visible ? "eye.slash.fill" : "eye.fill")
                        .foregroundStyle(.secondary)
                        .contentTransition(.symbolEffect(.replace))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(visible ? "Hide password" : "Show password")
            }
            .padding(.leading, 14)
            .frame(height: 52)
            .background(surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            HStack(spacing: 6) {
                ForEach(0..<4, id: \.self) { i in
                    Capsule().fill(i < score ? scoreColor : surface).frame(height: 8)
                }
            }
            .animation(anim, value: score)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L10n.string("micro.a11y.password_strength", language: AppLanguage.detectFromSystem()))
            .accessibilityValue(scoreLabel)
            Text(password.isEmpty ? "Use a phrase only you would know" : scoreLabel)
                .font(.subheadline.bold()).foregroundStyle(password.isEmpty ? .secondary : scoreColor)
            ForEach(criteria.indices, id: \.self) { i in
                HStack(spacing: 10) {
                    Image(systemName: criteria[i].1 ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(criteria[i].1 ? c0 : .secondary)
                        .contentTransition(.symbolEffect(.replace))
                    Text(criteria[i].0)
                        .foregroundStyle(criteria[i].1 ? .primary : .secondary)
                }
                .font(.subheadline)
                .animation(anim, value: criteria[i].1)
            }
        }
        .padding(22)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedDragToggleSwitchView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var isOn = true
    @State private var dragX: CGFloat = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { isOn = false }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { isOn = true }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 20) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Notifications").font(.headline)
                    Text(isOn ? "On, you will hear about replies" : "Off, replies wait silently")
                        .font(.subheadline).foregroundStyle(.secondary)
                        .contentTransition(.opacity).animation(anim, value: isOn)
                }
                Spacer()
                ZStack {
                    Capsule().fill(isOn ? c0 : surface).frame(width: 76, height: 44)
                    Circle().fill(backgroundColor).frame(width: 36, height: 36)
                        .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
                        .overlay {
                            Image(systemName: isOn ? "bell.fill" : "bell.slash.fill")
                                .font(.subheadline.bold()).foregroundStyle(isOn ? c0 : .secondary)
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .offset(x: (isOn ? 16 : -16) + dragX)
                }
                .frame(width: 76, height: 44)
                .contentShape(Capsule())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            dragX = min(32, max(-32, value.translation.width)) * 0.6
                        }
                        .onEnded { value in
                            withAnimation(anim) {
                                if abs(value.translation.width) < 6 {
                                    isOn.toggle()
                                } else {
                                    isOn = value.translation.width > 0
                                }
                                dragX = 0
                            }
                        }
                )
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(L10n.string("micro.a11y.notifications", language: AppLanguage.detectFromSystem()))
                .accessibilityValue(isOn ? "On" : "Off")
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { withAnimation(anim) { isOn.toggle() } }
            }
            .padding(18)
            .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            Text("Drag the thumb or tap it").font(.caption).foregroundStyle(.secondary)
        }
    }
}

struct RenewedFilterChipSelectionView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var selected: Set<String> = ["Design"]
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let rows = [["Design", "Engineering"], ["Marketing", "Finance"], ["Support", "Legal"]]
    let icons = ["Design": "paintbrush.fill", "Engineering": "hammer.fill", "Marketing": "megaphone.fill", "Finance": "chart.bar.fill", "Support": "lifepreserver.fill", "Legal": "scale.3d"]
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { _ = selected.insert("Engineering") }
            }
    }

    private var previewContent: some View {

        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Teams").font(.headline)
                Spacer()
                if !selected.isEmpty {
                    Button("Clear \(selected.count)") { withAnimation(anim) { selected = [] } }
                        .buttonStyle(.plain).foregroundStyle(c0).frame(height: 44)
                        .transition(.opacity)
                        .accessibilityLabel(L10n.string("micro.a11y.clear_filters", language: AppLanguage.detectFromSystem()))
                }
            }
            ForEach(rows.indices, id: \.self) { r in
                HStack(spacing: 8) {
                    ForEach(rows[r], id: \.self) { chip in
                        let on = selected.contains(chip)
                        Button {
                            withAnimation(anim) {
                                if on { selected.remove(chip) } else { selected.insert(chip) }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: on ? "checkmark" : (icons[chip] ?? "tag.fill"))
                                    .font(.caption.bold())
                                    .contentTransition(.symbolEffect(.replace))
                                Text(chip).font(.subheadline.bold())
                            }
                            .foregroundStyle(on ? backgroundColor : .primary)
                            .padding(.horizontal, 14)
                            .frame(height: 44)
                            .background(on ? c0 : surface, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(chip)
                        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
                    }
                }
            }
            Text(selected.isEmpty ? "Showing everyone" : "Showing \(selected.sorted().joined(separator: ", "))")
                .font(.subheadline).foregroundStyle(.secondary)
                .contentTransition(.opacity).animation(anim, value: selected)
        }
        .padding(20)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedCouponApplyFeedbackView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var code = ""
    @State private var applied = false
    @State private var invalid = false
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    func apply() {
        withAnimation(anim) {
            if code.uppercased() == "SAVE10" {
                applied = true; invalid = false
            } else {
                applied = false; invalid = true
            }
        }
    }
    var body: some View {
        previewContent
            .previewAutoDemo {
        code = "SAVE10"
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                apply()
            }
    }

    private var previewContent: some View {

        VStack(alignment: .leading, spacing: 14) {
            Text("Order summary").font(.headline)
            HStack {
                Text("Subtotal").foregroundStyle(.secondary)
                Spacer()
                Text("$120.00").monospacedDigit()
            }
            if applied {
                HStack {
                    Label("SAVE10", systemImage: "tag.fill").foregroundStyle(c0)
                    Spacer()
                    Text("-$12.00").monospacedDigit().foregroundStyle(c0)
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            Divider()
            HStack {
                Text("Total").font(.headline)
                Spacer()
                Text(applied ? "$108.00" : "$120.00").font(.headline.monospacedDigit())
                    .contentTransition(.numericText()).animation(anim, value: applied)
            }
            if applied {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.seal.fill").foregroundStyle(c0)
                    Text("Coupon applied").font(.subheadline.bold())
                    Spacer()
                    Button("Remove") { withAnimation(anim) { applied = false; code = "" } }
                        .buttonStyle(.plain).foregroundStyle(.red).frame(height: 44)
                        .accessibilityLabel(L10n.string("micro.a11y.remove_coupon", language: AppLanguage.detectFromSystem()))
                }
                .padding(.horizontal, 14)
                .background(c0.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(c0, style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                }
                .transition(.scale(scale: 0.95).combined(with: .opacity))
            } else {
                HStack(spacing: 10) {
                    TextField("Coupon code", text: $code)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(invalid ? Color.red : Color.clear, lineWidth: 1.5)
                        }
                    Button("Apply", action: apply)
                        .buttonStyle(.plain).font(.headline).foregroundStyle(backgroundColor)
                        .frame(width: 84, height: 48)
                        .background(c0, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .accessibilityLabel(L10n.string("micro.a11y.apply_coupon", language: AppLanguage.detectFromSystem()))
                }
                Text(invalid ? "That code is not valid. Check and try again." : "Hint for the demo: SAVE10")
                    .font(.caption).foregroundStyle(invalid ? .red : .secondary)
            }
        }
        .padding(20)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedOnboardingPageSwipeView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var page = 0
    @State private var dragX: CGFloat = 0
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let pages = [
        ("sparkles", "Welcome", "Everything you create stays in sync across your devices."),
        ("paintpalette.fill", "Make it yours", "Pick colors and motion that match your product, not a template."),
        ("paperplane.fill", "Ship it", "Copy production-ready SwiftUI and paste it into your project.")
    ]
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { page = 1 }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { page = 2 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 18) {
            HStack(spacing: 0) {
                ForEach(pages.indices, id: \.self) { i in
                    VStack(spacing: 14) {
                        ZStack {
                            Circle().fill([c0, c1, c2][i].opacity(0.16)).frame(width: 104, height: 104)
                            Image(systemName: pages[i].0).font(.system(size: 42)).foregroundStyle([c0, c1, c2][i])
                        }
                        Text(pages[i].1).font(.title3.bold())
                        Text(pages[i].2).font(.subheadline).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center).padding(.horizontal, 24)
                    }
                    .frame(width: 292)
                }
            }
            .offset(x: -CGFloat(page) * 292 + dragX)
            .frame(width: 292, height: 230)
            .clipped()
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 12)
                    .onChanged { value in
                        let atEdge = (page == 0 && value.translation.width > 0) || (page == 2 && value.translation.width < 0)
                        dragX = value.translation.width * (atEdge ? 0.3 : 1)
                    }
                    .onEnded { value in
                        withAnimation(anim) {
                            if value.translation.width < -60 { page = min(2, page + 1) }
                            if value.translation.width > 60 { page = max(0, page - 1) }
                            dragX = 0
                        }
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L10n.format("micro.a11y.onboarding_page", language: AppLanguage.detectFromSystem(), page + 1, pages[page].1))
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: withAnimation(anim) { page = min(2, page + 1) }
                case .decrement: withAnimation(anim) { page = max(0, page - 1) }
                @unknown default: break
                }
            }
            HStack(spacing: 7) {
                ForEach(0..<3, id: \.self) { i in
                    Capsule().fill(i == page ? c0 : surface)
                        .frame(width: i == page ? 26 : 8, height: 8)
                }
            }
            .animation(anim, value: page)
            HStack {
                Button("Skip") { withAnimation(anim) { page = 2 } }
                    .buttonStyle(.plain).foregroundStyle(.secondary).frame(width: 70, height: 48)
                    .opacity(page == 2 ? 0 : 1)
                Spacer()
                Button(page == 2 ? "Get started" : "Next") {
                    withAnimation(anim) { page = page == 2 ? 0 : page + 1 }
                }
                .buttonStyle(.plain).font(.headline).foregroundStyle(backgroundColor)
                .frame(width: 140, height: 48)
                .background(c0, in: Capsule())
                .accessibilityLabel(page == 2 ? "Get started" : "Next page")
            }
            .frame(width: 292)
        }
    }
}

struct RenewedLongPressContextMenuView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var pressing = false
    @State private var showMenu = false
    @State private var status = "Press and hold the card"
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { pressing = true }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { pressing = false; showMenu = true }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 16) {
            ZStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous).fill(c1.opacity(0.25))
                        Image(systemName: "photo.fill").font(.system(size: 40)).foregroundStyle(c1)
                    }
                    .frame(height: 120)
                    Text("Mountain trip").font(.headline)
                    Text("48 photos, shared with 3 people").font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(16)
                .frame(width: 272)
                .background(surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .scaleEffect(pressing ? 0.96 : 1)
                .animation(anim, value: pressing)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in pressing = true }
                        .onEnded { _ in pressing = false }
                )
                .gesture(
                    LongPressGesture(minimumDuration: 0.45)
                        .onEnded { _ in withAnimation(anim) { showMenu = true } }
                )
                .accessibilityElement(children: .combine)
                .accessibilityLabel(L10n.string("micro.a11y.mountain_album", language: AppLanguage.detectFromSystem()))
                .accessibilityAction(named: "Show actions") { withAnimation(anim) { showMenu = true } }
                if showMenu {
                    VStack(spacing: 0) {
                        ForEach([("square.and.arrow.up", "Share album"), ("bookmark.fill", "Save offline"), ("trash.fill", "Delete album")], id: \.1) { action in
                            Button {
                                withAnimation(anim) { showMenu = false; status = "\(action.1) selected" }
                            } label: {
                                HStack {
                                    Text(action.1).foregroundStyle(action.1.hasPrefix("Delete") ? .red : .primary)
                                    Spacer()
                                    Image(systemName: action.0).foregroundStyle(action.1.hasPrefix("Delete") ? .red : c0)
                                }
                                .padding(.horizontal, 16)
                                .frame(width: 240, height: 48)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(action.1)
                            if action.1 != "Delete album" { Divider().frame(width: 240) }
                        }
                    }
                    .background(backgroundColor, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: .black.opacity(0.22), radius: 18, y: 8)
                    .offset(y: 24)
                    .transition(.scale(scale: 0.85, anchor: .top).combined(with: .opacity))
                }
            }
            Text(status).font(.subheadline).foregroundStyle(.secondary)
                .contentTransition(.opacity).animation(anim, value: status)
        }
    }
}

struct RenewedHabitWeekCheckinView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var done: Set<Int> = [0, 1, 3]
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let days = ["M", "T", "W", "T", "F", "S", "S"]
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { _ = done.insert(2) }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { _ = done.insert(4) }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 18) {
            HStack(spacing: 16) {
                ZStack {
                    Circle().stroke(surface, lineWidth: 10)
                    Circle().trim(from: 0, to: CGFloat(done.count) / 7)
                        .stroke(c0, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 0) {
                        Text("\(done.count)/7").font(.headline.monospacedDigit())
                            .contentTransition(.numericText())
                        Text("days").font(.caption2).foregroundStyle(.secondary)
                    }
                }
                .frame(width: 84, height: 84)
                .animation(anim, value: done.count)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Morning run").font(.headline)
                    Text(done.count == 7 ? "Perfect week. Rest earned." : "\(7 - done.count) to go this week")
                        .font(.subheadline).foregroundStyle(.secondary)
                        .contentTransition(.opacity).animation(anim, value: done.count)
                }
                Spacer()
            }
            HStack(spacing: 2) {
                ForEach(days.indices, id: \.self) { i in
                    let on = done.contains(i)
                    Button {
                        withAnimation(anim) {
                            if on { done.remove(i) } else { done.insert(i) }
                        }
                    } label: {
                        VStack(spacing: 5) {
                            Text(days[i]).font(.caption.bold()).foregroundStyle(.secondary)
                            ZStack {
                                Circle().fill(on ? c0 : surface).frame(width: 34, height: 34)
                                Image(systemName: on ? "checkmark" : "plus")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(on ? backgroundColor : .secondary)
                                    .contentTransition(.symbolEffect(.replace))
                            }
                        }
                        .frame(width: 38, height: 64)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(on ? L10n.format("micro.a11y.day_done", language: AppLanguage.detectFromSystem(), i + 1) : L10n.format("micro.a11y.day_not_done", language: AppLanguage.detectFromSystem(), i + 1))
                    .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
                }
            }
        }
        .padding(20)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct RenewedCommandPaletteSearchView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var query = ""
    @State private var highlight = 0
    @State private var executed = ""
    @FocusState private var focused: Bool
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let commands = [
        ("doc.badge.plus", "New document", "Cmd N"),
        ("square.and.arrow.up", "Export as PDF", "Cmd E"),
        ("paintbrush.fill", "Change theme", "Cmd T"),
        ("person.2.fill", "Invite teammate", "Cmd I"),
        ("gearshape.fill", "Open settings", "Cmd ,")
    ]
    var filtered: [(String, String, String)] {
        query.isEmpty ? commands : commands.filter { $0.1.localizedCaseInsensitiveContains(query) }
    }
    func run(_ name: String) {
        withAnimation(anim) { executed = name; query = ""; highlight = 0 }
    }
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { query = "open" }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { highlight = 1 }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(c0)
                TextField("Type a command", text: $query)
                    .textFieldStyle(.plain)
                    .focused($focused)
                    .onSubmit { if filtered.indices.contains(highlight) { run(filtered[highlight].1) } }
                    .onKeyPress(.downArrow) {
                        highlight = min(max(filtered.count - 1, 0), highlight + 1)
                        return .handled
                    }
                    .onKeyPress(.upArrow) {
                        highlight = max(0, highlight - 1)
                        return .handled
                    }
                if !query.isEmpty {
                    Button { query = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary).frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.string("micro.a11y.clear_command", language: AppLanguage.detectFromSystem()))
                }
            }
            .padding(.leading, 16)
            .frame(height: 52)
            Divider()
            if filtered.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").font(.title2).foregroundStyle(.secondary)
                    Text("No command matches \(query)").font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(height: 110)
            } else {
                ForEach(filtered.indices, id: \.self) { i in
                    Button { run(filtered[i].1) } label: {
                        HStack(spacing: 12) {
                            Image(systemName: filtered[i].0).foregroundStyle(c0).frame(width: 24)
                            Text(filtered[i].1)
                            Spacer()
                            Text(filtered[i].2).font(.caption.monospaced()).foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 48)
                        .background(i == highlight ? c0.opacity(0.14) : Color.clear)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(filtered[i].1)
                }
            }
            Divider()
            Text(executed.isEmpty ? "Arrow keys move, Enter runs" : "Ran: \(executed)")
                .font(.caption).foregroundStyle(executed.isEmpty ? .secondary : c0)
                .frame(height: 36)
                .contentTransition(.opacity).animation(anim, value: executed)
        }
        .frame(width: 300)
        .background(backgroundColor, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(surface, lineWidth: 1) }
        .shadow(color: .black.opacity(0.14), radius: 16, y: 6)
        .onChange(of: query) { _, _ in highlight = 0 }
        .onTapGesture { focused = true }
    }
}

struct RenewedSidebarCollapseToggleView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var collapsed = false
    @State private var selection = "Home"
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let items = [("house.fill", "Home"), ("tray.full.fill", "Inbox"), ("chart.bar.fill", "Reports"), ("gearshape.fill", "Settings")]
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { collapsed = true }
        try? await Task.sleep(for: .milliseconds(650))
                if Task.isCancelled { return }
                withAnimation(anim) { collapsed = false; selection = "Projects" }
            }
    }

    private var previewContent: some View {

        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(items, id: \.1) { item in
                    Button {
                        withAnimation(anim) { selection = item.1 }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: item.0).frame(width: 24)
                            if !collapsed {
                                Text(item.1).lineLimit(1)
                                    .transition(.opacity)
                            }
                            Spacer(minLength: 0)
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(selection == item.1 ? backgroundColor : .primary)
                        .padding(.horizontal, 12)
                        .frame(height: 44)
                        .background {
                            if selection == item.1 {
                                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(c0)
                                    .matchedGeometryEffect(id: "sidebarSelection", in: ns)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.1)
                    .accessibilityAddTraits(selection == item.1 ? [.isButton, .isSelected] : .isButton)
                }
                Spacer()
                Button {
                    withAnimation(anim) { collapsed.toggle() }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: collapsed ? "sidebar.right" : "sidebar.left")
                            .frame(width: 24)
                            .contentTransition(.symbolEffect(.replace))
                        if !collapsed { Text("Collapse").lineLimit(1).transition(.opacity) }
                        Spacer(minLength: 0)
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 12)
                    .frame(height: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(collapsed ? "Expand sidebar" : "Collapse sidebar")
            }
            .padding(10)
            .frame(width: collapsed ? 68 : 176, height: 250)
            .background(surface.opacity(0.7))
            VStack(alignment: .leading, spacing: 10) {
                Text(selection).font(.title3.bold())
                    .contentTransition(.opacity).animation(anim, value: selection)
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 8, style: .continuous).fill(surface).frame(height: 34)
                }
                Spacer()
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: 300, height: 250)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(surface, lineWidth: 1) }
    }
}

struct RenewedToolbarOverflowActionsView: View {
    let colors: [Color]
    let background: Color
    var paletteColors: [Color] { colors }
    var backgroundColor: Color { background }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var ns

    @State private var expanded = false
    @State private var status = "Document saved"
    var c0: Color { paletteColors.indices.contains(0) ? paletteColors[0] : .blue }
    var c1: Color { paletteColors.indices.contains(1) ? paletteColors[1] : .teal }
    var c2: Color { paletteColors.indices.contains(2) ? paletteColors[2] : .orange }
    var c3: Color { paletteColors.indices.contains(3) ? paletteColors[3] : .purple }
    var surface: Color { Color.primary.opacity(0.07) }
    var anim: Animation { reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85) }

    let actions = [("square.and.arrow.up", "Share"), ("doc.on.doc.fill", "Duplicate"), ("arrow.down.doc.fill", "Export"), ("trash.fill", "Delete")]
    var body: some View {
        previewContent
            .previewAutoDemo {
        withAnimation(anim) { expanded = true }
            }
    }

    private var previewContent: some View {

        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "doc.text.fill").foregroundStyle(c1)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Quarterly report").font(.headline)
                    Text(status).font(.caption).foregroundStyle(.secondary)
                        .contentTransition(.opacity).animation(anim, value: status)
                }
                Spacer()
                Button {
                    withAnimation(anim) { expanded.toggle() }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.headline).foregroundStyle(c0)
                        .frame(width: 44, height: 44)
                        .background(surface, in: Circle())
                        .rotationEffect(.degrees(expanded ? 90 : 0))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(expanded ? "Hide more actions" : "Show more actions")
            }
            .padding(16)
            .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            HStack(spacing: 10) {
                ForEach(actions.indices, id: \.self) { i in
                    if expanded {
                        Button {
                            withAnimation(anim) { expanded = false; status = "\(actions[i].1) selected" }
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: actions[i].0)
                                    .foregroundStyle(actions[i].1 == "Delete" ? .red : c0)
                                Text(actions[i].1).font(.caption.bold())
                                    .foregroundStyle(actions[i].1 == "Delete" ? .red : .primary)
                            }
                            .frame(width: 66, height: 62)
                            .background(surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(actions[i].1)
                        .transition(.move(edge: .top).combined(with: .opacity)
                            .animation(reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.85).delay(Double(i) * 0.05)))
                    }
                }
            }
            .frame(height: 62)
        }
    }
}
