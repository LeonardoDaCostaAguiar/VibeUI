import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

enum RenewedMicroExports {
    static func snippet(for id: Int, colorsLiteral: String) -> String? {
        switch id {
        case 2:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct SearchFieldExpandView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                            .accessibilityLabel("Clear search")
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
                    .accessibilityLabel("Open search")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 4:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct AsyncSubmitButtonView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 8:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct UndoDeleteToastView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                    .accessibilityLabel("Delete \(item)")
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
                        .accessibilityLabel("Undo delete")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 9:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct DragReorderListView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                        .accessibilityLabel("Reorder \(item)")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 10:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct SwipeRowActionsView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                        .accessibilityLabel("Archive \(row)")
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
                        .accessibilityLabel("Delete \(row)")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 11:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct StarRatingScrubView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
            .accessibilityLabel("Rating")
            .accessibilityValue(rating == 0 ? "Not rated" : "\(rating) of 5, \(label)")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 12:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct PriceRangeSliderView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                    .accessibilityLabel("Minimum price")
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
                    .accessibilityLabel("Maximum price")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 14:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct CheckoutStepProgressView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                    .accessibilityLabel("Step \(i + 1), \(steps[i].1)\(i < step ? ", completed, tap to go back" : "")")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 16:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct OTPCodeEntryView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                    .accessibilityLabel("Verification code, 6 digits")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 17:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct PasswordStrengthMeterView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
            .accessibilityLabel("Password strength")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 18:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct DragToggleSwitchView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                .accessibilityLabel("Notifications")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 19:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct FilterChipSelectionView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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

        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Teams").font(.headline)
                Spacer()
                if !selected.isEmpty {
                    Button("Clear \(selected.count)") { withAnimation(anim) { selected = [] } }
                        .buttonStyle(.plain).foregroundStyle(c0).frame(height: 44)
                        .transition(.opacity)
                        .accessibilityLabel("Clear all filters")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 20:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct CouponApplyFeedbackView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                        .accessibilityLabel("Remove coupon")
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
                        .accessibilityLabel("Apply coupon")
                }
                Text(invalid ? "That code is not valid. Check and try again." : "Hint for the demo: SAVE10")
                    .font(.caption).foregroundStyle(invalid ? .red : .secondary)
            }
        }
        .padding(20)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 21:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct OnboardingPageSwipeView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
            .accessibilityLabel("Onboarding page \(page + 1) of 3, \(pages[page].1)")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 24:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct LongPressContextMenuView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                .accessibilityLabel("Mountain trip album")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 28:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct HabitWeekCheckinView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                    .accessibilityLabel("Day \(i + 1), \(on ? "done" : "not done")")
                    .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
                }
            }
        }
        .padding(20)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 29:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct CommandPaletteSearchView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                    .accessibilityLabel("Clear command search")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 30:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct SidebarCollapseToggleView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 32:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct ToolbarOverflowActionsView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 34:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct LoadMorePaginationView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                .accessibilityLabel("Load more reports")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 40:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct StorageQuotaSegmentsView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                .accessibilityLabel("\(categories[i].0), \(Int(categories[i].2)) gigabytes")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 42:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct LongPressReactionPickerView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                            .accessibilityLabel("React with \(options[i].1)")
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
            .accessibilityLabel("React to post")
            .accessibilityHint("Long press to choose a reaction")
            .accessibilityAction(named: "Choose reaction") { withAnimation(anim) { showPicker = true } }
            Text("Tap for heart, hold for more").font(.caption).foregroundStyle(.secondary)
        }
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 44:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct PhotoGalleryPagerView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                .accessibilityLabel("Photo \(index + 1) of 4, \(photos[index].1)")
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
                .accessibilityLabel("Previous photo")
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
                .accessibilityLabel("Next photo")
            }
            Text(zoomed ? "Double tap to zoom out" : "Drag, or double tap to zoom")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 46:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct AppearancePickerCardsView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                    .accessibilityLabel("\(options[i]) appearance")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 47:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct GoalProgressRingView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
            .accessibilityLabel("Step goal")
            .accessibilityValue("\(steps) of \(goal) steps, \(Int(fraction * 100)) percent")
            HStack(spacing: 12) {
                Button("Add 500") {
                    withAnimation(anim) { steps = min(goal, steps + 500) }
                }
                .buttonStyle(.plain).font(.headline).foregroundStyle(backgroundColor)
                .frame(width: 130, height: 48)
                .background(c0, in: Capsule())
                .disabled(steps >= goal)
                .opacity(steps >= goal ? 0.5 : 1)
                .accessibilityLabel("Add 500 steps")
                Button("Reset") { withAnimation(anim) { steps = 0 } }
                    .buttonStyle(.plain).foregroundStyle(c0)
                    .frame(width: 90, height: 48)
                    .background(surface, in: Capsule())
                    .accessibilityLabel("Reset steps")
            }
            Text(steps >= goal ? "Goal reached. Well done." : "\(goal - steps) steps to go")
                .font(.subheadline).foregroundStyle(.secondary)
                .contentTransition(.opacity).animation(anim, value: steps >= goal)
        }
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 48:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct PressableDepthButtonView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 49:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct SegmentedDragControlView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
            .accessibilityLabel("Period")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 50:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct ExpandableReadMoreView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 51:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct BookmarkSaveToastView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 52:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct CopyCodeFeedbackView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 53:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct WeekDayStripPickerView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                    .accessibilityLabel("\(days[i].0) \(days[i].1), \(events[i].count) events")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 54:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct PaywallBlurRevealView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 57:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct FocusTimerRingView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
            .accessibilityLabel("Focus timer")
            .accessibilityValue("\(timeLabel) remaining")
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
                .accessibilityLabel("Reset timer")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 59:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct AchievementBannerDropView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                            .accessibilityLabel("Dismiss achievement")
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
                    .accessibilityLabel("Achievement unlocked, seven-day streak")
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
            .accessibilityLabel("Complete lesson")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 60:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct RubberBandDragCardView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                .accessibilityLabel("Draggable card")
                .accessibilityHint("Drag in any direction, it springs back on release")
            }
            .frame(height: 210)
            Text("Offset \(Int(offset.width)), \(Int(offset.height))")
                .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
        }
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 65:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct ChatTypingIndicatorView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                    .accessibilityLabel("Ana is typing")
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
            .accessibilityLabel("Simulate incoming reply")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 68:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct DoubleTapLikePhotoView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
            .accessibilityLabel("Mountain photo, \(likeCount) likes")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 70:
            return #"""
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif

struct PermissionPrimerCardView: View {
    let paletteColors: [Color] = __COLORS__
    var backgroundColor: Color { paletteColors.last ?? .black }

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
                    .accessibilityLabel("Turn on notifications")
                    Button("Not now") {
                        withAnimation(anim) { decision = 2 }
                    }
                    .buttonStyle(.plain).foregroundStyle(.secondary)
                    .frame(width: 262, height: 48)
                    .accessibilityLabel("Not now")
                }
                .transition(.opacity)
            } else {
                Button("Reset demo") { withAnimation(anim) { decision = 0 } }
                    .buttonStyle(.plain).foregroundStyle(c0)
                    .frame(height: 48)
                    .transition(.opacity)
                    .accessibilityLabel("Reset permission demo")
            }
        }
        .padding(24)
        .frame(width: 300)
        .background(surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 71:
            return #"""
import SwiftUI

enum PhysicsSpring {
    static var follow: Animation { .spring(response: 0.21, dampingFraction: 0.83) }
    static var settle: Animation { .spring(response: 0.38, dampingFraction: 0.66) }
    static var soft: Animation { .spring(response: 0.39, dampingFraction: 0.74) }
    static var lead: Animation { .spring(response: 0.25, dampingFraction: 0.72) }
    static var trail: Animation { .spring(response: 0.46, dampingFraction: 0.69) }
    static var pop: Animation { .spring(response: 0.28, dampingFraction: 0.35) }
}

struct MagneticLeanView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset = CGSize.zero
    var primary: Color { paletteColors.first ?? .blue }
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.primary.opacity(0.05)).frame(width: 272, height: 150)
            Capsule().fill(primary).frame(width: 168, height: 56)
                .overlay {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.up.right")
                        Text("Continue").fontWeight(.bold)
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
                withAnimation(PhysicsSpring.follow) { offset = CGSize(width: dx * 0.35, height: dy * 0.35) }
            case .ended:
                withAnimation(PhysicsSpring.settle) { offset = .zero }
            }
        }
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 72:
            return #"""
import SwiftUI

enum PhysicsSpring {
    static var follow: Animation { .spring(response: 0.21, dampingFraction: 0.83) }
    static var settle: Animation { .spring(response: 0.38, dampingFraction: 0.66) }
    static var soft: Animation { .spring(response: 0.39, dampingFraction: 0.74) }
    static var lead: Animation { .spring(response: 0.25, dampingFraction: 0.72) }
    static var trail: Animation { .spring(response: 0.46, dampingFraction: 0.69) }
    static var pop: Animation { .spring(response: 0.28, dampingFraction: 0.35) }
}

struct StretchingBottomBarView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selected = 0
    @State private var leadX: CGFloat = 0
    @State private var trailX: CGFloat = 0
    private let icons = ["house.fill", "magnifyingglass", "heart.fill", "person.fill"]
    private let slot: CGFloat = 62
    var primary: Color { paletteColors.first ?? .blue }
    var body: some View {
        ZStack(alignment: .leading) {
            Capsule().fill(Color.primary.opacity(0.07)).frame(width: slot * 4 + 16, height: 64)
            Capsule().fill(primary.opacity(0.18))
                .frame(width: slot + abs(leadX - trailX), height: 48)
                .offset(x: 8 + min(leadX, trailX))
            HStack(spacing: 0) {
                ForEach(icons.indices, id: \.self) { index in
                    Button { select(index) } label: {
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
    private func select(_ index: Int) {
        selected = index
        let target = CGFloat(index) * slot
        if reduceMotion { leadX = target; trailX = target; return }
        withAnimation(PhysicsSpring.lead) { leadX = target }
        withAnimation(PhysicsSpring.trail) { trailX = target }
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 73:
            return #"""
import SwiftUI

enum PhysicsSpring {
    static var follow: Animation { .spring(response: 0.21, dampingFraction: 0.83) }
    static var settle: Animation { .spring(response: 0.38, dampingFraction: 0.66) }
    static var soft: Animation { .spring(response: 0.39, dampingFraction: 0.74) }
    static var lead: Animation { .spring(response: 0.25, dampingFraction: 0.72) }
    static var trail: Animation { .spring(response: 0.46, dampingFraction: 0.69) }
    static var pop: Animation { .spring(response: 0.28, dampingFraction: 0.35) }
}

struct GlidingTooltipView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var active = 0
    private let items = [("paintpalette.fill", "Palette"), ("wand.and.stars", "Animate"), ("square.and.arrow.up", "Export")]
    var primary: Color { paletteColors.first ?? .blue }
    var body: some View {
        VStack(spacing: 14) {
            Capsule().fill(primary).frame(width: 92, height: 34)
                .overlay {
                    Text(items[active].1).font(.caption.bold()).foregroundStyle(.white)
                        .contentTransition(.opacity)
                }
                .offset(x: CGFloat(active - 1) * 92)
            HStack(spacing: 0) {
                ForEach(items.indices, id: \.self) { index in
                    Button {
                        withAnimation(reduceMotion ? nil : PhysicsSpring.soft) { active = index }
                    } label: {
                        Image(systemName: items[index].0)
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(active == index ? primary : Color.secondary)
                            .frame(width: 92, height: 52)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 74:
            return #"""
import SwiftUI

enum PhysicsSpring {
    static var follow: Animation { .spring(response: 0.21, dampingFraction: 0.83) }
    static var settle: Animation { .spring(response: 0.38, dampingFraction: 0.66) }
    static var soft: Animation { .spring(response: 0.39, dampingFraction: 0.74) }
    static var lead: Animation { .spring(response: 0.25, dampingFraction: 0.72) }
    static var trail: Animation { .spring(response: 0.46, dampingFraction: 0.69) }
    static var pop: Animation { .spring(response: 0.28, dampingFraction: 0.35) }
}

struct SquashingSliderView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var value: CGFloat = 0.32
    @State private var squash: CGFloat = 0
    var primary: Color { paletteColors.first ?? .blue }
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Volume").font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(Int(value * 100))%").font(.headline.monospacedDigit()).foregroundStyle(primary)
            }
            GeometryReader { geo in
                let width = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.09)).frame(height: 14)
                    Capsule().fill(primary).frame(width: max(14, width * value), height: 14)
                    Circle().fill(primary).frame(width: 34, height: 34)
                        .scaleEffect(x: 1 + squash, y: 1 - squash * 0.55)
                        .offset(x: width * value - 17)
                }
                .frame(height: 44)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let next = min(max(drag.location.x / width, 0), 1)
                        squash = reduceMotion ? 0 : min(abs(next - value) * 2.4, 0.42)
                        value = next
                    }
                    .onEnded { _ in
                        withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { squash = 0 }
                    })
            }
            .frame(height: 44)
        }
        .frame(width: 292)
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 75:
            return #"""
import SwiftUI

enum PhysicsSpring {
    static var follow: Animation { .spring(response: 0.21, dampingFraction: 0.83) }
    static var settle: Animation { .spring(response: 0.38, dampingFraction: 0.66) }
    static var soft: Animation { .spring(response: 0.39, dampingFraction: 0.74) }
    static var lead: Animation { .spring(response: 0.25, dampingFraction: 0.72) }
    static var trail: Animation { .spring(response: 0.46, dampingFraction: 0.69) }
    static var pop: Animation { .spring(response: 0.28, dampingFraction: 0.35) }
}

struct PullCordThemeView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dark = false
    @State private var pull: CGFloat = 0
    var primary: Color { paletteColors.first ?? .blue }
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
                Text(dark ? "Good night" : "Good morning")
                    .font(.headline)
                    .foregroundStyle(dark ? Color.white : Color.primary)
                Spacer().frame(height: 18)
            }
            VStack(spacing: 0) {
                Rectangle().fill(Color.secondary.opacity(0.55)).frame(width: 2, height: 62 + pull)
                Circle().fill(primary).frame(width: 22, height: 22)
            }
            .offset(x: 96)
            .gesture(DragGesture()
                .onChanged { pull = min(max($0.translation.height, 0), 54) }
                .onEnded { _ in
                    if pull > 30 {
                        withAnimation(reduceMotion ? nil : PhysicsSpring.soft) { dark.toggle() }
                    }
                    withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { pull = 0 }
                })
        }
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 76:
            return #"""
import SwiftUI

enum PhysicsSpring {
    static var follow: Animation { .spring(response: 0.21, dampingFraction: 0.83) }
    static var settle: Animation { .spring(response: 0.38, dampingFraction: 0.66) }
    static var soft: Animation { .spring(response: 0.39, dampingFraction: 0.74) }
    static var lead: Animation { .spring(response: 0.25, dampingFraction: 0.72) }
    static var trail: Animation { .spring(response: 0.46, dampingFraction: 0.69) }
    static var pop: Animation { .spring(response: 0.28, dampingFraction: 0.35) }
}

struct MentionRiseView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false
    @State private var picked: String?
    private let people = [("Ana Prado", "ana"), ("Bruno Reis", "bruno"), ("Cecilia Melo", "cecilia")]
    var primary: Color { paletteColors.first ?? .blue }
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
                                Circle().fill(primary.opacity(0.16)).frame(width: 32, height: 32)
                                    .overlay(Text(String(person.0.prefix(1))).font(.caption.bold()).foregroundStyle(primary))
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(person.0).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                    Text("@\(person.1)").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 12).frame(height: 48).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .offset(y: shown ? 0 : 10)
                        .animation(reduceMotion ? nil : PhysicsSpring.settle.delay(Double(index) * 0.045), value: shown)
                    }
                }
                .padding(6)
                .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
            HStack(spacing: 8) {
                Text(picked.map { "Hi @\($0), look at this" } ?? "Hi @").font(.subheadline)
                Spacer()
                Image(systemName: "paperplane.fill").foregroundStyle(primary)
            }
            .padding(.horizontal, 16).frame(height: 52)
            .background(Color.primary.opacity(0.07), in: Capsule())
            .onTapGesture {
                picked = nil
                withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { shown.toggle() }
            }
        }
        .frame(width: 292)
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 77:
            return #"""
import SwiftUI

enum PhysicsSpring {
    static var follow: Animation { .spring(response: 0.21, dampingFraction: 0.83) }
    static var settle: Animation { .spring(response: 0.38, dampingFraction: 0.66) }
    static var soft: Animation { .spring(response: 0.39, dampingFraction: 0.74) }
    static var lead: Animation { .spring(response: 0.25, dampingFraction: 0.72) }
    static var trail: Animation { .spring(response: 0.46, dampingFraction: 0.69) }
    static var pop: Animation { .spring(response: 0.28, dampingFraction: 0.35) }
}

struct CharacterRingView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var count = 96
    private let limit = 140
    var primary: Color { paletteColors.first ?? .blue }
    private var fraction: CGFloat { min(CGFloat(count) / CGFloat(limit), 1) }
    private var ringColor: Color { fraction > 0.97 ? .red : (fraction > 0.85 ? .orange : primary) }
    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                Circle().stroke(Color.primary.opacity(0.1), lineWidth: 9)
                Circle().trim(from: 0, to: fraction)
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(limit - count)").font(.headline.monospacedDigit()).foregroundStyle(ringColor)
            }
            .frame(width: 92, height: 92)
            VStack(spacing: 10) {
                Button("Type more") {
                    withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { count = min(limit, count + 18) }
                }
                .buttonStyle(.borderedProminent).tint(primary)
                Button("Erase") {
                    withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { count = max(0, count - 24) }
                }
                .buttonStyle(.bordered)
            }
        }
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 78:
            return #"""
import SwiftUI

enum PhysicsSpring {
    static var follow: Animation { .spring(response: 0.21, dampingFraction: 0.83) }
    static var settle: Animation { .spring(response: 0.38, dampingFraction: 0.66) }
    static var soft: Animation { .spring(response: 0.39, dampingFraction: 0.74) }
    static var lead: Animation { .spring(response: 0.25, dampingFraction: 0.72) }
    static var trail: Animation { .spring(response: 0.46, dampingFraction: 0.69) }
    static var pop: Animation { .spring(response: 0.28, dampingFraction: 0.35) }
}

struct RollingPriceView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var yearly = false
    var primary: Color { paletteColors.first ?? .blue }
    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Capsule().fill(Color.primary.opacity(0.07)).frame(width: 228, height: 48)
                Capsule().fill(primary).frame(width: 110, height: 38)
                    .offset(x: yearly ? 55 : -55)
                HStack(spacing: 0) {
                    Text("Monthly").frame(width: 110)
                    Text("Yearly").frame(width: 110)
                }
                .font(.subheadline.weight(.bold))
            }
            .onTapGesture {
                withAnimation(reduceMotion ? nil : PhysicsSpring.settle) { yearly.toggle() }
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("$").font(.title3.bold()).foregroundStyle(.secondary)
                Text(yearly ? "24" : "29")
                    .font(.system(size: 54, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: yearly ? 24 : 29))
                Text("/mo").foregroundStyle(.secondary)
            }
            Text(yearly ? "Save 17% on the yearly plan" : "Cancel anytime")
                .font(.caption.weight(.semibold)).foregroundStyle(primary)
                .contentTransition(.opacity)
        }
        .animation(reduceMotion ? nil : PhysicsSpring.settle, value: yearly)
    }
}
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 79:
            return #"""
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

struct ListStretchRefreshView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pull: CGFloat = 0
    @State private var refreshing = false
    @State private var spin: Double = 0
    @State private var nextID = 0
    @State private var poolIndex = 0
    @State private var entries: [Entry] = [
        Entry(id: 1, icon: "photo.fill", title: "Luna at the park", detail: "12 min ago"),
        Entry(id: 2, icon: "message.fill", title: "Ana Prado replied", detail: "32 min ago"),
        Entry(id: 3, icon: "paintpalette.fill", title: "Palette saved", detail: "1 h ago"),
        Entry(id: 4, icon: "bell.fill", title: "Review reminder", detail: "2 h ago")
    ]
    private let pool: [(String, String, String)] = [
        ("sparkles", "Something new for you", "now"),
        ("heart.fill", "Someone liked your photo", "now"),
        ("envelope.fill", "A new message arrived", "now"),
        ("star.fill", "Featured item for you", "now")
    ]
    var primary: Color { paletteColors.first ?? .blue }
    private var progress: CGFloat { min(pull / 48, 1) }

    private struct Entry: Identifiable {
        let id: Int
        let icon: String
        let title: String
        let detail: String
    }

    var body: some View {
        VStack(spacing: 14) {
            Text("Pull the list to refresh").font(.subheadline.weight(.semibold))
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
                VStack(spacing: 8) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        HStack(spacing: 10) {
                            Circle().fill(primary.opacity(0.16)).frame(width: 32, height: 32)
                                .overlay {
                                    Image(systemName: entry.icon)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(primary)
                                }
                            VStack(alignment: .leading, spacing: 1) {
                                Text(entry.title).font(.subheadline.weight(.semibold)).lineLimit(1)
                                Text(entry.detail).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 12).frame(height: 44)
                        .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .transition(.asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .opacity))
                        .animation(reduceMotion ? nil : PhysicsSpring.settle.delay(Double(index) * 0.07), value: entries.map(\.id))
                    }
                }
                .padding(10)
                .offset(y: pull)
                ZStack {
                    Circle().stroke(Color.primary.opacity(0.12), lineWidth: 4)
                    Circle().trim(from: 0, to: refreshing ? 0.72 : progress)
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
            .gesture(DragGesture(minimumDistance: 6)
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
                })
            .onTapGesture { refresh() }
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 80:
            return #"""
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

struct CropFrameCornersView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var crop = CGRect(x: 36, y: 28, width: 200, height: 148)
    @State private var mode = 0
    @State private var dragStart: CGRect?
    private let photoW: CGFloat = 272
    private let photoH: CGFloat = 204
    private let minSide: CGFloat = 72
    private let corners: [(dx: CGFloat, dy: CGFloat)] = [(-1, -1), (1, -1), (-1, 1), (1, 1)]
    var primary: Color { paletteColors.first ?? .blue }
    var secondary: Color { paletteColors.dropFirst().first ?? .teal }
    var tertiary: Color { paletteColors.dropFirst(2).first ?? .orange }
    private var modeLabel: String { mode == 1 ? "Square" : (mode == 2 ? "4:5" : "Free") }
    private var ratio: CGFloat? { mode == 1 ? 1 : (mode == 2 ? 0.8 : nil) }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                LinearGradient(colors: [secondary, primary], startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle().fill(Color.white.opacity(0.85)).frame(width: 44, height: 44)
                    .position(x: 216, y: 48)
                Capsule().fill(Color.white.opacity(0.35)).frame(width: 86, height: 20)
                    .position(x: 78, y: 44)
                Capsule().fill(Color.white.opacity(0.25)).frame(width: 54, height: 14)
                    .position(x: 118, y: 66)
                Ellipse().fill(tertiary.opacity(0.55)).frame(width: 300, height: 130)
                    .position(x: 56, y: 198)
                Ellipse().fill(primary.opacity(0.45)).frame(width: 280, height: 120)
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
                    Circle().fill(Color.white.opacity(0.001)).frame(width: 46, height: 46)
                        .position(cornerPoint(dx: corners[index].dx, dy: corners[index].dy))
                        .gesture(DragGesture(minimumDistance: 0)
                            .onChanged { drag in
                                dragCorner(dx: corners[index].dx, dy: corners[index].dy, translation: drag.translation)
                            }
                            .onEnded { _ in dragStart = nil })
                }
            }
            .frame(width: photoW, height: photoH)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .contentShape(Rectangle())
            .onTapGesture { cycleAspect() }
            HStack(spacing: 8) {
                Text(modeLabel).font(.subheadline.weight(.bold)).foregroundStyle(primary)
                    .contentTransition(.opacity)
                    .animation(reduceMotion ? nil : PhysicsSpring.fade, value: mode)
                Spacer()
                Text("Drag the corners, tap changes aspect")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .frame(width: photoW)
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 81:
            return #"""
import SwiftUI

struct SmoothValueState: Equatable, Sendable {
    var value: Double
    var velocity: Double
    var target: Double

    init(value: Double, velocity: Double = 0, target: Double? = nil) {
        self.value = value
        self.velocity = velocity
        self.target = target ?? value
    }
}

enum SmoothValueMath {
    static let fixedStep: Double = 1.0 / 240.0
    static let maxFrameStep: Double = 0.1
    static let stiffness: Double = 64
    static let dampingRatio: Double = 0.92
    static let settleDistance: Double = 0.0005
    static let settleVelocity: Double = 0.005

    static var damping: Double {
        2 * dampingRatio * stiffness.squareRoot()
    }

    static func retargeted(_ state: SmoothValueState, to newTarget: Double) -> SmoothValueState {
        SmoothValueState(value: state.value, velocity: state.velocity, target: newTarget)
    }

    static func snapped(_ state: SmoothValueState, to newTarget: Double) -> SmoothValueState {
        SmoothValueState(value: newTarget, velocity: 0, target: newTarget)
    }

    static func isSettled(_ state: SmoothValueState) -> Bool {
        state.value == state.target && state.velocity == 0
    }

    static func stepped(_ state: SmoothValueState, dt: Double) -> SmoothValueState {
        guard dt > 0, !isSettled(state) else { return state }
        var next = state
        var remaining = min(dt, maxFrameStep)
        while remaining > 0 {
            let h = min(fixedStep, remaining)
            let acceleration = stiffness * (next.target - next.value) - damping * next.velocity
            next.velocity += acceleration * h
            next.value += next.velocity * h
            remaining -= h
        }
        if abs(next.target - next.value) < settleDistance, abs(next.velocity) < settleVelocity {
            next.value = next.target
            next.velocity = 0
        }
        return next
    }
}

struct GlidingValueView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var axisX = SmoothValueState(value: 0.18)
    @State private var axisY = SmoothValueState(value: 0.72)
    @State private var trail: [CGPoint] = []
    @State private var lastFrame: Date?
    @State private var demo = 0
    @State private var userInterrupted = false
    private let fieldW: CGFloat = 272
    private let fieldH: CGFloat = 168
    var primary: Color { paletteColors.first ?? .blue }
    var secondary: Color { paletteColors.dropFirst().first ?? .teal }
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
                    Text("Change the target mid-flight")
                        .font(.subheadline.weight(.semibold))
                    Text("Position and velocity carry over, no kink")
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
                .accessibilityLabel("Replay the demo")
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
                    Text("value, target \(Int((axisX.target * 100).rounded()))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 5) {
                    Text("velocity")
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
        .accessibilityLabel("Value gliding to the target")
        .accessibilityValue("\(Int((axisX.value * 100).rounded())) of 100, target \(Int((axisX.target * 100).rounded()))")
        .accessibilityHint("Drag or tap to change the target")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 82:
            return #"""
import SwiftUI

enum RecipeSpring {
    static var settle: Animation { .spring(response: 0.42, dampingFraction: 0.78) }
    static var pop: Animation { .spring(response: 0.34, dampingFraction: 0.62) }
    static var glide: Animation { .spring(response: 0.5, dampingFraction: 0.86) }
    static var snap: Animation { .spring(response: 0.3, dampingFraction: 0.72) }
}

private struct SegmentIconHeader: View {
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
            .accessibilityLabel("Replay the demo")
        }
        .frame(width: 272)
        .contentShape(Rectangle())
        .onTapGesture { replay() }
    }
}

struct SegmentIconScrubView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: Double = 0
    @State private var demo = 0
    @State private var userInterrupted = false
    private var primary: Color { paletteColors.first ?? .blue }
    private var secondary: Color { paletteColors.dropFirst().first ?? .teal }

    var body: some View {
        VStack(spacing: 16) {
            SegmentIconHeader(
                title: "Drag and the icon becomes another",
                subtitle: "Three segments, continuous reversible progress",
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
                        Text(progress < 0.5 ? "menu" : "close")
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
            .accessibilityLabel("Menu icon morphing into close by segments")
            .accessibilityValue("\(Int((progress * 100).rounded())) percent")
            .accessibilityHint("Drag to morph, release to settle")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 83:
            return #"""
import SwiftUI

enum RecipeSpring {
    static var settle: Animation { .spring(response: 0.42, dampingFraction: 0.78) }
    static var pop: Animation { .spring(response: 0.34, dampingFraction: 0.62) }
    static var glide: Animation { .spring(response: 0.5, dampingFraction: 0.86) }
    static var snap: Animation { .spring(response: 0.3, dampingFraction: 0.72) }
}

private struct CometTrailHeader: View {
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
            .accessibilityLabel("Replay the demo")
        }
        .frame(width: 272)
        .contentShape(Rectangle())
        .onTapGesture { replay() }
    }
}

struct CometTrailView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var head: Double = 0.12
    @State private var running = true
    @State private var demo = 0
    @State private var scrubbing = false
    private var primary: Color { paletteColors.first ?? .blue }
    private var secondary: Color { paletteColors.dropFirst().first ?? .teal }
    private let trailLength: Double = 0.34
    private let slices = 14

    var body: some View {
        VStack(spacing: 16) {
            CometTrailHeader(
                title: "A comet orbits the border",
                subtitle: "Sliding stroke window, head and tail",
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
                    Label(running ? "Pause" : "Resume", systemImage: running ? "pause.fill" : "play.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(primary)
                        .padding(.horizontal, 14)
                        .frame(height: 34)
                        .background(primary.opacity(0.12), in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                Text("Drag on the card to spin the comet")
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
                Text(running ? "Syncing" : "Paused")
                    .font(.subheadline.weight(.semibold))
                Text("The stroke never fills: it travels")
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
        .accessibilityLabel("Comet orbiting the card border")
        .accessibilityValue(running ? "Syncing" : "Paused")
        .accessibilityHint("Tap to pause or resume, drag to spin")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 84:
            return #"""
import SwiftUI

enum RecipeSpring {
    static var settle: Animation { .spring(response: 0.42, dampingFraction: 0.78) }
    static var pop: Animation { .spring(response: 0.34, dampingFraction: 0.62) }
    static var glide: Animation { .spring(response: 0.5, dampingFraction: 0.86) }
    static var snap: Animation { .spring(response: 0.3, dampingFraction: 0.72) }
}

private struct ThinkingPillHeader: View {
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
            .accessibilityLabel("Replay the demo")
        }
        .frame(width: 272)
        .contentShape(Rectangle())
        .onTapGesture { replay() }
    }
}

struct ThinkingPillView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stage = 0
    @State private var expanded = false
    @State private var demo = 0
    @State private var userInterrupted = false
    private var primary: Color { paletteColors.first ?? .blue }
    private var secondary: Color { paletteColors.dropFirst().first ?? .teal }
    private let statuses = ["Reading the context", "Planning the answer", "Writing"]
    private let steps = ["Context read", "Plan ready", "Answer written"]
    private var done: Bool { stage >= 3 }

    var body: some View {
        VStack(spacing: 16) {
            ThinkingPillHeader(
                title: "The pill shows the thinking",
                subtitle: "Tap to open the live steps",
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
                        Text("Done in 3.2 s")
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
            .accessibilityLabel("Thinking pill with steps")
            .accessibilityValue(done ? "Done" : statuses[min(stage, 2)])
            .accessibilityHint("Tap to open the steps")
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
            shimmerText(done ? "Thinking complete" : statuses[min(stage, 2)])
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
                        Text("now")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        case 85:
            return #"""
import SwiftUI

enum RecipeSpring {
    static var settle: Animation { .spring(response: 0.42, dampingFraction: 0.78) }
    static var pop: Animation { .spring(response: 0.34, dampingFraction: 0.62) }
    static var glide: Animation { .spring(response: 0.5, dampingFraction: 0.86) }
    static var snap: Animation { .spring(response: 0.3, dampingFraction: 0.72) }
}

private struct ChapterSeekHeader: View {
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
            .accessibilityLabel("Replay the demo")
        }
        .frame(width: 272)
        .contentShape(Rectangle())
        .onTapGesture { replay() }
    }
}

struct ChapterSeekBarView: View {
    let paletteColors: [Color] = __COLORS__
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: Double = 0.08
    @State private var playing = false
    @State private var scrubbing = false
    @State private var demo = 0
    @State private var userInterrupted = false
    private var primary: Color { paletteColors.first ?? .blue }
    private var secondary: Color { paletteColors.dropFirst().first ?? .teal }
    private let chapters: [(name: String, start: Double)] = [
        ("Opening", 0),
        ("The problem", 0.24),
        ("The turning point", 0.52),
        ("Finale", 0.8)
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
            ChapterSeekHeader(
                title: "Drag and snap to a chapter",
                subtitle: "Magnet at boundaries, preview while seeking",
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
                    .accessibilityLabel(playing ? "Pause" : "Play")
                    VStack(alignment: .leading, spacing: 1) {
                        Text(chapters[currentChapter].name)
                            .font(.subheadline.weight(.semibold))
                        Text("\(timeText(progress * duration)) of \(timeText(duration))")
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
        .accessibilityLabel("Video seek bar with chapters")
        .accessibilityValue("\(chapters[currentChapter].name), \(timeText(progress * duration))")
        .accessibilityHint("Drag to seek, chapters attract your finger")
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
"""#.replacingOccurrences(of: "__COLORS__", with: "[\(colorsLiteral)]")
        default:
            return nil
        }
    }
}
