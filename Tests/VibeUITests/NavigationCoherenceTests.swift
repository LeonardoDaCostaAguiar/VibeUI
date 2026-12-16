import XCTest
@testable import VibeUI

final class NavigationCoherenceTests: XCTestCase {

    func testAnimationsAndTransitionsAreSeparateSidebarSections() {
        let modes = StudioMode.allCases
        XCTAssertTrue(modes.contains(.fullScreenAnimations))
        XCTAssertTrue(modes.contains(.transitions))
        XCTAssertNotEqual(StudioMode.fullScreenAnimations, StudioMode.transitions)
        for language in AppLanguage.allCases {
            XCTAssertNotEqual(
                StudioMode.fullScreenAnimations.localizedTitle(language: language),
                StudioMode.transitions.localizedTitle(language: language)
            )
            XCTAssertFalse(StudioMode.fullScreenAnimations.localizedSubtitle(language: language).isEmpty)
            XCTAssertFalse(StudioMode.transitions.localizedSubtitle(language: language).isEmpty)
        }
    }

    func testBuiltInTokenNamesDisplayLocalized() {
        let accent = ColorToken(name: "brandAccent", lightHex: "#B23A1E", darkHex: "#FF8A66", role: .accent)
        XCTAssertEqual(accent.localizedDisplayName(.ptBR), "Destaque")
        XCTAssertEqual(accent.localizedDisplayName(.en), "Accent")
        XCTAssertEqual(accent.localizedDisplayName(.es), "Acento")
        let background = ColorToken(name: "canvasBackground", lightHex: "#FFF3EE", darkHex: "#180A26", role: .background)
        XCTAssertEqual(background.localizedDisplayName(.ptBR), "Fundo")
        let custom = ColorToken(name: "Cor da Thaís", lightHex: "#85CED1", darkHex: "#85CED1", role: .primary)
        XCTAssertEqual(custom.localizedDisplayName(.ptBR), "Cor da Thaís")
        for preset in PresetPalettes.all {
            for token in preset.project.tokens {
                for language in AppLanguage.allCases {
                    let display = token.localizedDisplayName(language)
                    XCTAssertFalse(display.contains("brand"), display)
                    XCTAssertFalse(display.contains("canvas"), display)
                    XCTAssertFalse(display.contains("semantic"), display)
                }
            }
        }
    }

    func testTenSidebarSectionsInThreeGroups() {
        XCTAssertEqual(
            StudioMode.allCases,
            [.palette, .colorMeter, .fullScreenAnimations, .microInteractions, .transitions,
             .imageExtraction, .fonts, .mapKit, .appIcons, .exportCode]
        )
        XCTAssertEqual(
            StudioMode.allCases.filter { $0.sectionGroup == .studio }.count, 5
        )
        XCTAssertEqual(
            StudioMode.allCases.filter { $0.sectionGroup == .origins },
            [.imageExtraction, .fonts]
        )
        XCTAssertEqual(
            StudioMode.allCases.filter { $0.sectionGroup == .stages },
            [.mapKit, .appIcons, .exportCode]
        )
        for mode in StudioMode.allCases {
            for language in AppLanguage.allCases {
                XCTAssertFalse(mode.localizedTitle(language: language).isEmpty, mode.rawValue)
                XCTAssertNotEqual(mode.localizedTitle(language: language), mode.rawValue)
                XCTAssertFalse(mode.localizedSubtitle(language: language).isEmpty, mode.rawValue)
                XCTAssertFalse(mode.localizedSubtitle(language: language).contains("mode."), mode.rawValue)
            }
        }
        for group in StudioMode.SectionGroup.allCases {
            for language in AppLanguage.allCases {
                XCTAssertFalse(group.localizedTitle(language: language).contains("mode.group"))
            }
        }
    }
}
