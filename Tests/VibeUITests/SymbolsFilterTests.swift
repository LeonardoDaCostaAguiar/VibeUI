import XCTest
@testable import VibeUI

final class SymbolsFilterTests: XCTestCase {

    func testSymbolsIsItsOwnCategoryWithExactlyTheSFSymbolsMicros() {
        XCTAssertEqual(MicroInteractionPreset.symbolPresets.map(\.id), [64, 66, 67, 69])
        XCTAssertEqual(MicroInteractionPreset.presets(in: .symbols).map(\.id), [64, 66, 67, 69])
        for preset in MicroInteractionPreset.symbolPresets {
            XCTAssertEqual(preset.category, .symbols)
            XCTAssertTrue(preset.isSymbolEffect)
            XCTAssertTrue(preset.sourceReference.hasPrefix("SF Symbols"), preset.sourceReference)
        }
        for preset in MicroInteractionPreset.allPresets where preset.category != .symbols {
            XCTAssertFalse(preset.sourceReference.hasPrefix("SF Symbols"), preset.sourceReference)
        }
        let categorized = MicroInteractionPreset.Category.allCases.reduce(0) {
            $0 + MicroInteractionPreset.presets(in: $1).count
        }
        XCTAssertEqual(categorized, MicroInteractionPreset.allPresets.count)
    }

    func testSymbolsCategoryLabelLocalized() {
        XCTAssertEqual(MicroInteractionPreset.Category.symbols.localizedTitle(language: .ptBR), "Símbolos")
        XCTAssertEqual(MicroInteractionPreset.Category.symbols.localizedTitle(language: .en), "Symbols")
        XCTAssertEqual(MicroInteractionPreset.Category.symbols.localizedTitle(language: .es), "Símbolos")
        XCTAssertEqual(L10n.stageFormat("micro.filter.symbols", language: .ptBR, 4), "Símbolos (4)")
    }
}
