import Foundation
import AppKit

enum AppIconValidationError: LocalizedError {
    case invalidImageData
    case notPNGFormat
    case invalidDimensions(width: Int, height: Int)
    case processingFailed

    var errorDescription: String? {
        message(for: AppLanguage.detectFromSystem())
    }

    func message(for language: AppLanguage) -> String {
        switch self {
        case .invalidImageData:
            return L10n.string("icon.error.invalid_data", language: language)
        case .notPNGFormat:
            return L10n.string("icon.error.not_png", language: language)
        case .invalidDimensions(let width, let height):
            return L10n.format("icon.error.dimensions", language: language, width, height)
        case .processingFailed:
            return L10n.string("icon.error.processing", language: language)
        }
    }
}

struct GeneratedIconVariants {
    let originalImage: NSImage
    let darkImage: NSImage
    let tintedImage: NSImage
    let originalPNGData: Data
    let darkPNGData: Data
    let tintedPNGData: Data
}

enum AppIconVariantGenerator {
    private static let pngSignature: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]
    private static let targetSize: Int = 1024
    private static let srgbColorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()

    static func validateAndGenerate(
        from fileURL: URL
    ) throws -> GeneratedIconVariants {
        let data = try Data(contentsOf: fileURL)
        return try validateAndGenerate(from: data, fileExtension: fileURL.pathExtension)
    }

    static func validateAndGenerate(
        from data: Data,
        fileExtension: String = "png"
    ) throws -> GeneratedIconVariants {
        guard data.count >= 8 else {
            throw AppIconValidationError.invalidImageData
        }
        let bytes = [UInt8](data.prefix(8))
        guard fileExtension.lowercased() == "png", bytes == pngSignature else {
            throw AppIconValidationError.notPNGFormat
        }

        guard let bitmap = NSBitmapImageRep(data: data) else {
            throw AppIconValidationError.invalidImageData
        }

        let width = bitmap.pixelsWide
        let height = bitmap.pixelsHigh
        guard width == targetSize, height == targetSize else {
            throw AppIconValidationError.invalidDimensions(width: width, height: height)
        }

        guard let pixels = extractPixels(from: bitmap, size: targetSize) else {
            throw AppIconValidationError.processingFailed
        }

        let analysis = IconVariantMath.analyze(
            pixels: pixels,
            width: targetSize,
            height: targetSize
        )
        let darkPixels = IconVariantMath.darkPixels(pixels: pixels, analysis: analysis)
        let tintedPixels = IconVariantMath.tintedPixels(pixels: pixels, analysis: analysis)

        guard let darkData = pngData(from: darkPixels, size: targetSize),
              let tintedData = pngData(from: tintedPixels, size: targetSize),
              let origImg = NSImage(data: data),
              let darkImg = NSImage(data: darkData),
              let tintedImg = NSImage(data: tintedData) else {
            throw AppIconValidationError.processingFailed
        }

        return GeneratedIconVariants(
            originalImage: origImg,
            darkImage: darkImg,
            tintedImage: tintedImg,
            originalPNGData: data,
            darkPNGData: darkData,
            tintedPNGData: tintedData
        )
    }

    static func exportSetData(platform: AppIconExportPlatform, variants: GeneratedIconVariants) throws -> Data {
        let variantSets: [(prefix: String, pngData: Data)] = platform.includesAppearanceVariants
            ? [("", variants.originalPNGData), ("dark-", variants.darkPNGData), ("tinted-", variants.tintedPNGData)]
            : [("", variants.originalPNGData)]
        var entries: [(name: String, data: Data)] = [
            (name: "AppIcon.appiconset/Contents.json", data: Data(platform.contentsJSON.utf8))
        ]
        for variantSet in variantSets {
            var resizedByPixelSize: [Int: Data] = [:]
            var writtenFilenames = Set<String>()
            for entry in platform.entries where writtenFilenames.insert(entry.filename).inserted {
                let resized: Data
                if let cached = resizedByPixelSize[entry.pixelSize] {
                    resized = cached
                } else if let generated = resizedPNGData(from: variantSet.pngData, pixelSize: entry.pixelSize) {
                    resized = generated
                    resizedByPixelSize[entry.pixelSize] = generated
                } else {
                    throw AppIconValidationError.processingFailed
                }
                entries.append((name: "AppIcon.appiconset/\(variantSet.prefix)\(entry.filename)", data: resized))
            }
        }
        return AppIconZipArchive.data(entries: entries)
    }

    static func resizedPNGData(from data: Data, pixelSize: Int) -> Data? {
        if pixelSize == targetSize {
            return data
        }
        guard pixelSize > 0,
              let bitmap = NSBitmapImageRep(data: data),
              let cgImage = bitmap.cgImage,
              let context = CGContext(
                  data: nil,
                  width: pixelSize,
                  height: pixelSize,
                  bitsPerComponent: 8,
                  bytesPerRow: 0,
                  space: srgbColorSpace,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else {
            return nil
        }
        context.interpolationQuality = .high
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: pixelSize, height: pixelSize))
        guard let resizedImage = context.makeImage() else {
            return nil
        }
        let rep = NSBitmapImageRep(cgImage: resizedImage)
        rep.size = NSSize(width: pixelSize, height: pixelSize)
        return rep.representation(using: .png, properties: [:])
    }

    private static func extractPixels(
        from bitmap: NSBitmapImageRep,
        size: Int
    ) -> [IconPixel]? {
        guard let cgImage = bitmap.cgImage else {
            return nil
        }
        var bytes = [UInt8](repeating: 0, count: size * size * 4)
        let context = bytes.withUnsafeMutableBytes { buffer -> CGContext? in
            CGContext(
                data: buffer.baseAddress,
                width: size,
                height: size,
                bitsPerComponent: 8,
                bytesPerRow: size * 4,
                space: srgbColorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        }
        guard let context else {
            return nil
        }
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: size, height: size))
        var pixels: [IconPixel] = []
        pixels.reserveCapacity(size * size)
        for offset in stride(from: 0, to: bytes.count, by: 4) {
            let alpha = Double(bytes[offset + 3]) / 255
            if alpha > 0.001 {
                pixels.append(IconPixel(
                    red: min(Double(bytes[offset]) / 255 / alpha, 1),
                    green: min(Double(bytes[offset + 1]) / 255 / alpha, 1),
                    blue: min(Double(bytes[offset + 2]) / 255 / alpha, 1),
                    alpha: alpha
                ))
            } else {
                pixels.append(IconPixel(red: 0, green: 0, blue: 0, alpha: 0))
            }
        }
        return pixels
    }

    private static func pngData(from pixels: [IconPixel], size: Int) -> Data? {
        var bytes = [UInt8](repeating: 0, count: size * size * 4)
        for (index, pixel) in pixels.enumerated() {
            let offset = index * 4
            let alpha = min(max(pixel.alpha, 0), 1)
            bytes[offset] = UInt8(min(max(pixel.red, 0), 1) * alpha * 255)
            bytes[offset + 1] = UInt8(min(max(pixel.green, 0), 1) * alpha * 255)
            bytes[offset + 2] = UInt8(min(max(pixel.blue, 0), 1) * alpha * 255)
            bytes[offset + 3] = UInt8(alpha * 255)
        }
        let context = bytes.withUnsafeMutableBytes { buffer -> CGContext? in
            CGContext(
                data: buffer.baseAddress,
                width: size,
                height: size,
                bitsPerComponent: 8,
                bytesPerRow: size * 4,
                space: srgbColorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        }
        guard let cgImage = context?.makeImage() else {
            return nil
        }
        let rep = NSBitmapImageRep(cgImage: cgImage)
        rep.size = NSSize(width: size, height: size)
        return rep.representation(using: .png, properties: [:])
    }
}
