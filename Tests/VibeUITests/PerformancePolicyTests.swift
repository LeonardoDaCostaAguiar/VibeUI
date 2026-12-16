import XCTest
@testable import VibeUI

final class PerformancePolicyTests: XCTestCase {
    func testAppleSiliconWithoutConstraintsUsesFullPolicy() {
        let policy = PerformancePolicy.policy(isAppleSilicon: true, lowPowerMode: false, thermalSerious: false)
        XCTAssertEqual(policy, .full)
        XCTAssertNil(policy.frameInterval)
        XCTAssertEqual(policy.scaledCount(160), 160)
    }

    func testIntelUsesEconomyPolicy() {
        let policy = PerformancePolicy.policy(isAppleSilicon: false, lowPowerMode: false, thermalSerious: false)
        XCTAssertEqual(policy, .economy)
        XCTAssertEqual(policy.frameInterval ?? 0, 1.0 / 30.0, accuracy: 0.0001)
        XCTAssertEqual(policy.scaledCount(160), 80)
        XCTAssertEqual(policy.scaledCount(130), 65)
    }

    func testLowPowerAndThermalPressureUseEconomyPolicy() {
        XCTAssertEqual(
            PerformancePolicy.policy(isAppleSilicon: true, lowPowerMode: true, thermalSerious: false),
            .economy
        )
        XCTAssertEqual(
            PerformancePolicy.policy(isAppleSilicon: true, lowPowerMode: false, thermalSerious: true),
            .economy
        )
    }

    func testScaledCountKeepsMinimumDensity() {
        XCTAssertEqual(PerformancePolicy.economy.scaledCount(10), 12)
        XCTAssertEqual(PerformancePolicy.economy.scaledCount(70), 35)
    }
}
