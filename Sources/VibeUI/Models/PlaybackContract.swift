import Foundation

enum PreviewPlayback: String, CaseIterable, Hashable, Sendable {
    case continuous
    case autoDemo
    case triggeredToggle
    case screenSwap
}

extension FullScreenAnimationPreset {
    var playback: PreviewPlayback {
        .continuous
    }
}

extension MicroInteractionPreset {
    var playback: PreviewPlayback {
        switch kind {
        case .renewedSearchFieldExpand, .renewedAsyncSubmitButton, .renewedUndoDeleteToast,
             .renewedDragReorderList, .renewedSwipeRowActions, .renewedStarRatingScrub,
             .renewedPriceRangeSlider, .renewedCheckoutStepProgress, .renewedOTPCodeEntry,
             .renewedPasswordStrengthMeter, .renewedDragToggleSwitch, .renewedFilterChipSelection,
             .renewedCouponApplyFeedback, .renewedOnboardingPageSwipe, .renewedLongPressContextMenu,
             .renewedHabitWeekCheckin, .renewedCommandPaletteSearch, .renewedSidebarCollapseToggle,
             .renewedToolbarOverflowActions, .renewedLoadMorePagination, .renewedStorageQuotaSegments,
             .renewedLongPressReactionPicker, .renewedPhotoGalleryPager, .renewedAppearancePickerCards,
             .renewedGoalProgressRing, .renewedPressableDepthButton, .renewedSegmentedDragControl,
             .renewedExpandableReadMore, .renewedBookmarkSaveToast, .renewedCopyCodeFeedback,
             .renewedWeekDayStripPicker, .renewedPaywallBlurReveal, .renewedFocusTimerRing,
             .renewedAchievementBannerDrop, .renewedRubberBandDragCard, .renewedChatTypingIndicator,
             .renewedDoubleTapLikePhoto, .renewedPermissionPrimerCard,
             .phaseSuccessSequence, .phaseErrorShake, .keyframeCardDeal,
             .canvasConfettiBurst, .shaderNoiseDissolve,
             .symbolBellBounce, .symbolWifiVariableColor, .symbolPlayPauseReplace,
             .symbolVariableValueGauge,
             .physicsMagneticLean, .physicsStretchingBottomBar, .physicsGlidingTooltip,
             .physicsSquashingSlider, .physicsPullCordTheme, .physicsMentionRise,
             .physicsCharacterRing, .physicsRollingPrice,
             .physicsStretchingRefreshList, .physicsCropFrameCorners,
             .physicsGlidingValue,
             .recipeSegmentIconScrub, .recipeCometTrail,
             .recipeThinkingPill, .recipeChapterSeekBar:
            return .autoDemo
        default:
            return .triggeredToggle
        }
    }
}
