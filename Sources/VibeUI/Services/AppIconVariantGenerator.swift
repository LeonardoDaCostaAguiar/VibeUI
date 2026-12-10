import Foundation
import AppKit
import CoreImage
import CoreImage.CIFilterBuiltins

enum AppIconSetPlatform: String, CaseIterable, Identifiable {
    case iOS
    case macOS

    var id: String { rawValue }

    func localizedName(_ language: AppLanguage) -> String {
        L10n.string(self == .iOS ? "icon.platform.ios" : "icon.platform.macos", language: language)
    }
}

enum AppIconValidationError: LocalizedError {
    case invalidImageData
    case notPNGFormat
    case invalidDimensions(width: Int, height: Int)
    case processingFailed
    case archiveFailed

    var errorDescription: String? {
        message(for: .en)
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
        case .archiveFailed:
            return L10n.string("icon.error.archive", language: language)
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
    private static let srgbColorSpace = CGColorSpace(name: CGColorSpace.sRGB)!

    private static let ciContext = CIContext(options: [
        .workingColorSpace: srgbColorSpace,
        .outputColorSpace: srgbColorSpace,
        .useSoftwareRenderer: false
    ])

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

        guard let ciInput = CIImage(bitmapImageRep: bitmap) else {
            throw AppIconValidationError.processingFailed
        }

        let darkCI = try renderDarkIcon(from: ciInput)
        let tintedCI = try renderTintedIcon(from: ciInput)

        guard let darkData = pngData(from: darkCI, size: targetSize),
              let tintedData = pngData(from: tintedCI, size: targetSize),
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

    static func archiveData(
        for variants: GeneratedIconVariants,
        platform: AppIconSetPlatform
    ) throws -> Data {
        let fileManager = FileManager.default
        let temporaryRoot = fileManager.temporaryDirectory
            .appendingPathComponent("VibeUIIcons-\(UUID().uuidString)", isDirectory: true)
        let iconsRoot = temporaryRoot.appendingPathComponent("icons", isDirectory: true)
        let archiveURL = temporaryRoot.appendingPathComponent("icons.zip")
        defer { try? fileManager.removeItem(at: temporaryRoot) }

        try fileManager.createDirectory(at: iconsRoot, withIntermediateDirectories: true)
        try writeIconSets(to: iconsRoot, platform: platform, variants: [
            ("AppIcon", variants.originalPNGData),
            ("AppIcon-Dark", variants.darkPNGData),
            ("AppIcon-Tinted", variants.tintedPNGData)
        ])

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        process.arguments = ["-c", "-k", "--sequesterRsrc", "--keepParent", iconsRoot.path, archiveURL.path]
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            throw AppIconValidationError.archiveFailed
        }
        return try Data(contentsOf: archiveURL)
    }

    private static func writeIconSets(
        to root: URL,
        platform: AppIconSetPlatform,
        variants: [(name: String, data: Data)]
    ) throws {
        for variant in variants {
            let folderName = platform == .iOS ? "\(variant.name).appiconset" : "\(variant.name).iconset"
            let folder = root
                .appendingPathComponent(platform.rawValue, isDirectory: true)
                .appendingPathComponent(folderName, isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

            if platform == .iOS {
                try writeIOSIconSet(variant.data, named: variant.name, to: folder)
            } else {
                try writeMacOSIconSet(variant.data, to: folder)
            }
        }
    }

    private static func writeIOSIconSet(_ sourceData: Data, named name: String, to folder: URL) throws {
        let sizes = [16, 32, 64, 128, 512, 1024]
        guard let sourceImage = decodedImage(from: sourceData) else {
            throw AppIconValidationError.invalidImageData
        }
        var images: [[String: String]] = []
        for size in sizes {
            let filename = "\(name)-\(size).png"
            let imageData = try roundedPNGData(from: sourceImage, size: size)
            try imageData.write(to: folder.appendingPathComponent(filename), options: .atomic)
            images.append([
                "filename": filename,
                "idiom": "universal",
                "platform": "ios",
                "scale": "1x",
                "size": "\(size)x\(size)"
            ])
        }
        let contents: [String: Any] = [
            "images": images,
            "info": ["author": "xcode", "version": 1]
        ]
        let data = try JSONSerialization.data(withJSONObject: contents, options: [.prettyPrinted, .sortedKeys])
        try data.write(to: folder.appendingPathComponent("Contents.json"), options: .atomic)
    }

    private static func writeMacOSIconSet(_ sourceData: Data, to folder: URL) throws {
        let images: [(name: String, size: Int)] = [
            ("icon_16x16.png", 16),
            ("icon_16x16@2x.png", 32),
            ("icon_32x32.png", 32),
            ("icon_32x32@2x.png", 64),
            ("icon_128x128.png", 128),
            ("icon_128x128@2x.png", 256),
            ("icon_256x256.png", 256),
            ("icon_256x256@2x.png", 512),
            ("icon_512x512.png", 512),
            ("icon_512x512@2x.png", 1024)
        ]
        guard let sourceImage = decodedImage(from: sourceData) else {
            throw AppIconValidationError.invalidImageData
        }
        for image in images {
            let data = try roundedPNGData(from: sourceImage, size: image.size)
            try data.write(to: folder.appendingPathComponent(image.name), options: .atomic)
        }
    }

    private static func decodedImage(from sourceData: Data) -> CGImage? {
        guard let image = NSImage(data: sourceData) else { return nil }
        var proposedRect = CGRect(origin: .zero, size: image.size)
        return image.cgImage(forProposedRect: &proposedRect, context: nil, hints: nil)
    }

    private static func roundedPNGData(from sourceImage: CGImage, size: Int) throws -> Data {
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                data: nil,
                width: size,
                height: size,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
              ) else {
            throw AppIconValidationError.processingFailed
        }

        let bounds = CGRect(x: 0, y: 0, width: size, height: size)
        let cornerRadius = CGFloat(size) * 0.2237
        context.clear(bounds)
        context.interpolationQuality = .high
        context.setShouldAntialias(true)
        context.addPath(CGPath(roundedRect: bounds, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil))
        context.clip()
        context.draw(sourceImage, in: bounds)

        guard let outputImage = context.makeImage() else {
            throw AppIconValidationError.processingFailed
        }
        let bitmap = NSBitmapImageRep(cgImage: outputImage)
        guard let data = bitmap.representation(using: .png, properties: [:]) else {
            throw AppIconValidationError.processingFailed
        }
        return data
    }

    private static func renderDarkIcon(from input: CIImage) throws -> CIImage {
        let extent = CGRect(
            x: 0,
            y: 0,
            width: targetSize,
            height: targetSize
        )

        let normalizedInput = try normalizeIcon(input, to: extent)

        let controls = CIFilter.colorControls()
        controls.inputImage = normalizedInput
        controls.saturation = 0.88
        controls.brightness = 0
        controls.contrast = 0.94
        guard let adjustedImage = controls.outputImage else {
            throw AppIconValidationError.processingFailed
        }

        let tonal = CIFilter.toneCurve()
        tonal.inputImage = adjustedImage
        tonal.point0 = CGPoint(x: 0.00, y: 0.18)
        tonal.point1 = CGPoint(x: 0.25, y: 0.29)
        tonal.point2 = CGPoint(x: 0.50, y: 0.43)
        tonal.point3 = CGPoint(x: 0.75, y: 0.59)
        tonal.point4 = CGPoint(x: 1.00, y: 0.76)

        guard let outputImage = tonal.outputImage else {
            throw AppIconValidationError.processingFailed
        }
        return outputImage.cropped(to: extent)
    }

    private static func renderTintedIcon(from input: CIImage) throws -> CIImage {
        let extent = CGRect(
            x: 0,
            y: 0,
            width: targetSize,
            height: targetSize
        )

        let normalizedInput = try normalizeIcon(input, to: extent)

        let grayscaleFilter = CIFilter.colorControls()
        grayscaleFilter.inputImage = normalizedInput
        grayscaleFilter.saturation = 0
        grayscaleFilter.brightness = 0
        grayscaleFilter.contrast = 1.18

        guard let grayscaleImage = grayscaleFilter.outputImage else {
            throw AppIconValidationError.processingFailed
        }

        let toneCurve = CIFilter.toneCurve()
        toneCurve.inputImage = grayscaleImage

        toneCurve.point0 = CGPoint(x: 0.00, y: 0.06)
        toneCurve.point1 = CGPoint(x: 0.25, y: 0.20)
        toneCurve.point2 = CGPoint(x: 0.50, y: 0.50)
        toneCurve.point3 = CGPoint(x: 0.75, y: 0.80)
        toneCurve.point4 = CGPoint(x: 1.00, y: 0.94)

        guard let tonalImage = toneCurve.outputImage else {
            throw AppIconValidationError.processingFailed
        }
        return tonalImage.cropped(to: extent)
    }

    private static func normalizeIcon(
        _ input: CIImage,
        to targetExtent: CGRect
    ) throws -> CIImage {
        let sourceExtent = input.extent
        guard sourceExtent.width.isFinite, sourceExtent.height.isFinite,
              sourceExtent.width > 0, sourceExtent.height > 0 else {
            throw AppIconValidationError.processingFailed
        }

        let translated = input.transformed(
            by: CGAffineTransform(
                translationX: -sourceExtent.minX,
                y: -sourceExtent.minY
            )
        )

        let scale = max(
            targetExtent.width / sourceExtent.width,
            targetExtent.height / sourceExtent.height
        )

        let scaled = translated.transformed(
            by: CGAffineTransform(scaleX: scale, y: scale)
        )

        let offsetX = (scaled.extent.width - targetExtent.width) / 2
        let offsetY = (scaled.extent.height - targetExtent.height) / 2

        let centered = scaled.transformed(
            by: CGAffineTransform(
                translationX: -offsetX,
                y: -offsetY
            )
        )

        return centered.cropped(to: targetExtent)
    }

    private static func pngData(from ciImage: CIImage, size: Int) -> Data? {
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        guard let cgImage = ciContext.createCGImage(ciImage, from: rect, format: .RGBA8, colorSpace: srgbColorSpace) else {
            return nil
        }
        let rep = NSBitmapImageRep(cgImage: cgImage)
        rep.size = NSSize(width: size, height: size)
        return rep.representation(using: .png, properties: [:])
    }
}

