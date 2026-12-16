import XCTest
@testable import VibeUI

final class IntegratedPresetsTests: XCTestCase {
    func testIntegratedAnimationPresetsExist() {
        let integrated = FullScreenAnimationPreset.allPresets.filter { (63...72).contains($0.id) }
        XCTAssertEqual(integrated.count, 10)
        XCTAssertEqual(Set(integrated.map(\.id)), Set(63...72))
        XCTAssertEqual(integrated.filter { $0.engine == .metalShader }.count, 4)
        XCTAssertEqual(integrated.filter { $0.engine == .swiftUICanvas }.count, 6)
    }

    func testIntegratedMicroPresetsExist() {
        let integrated = MicroInteractionPreset.allPresets.filter { (56...70).contains($0.id) }
        XCTAssertEqual(integrated.count, 15)
        XCTAssertEqual(Set(integrated.map(\.id)), Set(56...70))
        XCTAssertEqual(integrated.filter { (64...70).contains($0.id) }.count, 7)
    }

    func testIntegratedPresetsAreLocalizedInAllLanguages() {
        for preset in FullScreenAnimationPreset.allPresets where (63...72).contains(preset.id) {
            for language in AppLanguage.allCases {
                XCTAssertNotEqual(preset.localizedTitle(language: language), "animations.preset.\(preset.id).title")
                XCTAssertNotEqual(preset.localizedSubtitle(language: language), "animations.preset.\(preset.id).subtitle")
            }
        }
        for preset in MicroInteractionPreset.allPresets where (56...70).contains(preset.id) {
            for language in AppLanguage.allCases {
                XCTAssertNotEqual(preset.localizedTitle(language: language), "micro.preset.\(preset.id).title")
                XCTAssertNotEqual(preset.localizedSubtitle(language: language), "micro.preset.\(preset.id).subtitle")
            }
        }
    }

    func testParticleEngineIsDeterministicPerSeed() {
        let first = ParticleField.makeBurst(seed: 42, count: 30)
        let second = ParticleField.makeBurst(seed: 42, count: 30)
        XCTAssertEqual(first, second)
        XCTAssertNotEqual(first, ParticleField.makeBurst(seed: 43, count: 30))
    }

    func testParticleFadesOutByEndOfLifetime() {
        let particle = ParticleField.makeBurst(seed: 1, count: 1)[0]
        XCTAssertEqual(particle.opacity(at: 0), 0, accuracy: 0.001)
        XCTAssertGreaterThan(particle.opacity(at: particle.delay + 0.2), 0)
        XCTAssertEqual(particle.opacity(at: particle.delay + particle.lifetime + 0.1), 0, accuracy: 0.001)
    }

    func testSnowWrapsWithinHeight() {
        let particle = ParticleField.makeAmbient(seed: 99, count: 1)[0]
        let size = CGSize(width: 300, height: 180)
        for step in 0..<40 {
            let point = particle.snowPosition(at: Double(step) * 0.7, size: size)
            XCTAssertGreaterThanOrEqual(point.y, -12)
            XCTAssertLessThanOrEqual(point.y, size.height + 12)
        }
    }
}
