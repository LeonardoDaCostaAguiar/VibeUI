import XCTest
@testable import VibeUI

@MainActor
final class PlaybackContractTests: XCTestCase {

    func testSelectingInteractionReplaysIt() {
        let viewModel = StudioViewModel()
        let preset = MicroInteractionPreset.allPresets[10]
        let before = viewModel.interactionReplayID
        viewModel.selectInteraction(preset)
        XCTAssertEqual(viewModel.selectedInteraction.id, preset.id)
        XCTAssertEqual(viewModel.interactionReplayID, before + 1)
        XCTAssertFalse(viewModel.isInteractionTriggered)
    }

    func testReplayInteractionAlwaysAdvancesGeneration() {
        let viewModel = StudioViewModel()
        var seen = Set<Int>()
        for _ in 0..<5 {
            viewModel.replayInteraction()
            XCTAssertFalse(seen.contains(viewModel.interactionReplayID))
            seen.insert(viewModel.interactionReplayID)
        }
    }

    func testSelectingAnimationPlaysAndRepeatRetriggers() {
        let viewModel = StudioViewModel()
        let preset = FullScreenAnimationPreset.allPresets[5]
        viewModel.isAnimationPlaying = false
        viewModel.triggerAnimation(preset)
        XCTAssertEqual(viewModel.selectedAnimation.id, preset.id)
        XCTAssertTrue(viewModel.isAnimationPlaying)
        let first = viewModel.animationTriggerID
        viewModel.triggerAnimation()
        XCTAssertNotEqual(viewModel.animationTriggerID, first)
        XCTAssertTrue(viewModel.isAnimationPlaying)
    }

    func testEveryCatalogKeepsItsCount() {
        XCTAssertEqual(FullScreenAnimationPreset.allPresets.count, 100)
        XCTAssertEqual(MicroInteractionPreset.allPresets.count, 85)
        XCTAssertEqual(TransitionPreset.all.count, 105)
    }

    func testEveryPresetDeclaresPlayback() {
        XCTAssertEqual(
            FullScreenAnimationPreset.allPresets.filter { $0.playback == .continuous }.map(\.id),
            Array(1...100)
        )
        XCTAssertEqual(
            MicroInteractionPreset.allPresets.filter { $0.playback == .autoDemo }.map(\.id),
            [2, 4, 8, 9, 10, 11, 12, 14, 16, 17, 18, 19, 20, 21, 24, 28, 29, 30, 32, 34,
             40, 42, 44, 46, 47, 48, 49, 50, 51, 52, 53, 54, 56, 57, 58, 59, 60, 61, 62,
             63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81,
             82, 83, 84, 85]
        )
        XCTAssertEqual(
            MicroInteractionPreset.allPresets.filter { $0.playback == .triggeredToggle }.map(\.id),
            [1, 3, 5, 6, 7, 13, 15, 22, 23, 25, 26, 27, 31, 33, 35, 36, 37, 38, 39, 41, 43, 45, 55]
        )
        XCTAssertEqual(
            TransitionPreset.all.filter { $0.playback == .screenSwap }.map(\.id),
            Array(1...105)
        )
        XCTAssertTrue(MicroInteractionPreset.symbolPresets.allSatisfy { $0.playback == .autoDemo })
    }

    func testStretchingRefreshListPresetTriggersAutoDemo() {
        let preset = MicroInteractionPreset.allPresets.first { $0.id == 79 }
        XCTAssertEqual(preset?.kind, .physicsStretchingRefreshList)
        XCTAssertEqual(preset?.category, .feedback)
        XCTAssertEqual(preset?.playback, .autoDemo)
        for language in AppLanguage.allCases {
            XCTAssertNotEqual(preset?.localizedTitle(language: language), "micro.preset.79.title")
            XCTAssertNotEqual(preset?.localizedSubtitle(language: language), "micro.preset.79.subtitle")
        }
        let snippet = RenewedMicroExports.snippet(for: 79, colorsLiteral: "Color.blue, Color.mint")
        XCTAssertTrue(snippet?.contains("struct ListStretchRefreshView") == true)
        XCTAssertTrue(snippet?.contains("PhysicsSpring.settle") == true)
    }

    func testCropFrameCornersPresetTriggersAutoDemo() {
        let preset = MicroInteractionPreset.allPresets.first { $0.id == 80 }
        XCTAssertEqual(preset?.kind, .physicsCropFrameCorners)
        XCTAssertEqual(preset?.category, .controls)
        XCTAssertEqual(preset?.playback, .autoDemo)
        for language in AppLanguage.allCases {
            XCTAssertNotEqual(preset?.localizedTitle(language: language), "micro.preset.80.title")
            XCTAssertNotEqual(preset?.localizedSubtitle(language: language), "micro.preset.80.subtitle")
        }
        let snippet = RenewedMicroExports.snippet(for: 80, colorsLiteral: "Color.blue, Color.mint")
        XCTAssertTrue(snippet?.contains("struct CropFrameCornersView") == true)
        XCTAssertTrue(snippet?.contains("PhysicsSpring.settle") == true)
    }

    func testRecipeMicrosTriggerAutoDemo() {
        let expected: [(Int, MicroInteractionPreset.InteractionKind, String)] = [
            (82, .recipeSegmentIconScrub, "struct SegmentIconScrubView"),
            (83, .recipeCometTrail, "struct CometTrailView"),
            (84, .recipeThinkingPill, "struct ThinkingPillView"),
            (85, .recipeChapterSeekBar, "struct ChapterSeekBarView")
        ]
        for (id, kind, marker) in expected {
            let preset = MicroInteractionPreset.allPresets.first { $0.id == id }
            XCTAssertEqual(preset?.kind, kind)
            XCTAssertEqual(preset?.playback, .autoDemo)
            for language in AppLanguage.allCases {
                XCTAssertNotEqual(preset?.localizedTitle(language: language), "micro.preset.\(id).title")
                XCTAssertNotEqual(preset?.localizedSubtitle(language: language), "micro.preset.\(id).subtitle")
            }
            let snippet = RenewedMicroExports.snippet(for: id, colorsLiteral: "Color.blue, Color.mint")
            XCTAssertTrue(snippet?.contains(marker) == true)
            XCTAssertTrue(snippet?.contains("accessibilityReduceMotion") == true)
            XCTAssertTrue(snippet?.contains("RecipeSpring.") == true)
        }
    }

    func testRecipeTransitionsExportSelfContained() {
        let expected: [(Int, TransitionPreset.MotionType, String)] = [
            (102, .gridStaggerFromCenter, "struct GridStaggerFromCenterView"),
            (103, .scrambleTextReveal, "struct ScrambleTextRevealView"),
            (104, .motionPathFlight, "struct MotionPathFlightView"),
            (105, .originStaggerMenu, "struct OriginStaggerMenuView")
        ]
        for (id, motion, marker) in expected {
            let preset = TransitionPreset.all.first { $0.id == id }
            XCTAssertEqual(preset?.motion, motion)
            XCTAssertEqual(preset?.playback, .screenSwap)
            for language in AppLanguage.allCases {
                XCTAssertNotEqual(preset?.localizedTitle(language: language), "transition.\(id).title")
                XCTAssertNotEqual(preset?.localizedSubtitle(language: language), "transition.\(id).subtitle")
                XCTAssertFalse(preset?.motion.localizedName(language: language).hasPrefix("transition.motion.") ?? true)
            }
            XCTAssertTrue(preset?.swiftUISnippet.contains("import SwiftUI") == true)
            XCTAssertTrue(preset?.swiftUISnippet.contains(marker) == true)
            XCTAssertTrue(preset?.swiftUISnippet.contains("accessibilityReduceMotion") == true)
        }
        XCTAssertNil(RecipeTransitionExports.snippet(for: 101))
        XCTAssertNil(RecipeTransitionExports.snippet(for: 106))
    }
}
