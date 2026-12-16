import XCTest
@testable import VibeUI

final class CenturyCatalogTests: XCTestCase {
    func testCatalogCountsAreOneHundredEightyFiveOneHundredFive() {
        XCTAssertEqual(FullScreenAnimationPreset.allPresets.count, 100)
        XCTAssertEqual(MicroInteractionPreset.allPresets.count, 85)
        XCTAssertEqual(TransitionPreset.all.count, 105)
        XCTAssertEqual(FullScreenAnimationPreset.allPresets.map(\.id), Array(1...100))
        XCTAssertEqual(MicroInteractionPreset.allPresets.map(\.id), Array(1...85))
        XCTAssertEqual(TransitionPreset.all.map(\.id), Array(1...105))
    }

    func testCenturyAnimationsExistLocalizedWithExports() {
        let century = FullScreenAnimationPreset.allPresets.filter { $0.id >= 73 }
        XCTAssertEqual(century.count, 28)
        XCTAssertEqual(Set(century.map(\.kind)).count, 28)
        XCTAssertEqual(Set(century.map(\.title)).count, 28)
        for preset in century {
            assertLocalizedPair(
                title: { preset.localizedTitle(language: $0) },
                subtitle: { preset.localizedSubtitle(language: $0) },
                keyPrefix: "animations.preset.",
                context: "animation \(preset.id)"
            )
            let snippet = CenturyAnimationExports.snippet(for: preset.id, colorsLiteral: "Color.red")
            XCTAssertNotNil(snippet)
            XCTAssertFalse(snippet?.isEmpty ?? true)
        }
        XCTAssertNil(CenturyAnimationExports.snippet(for: 72, colorsLiteral: "Color.red"))
        XCTAssertNil(CenturyAnimationExports.snippet(for: 101, colorsLiteral: "Color.red"))
    }

    func testCenturyTransitionsExistLocalizedWithExports() {
        let century = TransitionPreset.all.filter { (31...100).contains($0.id) }
        XCTAssertEqual(century.count, 70)
        XCTAssertEqual(Set(century.map(\.motion)).count, 70)
        for preset in century {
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
            XCTAssertFalse(preset.swiftUISnippet.isEmpty)
            XCTAssertNotNil(CenturyTransitionExports.snippet(for: preset.id))
            XCTAssertNotNil(CenturyTransitions.transition(for: preset.id))
            XCTAssertNotNil(CenturyTransitions.animation(for: preset.id))
        }
        XCTAssertNil(CenturyTransitionExports.snippet(for: 30))
        XCTAssertNil(CenturyTransitionExports.snippet(for: 101))
    }

    func testCutMicrosAreGone() {
        let titles = Set(MicroInteractionPreset.allPresets.map(\.title))
        XCTAssertFalse(titles.contains("Holographic Card 3D Tilt"))
        XCTAssertFalse(titles.contains("Wishlist Heart Particle Pop"))
        XCTAssertFalse(titles.contains("MatchedGeometry Pill Tabs"))
        XCTAssertFalse(titles.contains("Rolling Digit Stepper"))
        XCTAssertFalse(titles.contains("Folding Cell Accordion Card"))
        XCTAssertFalse(titles.contains("Gooey Tab Indicator Bar"))
        XCTAssertFalse(titles.contains("Appear Disappear"))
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
