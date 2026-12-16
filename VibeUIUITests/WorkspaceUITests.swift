import XCTest
import AppKit

@MainActor
final class WorkspaceUITests: XCTestCase {
    private let modes = [
        "palette", "colorMeter", "fullScreenAnimations", "microInteractions",
        "transitions", "imageExtraction", "fonts", "mapKit", "appIcons", "exportCode"
    ]

    func testPalettePresetsAndActivePanelOnlyInPalette() throws {
        let app = try application()
        app.launch()
        let grid = app.descendants(matching: .any)["palette.presets-grid"].firstMatch
        XCTAssertTrue(grid.waitForExistence(timeout: 15))
        let cards = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "palette.preset."))
        XCTAssertGreaterThanOrEqual(cards.count, 14)
        let window = app.windows.firstMatch
        XCTAssertTrue(window.frame.intersects(cards.firstMatch.frame))
        let active = app.descendants(matching: .any)["workspace.active-palette"].firstMatch
        XCTAssertTrue(active.exists)
        clickWhenHittable(cards.firstMatch, "palette.preset first card")
        clickWhenHittable(app.buttons["workspace.mode.mapKit"], scrollView: app.scrollViews["workspace.sidebar.scroll"], "mapKit")
        XCTAssertTrue(app.buttons["map.use-location"].waitForExistence(timeout: 10))
        XCTAssertFalse(active.exists)
        clickWhenHittable(app.buttons["workspace.mode.palette"], scrollView: app.scrollViews["workspace.sidebar.scroll"], "palette")
        XCTAssertTrue(active.waitForExistence(timeout: 10))
        XCTAssertTrue(grid.waitForExistence(timeout: 10))
    }

    func testNavigateAllTenWorkspaceSectionsAndInspectKeyControls() throws {
        let app = try application()
        app.launch()
        XCTAssertEqual(modes.count, 10)
        for mode in modes {
            let button = app.buttons["workspace.mode.\(mode)"]
            guard clickWhenHittable(button, timeout: 15, scrollView: app.scrollViews["workspace.sidebar.scroll"], mode) else { return }
            guard assertKeyControl(for: mode, in: app) else { return }
            let activePalette = app.descendants(matching: .any)["workspace.active-palette"]
            if mode == "palette" {
                XCTAssertTrue(activePalette.waitForExistence(timeout: 10), mode)
            } else {
                let gone = expectation(for: NSPredicate(format: "exists == NO"), evaluatedWith: activePalette)
                XCTAssertEqual(XCTWaiter.wait(for: [gone], timeout: 10), .completed, mode)
            }
        }
    }

    func testAllSectionsFitMinimumWindowWithoutTruncatedNavigation() throws {
        let app = try application()
        app.launchArguments += ["-ApplePersistenceIgnoreState", "YES"]
        app.launchEnvironment["VIBEUI_WINDOW_MINIMUM"] = "1"
        app.launch()
        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 15))
        _ = waitForCondition(timeout: 15) {
            window.frame.width <= 1180 + 48 && window.frame.height <= 760 + 48
        }
        XCTAssertLessThanOrEqual(window.frame.width, 1180 + 48)
        XCTAssertLessThanOrEqual(window.frame.height, 760 + 48)
        XCTAssertGreaterThanOrEqual(window.frame.width, 900)
        XCTAssertGreaterThanOrEqual(window.frame.height, 600)
        XCTAssertGreaterThanOrEqual(window.frame.minX, -10, "window \(window.frame) must stay on screen")
        XCTAssertGreaterThanOrEqual(window.frame.minY, -10, "window \(window.frame) must stay on screen")
        let sidebar = app.scrollViews["workspace.sidebar.scroll"]
        XCTAssertTrue(sidebar.waitForExistence(timeout: 10))
        XCTAssertTrue(window.frame.contains(sidebar.frame), "sidebar scroll \(sidebar.frame) must stay inside window \(window.frame)")
        for mode in modes {
            let button = app.buttons["workspace.mode.\(mode)"]
            XCTAssertTrue(button.waitForExistence(timeout: 15), mode)
            _ = reveal(button, in: sidebar)
            XCTAssertTrue(
                waitForCondition(timeout: 10) {
                    button.isHittable || window.frame.contains(CGPoint(x: button.frame.midX, y: button.frame.midY))
                },
                "\(mode) frame \(button.frame) window \(window.frame)"
            )
            XCTAssertTrue(window.frame.contains(CGPoint(x: button.frame.midX, y: button.frame.midY)), mode)
            XCTAssertFalse(button.label.isEmpty, mode)
            XCTAssertGreaterThan(button.frame.width, 44, mode)
            XCTAssertGreaterThan(button.frame.height, 18, mode)
            guard clickWhenHittable(button, scrollView: sidebar, mode) else { return }
            let keyControl = keyControlElement(for: mode, in: app)
            XCTAssertTrue(keyControl.waitForExistence(timeout: 15), mode)
            if !window.frame.intersects(keyControl.frame) {
                _ = revealInContent(keyControl, in: app)
            }
            XCTAssertTrue(waitForCondition(timeout: 10) { window.frame.intersects(keyControl.frame) }, "\(mode) key control \(keyControl.frame) window \(window.frame)")
            XCTAssertGreaterThan(keyControl.frame.width, 0, mode)
            XCTAssertGreaterThan(keyControl.frame.height, 0, mode)
        }
    }

    func testAppearanceAndSaveDialogs() throws {
        let app = try application()
        app.launch()
        guard clickWhenHittable(app.buttons["workspace.color-mode.light"], timeout: 15, scrollView: app.scrollViews["workspace.sidebar.scroll"], "color-mode.light") else { return }
        guard clickWhenHittable(app.buttons["workspace.color-mode.dark"], scrollView: app.scrollViews["workspace.sidebar.scroll"], "color-mode.dark") else { return }
        app.typeKey("s", modifierFlags: .command)
        let saveDialog = app.dialogs["save-panel"]
        XCTAssertTrue(saveDialog.waitForExistence(timeout: 10))
        XCTAssertTrue(saveDialog.textFields["saveAsNameTextField"].exists)
        clickWhenHittable(saveDialog.buttons["CancelButton"], "save-panel Cancel")
        XCTAssertTrue(app.buttons["workspace.mode.palette"].waitForExistence(timeout: 10))
    }

    func testTransitionSelectionAndReplayInBothAppearances() throws {
        let app = try application()
        app.launchArguments += ["-ApplePersistenceIgnoreState", "YES"]
        app.launch()
        let navigation = app.buttons["workspace.mode.transitions"]
        guard clickWhenHittable(navigation, timeout: 15, scrollView: app.scrollViews["workspace.sidebar.scroll"], "transitions") else { return }
        let firstCard = app.buttons["transition.preset.1"]
        let card = app.buttons["transition.preset.2"]
        let replay = app.buttons["transition.replay"]
        let preview = app.scrollViews["transitions.preview.scroll"]
        XCTAssertTrue(firstCard.waitForExistence(timeout: 10))
        XCTAssertTrue(card.waitForExistence(timeout: 10))
        XCTAssertTrue(replay.waitForExistence(timeout: 10))
        XCTAssertTrue(preview.waitForExistence(timeout: 10))
        for appearance in ["light", "dark"] {
            guard clickWhenHittable(app.buttons["workspace.color-mode.\(appearance)"], scrollView: app.scrollViews["workspace.sidebar.scroll"], "color-mode.\(appearance)") else { return }
            guard clickWhenHittable(firstCard, scrollView: app.scrollViews["transitions.catalog.scroll"], "transition.preset.1 \(appearance)") else { return }
            guard clickWhenHittable(card, scrollView: app.scrollViews["transitions.catalog.scroll"], "transition.preset.2 \(appearance)") else { return }
            for _ in 0..<2 {
                guard reveal(replay, in: preview) else {
                    XCTFail("Replay button could not be revealed in \(appearance) appearance; frame \(replay.frame) preview \(preview.frame)")
                    return
                }
                guard let previousScreen = replay.value as? String, !previousScreen.isEmpty else {
                    XCTFail("Replay button has no current screen value in \(appearance) appearance")
                    return
                }
                guard clickWhenHittable(replay, "transition.replay \(appearance)") else { return }
                let changed = expectation(
                    for: NSPredicate(format: "value != nil AND value != %@", previousScreen),
                    evaluatedWith: replay
                )
                XCTAssertEqual(XCTWaiter.wait(for: [changed], timeout: 10), .completed, appearance)
            }
        }
    }

    func testCatalogCardsHaveSpaceAtTopAndLeadingEdges() throws {
        let app = try application()
        app.launchArguments += ["-ApplePersistenceIgnoreState", "YES"]
        app.launch()
        for (mode, catalog, cardPrefix) in [
            ("fullScreenAnimations", "animations", "animations"),
            ("microInteractions", "interactions", "interactions"),
            ("transitions", "transitions", "transition")
        ] {
            let navigation = app.buttons["workspace.mode.\(mode)"]
            guard clickWhenHittable(navigation, timeout: 15, scrollView: app.scrollViews["workspace.sidebar.scroll"], mode) else { return }
            let scroll = app.scrollViews["\(catalog).catalog.scroll"]
            let card = app.buttons["\(cardPrefix).preset.1"]
            XCTAssertTrue(scroll.waitForExistence(timeout: 10), mode)
            XCTAssertTrue(card.waitForExistence(timeout: 10), mode)
            guard clickWhenHittable(card, "\(cardPrefix).preset.1 \(mode)") else { return }
            XCTAssertGreaterThanOrEqual(card.frame.minX - scroll.frame.minX, 5, mode)
            XCTAssertGreaterThanOrEqual(card.frame.minY - scroll.frame.minY, 5, mode)
        }
    }

    func testCopyCodeButtonsRemainUsable() throws {
        let app = try application()
        app.launchArguments += ["-ApplePersistenceIgnoreState", "YES"]
        app.launch()
        for mode in ["fullScreenAnimations", "microInteractions"] {
            let navigation = app.buttons["workspace.mode.\(mode)"]
            guard clickWhenHittable(navigation, timeout: 15, scrollView: app.scrollViews["workspace.sidebar.scroll"], mode) else { return }
            let viewAndCopy = app.buttons["code-inspector.view-and-copy"]
            XCTAssertTrue(viewAndCopy.waitForExistence(timeout: 10), mode)
            XCTAssertFalse(app.buttons["code-inspector.copy"].exists, mode)
            XCTAssertFalse(app.descendants(matching: .any)["code-inspector.code"].firstMatch.exists, mode)
            clearPasteboard()
            guard clickWhenHittable(viewAndCopy, in: app, "code-inspector.view-and-copy \(mode)") else { return }
            assertCopied("import SwiftUI", mode: mode)
            let copy = app.buttons["code-inspector.copy"]
            XCTAssertTrue(copy.waitForExistence(timeout: 10), mode)
            XCTAssertTrue(app.descendants(matching: .any)["code-inspector.code"].firstMatch.exists, mode)
            clearPasteboard()
            guard clickWhenHittable(copy, in: app, "code-inspector.copy \(mode)") else { return }
            assertCopied("import SwiftUI", mode: mode)
            let hide = app.buttons["code-inspector.hide"]
            XCTAssertTrue(hide.waitForExistence(timeout: 10), mode)
            guard clickWhenHittable(hide, in: app, "code-inspector.hide \(mode)") else { return }
            let codeGone = expectation(for: NSPredicate(format: "exists == NO"), evaluatedWith: app.descendants(matching: .any)["code-inspector.code"].firstMatch)
            XCTAssertEqual(XCTWaiter.wait(for: [codeGone], timeout: 10), .completed, mode)
            XCTAssertTrue(app.buttons["code-inspector.view-and-copy"].waitForExistence(timeout: 10), mode)
            XCTAssertFalse(app.buttons["code-inspector.hide"].exists, mode)
        }
        guard clickWhenHittable(app.buttons["workspace.mode.mapKit"], scrollView: app.scrollViews["workspace.sidebar.scroll"], "mapKit") else { return }
        let mapViewAndCopy = app.buttons["map.view-and-copy-code"]
        XCTAssertTrue(mapViewAndCopy.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["map.copy-code"].exists)
        clearPasteboard()
        guard clickWhenHittable(mapViewAndCopy, in: app, "map.view-and-copy-code") else { return }
        assertCopied("import MapKit", mode: "mapKit")
        let mapCopy = app.buttons["map.copy-code"]
        XCTAssertTrue(mapCopy.waitForExistence(timeout: 10))
        XCTAssertTrue(app.descendants(matching: .any)["map.swift-code"].firstMatch.exists)
        clearPasteboard()
        guard clickWhenHittable(mapCopy, in: app, "map.copy-code") else { return }
        assertCopied("import MapKit", mode: "mapKit")
        let mapHide = app.buttons["map.hide-code"]
        XCTAssertTrue(mapHide.waitForExistence(timeout: 10))
        guard clickWhenHittable(mapHide, in: app, "map.hide-code") else { return }
        let mapCodeGone = expectation(for: NSPredicate(format: "exists == NO"), evaluatedWith: app.descendants(matching: .any)["map.swift-code"].firstMatch)
        XCTAssertEqual(XCTWaiter.wait(for: [mapCodeGone], timeout: 10), .completed)
        XCTAssertTrue(app.buttons["map.view-and-copy-code"].waitForExistence(timeout: 10))
        guard clickWhenHittable(app.buttons["workspace.mode.exportCode"], scrollView: app.scrollViews["workspace.sidebar.scroll"], "exportCode") else { return }
        let exportCopy = app.buttons["export.copy-code"]
        XCTAssertTrue(exportCopy.waitForExistence(timeout: 10))
        clearPasteboard()
        guard clickWhenHittable(exportCopy, in: app, "export.copy-code") else { return }
        assertCopied("import SwiftUI", mode: "exportCode")
    }

    private func keyControlElement(for mode: String, in app: XCUIApplication) -> XCUIElement {
        switch mode {
        case "palette":
            return app.descendants(matching: .any)["palette.presets-grid"].firstMatch
        case "colorMeter":
            return app.colorWells.firstMatch
        case "fullScreenAnimations", "microInteractions":
            return app.descendants(matching: .any)["iphone-preview.frame"].firstMatch
        case "transitions":
            return app.buttons["transition.preset.1"]
        case "imageExtraction":
            return app.descendants(matching: .any)["image.drop-panel"].firstMatch
        case "fonts":
            return app.descendants(matching: .any)["fonts.drop-target"].firstMatch
        case "mapKit":
            return app.buttons["map.use-location"]
        case "appIcons":
            return app.staticTexts["icons.drop-zone.title"]
        case "exportCode":
            return app.buttons["export.copy-code"]
        default:
            return app.windows.firstMatch
        }
    }

    private func assertKeyControl(for mode: String, in app: XCUIApplication) -> Bool {
        let control = keyControlElement(for: mode, in: app)
        guard control.waitForExistence(timeout: 10) else {
            XCTFail("\(mode) key control did not appear within 10s")
            return false
        }
        if mode == "transitions" {
            XCTAssertFalse(control.label.contains("Ref:"), mode)
            return clickWhenHittable(control, mode)
        }
        if mode == "mapKit" {
            XCTAssertTrue(app.buttons["map.view-and-copy-code"].exists)
            XCTAssertFalse(app.descendants(matching: .any)["map.swift-code"].firstMatch.exists)
        }
        return true
    }

    private func waitForCondition(timeout: TimeInterval, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            Thread.sleep(forTimeInterval: 0.2)
        }
        return condition()
    }

    @discardableResult
    private func reveal(_ element: XCUIElement, in scrollView: XCUIElement, timeout: TimeInterval = 20) -> Bool {
        guard element.waitForExistence(timeout: timeout), scrollView.waitForExistence(timeout: timeout) else {
            return false
        }
        if element.isHittable { return true }
        var sign: CGFloat = 1
        var flipped = false
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if element.isHittable { return true }
            let viewport = scrollView.frame
            let frame = element.frame
            let offset: CGFloat
            if frame.maxY > viewport.maxY {
                offset = frame.maxY - viewport.maxY
            } else if frame.minY < viewport.minY {
                offset = frame.minY - viewport.minY
            } else {
                _ = waitForCondition(timeout: 2) { element.isHittable }
                if element.isHittable { return true }
                offset = viewport.height / 2
            }
            let step = min(max(abs(offset) + 40, 160), max(viewport.height * 0.8, 160))
            let direction: CGFloat = offset > 0 ? -1 : 1
            let before = element.frame.minY
            scrollView.scroll(byDeltaX: 0, deltaY: sign * direction * step)
            let moved = waitForCondition(timeout: 2) {
                element.isHittable || abs(element.frame.minY - before) > 2
            }
            if element.isHittable { return true }
            if !moved || (offset > 0 && element.frame.minY > before + 2) || (offset < 0 && element.frame.minY < before - 2) {
                if flipped { return element.isHittable }
                flipped = true
                sign = -sign
            }
        }
        return element.isHittable
    }

    @discardableResult
    private func revealInContent(_ element: XCUIElement, in app: XCUIApplication, timeout: TimeInterval = 20) -> Bool {
        if element.isHittable { return true }
        let candidates = app.scrollViews.allElementsBoundByIndex.filter {
            $0.exists && $0.identifier != "workspace.sidebar.scroll" && $0.frame.width > 200 && $0.frame.height > 200
        }
        guard let content = candidates.max(by: { $0.frame.width * $0.frame.height < $1.frame.width * $1.frame.height }) else {
            return false
        }
        return reveal(element, in: content, timeout: timeout)
    }

    private func waitUntilHittable(_ element: XCUIElement, timeout: TimeInterval = 10) -> Bool {
        if element.isHittable {
            return true
        }
        let hittable = expectation(for: NSPredicate(format: "hittable == YES"), evaluatedWith: element)
        return XCTWaiter.wait(for: [hittable], timeout: timeout) == .completed
    }

    @discardableResult
    private func clickWhenHittable(
        _ element: XCUIElement,
        timeout: TimeInterval = 15,
        scrollView: XCUIElement? = nil,
        in app: XCUIApplication? = nil,
        _ label: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> Bool {
        guard element.waitForExistence(timeout: timeout) else {
            XCTFail("\(label) did not appear within \(Int(timeout))s", file: file, line: line)
            return false
        }
        if let scrollView, !element.isHittable {
            _ = reveal(element, in: scrollView, timeout: timeout)
        }
        if !element.isHittable, let app {
            _ = revealInContent(element, in: app, timeout: timeout)
        }
        if waitUntilHittable(element, timeout: min(timeout, 5)) {
            element.click()
            return true
        }
        if element.exists, element.frame.width > 0, element.frame.height > 0 {
            element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).click()
            return true
        }
        XCTFail("\(label) exists but is not hittable within \(Int(timeout))s; frame \(element.frame)", file: file, line: line)
        return false
    }


    private func clearPasteboard() {
        NSPasteboard.general.clearContents()
        XCTAssertNil(NSPasteboard.general.string(forType: .string))
    }

    private func assertCopied(_ fragment: String, mode: String) {
        let deadline = Date().addingTimeInterval(10)
        var copied: String?
        while Date() < deadline {
            copied = NSPasteboard.general.string(forType: .string)
            if copied?.contains(fragment) == true { return }
            Thread.sleep(forTimeInterval: 0.25)
        }
        guard let copied else {
            XCTFail("pasteboard ficou nil apos copiar em \(mode); esperado conter \(fragment)")
            return
        }
        XCTFail("pasteboard em \(mode) nao contem \(fragment): \(copied.prefix(120))")
    }

    private func application() throws -> XCUIApplication {
        continueAfterFailure = false
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("VibeUI-UI-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let app = XCUIApplication()
        app.launchEnvironment["CFFIXED_USER_HOME"] = directory.path
        app.launchEnvironment["VIBEUI_UI_TEST"] = "1"
        addTeardownBlock {
            if app.state != .notRunning {
                app.terminate()
            }
            try FileManager.default.removeItem(at: directory)
        }
        return app
    }
}
