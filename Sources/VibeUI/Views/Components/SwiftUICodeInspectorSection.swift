import SwiftUI

struct SwiftUICodeInspectorSection: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme
    let title: String
    let subtitle: String
    let code: String
    let copyButtonLabel: String
    let toastMessage: String
    var maxCodeHeight: CGFloat = 240
    var toggleAccessibilityIdentifier: String = "code-inspector.toggle"
    var viewAndCopyAccessibilityIdentifier: String = "code-inspector.view-and-copy"
    var copyAccessibilityIdentifier: String = "code-inspector.copy"
    var hideAccessibilityIdentifier: String = "code-inspector.hide"
    var codeAccessibilityIdentifier: String = "code-inspector.code"
    var onCopy: (() -> Void)? = nil
    var initiallyExpanded: Bool = false
    var externalIsExpanded: Binding<Bool>? = nil

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isExpanded: Bool

    init(title: String, subtitle: String, code: String, copyButtonLabel: String, toastMessage: String, maxCodeHeight: CGFloat = 240, toggleAccessibilityIdentifier: String = "code-inspector.toggle", viewAndCopyAccessibilityIdentifier: String = "code-inspector.view-and-copy", copyAccessibilityIdentifier: String = "code-inspector.copy", hideAccessibilityIdentifier: String = "code-inspector.hide", codeAccessibilityIdentifier: String = "code-inspector.code", onCopy: (() -> Void)? = nil, initiallyExpanded: Bool = false, externalIsExpanded: Binding<Bool>? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.code = code
        self.copyButtonLabel = copyButtonLabel
        self.toastMessage = toastMessage
        self.maxCodeHeight = maxCodeHeight
        self.toggleAccessibilityIdentifier = toggleAccessibilityIdentifier
        self.viewAndCopyAccessibilityIdentifier = viewAndCopyAccessibilityIdentifier
        self.copyAccessibilityIdentifier = copyAccessibilityIdentifier
        self.hideAccessibilityIdentifier = hideAccessibilityIdentifier
        self.codeAccessibilityIdentifier = codeAccessibilityIdentifier
        self.onCopy = onCopy
        self.initiallyExpanded = initiallyExpanded
        self.externalIsExpanded = externalIsExpanded
        _isExpanded = State(initialValue: externalIsExpanded?.wrappedValue ?? initiallyExpanded)
    }
    @State private var isCopiedRecently: Bool = false
    @State private var copyResetTask: Task<Void, Never>?

    private var expansionAnimation: Animation? {
        reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.82)
    }

    private var expandedStateValue: String {
        L10n.string(isExpanded ? "common.expanded" : "common.collapsed", language: viewModel.language)
    }

    var body: some View {
        StagePanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                HStack(spacing: DesignTokens.Spacing.md) {
                    Button {
                        withAnimation(expansionAnimation) {
                            isExpanded.toggle()
                        }
                    } label: {
                        HStack(spacing: DesignTokens.Spacing.sm) {
                            Image(systemName: isExpanded ? "chevron.down.circle.fill" : "chevron.right.circle.fill")
                                .font(.subheadline)
                                .foregroundStyle(theme.accentText)

                            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                                Text(title)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(theme.textPrimary)
                                Text(subtitle)
                                    .font(.caption2)
                                    .foregroundStyle(theme.textSecondary)
                            }
                        }
                        .frame(minHeight: DesignTokens.HitTarget.minimum)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier(toggleAccessibilityIdentifier)
                    .accessibilityLabel(title)
                    .accessibilityValue(expandedStateValue)
                    .accessibilityHint(
                        L10n.string(
                            isExpanded ? "common.hide_code" : "common.view_and_copy_code",
                            language: viewModel.language
                        )
                    )

                    Spacer()

                    BadgeChip(title: "SwiftUI", tintText: theme.accentText)

                    if isExpanded {
                        ChromeActionButton(
                            title: L10n.string("common.hide", language: viewModel.language),
                            systemImage: "chevron.up",
                            isProminent: false
                        ) {
                            withAnimation(expansionAnimation) {
                                isExpanded = false
                            }
                        }
                        .accessibilityIdentifier(hideAccessibilityIdentifier)
                        .accessibilityValue(expandedStateValue)

                        ChromeActionButton(
                            title: isCopiedRecently
                                ? L10n.string("common.copied", language: viewModel.language)
                                : copyButtonLabel,
                            systemImage: isCopiedRecently ? "checkmark" : "doc.on.doc",
                            isProminent: true
                        ) {
                            copyCode()
                        }
                        .accessibilityIdentifier(copyAccessibilityIdentifier)
                    } else {
                        ChromeActionButton(
                            title: isCopiedRecently
                                ? L10n.string("common.copied", language: viewModel.language)
                                : L10n.string("common.view_and_copy_code", language: viewModel.language),
                            systemImage: isCopiedRecently ? "checkmark" : "doc.on.doc",
                            isProminent: true
                        ) {
                            withAnimation(expansionAnimation) {
                                isExpanded = true
                            }
                            copyCode()
                        }
                        .accessibilityIdentifier(viewAndCopyAccessibilityIdentifier)
                        .accessibilityValue(expandedStateValue)
                    }
                }

                if isExpanded {
                    JetBrainsCodeBlock(code: code, maxHeight: maxCodeHeight)
                        .accessibilityIdentifier(codeAccessibilityIdentifier)
                        .transition(.opacity)
                }
            }
        }
        .onChange(of: externalIsExpanded?.wrappedValue) { _, newValue in
            if let newValue, newValue != isExpanded {
                withAnimation(expansionAnimation) {
                    isExpanded = newValue
                }
            }
        }
        .onChange(of: isExpanded) { _, newValue in
            if let externalIsExpanded, externalIsExpanded.wrappedValue != newValue {
                externalIsExpanded.wrappedValue = newValue
            }
        }
    }

    private func copyCode() {
        if let onCopy {
            onCopy()
        } else {
            viewModel.copyCustomCode(code, label: toastMessage)
        }
        withAnimation(.easeInOut(duration: 0.2)) {
            isCopiedRecently = true
        }
        copyResetTask?.cancel()
        copyResetTask = Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            guard !Task.isCancelled else { return }
            isCopiedRecently = false
        }
    }
}

struct JetBrainsCodeBlock: View {
    let code: String
    var maxHeight: CGFloat? = nil

    var body: some View {
        ScrollView([.vertical, .horizontal], showsIndicators: true) {
            Text(SwiftSyntaxHighlighter.highlighted(code))
                .font(CodeFont.make(size: DesignTokens.Typography.codeSize))
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .padding(DesignTokens.Layout.cardPadding)
                .textSelection(.enabled)
        }
        .frame(maxHeight: maxHeight)
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous))
    }
}
