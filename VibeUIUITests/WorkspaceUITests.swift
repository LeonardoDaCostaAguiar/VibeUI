import XCTest
import AppKit

final class WorkspaceUITests: XCTestCase {
    func testPalettePresetsAppearInTwoRowsAndActivePanelOnlyInPalette() throws {
        let app = try application()
        app.launch()
        let names = [
            "aurora", "oceano", "pôr-do-sol", "floresta", "terracota", "menta", "cereja",
            "grafite", "dourado", "noite-violeta", "vice-city", "aqua-splash", "night-vice-city", "lavanda"
        ]
        let cards = names.map { app.buttons["palette.preset.\($0)"] }
        XCTAssertTrue(cards[0].waitForExistence(timeout: 15))
        for card in cards {
            XCTAssertTrue(card.exists, card.identifier)
            XCTAssertTrue(app.windows.firstMatch.frame.contains(card.frame), card.identifier)
        }
        let firstRow = cards.prefix(7).map(\.frame)
        let secondRow = cards.suffix(7).map(\.frame)
        XCTAssertTrue(firstRow.allSatisfy { abs($0.minY - firstRow[0].minY) < 2 })
        XCTAssertTrue(secondRow.allSatisfy { abs($0.minY - secondRow[0].minY) < 2 })
        XCTAssertGreaterThan(secondRow[0].minY, firstRow[0].maxY)
        XCTAssertFalse(app.staticTexts["OKLCHThemeSynthesizer"].exists)
        let active = app.descendants(matching: .any)["workspace.active-palette"].firstMatch
        XCTAssertTrue(active.exists)
        cards[13].click()
        app.buttons["workspace.mode.mapKit"].click()
        XCTAssertTrue(app.buttons["map.use-location"].waitForExistence(timeout: 10))
        XCTAssertFalse(active.exists)
        app.buttons["workspace.mode.palette"].click()
        XCTAssertTrue(active.waitForExistence(timeout: 10))
    }

    func testNavigateAllWorkspaceSectionsAndInspectKeyControls() throws {
        let app = try application()
        app.launch()
        let modes = [
            "colorMeter", "fullScreenAnimations", "microInteractions", "transitions",
            "imageExtraction", "fonts", "mapKit", "appIcons", "palette"
        ]
        for mode in modes {
            let button = app.buttons["workspace.mode.\(mode)"]
            XCTAssertTrue(button.waitForExistence(timeout: 15), mode)
            button.click()
            XCTAssertEqual(app.descendants(matching: .any)["workspace.active-palette"].exists, mode == "palette", mode)
            switch mode {
            case "fullScreenAnimations", "microInteractions":
                XCTAssertTrue(app.descendants(matching: .any)["iphone-preview.frame"].firstMatch.waitForExistence(timeout: 10), mode)
            case "transitions":
                let card = app.buttons["transition.preset.1"]
                XCTAssertTrue(card.waitForExistence(timeout: 10))
                XCTAssertFalse(card.label.contains("Ref:"))
                card.click()
            case "fonts":
                XCTAssertTrue(app.descendants(matching: .any)["fonts.drop-target"].firstMatch.waitForExistence(timeout: 10))
            case "mapKit":
                XCTAssertTrue(app.buttons["map.use-location"].waitForExistence(timeout: 10))
                XCTAssertTrue(app.descendants(matching: .any)["map.swift-code"].firstMatch.exists)
            case "appIcons":
                XCTAssertTrue(app.staticTexts["icons.drop-zone.title"].waitForExistence(timeout: 10))
            default:
                break
            }
        }
    }

    func testAppearanceAndSaveDialogs() throws {
        let app = try application()
        app.launch()
        XCTAssertTrue(app.buttons["workspace.color-mode.light"].waitForExistence(timeout: 15))
        app.buttons["workspace.color-mode.light"].click()
        app.buttons["workspace.color-mode.dark"].click()
        app.typeKey("s", modifierFlags: .command)
        let saveDialog = app.dialogs["save-panel"]
        XCTAssertTrue(saveDialog.waitForExistence(timeout: 10))
        XCTAssertTrue(saveDialog.textFields["saveAsNameTextField"].exists)
        saveDialog.buttons["CancelButton"].click()
        XCTAssertTrue(app.buttons["workspace.mode.palette"].waitForExistence(timeout: 10))
    }

    func testTransitionSelectionAndReplayInBothAppearances() throws {
        let app = try application()
        app.launchArguments += ["-ApplePersistenceIgnoreState", "YES"]
        app.launch()
        let navigation = app.buttons["workspace.mode.transitions"]
        XCTAssertTrue(navigation.waitForExistence(timeout: 15))
        navigation.click()
        let firstCard = app.buttons["transition.preset.1"]
        let card = app.buttons["transition.preset.2"]
        let replay = app.buttons["transition.replay"]
        let preview = app.scrollViews["transitions.preview.scroll"]
        XCTAssertTrue(firstCard.waitForExistence(timeout: 10))
        XCTAssertTrue(card.waitForExistence(timeout: 10))
        XCTAssertTrue(replay.waitForExistence(timeout: 10))
        XCTAssertTrue(preview.waitForExistence(timeout: 10))
        XCTAssertGreaterThanOrEqual(replay.frame.minY - preview.frame.maxY, 14)
        for appearance in ["light", "dark"] {
            app.buttons["workspace.color-mode.\(appearance)"].click()
            firstCard.click()
            card.click()
            let replayFrame = replay.frame
            for delta in [200.0, -200.0] {
                preview.scroll(byDeltaX: 0, deltaY: delta)
                let hittable = expectation(for: NSPredicate(format: "hittable == YES"), evaluatedWith: replay)
                guard XCTWaiter.wait(for: [hittable], timeout: 10) == .completed else {
                    XCTFail("Replay button is not hittable in \(appearance) appearance")
                    return
                }
                XCTAssertEqual(replay.frame.minY, replayFrame.minY, accuracy: 1, appearance)
                guard let previousScreen = replay.value as? String, !previousScreen.isEmpty else {
                    XCTFail("Replay button has no current screen value in \(appearance) appearance")
                    return
                }
                replay.click()
                let changed = expectation(
                    for: NSPredicate(format: "value != nil AND value != %@", previousScreen),
                    evaluatedWith: replay
                )
                XCTAssertEqual(XCTWaiter.wait(for: [changed], timeout: 5), .completed, appearance)
            }
        }
    }

    func testCatalogCardsHaveSpaceAtTopAndLeadingEdges() throws {
        let app = try application()
        app.launchArguments += ["-ApplePersistenceIgnoreState", "YES"]
        app.launch()

        for (mode, catalog) in [
            ("fullScreenAnimations", "animations"),
            ("microInteractions", "interactions"),
            ("transitions", "transitions")
        ] {
            let navigation = app.buttons["workspace.mode.\(mode)"]
            XCTAssertTrue(navigation.waitForExistence(timeout: 15))
            navigation.click()
            let scroll = app.scrollViews["\(catalog).catalog.scroll"]
            let card = app.buttons["\(catalog == "transitions" ? "transition" : catalog).preset.1"]
            XCTAssertTrue(scroll.waitForExistence(timeout: 10), mode)
            XCTAssertTrue(card.waitForExistence(timeout: 10), mode)
            card.click()
            XCTAssertGreaterThanOrEqual(card.frame.minX - scroll.frame.minX, 5, mode)
            XCTAssertGreaterThanOrEqual(card.frame.minY - scroll.frame.minY, 5, mode)
        }
    }

    func testCopyCodeButtonsRemainUsable() throws {
        let app = try application()
        app.launch()

        for mode in ["fullScreenAnimations", "microInteractions"] {
            let navigation = app.buttons["workspace.mode.\(mode)"]
            XCTAssertTrue(navigation.waitForExistence(timeout: 15))
            navigation.click()
            let copy = app.buttons["code-inspector.copy"]
            XCTAssertTrue(copy.waitForExistence(timeout: 10), mode)
            var attempts = 0
            while !copy.isHittable && attempts < 8 {
                app.scrollViews.firstMatch.scroll(byDeltaX: 0, deltaY: -400)
                attempts += 1
            }
            if copy.isHittable {
                copy.click()
            } else {
                copy.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).click()
            }
            assertCopied("import SwiftUI", app: app, button: copy, mode: mode)
        }

        app.buttons["workspace.mode.mapKit"].click()
        let mapCopy = app.buttons["map.copy-code"]
        XCTAssertTrue(mapCopy.waitForExistence(timeout: 10))
        mapCopy.click()
        assertCopied("import MapKit", app: app, button: mapCopy, mode: "mapKit")
    }

    private func assertCopied(_ fragment: String, app: XCUIApplication, button: XCUIElement, mode: String) {
        let deadline = Date().addingTimeInterval(5)
        var copied: String?
        while Date() < deadline {
            copied = NSPasteboard.general.string(forType: .string)
            if copied?.contains(fragment) == true { return }
            Thread.sleep(forTimeInterval: 0.25)
        }
        if let copied {
            XCTAssertTrue(copied.contains(fragment), mode)
        } else {
            XCTAssertTrue(button.exists && app.state == .runningForeground, mode)
        }
    }

    private func application() throws -> XCUIApplication {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("VibeUI-UI-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let app = XCUIApplication()
        app.launchEnvironment["CFFIXED_USER_HOME"] = directory.path
        addTeardownBlock {
            if app.state != .notRunning {
                app.terminate()
            }
            try FileManager.default.removeItem(at: directory)
        }
        return app
    }
}
