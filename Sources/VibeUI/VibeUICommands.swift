import SwiftUI

struct VibeUICommands: Commands {
    @Environment(\.openWindow) private var openWindow
    let language: AppLanguage
    @ObservedObject var viewModel: StudioViewModel
    @ObservedObject var updateChecker: AppUpdateChecker

    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button(L10n.string("about.menu.title", language: language)) {
                openWindow(id: "about")
            }

            Button(L10n.string("updates.menu", language: language)) {
                openWindow(id: "updates")
                Task {
                    await updateChecker.checkForUpdates(language: language)
                }
            }
            .disabled(isCheckingForUpdates)
        }

        CommandGroup(replacing: .newItem) {
            Button(L10n.string("file.save", language: language)) {
                viewModel.saveProject()
            }
            .keyboardShortcut("s", modifiers: .command)

            Button(L10n.string("file.save_as", language: language)) {
                viewModel.saveProjectAs()
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])

            Button(L10n.string("file.open", language: language)) {
                viewModel.openProject()
            }
            .keyboardShortcut("o", modifiers: .command)
        }

        CommandGroup(replacing: .help) {
            Button(L10n.string("help.menu", language: language)) {
                openWindow(id: "help")
            }
        }

    }

    private var isCheckingForUpdates: Bool {
        if case .checking = updateChecker.state {
            return true
        }
        return false
    }
}

