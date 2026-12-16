import Foundation

struct PaletteDocument: Codable, Equatable {
    static let currentFormatVersion = 1

    var formatVersion: Int
    var savedAt: Date
    var project: PaletteProject

    init(formatVersion: Int = PaletteDocument.currentFormatVersion, savedAt: Date = Date(), project: PaletteProject) {
        self.formatVersion = formatVersion
        self.savedAt = savedAt
        self.project = project
    }
}

enum PaletteStoreError: Error, LocalizedError {
    case unsupportedFormatVersion(Int)
    case emptyPalette
    case underlying(Error)

    var errorDescription: String? {
        switch self {
        case .unsupportedFormatVersion(let version):
            return L10n.format("palette.error.version", language: AppLanguage.detectFromSystem(), version)
        case .emptyPalette:
            return L10n.string("palette.error.empty", language: AppLanguage.detectFromSystem())
        case .underlying(let error):
            return error.localizedDescription
        }
    }
}

struct PaletteStore: Equatable {
    let fileURL: URL

    static var defaultFileURL: URL? {
        FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)
            .first?
            .appendingPathComponent("VibeUI", isDirectory: true)
            .appendingPathComponent("palette.json")
    }

    static var live: PaletteStore {
        if let url = defaultFileURL {
            return PaletteStore(fileURL: url)
        }
        return PaletteStore(fileURL: FileManager.default.temporaryDirectory
            .appendingPathComponent("VibeUI-palette.json"))
    }

    init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? Self.defaultFileURL
            ?? FileManager.default.temporaryDirectory
                .appendingPathComponent("VibeUI-palette.json")
    }

    var exists: Bool {
        FileManager.default.fileExists(atPath: fileURL.path)
    }


    static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    static func decodeDocument(from data: Data) throws -> PaletteDocument {
        let decoder = makeDecoder()
        if isEnvelope(data) {
            let document = try decoder.decode(PaletteDocument.self, from: data)
            guard document.formatVersion == PaletteDocument.currentFormatVersion else {
                throw PaletteStoreError.unsupportedFormatVersion(document.formatVersion)
            }
            guard !document.project.tokens.isEmpty else {
                throw PaletteStoreError.emptyPalette
            }
            return document
        }
        let project = try decoder.decode(PaletteProject.self, from: data)
        guard !project.tokens.isEmpty else {
            throw PaletteStoreError.emptyPalette
        }
        return PaletteDocument(savedAt: Date(), project: project)
    }

    static func decodeProject(from data: Data) throws -> PaletteProject {
        try decodeDocument(from: data).project
    }

    private static func isEnvelope(_ data: Data) -> Bool {
        let prefix = data.prefix(64)
        return String(decoding: prefix, as: UTF8.self).contains("\"formatVersion\"")
    }


    func loadDocument() throws -> PaletteDocument? {
        guard exists else { return nil }
        do {
            return try Self.decodeDocument(from: Data(contentsOf: fileURL))
        } catch let error as PaletteStoreError {
            throw error
        } catch {
            throw PaletteStoreError.underlying(error)
        }
    }

    func load() -> PaletteProject? {
        try? loadDocument()?.project
    }

    func save(_ project: PaletteProject) throws {
        try saveDocument(PaletteDocument(project: project))
    }

    func saveDocument(_ document: PaletteDocument) throws {
        guard !document.project.tokens.isEmpty else {
            throw PaletteStoreError.emptyPalette
        }
        do {
            let directory = fileURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let data = try Self.makeEncoder().encode(document)
            try data.write(to: fileURL, options: [.atomic])
        } catch let error as PaletteStoreError {
            throw error
        } catch {
            throw PaletteStoreError.underlying(error)
        }
    }

    func clear() throws {
        guard exists else { return }
        do {
            try FileManager.default.removeItem(at: fileURL)
        } catch {
            throw PaletteStoreError.underlying(error)
        }
    }
}
