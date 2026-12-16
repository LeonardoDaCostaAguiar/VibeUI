import Foundation

struct PerformancePolicy: Equatable {
    let isEconomy: Bool
    let frameInterval: Double?
    let particleCountScale: Double

    static let full = PerformancePolicy(isEconomy: false, frameInterval: nil, particleCountScale: 1)
    static let economy = PerformancePolicy(isEconomy: true, frameInterval: 1.0 / 30.0, particleCountScale: 0.5)

    static func policy(isAppleSilicon: Bool, lowPowerMode: Bool, thermalSerious: Bool) -> PerformancePolicy {
        if !isAppleSilicon || lowPowerMode || thermalSerious {
            return .economy
        }
        return .full
    }

    static var isAppleSilicon: Bool {
        #if arch(arm64)
        return true
        #else
        return false
        #endif
    }

    static var current: PerformancePolicy {
        #if os(macOS)
        return policy(
            isAppleSilicon: isAppleSilicon,
            lowPowerMode: ProcessInfo.processInfo.isLowPowerModeEnabled,
            thermalSerious: ProcessInfo.processInfo.thermalState == .serious || ProcessInfo.processInfo.thermalState == .critical
        )
        #else
        return policy(isAppleSilicon: isAppleSilicon, lowPowerMode: false, thermalSerious: false)
        #endif
    }

    func scaledCount(_ baseCount: Int) -> Int {
        max(12, Int((Double(baseCount) * particleCountScale).rounded()))
    }
}
