import XCTest
@testable import VibeUI

final class RenewedCatalogTests: XCTestCase {
    private let renewedAnimationIDs: Set<Int> = [2, 3, 5, 7, 8, 10, 11, 13, 15, 16, 17, 18, 19, 21, 22, 23, 26, 28, 29, 30, 31, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 65, 66, 67, 70]
    private let renewedMicroIDs: Set<Int> = [2, 4, 8, 9, 10, 11, 12, 14, 16, 17, 18, 19, 20, 21, 24, 28, 29, 30, 32, 34, 40, 42, 44, 46, 47, 48, 49, 50, 51, 52, 53, 54, 57, 59, 60, 65, 68, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80]
    private let renewedTransitionIDs: Set<Int> = [2, 3, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 24, 25, 26, 27, 29]

    func testRenewedPresetsExistWithUniqueKindsAndTitles() {
        let animations = FullScreenAnimationPreset.allPresets.filter { renewedAnimationIDs.contains($0.id) }
        XCTAssertEqual(animations.count, 55)
        XCTAssertEqual(Set(animations.map(\.kind)).count, 55)
        XCTAssertEqual(Set(animations.map(\.title)).count, 55)
        let micros = MicroInteractionPreset.allPresets.filter { renewedMicroIDs.contains($0.id) }
        XCTAssertEqual(micros.count, 48)
        XCTAssertEqual(Set(micros.map(\.kind)).count, 48)
        XCTAssertEqual(Set(micros.map(\.title)).count, 48)
        let transitions = TransitionPreset.all.filter { renewedTransitionIDs.contains($0.id) }
        XCTAssertEqual(transitions.count, 18)
        XCTAssertEqual(Set(transitions.map(\.motion)).count, 18)
    }

    func testRenewedPresetsAreLocalizedInAllLanguages() {
        for preset in FullScreenAnimationPreset.allPresets where renewedAnimationIDs.contains(preset.id) {
            assertLocalizedPair(
                title: { preset.localizedTitle(language: $0) },
                subtitle: { preset.localizedSubtitle(language: $0) },
                keyPrefix: "animations.preset.",
                context: "animation \(preset.id)"
            )
        }
        for preset in MicroInteractionPreset.allPresets where renewedMicroIDs.contains(preset.id) {
            assertLocalizedPair(
                title: { preset.localizedTitle(language: $0) },
                subtitle: { preset.localizedSubtitle(language: $0) },
                keyPrefix: "micro.preset.",
                context: "micro \(preset.id)"
            )
        }
        for preset in TransitionPreset.all where renewedTransitionIDs.contains(preset.id) {
            assertLocalizedPair(
                title: { preset.localizedTitle(language: $0) },
                subtitle: { preset.localizedSubtitle(language: $0) },
                keyPrefix: "transition.",
                context: "transition \(preset.id)"
            )
            let englishMotionName = preset.motion.localizedName(language: .en)
            for language in AppLanguage.allCases {
                let motionName = preset.motion.localizedName(language: language)
                XCTAssertFalse(motionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "transition \(preset.id) motion \(language.rawValue)")
                XCTAssertFalse(motionName.hasPrefix("transition.motion."), "transition \(preset.id) motion leaks key: \(motionName)")
                if language != .en {
                    XCTAssertNotEqual(motionName, englishMotionName, "transition \(preset.id) motion \(language.rawValue) falls back to English")
                }
            }
        }
    }

    func testRenewedExportsExistForEveryPreset() {
        for id in renewedAnimationIDs {
            let snippet = RenewedAnimationExports.snippet(for: id, colorsLiteral: "Color.blue, Color.mint")
            XCTAssertNotNil(snippet)
            XCTAssertTrue(snippet?.contains("import SwiftUI") == true)
        }
        for id in renewedMicroIDs {
            let snippet = RenewedMicroExports.snippet(for: id, colorsLiteral: "Color.blue, Color.mint")
            XCTAssertNotNil(snippet)
            XCTAssertTrue(snippet?.contains("import SwiftUI") == true)
        }
        for id in renewedTransitionIDs {
            let snippet = RenewedTransitionExports.snippet(for: id)
            XCTAssertNotNil(snippet)
            XCTAssertTrue(snippet?.contains(".transition(") == true)
            XCTAssertNotNil(RenewedTransitions.transition(for: id))
            XCTAssertNotNil(RenewedTransitions.animation(for: id))
        }
    }

    private func assertLocalizedPair(
        title: (AppLanguage) -> String,
        subtitle: (AppLanguage) -> String,
        keyPrefix: String,
        context: String
    ) {
        let englishTitle = title(.en)
        let englishSubtitle = subtitle(.en)
        for language in AppLanguage.allCases {
            let localizedTitle = title(language)
            let localizedSubtitle = subtitle(language)
            XCTAssertFalse(
                localizedTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                "\(context) \(language.rawValue) title"
            )
            XCTAssertFalse(
                localizedSubtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                "\(context) \(language.rawValue) subtitle"
            )
            XCTAssertFalse(localizedTitle.hasPrefix(keyPrefix), "\(context) \(language.rawValue) title leaks key: \(localizedTitle)")
            XCTAssertFalse(localizedSubtitle.hasPrefix(keyPrefix), "\(context) \(language.rawValue) subtitle leaks key: \(localizedSubtitle)")
            if language != .en {
                XCTAssertNotEqual(localizedTitle, englishTitle, "\(context) \(language.rawValue) title falls back to English")
                XCTAssertNotEqual(localizedSubtitle, englishSubtitle, "\(context) \(language.rawValue) subtitle falls back to English")
            }
        }
    }
}
