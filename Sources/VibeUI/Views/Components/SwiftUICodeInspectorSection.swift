import SwiftUI

private struct CodeUpdateAnimationModifier: ViewModifier {
    let code: String
    let cornerRadius: CGFloat
    @State private var isHighlighted = false
    @State private var updateTask: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .scaleEffect(isHighlighted ? 1.004 : 1)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        isHighlighted ? WorkspaceColors.accent : Color.white.opacity(0.14),
                        lineWidth: isHighlighted ? 2 : 1
                    )
                    .animation(.easeInOut(duration: 0.25), value: isHighlighted)
            }
            .animation(.easeOut(duration: 0.2), value: isHighlighted)
            .onChange(of: code) { _, _ in
                updateTask?.cancel()
                withAnimation(.easeOut(duration: 0.2)) {
                    isHighlighted = true
                }
                updateTask = Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 750_000_000)
                    guard !Task.isCancelled else { return }
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isHighlighted = false
                    }
                }
            }
            .onDisappear {
                updateTask?.cancel()
            }
    }
}

extension View {
    func codeUpdateAnimation(for code: String, cornerRadius: CGFloat = 12) -> some View {
        modifier(CodeUpdateAnimationModifier(code: code, cornerRadius: cornerRadius))
    }
}

struct SwiftUICodeInspectorSection: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    let title: String
    let subtitle: String
    let code: String
    let copyButtonLabel: String
    let toastMessage: String
    var maxCodeHeight: CGFloat = 240

    @State private var isExpanded: Bool = true
    @State private var isCopiedRecently: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                        isExpanded.toggle()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: isExpanded ? "chevron.down.circle.fill" : "chevron.right.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(WorkspaceColors.accent)

                        VStack(alignment: .leading, spacing: 1) {
                            Text(title)
                                .font(.subheadline.bold())
                                .foregroundStyle(.primary)
                            Text(subtitle)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .buttonStyle(.plain)

                Spacer()

                Text("SwiftUI")
                    .font(.system(size: 10, weight: .bold, design: .default))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(WorkspaceColors.accent.opacity(0.16), in: Capsule())
                    .foregroundStyle(WorkspaceColors.accent)

                Button {
                    viewModel.copyCustomCode(code, label: toastMessage)
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isCopiedRecently = true
                    }
                    Task {
                        try? await Task.sleep(nanoseconds: 1_800_000_000)
                        isCopiedRecently = false
                    }
                } label: {
                    Label(
                        isCopiedRecently
                            ? L10n.string("common.copied", language: viewModel.language)
                            : copyButtonLabel,
                        systemImage: isCopiedRecently ? "checkmark" : "doc.on.doc"
                    )
                    .font(.caption2.bold())
                }
                .buttonStyle(WorkspaceNeumorphicButtonStyle(
                    background: isCopiedRecently ? .green : WorkspaceColors.accent,
                    foreground: isCopiedRecently ? .white : WorkspaceColors.accentForeground
                ))
                .accessibilityIdentifier("code-inspector.copy")
            }

            if isExpanded {
                ScrollView([.vertical, .horizontal], showsIndicators: true) {
                    Text(code)
                        .font(CodeFont.make(size: 11.5))
                        .contentTransition(.opacity)
                        .animation(.easeInOut(duration: 0.2), value: code)
                        .foregroundStyle(Color(red: 0.90, green: 0.94, blue: 1.0))
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .padding(14)
                        .textSelection(.enabled)
                }
                .frame(maxHeight: maxCodeHeight)
                .background(Color.black.opacity(0.84), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .codeUpdateAnimation(for: code)
            }
        }
        .padding(14)
        .neumorphicSurface(cornerRadius: 18)
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.primary.opacity(0.1), lineWidth: 1)
        )
    }
}

