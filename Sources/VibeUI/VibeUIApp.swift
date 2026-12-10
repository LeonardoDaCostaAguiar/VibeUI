import SwiftUI
#if os(macOS)
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        if let appIcon = AppResourceBundle.bundle.image(forResource: "ApplicationIcon") {
            NSApp.applicationIconImage = appIcon
        }
        NSApp.activate(ignoringOtherApps: true)
    }
}
#endif

@main
struct VibeUIApp: App {
    #if os(macOS)
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    #endif
    @StateObject private var viewModel = StudioViewModel()
    @StateObject private var updateChecker = AppUpdateChecker()

    var body: some Scene {
        WindowGroup {
            MainWorkspaceView()
                .environmentObject(viewModel)
                .preferredColorScheme(viewModel.forceDarkAppearance ? .dark : .light)
                .frame(minWidth: 1120, minHeight: 720)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .defaultSize(width: 1440, height: 900)
        .commands {
            VibeUICommands(
                language: viewModel.language,
                viewModel: viewModel,
                updateChecker: updateChecker
            )
        }

        Window(L10n.string("about.menu.title", language: viewModel.language), id: "about") {
            AboutView()
                .environmentObject(viewModel)
                .preferredColorScheme(viewModel.forceDarkAppearance ? .dark : .light)
                .workspaceWindowBackground(WorkspaceColors.background)
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 460, height: 520)

        Window(L10n.string("help.title", language: viewModel.language), id: "help") {
            HelpView()
                .environmentObject(viewModel)
                .preferredColorScheme(viewModel.forceDarkAppearance ? .dark : .light)
                .workspaceWindowBackground(WorkspaceColors.background)
        }
        .defaultSize(width: 720, height: 760)

        Window(L10n.string("updates.title", language: viewModel.language), id: "updates") {
            UpdateCheckView()
                .environmentObject(viewModel)
                .environmentObject(updateChecker)
                .preferredColorScheme(viewModel.forceDarkAppearance ? .dark : .light)
                .workspaceWindowBackground(WorkspaceColors.background)
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 380, height: 180)
    }
}

