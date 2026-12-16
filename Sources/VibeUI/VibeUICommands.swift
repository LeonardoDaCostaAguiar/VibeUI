import SwiftUI
#if os(macOS)
import AppKit
#endif
import UniformTypeIdentifiers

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

            Divider()

            Button(L10n.string("updates.menu", language: language)) {
                openWindow(id: "updates")
                Task {
                    await updateChecker.checkForUpdates(language: language)
                }
            }
            .disabled(isCheckingForUpdates)
        }

        CommandGroup(replacing: .saveItem) {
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

            Divider()

            Button(L10n.string("projects.delete_saved", language: language)) {
                viewModel.deleteSavedPalette()
            }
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

func sanitizedPaletteExportFilename(_ raw: String) -> String {
    let invalid = CharacterSet(charactersIn: "/:\\?*\"<>|")
    let cleaned = raw.unicodeScalars.map { invalid.contains($0) ? "-" : String($0) }.joined()
    let trimmed = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "VibeUI Palette" : trimmed
}
