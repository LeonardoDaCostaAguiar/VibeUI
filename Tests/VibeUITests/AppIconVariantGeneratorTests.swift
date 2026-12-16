import XCTest
#if os(macOS)
import AppKit
#endif
@testable import VibeUI

final class AppIconVariantGeneratorTests: XCTestCase {
    private func makeIcon(
        background: IconPixel,
        symbol: IconPixel,
        size: Int = 64
    ) -> [IconPixel] {
        var pixels = [IconPixel](repeating: background, count: size * size)
        for y in (size / 4)..<(3 * size / 4) {
            for x in (size / 4)..<(3 * size / 4) {
                pixels[y * size + x] = symbol
            }
        }
        return pixels
    }

    func testLightBackgroundBecomesTrulyDarkWithVividSymbol() {
        let size = 64
        let pixels = makeIcon(
            background: IconPixel(red: 0.96, green: 0.97, blue: 0.98),
            symbol: IconPixel(red: 0.11, green: 0.33, blue: 0.71),
            size: size
        )
        let analysis = IconVariantMath.analyze(pixels: pixels, width: size, height: size)
        XCTAssertTrue(analysis.symbolIsDarker)
        let dark = IconVariantMath.darkPixels(pixels: pixels, analysis: analysis)
        let corner = dark[0]
        XCTAssertLessThan(corner.luminance, 0.06)
        let center = dark[(size / 2) * size + size / 2]
        XCTAssertGreaterThan(center.blue, 0.8)
        XCTAssertGreaterThan(center.blue, center.red * 2)
    }

    func testBlackSymbolIsLiftedOnDarkVariant() {
        let size = 64
        let pixels = makeIcon(
            background: IconPixel(red: 0.98, green: 0.96, blue: 0.91),
            symbol: IconPixel(red: 0.05, green: 0.05, blue: 0.06),
            size: size
        )
        let analysis = IconVariantMath.analyze(pixels: pixels, width: size, height: size)
        let dark = IconVariantMath.darkPixels(pixels: pixels, analysis: analysis)
        let center = dark[(size / 2) * size + size / 2]
        XCTAssertGreaterThan(center.luminance, 0.45)
        XCTAssertLessThan(dark[0].luminance, 0.06)
    }

    func testTintedSeparatesFigureFromGround() {
        let size = 64
        let pixels = makeIcon(
            background: IconPixel(red: 0.96, green: 0.97, blue: 0.98),
            symbol: IconPixel(red: 0.11, green: 0.33, blue: 0.71),
            size: size
        )
        let analysis = IconVariantMath.analyze(pixels: pixels, width: size, height: size)
        let tinted = IconVariantMath.tintedPixels(pixels: pixels, analysis: analysis)
        XCTAssertLessThan(tinted[0].luminance, 0.08)
        let center = tinted[(size / 2) * size + size / 2]
        XCTAssertGreaterThan(center.luminance, 0.55)
        XCTAssertEqual(center.red, center.green, accuracy: 0.0001)
        XCTAssertEqual(center.green, center.blue, accuracy: 0.0001)
    }

    func testDarkBackgroundIconKeepsDarkBackground() {
        let size = 64
        let pixels = makeIcon(
            background: IconPixel(red: 0.08, green: 0.08, blue: 0.09),
            symbol: IconPixel(red: 0.9, green: 0.25, blue: 0.2),
            size: size
        )
        let analysis = IconVariantMath.analyze(pixels: pixels, width: size, height: size)
        XCTAssertFalse(analysis.symbolIsDarker)
        let dark = IconVariantMath.darkPixels(pixels: pixels, analysis: analysis)
        XCTAssertLessThan(dark[0].luminance, 0.1)
        let center = dark[(size / 2) * size + size / 2]
        XCTAssertGreaterThan(center.red, 0.8)
    }

    func testCurvesAreMonotonicAndBounded() {
        var previous = -1.0
        for step in 0...20 {
            let value = IconVariantMath.tintedSymbolValue(
                luminance: Double(step) / 20,
                symbolIsDarker: false
            )
            XCTAssertGreaterThanOrEqual(value, previous)
            XCTAssertGreaterThanOrEqual(value, 0.4)
            XCTAssertLessThanOrEqual(value, 1)
            previous = value
        }
        XCTAssertEqual(
            IconVariantMath.smoothstep(0.05, from: 0.08, to: 0.30),
            0,
            accuracy: 0.0001
        )
        XCTAssertEqual(
            IconVariantMath.smoothstep(0.35, from: 0.08, to: 0.30),
            1,
            accuracy: 0.0001
        )
    }

    func testExportSetsCoverMacOSAndIOSAppIconSizes() throws {
        XCTAssertEqual(AppIconExportPlatform.macOS.entries.count, 10)
        XCTAssertEqual(Set(AppIconExportPlatform.macOS.entries.map(\.pixelSize)), [16, 32, 64, 128, 256, 512, 1024])
        XCTAssertEqual(AppIconExportPlatform.iOS.entries.count, 18)
        XCTAssertEqual(Set(AppIconExportPlatform.iOS.entries.map(\.pixelSize)), [20, 29, 40, 58, 60, 76, 80, 87, 120, 152, 167, 180, 1024])
        for platform in AppIconExportPlatform.allCases {
            let json = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(platform.contentsJSON.utf8)) as? [String: Any])
            let images = try XCTUnwrap(json["images"] as? [[String: Any]])
            let variantCount = platform.includesAppearanceVariants ? 3 : 1
            XCTAssertEqual(images.count, platform.entries.count * variantCount, platform.displayName)
            let expectedFilenames = Set(platform.entries.flatMap { entry in
                platform.includesAppearanceVariants
                    ? [entry.filename, "dark-\(entry.filename)", "tinted-\(entry.filename)"]
                    : [entry.filename]
            })
            XCTAssertEqual(Set(images.compactMap { $0["filename"] as? String }), expectedFilenames, platform.displayName)
            if platform.includesAppearanceVariants {
                let appearanceValues = images.flatMap { image in
                    (image["appearances"] as? [[String: Any]] ?? []).compactMap { $0["value"] as? String }
                }
                XCTAssertEqual(appearanceValues.filter { $0 == "dark" }.count, platform.entries.count)
                XCTAssertEqual(appearanceValues.filter { $0 == "tinted" }.count, platform.entries.count)
            }
        }
    }

    func testZipArchiveWritesStoredEntriesWithCRC() {
        XCTAssertEqual(AppIconZipArchive.crc32(Data("123456789".utf8)), 0xCBF4_3926)
        let archive = AppIconZipArchive.data(entries: [
            (name: "a/Contents.json", data: Data("{}".utf8)),
            (name: "a/icon.png", data: Data([137, 80, 78, 71]))
        ])
        XCTAssertEqual(Array(archive.prefix(4)), [0x50, 0x4B, 0x03, 0x04])
        XCTAssertNotNil(archive.range(of: Data([0x50, 0x4B, 0x01, 0x02])))
        XCTAssertNotNil(archive.range(of: Data([0x50, 0x4B, 0x05, 0x06])))
        XCTAssertNotNil(archive.range(of: Data("a/Contents.json".utf8)))
    }

    #if os(macOS)
    private func unzipStoredEntries(_ archive: Data) throws -> [String: Data] {
        func littleEndian16(at offset: Int) -> Int {
            Int(archive[offset]) | Int(archive[offset + 1]) << 8
        }
        func littleEndian32(at offset: Int) -> Int {
            Int(archive[offset]) | Int(archive[offset + 1]) << 8
                | Int(archive[offset + 2]) << 16 | Int(archive[offset + 3]) << 24
        }
        var entries: [String: Data] = [:]
        var offset = 0
        while offset + 30 <= archive.count, littleEndian32(at: offset) == 0x0403_4B50 {
            XCTAssertEqual(littleEndian16(at: offset + 8), 0, "stored method")
            let compressedSize = littleEndian32(at: offset + 18)
            let nameLength = littleEndian16(at: offset + 26)
            let extraLength = littleEndian16(at: offset + 28)
            let nameStart = offset + 30
            let dataStart = nameStart + nameLength + extraLength
            let name = String(decoding: archive[nameStart..<nameStart + nameLength], as: UTF8.self)
            XCTAssertNil(entries[name], "duplicate zip entry \(name)")
            entries[name] = archive[dataStart..<dataStart + compressedSize]
            offset = dataStart + compressedSize
        }
        XCTAssertEqual(littleEndian32(at: offset), 0x0201_4B50, "central directory")
        return entries
    }

    func testExportSetDataContainsSingleAppIconSetWithAppearanceVariants() throws {
        let rep = try XCTUnwrap(NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: 1024,
            pixelsHigh: 1024,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ))
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        NSColor(calibratedRed: 0.96, green: 0.97, blue: 0.98, alpha: 1).setFill()
        NSRect(x: 0, y: 0, width: 1024, height: 1024).fill()
        NSColor(calibratedRed: 0.11, green: 0.33, blue: 0.71, alpha: 1).setFill()
        NSRect(x: 256, y: 256, width: 512, height: 512).fill()
        NSGraphicsContext.restoreGraphicsState()
        let png = try XCTUnwrap(rep.representation(using: .png, properties: [:]))
        let variants = try AppIconVariantGenerator.validateAndGenerate(from: png)
        for platform in AppIconExportPlatform.allCases {
            let archive = try AppIconVariantGenerator.exportSetData(platform: platform, variants: variants)
            let entries = try unzipStoredEntries(archive)
            let prefixes = platform.includesAppearanceVariants ? ["", "dark-", "tinted-"] : [""]
            XCTAssertEqual(
                entries.count,
                prefixes.count * Set(platform.entries.map(\.filename)).count + 1,
                platform.displayName
            )
            let contentsData = try XCTUnwrap(entries["AppIcon.appiconset/Contents.json"], platform.displayName)
            let contents = try XCTUnwrap(
                JSONSerialization.jsonObject(with: contentsData) as? [String: Any]
            )
            let images = try XCTUnwrap(contents["images"] as? [[String: Any]])
            XCTAssertEqual(images.count, platform.entries.count * prefixes.count, platform.displayName)
            for prefix in prefixes {
                for entry in platform.entries {
                    let label = "\(platform.displayName) \(prefix)\(entry.filename)"
                    let data = try XCTUnwrap(entries["AppIcon.appiconset/\(prefix)\(entry.filename)"], label)
                    let iconRep = try XCTUnwrap(NSBitmapImageRep(data: data), label)
                    XCTAssertEqual(iconRep.pixelsWide, entry.pixelSize, label)
                    XCTAssertEqual(iconRep.pixelsHigh, entry.pixelSize, label)
                    let corner = try XCTUnwrap(iconRep.colorAt(x: 0, y: 0)?.usingColorSpace(.sRGB), label)
                    let center = try XCTUnwrap(
                        iconRep.colorAt(x: entry.pixelSize / 2, y: entry.pixelSize / 2)?.usingColorSpace(.sRGB),
                        label
                    )
                    XCTAssertEqual(corner.alphaComponent, 1, accuracy: 0.01, label)
                    XCTAssertEqual(center.alphaComponent, 1, accuracy: 0.01, label)
                    switch prefix {
                    case "":
                        XCTAssertGreaterThan(corner.redComponent, 0.9, label)
                        XCTAssertGreaterThan(center.blueComponent, 0.6, label)
                        XCTAssertGreaterThan(center.blueComponent, center.redComponent * 2, label)
                    case "dark-":
                        XCTAssertLessThan(corner.redComponent, 0.2, label)
                        XCTAssertLessThan(corner.greenComponent, 0.2, label)
                        XCTAssertLessThan(corner.blueComponent, 0.2, label)
                        XCTAssertGreaterThan(center.blueComponent, 0.8, label)
                        XCTAssertGreaterThan(center.blueComponent, center.redComponent * 2, label)
                    default:
                        XCTAssertLessThan(corner.redComponent, 0.2, label)
                        XCTAssertLessThan(corner.greenComponent, 0.2, label)
                        XCTAssertLessThan(corner.blueComponent, 0.2, label)
                        XCTAssertGreaterThan(center.redComponent, 0.55, label)
                        XCTAssertEqual(center.redComponent, center.greenComponent, accuracy: 0.02, label)
                        XCTAssertEqual(center.greenComponent, center.blueComponent, accuracy: 0.02, label)
                    }
                }
            }
        }
        let resized = try XCTUnwrap(AppIconVariantGenerator.resizedPNGData(from: png, pixelSize: 180))
        let resizedRep = try XCTUnwrap(NSBitmapImageRep(data: resized))
        XCTAssertEqual(resizedRep.pixelsWide, 180)
        XCTAssertEqual(resizedRep.pixelsHigh, 180)
    }
    #endif
}
