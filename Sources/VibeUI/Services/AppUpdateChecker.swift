import Foundation
import Combine

enum AppVersionComparator {
    static func isNewer(_ candidate: String, than current: String) throws -> Bool {
        let candidateComponents = try components(from: candidate)
        let currentComponents = try components(from: current)
        let count = max(candidateComponents.count, currentComponents.count)

        for index in 0..<count {
            let candidateValue = index < candidateComponents.count ? candidateComponents[index] : 0
            let currentValue = index < currentComponents.count ? currentComponents[index] : 0
            if candidateValue != currentValue {
                return candidateValue > currentValue
            }
        }

        return false
    }

    private static func components(from version: String) throws -> [Int] {
        let normalized = version.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: #"^[vV]"#, with: "", options: .regularExpression)
        let parts = normalized.split(separator: ".", omittingEmptySubsequences: false)
        let values = parts.compactMap { Int($0) }
        guard !parts.isEmpty, values.count == parts.count else {
            throw AppUpdateError.invalidVersion(version)
        }
        return values
    }
}

enum AppUpdateError: LocalizedError {
    case missingInstalledVersion
    case invalidVersion(String)
    case invalidResponse
    case httpStatus(Int)

    var errorDescription: String? {
        localizedMessage(.en)
    }

    func localizedMessage(_ language: AppLanguage) -> String {
        switch self {
        case .missingInstalledVersion:
            return L10n.string("updates.error.installed_version", language: language)
        case let .invalidVersion(version):
            return L10n.format("updates.error.invalid_version", language: language, version)
        case .invalidResponse:
            return L10n.string("updates.error.invalid_response", language: language)
        case let .httpStatus(status):
            return L10n.format("updates.error.http", language: language, status)
        }
    }
}

@MainActor
final class AppUpdateChecker: ObservableObject {
    enum State: Equatable {
        case idle
        case checking
        case noUpdateAvailable
        case upToDate(currentVersion: String, latestVersion: String)
        case updateAvailable(currentVersion: String, latestVersion: String, downloadURL: URL)
        case failed(String)
    }

    @Published private(set) var state: State = .idle

    private let releasesURL = URL(string: "https://api.github.com/repos/LeonardoDaCostaAguiar/VibeUI/releases?per_page=100")!
    static let dmgAssetNames = ["VibeUI-macOS.dmg", "VibeUI-macOS.dmg"]

    static func preferredDmgName(in names: [String]) -> String? {
        dmgAssetNames.first { names.contains($0) }
    }

    static var installedVersion: String? {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
    }

    static func state(for data: Data, statusCode: Int, currentVersion: String) throws -> State {
        if statusCode == 404 {
            return .noUpdateAvailable
        }
        guard (200..<300).contains(statusCode) else {
            throw AppUpdateError.httpStatus(statusCode)
        }
        let releases = try JSONDecoder().decode([GitHubRelease].self, from: data)
        guard let release = releases.first(where: { release in
            release.assets.contains { Self.dmgAssetNames.contains($0.name) }
        }) else {
            return .noUpdateAvailable
        }
        guard let assetName = preferredDmgName(in: release.assets.map(\.name)),
              let assetURL = release.assets.first(where: { $0.name == assetName })?.downloadURL else {
            throw AppUpdateError.invalidResponse
        }
        if try AppVersionComparator.isNewer(release.tagName, than: currentVersion) {
            return .updateAvailable(currentVersion: currentVersion, latestVersion: release.tagName, downloadURL: assetURL)
        }
        return .upToDate(currentVersion: currentVersion, latestVersion: release.tagName)
    }

    func checkForUpdates(language: AppLanguage) async {
        state = .checking

        do {
            guard let currentVersion = Self.installedVersion else {
                throw AppUpdateError.missingInstalledVersion
            }

            var request = URLRequest(url: releasesURL)
            request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
            request.setValue("VibeUI", forHTTPHeaderField: "User-Agent")
            request.timeoutInterval = 20

            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw AppUpdateError.invalidResponse
            }
            state = try Self.state(for: data, statusCode: httpResponse.statusCode, currentVersion: currentVersion)
        } catch let error as AppUpdateError {
            state = .failed(error.localizedMessage(language))
        } catch is DecodingError {
            state = .failed(AppUpdateError.invalidResponse.localizedMessage(language))
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}

private struct GitHubRelease: Decodable {
    let tagName: String
    let assets: [Asset]

    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
        case assets
    }

    struct Asset: Decodable {
        let name: String
        let downloadURL: URL

        enum CodingKeys: String, CodingKey {
            case name
            case downloadURL = "browser_download_url"
        }
    }
}
