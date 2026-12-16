import XCTest
@testable import VibeUI

final class NeumorphicControlsAndTransitionsTests: XCTestCase {
    func testTransitionColorOrderSwapInvertsOriginAndDestination() {
        var order = TransitionPreviewColorOrder(
            primaryHex: "#112233",
            secondaryHex: "#AABBCC",
            isSwapped: false
        )
        XCTAssertEqual(order.originHex, "#112233")
        XCTAssertEqual(order.destinationHex, "#AABBCC")
        XCTAssertTrue(order.originIsPrimary)

        order.swap()
        XCTAssertEqual(order.originHex, "#AABBCC")
        XCTAssertEqual(order.destinationHex, "#112233")
        XCTAssertFalse(order.originIsPrimary)

        order.swap()
        XCTAssertEqual(order.originHex, "#112233")
        XCTAssertEqual(order.destinationHex, "#AABBCC")
        XCTAssertTrue(order.originIsPrimary)
    }

    func testNeumorphicSliderMathClampsAndSnaps() {
        XCTAssertEqual(NeumorphicSliderMath.fraction(value: 5, range: 0...10), 0.5, accuracy: 0.0001)
        XCTAssertEqual(NeumorphicSliderMath.fraction(value: -4, range: 0...10), 0, accuracy: 0.0001)
        XCTAssertEqual(NeumorphicSliderMath.fraction(value: 99, range: 0...10), 1, accuracy: 0.0001)
        XCTAssertEqual(NeumorphicSliderMath.value(fraction: 0.26, range: 12...48, step: 1), 21, accuracy: 0.0001)
        XCTAssertEqual(NeumorphicSliderMath.value(fraction: 2, range: 12...48, step: 1), 48, accuracy: 0.0001)
        XCTAssertEqual(NeumorphicSliderMath.value(fraction: -1, range: 12...48, step: 1), 12, accuracy: 0.0001)
    }

    func testNeumorphicSliderKeyboardAdjustmentUsesStepAndClamps() {
        XCTAssertEqual(NeumorphicSliderMath.adjusted(value: 24, range: 12...48, step: 1, direction: 1), 25, accuracy: 0.0001)
        XCTAssertEqual(NeumorphicSliderMath.adjusted(value: 24, range: 12...48, step: 1, direction: -1), 23, accuracy: 0.0001)
        XCTAssertEqual(NeumorphicSliderMath.adjusted(value: 48, range: 12...48, step: 1, direction: 1), 48, accuracy: 0.0001)
        XCTAssertEqual(NeumorphicSliderMath.adjusted(value: 12, range: 12...48, step: 1, direction: -1), 12, accuracy: 0.0001)
        XCTAssertEqual(NeumorphicSliderMath.adjusted(value: 45, range: 0...80, step: nil, direction: 1), 49, accuracy: 0.0001)
    }

    func testNewControlStringsExistInEveryLanguage() {
        let keys = [
            "image.extracting",
            "transitions.origin",
            "transitions.destination",
            "transitions.swap_colors"
        ]
        for key in keys {
            for language in AppLanguage.allCases {
                XCTAssertNotEqual(L10n.string(key, language: language), key, "\(key) \(language)")
                XCTAssertFalse(L10n.string(key, language: language).isEmpty, "\(key) \(language)")
            }
        }
    }
}
