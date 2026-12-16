import XCTest
@testable import VibeUI
#if os(macOS)
import AppKit
#endif

final class Round15ItemsTests: XCTestCase {
    func testEveryLocalizedFormatRendersInEveryLanguage() {
        for key in L10n.allKeys {
            for language in AppLanguage.allCases {
                let template = L10n.string(key, language: language)
                let specifiers = L10n.formatSpecifiers(in: template)
                var args: [CVarArg] = []
                for specifier in specifiers {
                    if specifier.hasSuffix("f") {
                        args.append(12.5)
                    } else if specifier.hasSuffix("d") || specifier.hasSuffix("i") {
                        args.append(7)
                    } else {
                        args.append("X")
                    }
                }
                let rendered: String
                switch args.count {
                case 0:
                    rendered = L10n.format(key, language: language)
                case 1:
                    rendered = L10n.format(key, language: language, args[0])
                case 2:
                    rendered = L10n.format(key, language: language, args[0], args[1])
                case 3:
                    rendered = L10n.format(key, language: language, args[0], args[1], args[2])
                default:
                    rendered = L10n.format(key, language: language, args[0], args[1], args[2], args[3])
                }
                XCTAssertTrue(L10n.formatSpecifiers(in: rendered).isEmpty, "\(key) \(language.rawValue)")
                XCTAssertFalse(rendered.isEmpty, "\(key) \(language.rawValue)")
            }
        }
    }

    func testExportSubtitleUsesPaletteAnimationAndInteraction() {
        XCTAssertEqual(
            L10n.format("export.subtitle", language: .ptBR, "Mata Atlântica", "Anim", "Micro"),
            "Paleta: Mata Atlântica \u{2022} Animação: Anim \u{2022} Interação: Micro"
        )
        XCTAssertFalse(L10n.format("export.subtitle", language: .ptBR, "Anim", "Micro").contains("%@"))
    }

    func testPresetPalettesHaveDistinctIdentitiesInEachTheme() {
        let weights: [(ColorToken.TokenRole, Double)] = [(.primary, 3), (.secondary, 2), (.accent, 2), (.background, 1), (.surface, 0.7), (.textPrimary, 0.5)]
        func deltaE(_ firstHex: String, _ secondHex: String) -> Double {
            let first = OKLCHConverter.oklch(from: firstHex)
            let second = OKLCHConverter.oklch(from: secondHex)
            let firstA = first.c * cos(first.h * .pi / 180)
            let firstB = first.c * sin(first.h * .pi / 180)
            let secondA = second.c * cos(second.h * .pi / 180)
            let secondB = second.c * sin(second.h * .pi / 180)
            return 100 * (pow(first.l - second.l, 2) + pow(firstA - secondA, 2) + pow(firstB - secondB, 2)).squareRoot()
        }
        func distance(_ first: PresetPalette, _ second: PresetPalette, isDark: Bool) -> Double {
            var total = 0.0
            var weightSum = 0.0
            for (role, weight) in weights {
                guard let firstToken = first.project.tokens.first(where: { $0.role == role }),
                      let secondToken = second.project.tokens.first(where: { $0.role == role }) else {
                    XCTFail("papel ausente \(first.id) \(second.id) \(role.rawValue)")
                    return 0
                }
                let delta = deltaE(firstToken.hex(forDarkMode: isDark), secondToken.hex(forDarkMode: isDark))
                total += weight * delta * delta
                weightSum += weight
            }
            return (total / weightSum).squareRoot()
        }
        for isDark in [false, true] {
            for firstIndex in PresetPalettes.all.indices {
                for secondIndex in PresetPalettes.all.indices where secondIndex > firstIndex {
                    XCTAssertGreaterThanOrEqual(
                        distance(PresetPalettes.all[firstIndex], PresetPalettes.all[secondIndex], isDark: isDark),
                        6.0,
                        "DeltaE OKLab ponderado >= 6.0 por tema, cerca de 2.5x o JND de 2.3: \(isDark ? "dark" : "light") \(PresetPalettes.all[firstIndex].id) x \(PresetPalettes.all[secondIndex].id)"
                    )
                }
            }
        }
    }

    func testUpdateWindowStringsExistInEveryLanguage() {
        for language in AppLanguage.allCases {
            XCTAssertEqual(L10n.string("updates.ok", language: language), "OK")
            XCTAssertNotEqual(L10n.string("updates.back", language: language), "updates.back")
            XCTAssertNotEqual(L10n.string("updates.checking", language: language), "updates.checking")
        }
    }

    #if os(macOS)
    func testAppIconBodyIsOpaqueWithTransparentCorners() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let assets = root.appendingPathComponent("Sources/VibeUI/Resources/Assets.xcassets")
        let paths = [
            "AppIcon.appiconset/icon-1024.png",
            "AppIcon.appiconset/icon-512.png",
            "AboutArtwork.imageset/icon-1024.png",
            "ApplicationIcon.imageset/icon.png"
        ]
        for path in paths {
            let data = try Data(contentsOf: assets.appendingPathComponent(path))
            let bitmap = try XCTUnwrap(NSBitmapImageRep(data: data), path)
            let center = try XCTUnwrap(bitmap.colorAt(x: bitmap.pixelsWide / 2, y: bitmap.pixelsHigh / 2), path)
            let corner = try XCTUnwrap(bitmap.colorAt(x: 0, y: 0), path)
            XCTAssertGreaterThan(center.alphaComponent, 0.95, path)
            XCTAssertLessThan(corner.alphaComponent, 0.05, path)
        }
    }
    #endif
}
