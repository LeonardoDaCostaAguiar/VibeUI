import SwiftUI

struct PreviewAutoDemoModifier: ViewModifier {
    let action: @MainActor () async -> Void

    func body(content: Content) -> some View {
        content
            .task {
                try? await Task.sleep(for: .milliseconds(450))
                if Task.isCancelled { return }
                await action()
            }
    }
}

extension View {
    func previewAutoDemo(_ action: @escaping @MainActor () async -> Void) -> some View {
        modifier(PreviewAutoDemoModifier(action: action))
    }
}

private struct PreviewIsPlayingKey: EnvironmentKey {
    static let defaultValue = true
}

private struct PreviewPlaybackSpeedKey: EnvironmentKey {
    static let defaultValue = 1.0
}

extension EnvironmentValues {
    var previewIsPlaying: Bool {
        get { self[PreviewIsPlayingKey.self] }
        set { self[PreviewIsPlayingKey.self] = newValue }
    }

    var previewPlaybackSpeed: Double {
        get { self[PreviewPlaybackSpeedKey.self] }
        set { self[PreviewPlaybackSpeedKey.self] = newValue }
    }
}
