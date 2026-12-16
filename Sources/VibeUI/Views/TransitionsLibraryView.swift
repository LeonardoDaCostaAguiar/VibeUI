import SwiftUI

struct TransitionPreset: Identifiable, Hashable {
    enum Category: String, CaseIterable, Identifiable {
        case swiftUINative
        case perspective3D
        case geometric
        case physicsPortal

        var id: String { rawValue }

        func localizedTitle(language: AppLanguage) -> String {
            switch self {
            case .swiftUINative:
                return L10n.stageString("transitions.cat.swiftui_native", language: language)
            case .perspective3D:
                return L10n.stageString("transitions.cat.perspective_3d", language: language)
            case .geometric:
                return L10n.stageString("transitions.cat.geometric", language: language)
            case .physicsPortal:
                return L10n.stageString("transitions.cat.physics_portal", language: language)
            }
        }
    }

    enum MotionType: String, CaseIterable, Hashable {
        case pushLeading
        case renewedSheetRise
        case renewedTabDrift
        case moveEdgeTrailing
        case moveEdgeBottom
        case opacityCrossfade
        case blurMaterialize
        case scaleCenterSpring
        case scaleBottomSheet
        case asymmetricNavigation
        case renewedOnboardingPage
        case renewedTopBannerDrop
        case renewedToastFloatUp
        case renewedPopoverFromCorner
        case renewedSideDrawer
        case renewedContentCardLift
        case renewedDetailZoomSettle
        case renewedMiniplayerExpand
        case renewedCardClipExpand
        case irisCircleExpand
        case renewedListRowReveal
        case renewedSearchResultsReveal
        case curtainRevealTop
        case renewedContentColorize
        case renewedCardStackAdvance
        case renewedPaywallSheetTilt
        case renewedFormStepRise
        case parallaxDepthPush
        case renewedLiveBarExpand
        case glassMorphDissolve
        case centuryNavPushDepth
        case centuryStackParentRecede
        case centuryDrillDownRadiusZoom
        case centurySiblingBlurSlide
        case centurySplitDetailWipe
        case centuryInspectorPanelIn
        case centuryCoverBloomRise
        case centuryPopPreviewSettle
        case centuryAlertScaleSettle
        case centuryActionSheetStackRise
        case centuryDetentStretchExpand
        case centuryPopoverArrowGrow
        case centuryContextMenuLift
        case centuryShareSheetBlurRise
        case centuryDialogDropSettle
        case centuryBottomBarClipReveal
        case centuryTabFadeScale
        case centuryTabBlurDrift
        case centurySegmentedWipeSwap
        case centurySidebarSectionFade
        case centuryWorkspaceZoomOutSettle
        case centuryRowInsertSlideClip
        case centuryRowDeleteCollapse
        case centurySearchFieldExpand
        case centuryFilterChipsDrop
        case centuryGridItemBlurIn
        case centuryRefreshHeaderReveal
        case centuryNoResultsTiltIn
        case centuryPhotoPagerCardSlide
        case centuryPhotoZoomDismiss
        case centuryVideoTheaterExpand
        case centuryGalleryIrisOpen
        case centuryStoryAdvanceWipe
        case centuryWaveformMaskReveal
        case centuryLivePhotoSettle
        case centuryKeyboardAccessoryRise
        case centuryFieldErrorSpringShake
        case centuryCodeSuccessMorph
        case centuryPasswordRevealUnblur
        case centuryBiometricGateOpen
        case centuryValidationSummaryExpand
        case centuryWizardStepWipe
        case centuryOnboardingWaveReveal
        case centuryOnboardingCardFan
        case centuryPaywallPriceSwap
        case centuryTrialBannerUnfold
        case centuryFeatureTourSpotlight
        case centuryWelcomeHeroBloom
        case centurySuccessToastPop
        case centuryErrorBannerTiltDrop
        case centuryUndoBarRise
        case centuryOfflineBarCompress
        case centuryStatusPillExpand
        case centuryNotificationStackExpand
        case centuryBadgeCountPop
        case centuryCardFlipHalfTurn
        case centuryCardPeekExpand
        case centuryAccordionCenterOpen
        case centuryMapPinToCard
        case centuryTicketDiagonalReveal
        case centuryProfileHeaderCollapse
        case centuryHeroParallaxExit
        case centurySkeletonResolve
        case centuryLoadingToSuccessTurn
        case centuryEmptyStateDropIn
        case centuryThemeDiagonalSweep
        case centuryAccentHueMorph
        case centuryReconnectColorReturn
        case centuryCalmFadeSettle
        case centuryLaunchRevealSettle
        case tokenMatchMorph
        case gridStaggerFromCenter
        case scrambleTextReveal
        case motionPathFlight
        case originStaggerMenu

        func localizedName(language: AppLanguage) -> String {
            switch self {
            case .pushLeading: return L10n.stageString("transition.motion.pushLeading", language: language)
            case .renewedSheetRise: return L10n.stageString("transition.motion.renewedSheetRise", language: language)
            case .renewedTabDrift: return L10n.stageString("transition.motion.renewedTabDrift", language: language)
            case .moveEdgeTrailing: return L10n.stageString("transition.motion.moveEdgeTrailing", language: language)
            case .moveEdgeBottom: return L10n.stageString("transition.motion.moveEdgeBottom", language: language)
            case .opacityCrossfade: return L10n.stageString("transition.motion.opacityCrossfade", language: language)
            case .blurMaterialize: return L10n.stageString("transition.motion.blurMaterialize", language: language)
            case .scaleCenterSpring: return L10n.stageString("transition.motion.scaleCenterSpring", language: language)
            case .scaleBottomSheet: return L10n.stageString("transition.motion.scaleBottomSheet", language: language)
            case .asymmetricNavigation: return L10n.stageString("transition.motion.asymmetricNavigation", language: language)
            case .renewedOnboardingPage: return L10n.stageString("transition.motion.renewedOnboardingPage", language: language)
            case .renewedTopBannerDrop: return L10n.stageString("transition.motion.renewedTopBannerDrop", language: language)
            case .renewedToastFloatUp: return L10n.stageString("transition.motion.renewedToastFloatUp", language: language)
            case .renewedPopoverFromCorner: return L10n.stageString("transition.motion.renewedPopoverFromCorner", language: language)
            case .renewedSideDrawer: return L10n.stageString("transition.motion.renewedSideDrawer", language: language)
            case .renewedContentCardLift: return L10n.stageString("transition.motion.renewedContentCardLift", language: language)
            case .renewedDetailZoomSettle: return L10n.stageString("transition.motion.renewedDetailZoomSettle", language: language)
            case .renewedMiniplayerExpand: return L10n.stageString("transition.motion.renewedMiniplayerExpand", language: language)
            case .renewedCardClipExpand: return L10n.stageString("transition.motion.renewedCardClipExpand", language: language)
            case .irisCircleExpand: return L10n.stageString("transition.motion.irisCircleExpand", language: language)
            case .renewedListRowReveal: return L10n.stageString("transition.motion.renewedListRowReveal", language: language)
            case .renewedSearchResultsReveal: return L10n.stageString("transition.motion.renewedSearchResultsReveal", language: language)
            case .curtainRevealTop: return L10n.stageString("transition.motion.curtainRevealTop", language: language)
            case .renewedContentColorize: return L10n.stageString("transition.motion.renewedContentColorize", language: language)
            case .renewedCardStackAdvance: return L10n.stageString("transition.motion.renewedCardStackAdvance", language: language)
            case .renewedPaywallSheetTilt: return L10n.stageString("transition.motion.renewedPaywallSheetTilt", language: language)
            case .renewedFormStepRise: return L10n.stageString("transition.motion.renewedFormStepRise", language: language)
            case .parallaxDepthPush: return L10n.stageString("transition.motion.parallaxDepthPush", language: language)
            case .renewedLiveBarExpand: return L10n.stageString("transition.motion.renewedLiveBarExpand", language: language)
            case .glassMorphDissolve: return L10n.stageString("transition.motion.glassMorphDissolve", language: language)
            case .centuryNavPushDepth: return L10n.stageString("transition.motion.centuryNavPushDepth", language: language)
            case .centuryStackParentRecede: return L10n.stageString("transition.motion.centuryStackParentRecede", language: language)
            case .centuryDrillDownRadiusZoom: return L10n.stageString("transition.motion.centuryDrillDownRadiusZoom", language: language)
            case .centurySiblingBlurSlide: return L10n.stageString("transition.motion.centurySiblingBlurSlide", language: language)
            case .centurySplitDetailWipe: return L10n.stageString("transition.motion.centurySplitDetailWipe", language: language)
            case .centuryInspectorPanelIn: return L10n.stageString("transition.motion.centuryInspectorPanelIn", language: language)
            case .centuryCoverBloomRise: return L10n.stageString("transition.motion.centuryCoverBloomRise", language: language)
            case .centuryPopPreviewSettle: return L10n.stageString("transition.motion.centuryPopPreviewSettle", language: language)
            case .centuryAlertScaleSettle: return L10n.stageString("transition.motion.centuryAlertScaleSettle", language: language)
            case .centuryActionSheetStackRise: return L10n.stageString("transition.motion.centuryActionSheetStackRise", language: language)
            case .centuryDetentStretchExpand: return L10n.stageString("transition.motion.centuryDetentStretchExpand", language: language)
            case .centuryPopoverArrowGrow: return L10n.stageString("transition.motion.centuryPopoverArrowGrow", language: language)
            case .centuryContextMenuLift: return L10n.stageString("transition.motion.centuryContextMenuLift", language: language)
            case .centuryShareSheetBlurRise: return L10n.stageString("transition.motion.centuryShareSheetBlurRise", language: language)
            case .centuryDialogDropSettle: return L10n.stageString("transition.motion.centuryDialogDropSettle", language: language)
            case .centuryBottomBarClipReveal: return L10n.stageString("transition.motion.centuryBottomBarClipReveal", language: language)
            case .centuryTabFadeScale: return L10n.stageString("transition.motion.centuryTabFadeScale", language: language)
            case .centuryTabBlurDrift: return L10n.stageString("transition.motion.centuryTabBlurDrift", language: language)
            case .centurySegmentedWipeSwap: return L10n.stageString("transition.motion.centurySegmentedWipeSwap", language: language)
            case .centurySidebarSectionFade: return L10n.stageString("transition.motion.centurySidebarSectionFade", language: language)
            case .centuryWorkspaceZoomOutSettle: return L10n.stageString("transition.motion.centuryWorkspaceZoomOutSettle", language: language)
            case .centuryRowInsertSlideClip: return L10n.stageString("transition.motion.centuryRowInsertSlideClip", language: language)
            case .centuryRowDeleteCollapse: return L10n.stageString("transition.motion.centuryRowDeleteCollapse", language: language)
            case .centurySearchFieldExpand: return L10n.stageString("transition.motion.centurySearchFieldExpand", language: language)
            case .centuryFilterChipsDrop: return L10n.stageString("transition.motion.centuryFilterChipsDrop", language: language)
            case .centuryGridItemBlurIn: return L10n.stageString("transition.motion.centuryGridItemBlurIn", language: language)
            case .centuryRefreshHeaderReveal: return L10n.stageString("transition.motion.centuryRefreshHeaderReveal", language: language)
            case .centuryNoResultsTiltIn: return L10n.stageString("transition.motion.centuryNoResultsTiltIn", language: language)
            case .centuryPhotoPagerCardSlide: return L10n.stageString("transition.motion.centuryPhotoPagerCardSlide", language: language)
            case .centuryPhotoZoomDismiss: return L10n.stageString("transition.motion.centuryPhotoZoomDismiss", language: language)
            case .centuryVideoTheaterExpand: return L10n.stageString("transition.motion.centuryVideoTheaterExpand", language: language)
            case .centuryGalleryIrisOpen: return L10n.stageString("transition.motion.centuryGalleryIrisOpen", language: language)
            case .centuryStoryAdvanceWipe: return L10n.stageString("transition.motion.centuryStoryAdvanceWipe", language: language)
            case .centuryWaveformMaskReveal: return L10n.stageString("transition.motion.centuryWaveformMaskReveal", language: language)
            case .centuryLivePhotoSettle: return L10n.stageString("transition.motion.centuryLivePhotoSettle", language: language)
            case .centuryKeyboardAccessoryRise: return L10n.stageString("transition.motion.centuryKeyboardAccessoryRise", language: language)
            case .centuryFieldErrorSpringShake: return L10n.stageString("transition.motion.centuryFieldErrorSpringShake", language: language)
            case .centuryCodeSuccessMorph: return L10n.stageString("transition.motion.centuryCodeSuccessMorph", language: language)
            case .centuryPasswordRevealUnblur: return L10n.stageString("transition.motion.centuryPasswordRevealUnblur", language: language)
            case .centuryBiometricGateOpen: return L10n.stageString("transition.motion.centuryBiometricGateOpen", language: language)
            case .centuryValidationSummaryExpand: return L10n.stageString("transition.motion.centuryValidationSummaryExpand", language: language)
            case .centuryWizardStepWipe: return L10n.stageString("transition.motion.centuryWizardStepWipe", language: language)
            case .centuryOnboardingWaveReveal: return L10n.stageString("transition.motion.centuryOnboardingWaveReveal", language: language)
            case .centuryOnboardingCardFan: return L10n.stageString("transition.motion.centuryOnboardingCardFan", language: language)
            case .centuryPaywallPriceSwap: return L10n.stageString("transition.motion.centuryPaywallPriceSwap", language: language)
            case .centuryTrialBannerUnfold: return L10n.stageString("transition.motion.centuryTrialBannerUnfold", language: language)
            case .centuryFeatureTourSpotlight: return L10n.stageString("transition.motion.centuryFeatureTourSpotlight", language: language)
            case .centuryWelcomeHeroBloom: return L10n.stageString("transition.motion.centuryWelcomeHeroBloom", language: language)
            case .centurySuccessToastPop: return L10n.stageString("transition.motion.centurySuccessToastPop", language: language)
            case .centuryErrorBannerTiltDrop: return L10n.stageString("transition.motion.centuryErrorBannerTiltDrop", language: language)
            case .centuryUndoBarRise: return L10n.stageString("transition.motion.centuryUndoBarRise", language: language)
            case .centuryOfflineBarCompress: return L10n.stageString("transition.motion.centuryOfflineBarCompress", language: language)
            case .centuryStatusPillExpand: return L10n.stageString("transition.motion.centuryStatusPillExpand", language: language)
            case .centuryNotificationStackExpand: return L10n.stageString("transition.motion.centuryNotificationStackExpand", language: language)
            case .centuryBadgeCountPop: return L10n.stageString("transition.motion.centuryBadgeCountPop", language: language)
            case .centuryCardFlipHalfTurn: return L10n.stageString("transition.motion.centuryCardFlipHalfTurn", language: language)
            case .centuryCardPeekExpand: return L10n.stageString("transition.motion.centuryCardPeekExpand", language: language)
            case .centuryAccordionCenterOpen: return L10n.stageString("transition.motion.centuryAccordionCenterOpen", language: language)
            case .centuryMapPinToCard: return L10n.stageString("transition.motion.centuryMapPinToCard", language: language)
            case .centuryTicketDiagonalReveal: return L10n.stageString("transition.motion.centuryTicketDiagonalReveal", language: language)
            case .centuryProfileHeaderCollapse: return L10n.stageString("transition.motion.centuryProfileHeaderCollapse", language: language)
            case .centuryHeroParallaxExit: return L10n.stageString("transition.motion.centuryHeroParallaxExit", language: language)
            case .centurySkeletonResolve: return L10n.stageString("transition.motion.centurySkeletonResolve", language: language)
            case .centuryLoadingToSuccessTurn: return L10n.stageString("transition.motion.centuryLoadingToSuccessTurn", language: language)
            case .centuryEmptyStateDropIn: return L10n.stageString("transition.motion.centuryEmptyStateDropIn", language: language)
            case .centuryThemeDiagonalSweep: return L10n.stageString("transition.motion.centuryThemeDiagonalSweep", language: language)
            case .centuryAccentHueMorph: return L10n.stageString("transition.motion.centuryAccentHueMorph", language: language)
            case .centuryReconnectColorReturn: return L10n.stageString("transition.motion.centuryReconnectColorReturn", language: language)
            case .centuryCalmFadeSettle: return L10n.stageString("transition.motion.centuryCalmFadeSettle", language: language)
            case .centuryLaunchRevealSettle: return L10n.stageString("transition.motion.centuryLaunchRevealSettle", language: language)
            case .tokenMatchMorph: return L10n.stageString("transition.motion.tokenMatchMorph", language: language)
            case .gridStaggerFromCenter: return L10n.stageString("transition.motion.gridStaggerFromCenter", language: language)
            case .scrambleTextReveal: return L10n.stageString("transition.motion.scrambleTextReveal", language: language)
            case .motionPathFlight: return L10n.stageString("transition.motion.motionPathFlight", language: language)
            case .originStaggerMenu: return L10n.stageString("transition.motion.originStaggerMenu", language: language)
            }
        }

        func localizedBadge(language: AppLanguage) -> String {
            switch self {
            case .pushLeading, .renewedSheetRise, .renewedTabDrift, .moveEdgeTrailing, .moveEdgeBottom,
                 .opacityCrossfade, .blurMaterialize, .scaleCenterSpring, .scaleBottomSheet, .asymmetricNavigation:
                return L10n.stageString("transitions.badge.swiftui", language: language)
            case .renewedOnboardingPage, .renewedTopBannerDrop, .renewedToastFloatUp, .renewedPopoverFromCorner, .renewedSideDrawer, .renewedContentCardLift, .renewedDetailZoomSettle:
                return L10n.stageString("transitions.badge.3d", language: language)
            case .renewedMiniplayerExpand, .renewedCardClipExpand, .irisCircleExpand, .renewedListRowReveal, .renewedSearchResultsReveal, .curtainRevealTop:
                return L10n.stageString("transitions.badge.mask", language: language)
            case .renewedContentColorize, .renewedCardStackAdvance, .renewedPaywallSheetTilt, .renewedFormStepRise, .parallaxDepthPush, .renewedLiveBarExpand, .glassMorphDissolve:
                return L10n.stageString("transitions.badge.spring", language: language)
            case .centuryNavPushDepth, .centuryStackParentRecede, .centuryInspectorPanelIn, .centuryCoverBloomRise, .centuryPopPreviewSettle, .centuryAlertScaleSettle,
                 .centuryActionSheetStackRise, .centuryDetentStretchExpand, .centuryPopoverArrowGrow, .centuryContextMenuLift, .centuryShareSheetBlurRise, .centuryDialogDropSettle,
                 .centuryWorkspaceZoomOutSettle, .centuryFilterChipsDrop, .centuryNoResultsTiltIn, .centuryPhotoPagerCardSlide, .centuryPhotoZoomDismiss, .centuryKeyboardAccessoryRise,
                 .centuryFieldErrorSpringShake, .centuryCodeSuccessMorph, .centuryTrialBannerUnfold, .centuryWelcomeHeroBloom, .centurySuccessToastPop, .centuryErrorBannerTiltDrop,
                 .centuryUndoBarRise, .centuryStatusPillExpand, .centuryNotificationStackExpand, .centuryBadgeCountPop, .centuryCardPeekExpand, .centuryMapPinToCard,
                 .centuryHeroParallaxExit, .centuryLoadingToSuccessTurn, .centuryEmptyStateDropIn, .centuryLaunchRevealSettle, .tokenMatchMorph, .gridStaggerFromCenter, .motionPathFlight, .originStaggerMenu:
                return L10n.stageString("transitions.badge.spring", language: language)
            case .centuryDrillDownRadiusZoom, .centurySplitDetailWipe, .centuryBottomBarClipReveal, .centurySegmentedWipeSwap, .centuryRowInsertSlideClip, .centuryRowDeleteCollapse,
                 .centurySearchFieldExpand, .centuryRefreshHeaderReveal, .centuryVideoTheaterExpand, .centuryGalleryIrisOpen, .centuryStoryAdvanceWipe, .centuryWaveformMaskReveal,
                 .centuryBiometricGateOpen, .centuryValidationSummaryExpand, .centuryWizardStepWipe, .centuryOnboardingWaveReveal, .centuryFeatureTourSpotlight, .centuryAccordionCenterOpen,
                 .centuryTicketDiagonalReveal, .centuryThemeDiagonalSweep:
                return L10n.stageString("transitions.badge.mask", language: language)
            case .centuryOnboardingCardFan, .centuryCardFlipHalfTurn:
                return L10n.stageString("transitions.badge.3d", language: language)
            case .centurySiblingBlurSlide, .centuryTabFadeScale, .centuryTabBlurDrift, .centurySidebarSectionFade, .centuryGridItemBlurIn, .centuryLivePhotoSettle,
                 .centuryPasswordRevealUnblur, .centuryPaywallPriceSwap, .centuryOfflineBarCompress, .centuryProfileHeaderCollapse, .centurySkeletonResolve, .centuryAccentHueMorph,
                 .centuryReconnectColorReturn, .centuryCalmFadeSettle, .scrambleTextReveal:
                return L10n.stageString("transitions.badge.swiftui", language: language)
            }
        }
    }

    let id: Int
    let category: Category
    let reference: String
    let motion: MotionType

    var playback: PreviewPlayback {
        .screenSwap
    }

    func localizedTitle(language: AppLanguage) -> String {
        L10n.stageString(String(format: "transition.%02d.title", id), language: language)
    }

    func localizedSubtitle(language: AppLanguage) -> String {
        L10n.stageString(String(format: "transition.%02d.subtitle", id), language: language)
    }

    var swiftUISnippet: String {
        switch motion {
        case .pushLeading:
            return """
            .transition(.push(from: .leading))
            """
        case .renewedSheetRise:
            return RenewedTransitionExports.snippet(for: 2) ?? ""
        case .renewedTabDrift:
            return RenewedTransitionExports.snippet(for: 3) ?? ""
        case .moveEdgeTrailing:
            return """
            .transition(.move(edge: .trailing).combined(with: .opacity))
            """
        case .moveEdgeBottom:
            return """
            .transition(.move(edge: .bottom).combined(with: .opacity))
            """
        case .opacityCrossfade:
            return """
            .transition(.opacity)
            """
        case .blurMaterialize:
            return """
            .transition(.opacity.combined(with: .scale(scale: 0.96)))
            """
        case .scaleCenterSpring:
            return """
            .transition(.scale(scale: 0.55, anchor: .center).combined(with: .opacity))
            """
        case .scaleBottomSheet:
            return """
            .transition(.scale(scale: 0.86, anchor: .bottom).combined(with: .move(edge: .bottom)))
            """
        case .asymmetricNavigation:
            return """
            .transition(.asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .scale(scale: 0.90).combined(with: .opacity)
            ))
            """
        case .renewedOnboardingPage:
            return RenewedTransitionExports.snippet(for: 11) ?? ""
        case .renewedTopBannerDrop:
            return RenewedTransitionExports.snippet(for: 12) ?? ""
        case .renewedToastFloatUp:
            return RenewedTransitionExports.snippet(for: 13) ?? ""
        case .renewedPopoverFromCorner:
            return RenewedTransitionExports.snippet(for: 14) ?? ""
        case .renewedSideDrawer:
            return RenewedTransitionExports.snippet(for: 15) ?? ""
        case .renewedContentCardLift:
            return RenewedTransitionExports.snippet(for: 16) ?? ""
        case .renewedDetailZoomSettle:
            return RenewedTransitionExports.snippet(for: 17) ?? ""
        case .renewedMiniplayerExpand:
            return RenewedTransitionExports.snippet(for: 18) ?? ""
        case .renewedCardClipExpand:
            return RenewedTransitionExports.snippet(for: 19) ?? ""
        case .irisCircleExpand:
            return """
            .clipShape(Circle().scale(isPresented ? 1.48 : 0.001))
            """
        case .renewedListRowReveal:
            return RenewedTransitionExports.snippet(for: 21) ?? ""
        case .renewedSearchResultsReveal:
            return RenewedTransitionExports.snippet(for: 22) ?? ""
        case .curtainRevealTop:
            return """
            .mask(Rectangle().scaleEffect(x: 1, y: isPresented ? 1 : 0.001, anchor: .bottom))
            """
        case .renewedContentColorize:
            return RenewedTransitionExports.snippet(for: 24) ?? ""
        case .renewedCardStackAdvance:
            return RenewedTransitionExports.snippet(for: 25) ?? ""
        case .renewedPaywallSheetTilt:
            return RenewedTransitionExports.snippet(for: 26) ?? ""
        case .renewedFormStepRise:
            return RenewedTransitionExports.snippet(for: 27) ?? ""
        case .parallaxDepthPush:
            return """
            .transition(.asymmetric(
                insertion: .offset(x: 240).combined(with: .opacity),
                removal: .scale(scale: 0.86).combined(with: .offset(x: -80)).combined(with: .opacity)
            ))
            """
        case .renewedLiveBarExpand:
            return RenewedTransitionExports.snippet(for: 29) ?? ""
        case .glassMorphDissolve:
            return """
            .transition(.scale(scale: 1.08).combined(with: .opacity))
            """
        case .centuryNavPushDepth:
            return CenturyTransitionExports.snippet(for: 31) ?? ""
        case .centuryStackParentRecede:
            return CenturyTransitionExports.snippet(for: 32) ?? ""
        case .centuryDrillDownRadiusZoom:
            return CenturyTransitionExports.snippet(for: 33) ?? ""
        case .centurySiblingBlurSlide:
            return CenturyTransitionExports.snippet(for: 34) ?? ""
        case .centurySplitDetailWipe:
            return CenturyTransitionExports.snippet(for: 35) ?? ""
        case .centuryInspectorPanelIn:
            return CenturyTransitionExports.snippet(for: 36) ?? ""
        case .centuryCoverBloomRise:
            return CenturyTransitionExports.snippet(for: 37) ?? ""
        case .centuryPopPreviewSettle:
            return CenturyTransitionExports.snippet(for: 38) ?? ""
        case .centuryAlertScaleSettle:
            return CenturyTransitionExports.snippet(for: 39) ?? ""
        case .centuryActionSheetStackRise:
            return CenturyTransitionExports.snippet(for: 40) ?? ""
        case .centuryDetentStretchExpand:
            return CenturyTransitionExports.snippet(for: 41) ?? ""
        case .centuryPopoverArrowGrow:
            return CenturyTransitionExports.snippet(for: 42) ?? ""
        case .centuryContextMenuLift:
            return CenturyTransitionExports.snippet(for: 43) ?? ""
        case .centuryShareSheetBlurRise:
            return CenturyTransitionExports.snippet(for: 44) ?? ""
        case .centuryDialogDropSettle:
            return CenturyTransitionExports.snippet(for: 45) ?? ""
        case .centuryBottomBarClipReveal:
            return CenturyTransitionExports.snippet(for: 46) ?? ""
        case .centuryTabFadeScale:
            return CenturyTransitionExports.snippet(for: 47) ?? ""
        case .centuryTabBlurDrift:
            return CenturyTransitionExports.snippet(for: 48) ?? ""
        case .centurySegmentedWipeSwap:
            return CenturyTransitionExports.snippet(for: 49) ?? ""
        case .centurySidebarSectionFade:
            return CenturyTransitionExports.snippet(for: 50) ?? ""
        case .centuryWorkspaceZoomOutSettle:
            return CenturyTransitionExports.snippet(for: 51) ?? ""
        case .centuryRowInsertSlideClip:
            return CenturyTransitionExports.snippet(for: 52) ?? ""
        case .centuryRowDeleteCollapse:
            return CenturyTransitionExports.snippet(for: 53) ?? ""
        case .centurySearchFieldExpand:
            return CenturyTransitionExports.snippet(for: 54) ?? ""
        case .centuryFilterChipsDrop:
            return CenturyTransitionExports.snippet(for: 55) ?? ""
        case .centuryGridItemBlurIn:
            return CenturyTransitionExports.snippet(for: 56) ?? ""
        case .centuryRefreshHeaderReveal:
            return CenturyTransitionExports.snippet(for: 57) ?? ""
        case .centuryNoResultsTiltIn:
            return CenturyTransitionExports.snippet(for: 58) ?? ""
        case .centuryPhotoPagerCardSlide:
            return CenturyTransitionExports.snippet(for: 59) ?? ""
        case .centuryPhotoZoomDismiss:
            return CenturyTransitionExports.snippet(for: 60) ?? ""
        case .centuryVideoTheaterExpand:
            return CenturyTransitionExports.snippet(for: 61) ?? ""
        case .centuryGalleryIrisOpen:
            return CenturyTransitionExports.snippet(for: 62) ?? ""
        case .centuryStoryAdvanceWipe:
            return CenturyTransitionExports.snippet(for: 63) ?? ""
        case .centuryWaveformMaskReveal:
            return CenturyTransitionExports.snippet(for: 64) ?? ""
        case .centuryLivePhotoSettle:
            return CenturyTransitionExports.snippet(for: 65) ?? ""
        case .centuryKeyboardAccessoryRise:
            return CenturyTransitionExports.snippet(for: 66) ?? ""
        case .centuryFieldErrorSpringShake:
            return CenturyTransitionExports.snippet(for: 67) ?? ""
        case .centuryCodeSuccessMorph:
            return CenturyTransitionExports.snippet(for: 68) ?? ""
        case .centuryPasswordRevealUnblur:
            return CenturyTransitionExports.snippet(for: 69) ?? ""
        case .centuryBiometricGateOpen:
            return CenturyTransitionExports.snippet(for: 70) ?? ""
        case .centuryValidationSummaryExpand:
            return CenturyTransitionExports.snippet(for: 71) ?? ""
        case .centuryWizardStepWipe:
            return CenturyTransitionExports.snippet(for: 72) ?? ""
        case .centuryOnboardingWaveReveal:
            return CenturyTransitionExports.snippet(for: 73) ?? ""
        case .centuryOnboardingCardFan:
            return CenturyTransitionExports.snippet(for: 74) ?? ""
        case .centuryPaywallPriceSwap:
            return CenturyTransitionExports.snippet(for: 75) ?? ""
        case .centuryTrialBannerUnfold:
            return CenturyTransitionExports.snippet(for: 76) ?? ""
        case .centuryFeatureTourSpotlight:
            return CenturyTransitionExports.snippet(for: 77) ?? ""
        case .centuryWelcomeHeroBloom:
            return CenturyTransitionExports.snippet(for: 78) ?? ""
        case .centurySuccessToastPop:
            return CenturyTransitionExports.snippet(for: 79) ?? ""
        case .centuryErrorBannerTiltDrop:
            return CenturyTransitionExports.snippet(for: 80) ?? ""
        case .centuryUndoBarRise:
            return CenturyTransitionExports.snippet(for: 81) ?? ""
        case .centuryOfflineBarCompress:
            return CenturyTransitionExports.snippet(for: 82) ?? ""
        case .centuryStatusPillExpand:
            return CenturyTransitionExports.snippet(for: 83) ?? ""
        case .centuryNotificationStackExpand:
            return CenturyTransitionExports.snippet(for: 84) ?? ""
        case .centuryBadgeCountPop:
            return CenturyTransitionExports.snippet(for: 85) ?? ""
        case .centuryCardFlipHalfTurn:
            return CenturyTransitionExports.snippet(for: 86) ?? ""
        case .centuryCardPeekExpand:
            return CenturyTransitionExports.snippet(for: 87) ?? ""
        case .centuryAccordionCenterOpen:
            return CenturyTransitionExports.snippet(for: 88) ?? ""
        case .centuryMapPinToCard:
            return CenturyTransitionExports.snippet(for: 89) ?? ""
        case .centuryTicketDiagonalReveal:
            return CenturyTransitionExports.snippet(for: 90) ?? ""
        case .centuryProfileHeaderCollapse:
            return CenturyTransitionExports.snippet(for: 91) ?? ""
        case .centuryHeroParallaxExit:
            return CenturyTransitionExports.snippet(for: 92) ?? ""
        case .centurySkeletonResolve:
            return CenturyTransitionExports.snippet(for: 93) ?? ""
        case .centuryLoadingToSuccessTurn:
            return CenturyTransitionExports.snippet(for: 94) ?? ""
        case .centuryEmptyStateDropIn:
            return CenturyTransitionExports.snippet(for: 95) ?? ""
        case .centuryThemeDiagonalSweep:
            return CenturyTransitionExports.snippet(for: 96) ?? ""
        case .centuryAccentHueMorph:
            return CenturyTransitionExports.snippet(for: 97) ?? ""
        case .centuryReconnectColorReturn:
            return CenturyTransitionExports.snippet(for: 98) ?? ""
        case .centuryCalmFadeSettle:
            return CenturyTransitionExports.snippet(for: 99) ?? ""
        case .centuryLaunchRevealSettle:
            return CenturyTransitionExports.snippet(for: 100) ?? ""
        case .tokenMatchMorph:
            return TokenMatchMorphExport.snippet
        case .gridStaggerFromCenter:
            return RecipeTransitionExports.snippet(for: 102) ?? ""
        case .scrambleTextReveal:
            return RecipeTransitionExports.snippet(for: 103) ?? ""
        case .motionPathFlight:
            return RecipeTransitionExports.snippet(for: 104) ?? ""
        case .originStaggerMenu:
            return RecipeTransitionExports.snippet(for: 105) ?? ""
        }
    }

    var transition: AnyTransition {
        switch motion {
        case .pushLeading:
            return .push(from: .leading)
        case .renewedSheetRise:
            return RenewedTransitions.transition(for: 2) ?? .opacity
        case .renewedTabDrift:
            return RenewedTransitions.transition(for: 3) ?? .opacity
        case .moveEdgeTrailing:
            return .move(edge: .trailing).combined(with: .opacity)
        case .moveEdgeBottom:
            return .move(edge: .bottom).combined(with: .opacity)
        case .opacityCrossfade:
            return .opacity
        case .blurMaterialize:
            return .modifier(
                active: BlurRevealModifier(blur: 18, opacity: 0),
                identity: BlurRevealModifier(blur: 0, opacity: 1)
            )
        case .scaleCenterSpring:
            return .scale(scale: 0.55, anchor: .center).combined(with: .opacity)
        case .scaleBottomSheet:
            return .scale(scale: 0.86, anchor: .bottom).combined(with: .move(edge: .bottom))
        case .asymmetricNavigation:
            return .asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .scale(scale: 0.90).combined(with: .opacity)
            )
        case .renewedOnboardingPage:
            return RenewedTransitions.transition(for: 11) ?? .opacity
        case .renewedTopBannerDrop:
            return RenewedTransitions.transition(for: 12) ?? .opacity
        case .renewedToastFloatUp:
            return RenewedTransitions.transition(for: 13) ?? .opacity
        case .renewedPopoverFromCorner:
            return RenewedTransitions.transition(for: 14) ?? .opacity
        case .renewedSideDrawer:
            return RenewedTransitions.transition(for: 15) ?? .opacity
        case .renewedContentCardLift:
            return RenewedTransitions.transition(for: 16) ?? .opacity
        case .renewedDetailZoomSettle:
            return RenewedTransitions.transition(for: 17) ?? .opacity
        case .renewedMiniplayerExpand:
            return RenewedTransitions.transition(for: 18) ?? .opacity
        case .renewedCardClipExpand:
            return RenewedTransitions.transition(for: 19) ?? .opacity
        case .irisCircleExpand:
            return .modifier(
                active: IrisCircleModifier(progress: 0.02),
                identity: IrisCircleModifier(progress: 1.0)
            )
        case .renewedListRowReveal:
            return RenewedTransitions.transition(for: 21) ?? .opacity
        case .renewedSearchResultsReveal:
            return RenewedTransitions.transition(for: 22) ?? .opacity
        case .curtainRevealTop:
            return .modifier(
                active: CurtainClipModifier(progress: 0.0),
                identity: CurtainClipModifier(progress: 1.0)
            )
        case .renewedContentColorize:
            return RenewedTransitions.transition(for: 24) ?? .opacity
        case .renewedCardStackAdvance:
            return RenewedTransitions.transition(for: 25) ?? .opacity
        case .renewedPaywallSheetTilt:
            return RenewedTransitions.transition(for: 26) ?? .opacity
        case .renewedFormStepRise:
            return RenewedTransitions.transition(for: 27) ?? .opacity
        case .parallaxDepthPush:
            return .asymmetric(
                insertion: .offset(x: 240).combined(with: .opacity),
                removal: .scale(scale: 0.86).combined(with: .offset(x: -80)).combined(with: .opacity)
            )
        case .renewedLiveBarExpand:
            return RenewedTransitions.transition(for: 29) ?? .opacity
        case .glassMorphDissolve:
            return .modifier(
                active: BlurRevealModifier(blur: 24, opacity: 0.0),
                identity: BlurRevealModifier(blur: 0, opacity: 1.0)
            ).combined(with: .scale(scale: 1.08))
        case .centuryNavPushDepth:
            return CenturyTransitions.transition(for: 31) ?? .opacity
        case .centuryStackParentRecede:
            return CenturyTransitions.transition(for: 32) ?? .opacity
        case .centuryDrillDownRadiusZoom:
            return CenturyTransitions.transition(for: 33) ?? .opacity
        case .centurySiblingBlurSlide:
            return CenturyTransitions.transition(for: 34) ?? .opacity
        case .centurySplitDetailWipe:
            return CenturyTransitions.transition(for: 35) ?? .opacity
        case .centuryInspectorPanelIn:
            return CenturyTransitions.transition(for: 36) ?? .opacity
        case .centuryCoverBloomRise:
            return CenturyTransitions.transition(for: 37) ?? .opacity
        case .centuryPopPreviewSettle:
            return CenturyTransitions.transition(for: 38) ?? .opacity
        case .centuryAlertScaleSettle:
            return CenturyTransitions.transition(for: 39) ?? .opacity
        case .centuryActionSheetStackRise:
            return CenturyTransitions.transition(for: 40) ?? .opacity
        case .centuryDetentStretchExpand:
            return CenturyTransitions.transition(for: 41) ?? .opacity
        case .centuryPopoverArrowGrow:
            return CenturyTransitions.transition(for: 42) ?? .opacity
        case .centuryContextMenuLift:
            return CenturyTransitions.transition(for: 43) ?? .opacity
        case .centuryShareSheetBlurRise:
            return CenturyTransitions.transition(for: 44) ?? .opacity
        case .centuryDialogDropSettle:
            return CenturyTransitions.transition(for: 45) ?? .opacity
        case .centuryBottomBarClipReveal:
            return CenturyTransitions.transition(for: 46) ?? .opacity
        case .centuryTabFadeScale:
            return CenturyTransitions.transition(for: 47) ?? .opacity
        case .centuryTabBlurDrift:
            return CenturyTransitions.transition(for: 48) ?? .opacity
        case .centurySegmentedWipeSwap:
            return CenturyTransitions.transition(for: 49) ?? .opacity
        case .centurySidebarSectionFade:
            return CenturyTransitions.transition(for: 50) ?? .opacity
        case .centuryWorkspaceZoomOutSettle:
            return CenturyTransitions.transition(for: 51) ?? .opacity
        case .centuryRowInsertSlideClip:
            return CenturyTransitions.transition(for: 52) ?? .opacity
        case .centuryRowDeleteCollapse:
            return CenturyTransitions.transition(for: 53) ?? .opacity
        case .centurySearchFieldExpand:
            return CenturyTransitions.transition(for: 54) ?? .opacity
        case .centuryFilterChipsDrop:
            return CenturyTransitions.transition(for: 55) ?? .opacity
        case .centuryGridItemBlurIn:
            return CenturyTransitions.transition(for: 56) ?? .opacity
        case .centuryRefreshHeaderReveal:
            return CenturyTransitions.transition(for: 57) ?? .opacity
        case .centuryNoResultsTiltIn:
            return CenturyTransitions.transition(for: 58) ?? .opacity
        case .centuryPhotoPagerCardSlide:
            return CenturyTransitions.transition(for: 59) ?? .opacity
        case .centuryPhotoZoomDismiss:
            return CenturyTransitions.transition(for: 60) ?? .opacity
        case .centuryVideoTheaterExpand:
            return CenturyTransitions.transition(for: 61) ?? .opacity
        case .centuryGalleryIrisOpen:
            return CenturyTransitions.transition(for: 62) ?? .opacity
        case .centuryStoryAdvanceWipe:
            return CenturyTransitions.transition(for: 63) ?? .opacity
        case .centuryWaveformMaskReveal:
            return CenturyTransitions.transition(for: 64) ?? .opacity
        case .centuryLivePhotoSettle:
            return CenturyTransitions.transition(for: 65) ?? .opacity
        case .centuryKeyboardAccessoryRise:
            return CenturyTransitions.transition(for: 66) ?? .opacity
        case .centuryFieldErrorSpringShake:
            return CenturyTransitions.transition(for: 67) ?? .opacity
        case .centuryCodeSuccessMorph:
            return CenturyTransitions.transition(for: 68) ?? .opacity
        case .centuryPasswordRevealUnblur:
            return CenturyTransitions.transition(for: 69) ?? .opacity
        case .centuryBiometricGateOpen:
            return CenturyTransitions.transition(for: 70) ?? .opacity
        case .centuryValidationSummaryExpand:
            return CenturyTransitions.transition(for: 71) ?? .opacity
        case .centuryWizardStepWipe:
            return CenturyTransitions.transition(for: 72) ?? .opacity
        case .centuryOnboardingWaveReveal:
            return CenturyTransitions.transition(for: 73) ?? .opacity
        case .centuryOnboardingCardFan:
            return CenturyTransitions.transition(for: 74) ?? .opacity
        case .centuryPaywallPriceSwap:
            return CenturyTransitions.transition(for: 75) ?? .opacity
        case .centuryTrialBannerUnfold:
            return CenturyTransitions.transition(for: 76) ?? .opacity
        case .centuryFeatureTourSpotlight:
            return CenturyTransitions.transition(for: 77) ?? .opacity
        case .centuryWelcomeHeroBloom:
            return CenturyTransitions.transition(for: 78) ?? .opacity
        case .centurySuccessToastPop:
            return CenturyTransitions.transition(for: 79) ?? .opacity
        case .centuryErrorBannerTiltDrop:
            return CenturyTransitions.transition(for: 80) ?? .opacity
        case .centuryUndoBarRise:
            return CenturyTransitions.transition(for: 81) ?? .opacity
        case .centuryOfflineBarCompress:
            return CenturyTransitions.transition(for: 82) ?? .opacity
        case .centuryStatusPillExpand:
            return CenturyTransitions.transition(for: 83) ?? .opacity
        case .centuryNotificationStackExpand:
            return CenturyTransitions.transition(for: 84) ?? .opacity
        case .centuryBadgeCountPop:
            return CenturyTransitions.transition(for: 85) ?? .opacity
        case .centuryCardFlipHalfTurn:
            return CenturyTransitions.transition(for: 86) ?? .opacity
        case .centuryCardPeekExpand:
            return CenturyTransitions.transition(for: 87) ?? .opacity
        case .centuryAccordionCenterOpen:
            return CenturyTransitions.transition(for: 88) ?? .opacity
        case .centuryMapPinToCard:
            return CenturyTransitions.transition(for: 89) ?? .opacity
        case .centuryTicketDiagonalReveal:
            return CenturyTransitions.transition(for: 90) ?? .opacity
        case .centuryProfileHeaderCollapse:
            return CenturyTransitions.transition(for: 91) ?? .opacity
        case .centuryHeroParallaxExit:
            return CenturyTransitions.transition(for: 92) ?? .opacity
        case .centurySkeletonResolve:
            return CenturyTransitions.transition(for: 93) ?? .opacity
        case .centuryLoadingToSuccessTurn:
            return CenturyTransitions.transition(for: 94) ?? .opacity
        case .centuryEmptyStateDropIn:
            return CenturyTransitions.transition(for: 95) ?? .opacity
        case .centuryThemeDiagonalSweep:
            return CenturyTransitions.transition(for: 96) ?? .opacity
        case .centuryAccentHueMorph:
            return CenturyTransitions.transition(for: 97) ?? .opacity
        case .centuryReconnectColorReturn:
            return CenturyTransitions.transition(for: 98) ?? .opacity
        case .centuryCalmFadeSettle:
            return CenturyTransitions.transition(for: 99) ?? .opacity
        case .centuryLaunchRevealSettle:
            return CenturyTransitions.transition(for: 100) ?? .opacity
        case .tokenMatchMorph:
            return CenturyTransitions.transition(for: 101) ?? .opacity
        case .gridStaggerFromCenter:
            return CenturyTransitions.transition(for: 102) ?? .opacity
        case .scrambleTextReveal:
            return CenturyTransitions.transition(for: 103) ?? .opacity
        case .motionPathFlight:
            return CenturyTransitions.transition(for: 104) ?? .opacity
        case .originStaggerMenu:
            return CenturyTransitions.transition(for: 105) ?? .opacity
        }
    }

    static let all: [TransitionPreset] = [
        TransitionPreset(id: 1, category: .swiftUINative, reference: ".push(from: .leading)", motion: .pushLeading),
        TransitionPreset(id: 2, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .renewedSheetRise),
        TransitionPreset(id: 3, category: .swiftUINative, reference: "SwiftUI AnyTransition.asymmetric", motion: .renewedTabDrift),
        TransitionPreset(id: 4, category: .swiftUINative, reference: ".move(edge: .trailing)", motion: .moveEdgeTrailing),
        TransitionPreset(id: 5, category: .swiftUINative, reference: ".move(edge: .bottom)", motion: .moveEdgeBottom),
        TransitionPreset(id: 6, category: .swiftUINative, reference: ".opacity", motion: .opacityCrossfade),
        TransitionPreset(id: 7, category: .swiftUINative, reference: "BlurRadius + Opacity", motion: .blurMaterialize),
        TransitionPreset(id: 8, category: .swiftUINative, reference: ".scale(0.55)", motion: .scaleCenterSpring),
        TransitionPreset(id: 9, category: .swiftUINative, reference: "Bottom Sheet Scale", motion: .scaleBottomSheet),
        TransitionPreset(id: 10, category: .swiftUINative, reference: ".asymmetric(ins/rem)", motion: .asymmetricNavigation),
        TransitionPreset(id: 11, category: .swiftUINative, reference: "SwiftUI AnyTransition.asymmetric", motion: .renewedOnboardingPage),
        TransitionPreset(id: 12, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .renewedTopBannerDrop),
        TransitionPreset(id: 13, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .renewedToastFloatUp),
        TransitionPreset(id: 14, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .renewedPopoverFromCorner),
        TransitionPreset(id: 15, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .renewedSideDrawer),
        TransitionPreset(id: 16, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .renewedContentCardLift),
        TransitionPreset(id: 17, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .renewedDetailZoomSettle),
        TransitionPreset(id: 18, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .renewedMiniplayerExpand),
        TransitionPreset(id: 19, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .renewedCardClipExpand),
        TransitionPreset(id: 20, category: .geometric, reference: "Circle.scale ClipShape", motion: .irisCircleExpand),
        TransitionPreset(id: 21, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .renewedListRowReveal),
        TransitionPreset(id: 22, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .renewedSearchResultsReveal),
        TransitionPreset(id: 23, category: .geometric, reference: "Bottom Anchor Mask", motion: .curtainRevealTop),
        TransitionPreset(id: 24, category: .swiftUINative, reference: "SwiftUI AnyTransition.modifier", motion: .renewedContentColorize),
        TransitionPreset(id: 25, category: .physicsPortal, reference: "SwiftUI AnyTransition.asymmetric", motion: .renewedCardStackAdvance),
        TransitionPreset(id: 26, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .renewedPaywallSheetTilt),
        TransitionPreset(id: 27, category: .swiftUINative, reference: "SwiftUI AnyTransition.asymmetric", motion: .renewedFormStepRise),
        TransitionPreset(id: 28, category: .physicsPortal, reference: "Parallax Depth Push", motion: .parallaxDepthPush),
        TransitionPreset(id: 29, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .renewedLiveBarExpand),
        TransitionPreset(id: 30, category: .physicsPortal, reference: "Blur 24pt + Scale 1.08", motion: .glassMorphDissolve),
        TransitionPreset(id: 31, category: .swiftUINative, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryNavPushDepth),
        TransitionPreset(id: 32, category: .physicsPortal, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryStackParentRecede),
        TransitionPreset(id: 33, category: .geometric, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryDrillDownRadiusZoom),
        TransitionPreset(id: 34, category: .swiftUINative, reference: "SwiftUI AnyTransition.asymmetric", motion: .centurySiblingBlurSlide),
        TransitionPreset(id: 35, category: .geometric, reference: "SwiftUI AnyTransition.asymmetric", motion: .centurySplitDetailWipe),
        TransitionPreset(id: 36, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryInspectorPanelIn),
        TransitionPreset(id: 37, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryCoverBloomRise),
        TransitionPreset(id: 38, category: .physicsPortal, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryPopPreviewSettle),
        TransitionPreset(id: 39, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryAlertScaleSettle),
        TransitionPreset(id: 40, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryActionSheetStackRise),
        TransitionPreset(id: 41, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryDetentStretchExpand),
        TransitionPreset(id: 42, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryPopoverArrowGrow),
        TransitionPreset(id: 43, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryContextMenuLift),
        TransitionPreset(id: 44, category: .physicsPortal, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryShareSheetBlurRise),
        TransitionPreset(id: 45, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryDialogDropSettle),
        TransitionPreset(id: 46, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryBottomBarClipReveal),
        TransitionPreset(id: 47, category: .swiftUINative, reference: "SwiftUI AnyTransition.modifier", motion: .centuryTabFadeScale),
        TransitionPreset(id: 48, category: .swiftUINative, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryTabBlurDrift),
        TransitionPreset(id: 49, category: .geometric, reference: "SwiftUI AnyTransition.asymmetric", motion: .centurySegmentedWipeSwap),
        TransitionPreset(id: 50, category: .swiftUINative, reference: "SwiftUI AnyTransition.asymmetric", motion: .centurySidebarSectionFade),
        TransitionPreset(id: 51, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryWorkspaceZoomOutSettle),
        TransitionPreset(id: 52, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryRowInsertSlideClip),
        TransitionPreset(id: 53, category: .geometric, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryRowDeleteCollapse),
        TransitionPreset(id: 54, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centurySearchFieldExpand),
        TransitionPreset(id: 55, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryFilterChipsDrop),
        TransitionPreset(id: 56, category: .swiftUINative, reference: "SwiftUI AnyTransition.modifier", motion: .centuryGridItemBlurIn),
        TransitionPreset(id: 57, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryRefreshHeaderReveal),
        TransitionPreset(id: 58, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryNoResultsTiltIn),
        TransitionPreset(id: 59, category: .geometric, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryPhotoPagerCardSlide),
        TransitionPreset(id: 60, category: .physicsPortal, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryPhotoZoomDismiss),
        TransitionPreset(id: 61, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryVideoTheaterExpand),
        TransitionPreset(id: 62, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryGalleryIrisOpen),
        TransitionPreset(id: 63, category: .geometric, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryStoryAdvanceWipe),
        TransitionPreset(id: 64, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryWaveformMaskReveal),
        TransitionPreset(id: 65, category: .swiftUINative, reference: "SwiftUI AnyTransition.modifier", motion: .centuryLivePhotoSettle),
        TransitionPreset(id: 66, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryKeyboardAccessoryRise),
        TransitionPreset(id: 67, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryFieldErrorSpringShake),
        TransitionPreset(id: 68, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryCodeSuccessMorph),
        TransitionPreset(id: 69, category: .swiftUINative, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryPasswordRevealUnblur),
        TransitionPreset(id: 70, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryBiometricGateOpen),
        TransitionPreset(id: 71, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryValidationSummaryExpand),
        TransitionPreset(id: 72, category: .geometric, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryWizardStepWipe),
        TransitionPreset(id: 73, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryOnboardingWaveReveal),
        TransitionPreset(id: 74, category: .perspective3D, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryOnboardingCardFan),
        TransitionPreset(id: 75, category: .swiftUINative, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryPaywallPriceSwap),
        TransitionPreset(id: 76, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryTrialBannerUnfold),
        TransitionPreset(id: 77, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryFeatureTourSpotlight),
        TransitionPreset(id: 78, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryWelcomeHeroBloom),
        TransitionPreset(id: 79, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centurySuccessToastPop),
        TransitionPreset(id: 80, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryErrorBannerTiltDrop),
        TransitionPreset(id: 81, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryUndoBarRise),
        TransitionPreset(id: 82, category: .swiftUINative, reference: "SwiftUI AnyTransition.modifier", motion: .centuryOfflineBarCompress),
        TransitionPreset(id: 83, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryStatusPillExpand),
        TransitionPreset(id: 84, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryNotificationStackExpand),
        TransitionPreset(id: 85, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryBadgeCountPop),
        TransitionPreset(id: 86, category: .perspective3D, reference: "SwiftUI AnyTransition.modifier", motion: .centuryCardFlipHalfTurn),
        TransitionPreset(id: 87, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryCardPeekExpand),
        TransitionPreset(id: 88, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryAccordionCenterOpen),
        TransitionPreset(id: 89, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryMapPinToCard),
        TransitionPreset(id: 90, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryTicketDiagonalReveal),
        TransitionPreset(id: 91, category: .swiftUINative, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryProfileHeaderCollapse),
        TransitionPreset(id: 92, category: .physicsPortal, reference: "SwiftUI AnyTransition.asymmetric", motion: .centuryHeroParallaxExit),
        TransitionPreset(id: 93, category: .swiftUINative, reference: "SwiftUI AnyTransition.modifier", motion: .centurySkeletonResolve),
        TransitionPreset(id: 94, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryLoadingToSuccessTurn),
        TransitionPreset(id: 95, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryEmptyStateDropIn),
        TransitionPreset(id: 96, category: .geometric, reference: "SwiftUI AnyTransition.modifier", motion: .centuryThemeDiagonalSweep),
        TransitionPreset(id: 97, category: .swiftUINative, reference: "SwiftUI AnyTransition.modifier", motion: .centuryAccentHueMorph),
        TransitionPreset(id: 98, category: .swiftUINative, reference: "SwiftUI AnyTransition.modifier", motion: .centuryReconnectColorReturn),
        TransitionPreset(id: 99, category: .swiftUINative, reference: "SwiftUI AnyTransition.modifier", motion: .centuryCalmFadeSettle),
        TransitionPreset(id: 100, category: .physicsPortal, reference: "SwiftUI AnyTransition.modifier", motion: .centuryLaunchRevealSettle),
        TransitionPreset(id: 101, category: .geometric, reference: "Token identity matching + spring", motion: .tokenMatchMorph),
        TransitionPreset(id: 102, category: .geometric, reference: "Distance-based stagger + spring", motion: .gridStaggerFromCenter),
        TransitionPreset(id: 103, category: .swiftUINative, reference: "Per-character scramble reveal", motion: .scrambleTextReveal),
        TransitionPreset(id: 104, category: .physicsPortal, reference: "Cubic Bezier motion path", motion: .motionPathFlight),
        TransitionPreset(id: 105, category: .physicsPortal, reference: "Origin-anchored stagger + spring", motion: .originStaggerMenu)
    ]
}

struct TransitionsLibraryView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.windowChromeTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var externalSearchQuery: String = ""

    @State private var selected: TransitionPreset = TransitionPreset.all[0]
    @State private var selectedCategory: TransitionPreset.Category?
    @State private var activeScreenIndex: Int = 0
    @State private var query = ""
    @State private var localReduceMotion = false
    @State private var isCodeExpanded = false
    @State private var replayGeneration = 0
    @State private var isColorOrderSwapped = false
    @State private var isSwapHovered = false

    private var effectiveQuery: String {
        externalSearchQuery.isEmpty ? query : externalSearchQuery
    }

    private var filtered: [TransitionPreset] {
        let lang = viewModel.language
        return TransitionPreset.all.filter { preset in
            let title = preset.localizedTitle(language: lang)
            let subtitle = preset.localizedSubtitle(language: lang)
            let motionName = preset.motion.localizedName(language: lang)
            let matchesCat = selectedCategory == nil || preset.category == selectedCategory
            let matchesQuery = effectiveQuery.isEmpty
                || title.localizedCaseInsensitiveContains(effectiveQuery)
                || subtitle.localizedCaseInsensitiveContains(effectiveQuery)
                || preset.reference.localizedCaseInsensitiveContains(effectiveQuery)
                || motionName.localizedCaseInsensitiveContains(effectiveQuery)
            return matchesCat && matchesQuery
        }
    }

    private var transitionCodeIdentity: String {
        "\(selected.id)-\(viewModel.language.rawValue)"
    }

    private var inspectorTitle: String {
        let baseTitle = L10n.stageString("transitions.code_title", language: viewModel.language)
        let codeNumber = String(format: "%02d", selected.id)
        let title = selected.localizedTitle(language: viewModel.language)
        return "\(baseTitle) (#\(codeNumber) • \(title))"
    }

    private var inspectorSubtitle: String {
        let categoryTitle = selected.category.localizedTitle(language: viewModel.language)
        return L10n.stageFormat("transitions.code_subtitle", language: viewModel.language, selected.reference, categoryTitle)
    }

    private var generatedTransitionCode: String {
        if selected.swiftUISnippet.contains("import SwiftUI") {
            return selected.swiftUISnippet
        }
        let indentedSnippet = selected.swiftUISnippet.replacingOccurrences(of: "\n", with: "\n                    ")
        let toggleLabel = L10n.stageString("transitions.toggle_action", language: viewModel.language)
        let durationValue = String(format: "%.1f", locale: Locale(identifier: "en_US_POSIX"), viewModel.animationDuration)
        let structName = sanitizedTypeName(from: selected.motion.rawValue)
        return """
        import SwiftUI

        struct \(structName)TransitionPreview: View {
            @State private var isPresented = true
            private let duration: Double = \(durationValue)

            var body: some View {
                VStack(spacing: 16) {
                    if isPresented {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .frame(width: 220, height: 220)
                            \(indentedSnippet)
                    }

                    Button("\(toggleLabel)") {
                        withAnimation(.easeInOut(duration: duration)) {
                            isPresented.toggle()
                        }
                    }
                }
            }
        }
        """
    }

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            HStack(spacing: DesignTokens.Spacing.lg) {
                catalogPanel
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                iphoneStagePanel
                    .frame(
                        minWidth: DesignTokens.Layout.previewPanelMinWidth,
                        idealWidth: DesignTokens.Layout.previewPanelIdealWidth,
                        maxWidth: DesignTokens.Layout.previewPanelMaxWidth
                    )
            }

            SwiftUICodeInspectorSection(
                title: inspectorTitle,
                subtitle: inspectorSubtitle,
                code: generatedTransitionCode,
                copyButtonLabel: L10n.stageString("transitions.copy_code", language: viewModel.language),
                toastMessage: L10n.stageString("transitions.toast_copied", language: viewModel.language),
                maxCodeHeight: 165,
                viewAndCopyAccessibilityIdentifier: "transitions.view-and-copy-code",
                copyAccessibilityIdentifier: "transitions.copy-code",
                hideAccessibilityIdentifier: "transitions.hide-code",
                codeAccessibilityIdentifier: "transitions.code",
                externalIsExpanded: $isCodeExpanded
            )
            .id(transitionCodeIdentity)
        }
        .sensoryFeedback(.selection, trigger: selected.id)
        .onAppear {
            if let restored = TransitionPreset.all.first(where: { $0.id == viewModel.selectedTransitionID }) {
                selected = restored
            }
            localReduceMotion = viewModel.reduceTransitionMotion
            replayTransition()
        }
        .onChange(of: selected.id) { _, newID in
            viewModel.selectedTransitionID = newID
        }
        .onChange(of: viewModel.selectedTransitionID) { _, newID in
            if selected.id != newID, let restored = TransitionPreset.all.first(where: { $0.id == newID }) {
                selected = restored
            }
        }
        .onChange(of: localReduceMotion) { _, newValue in
            viewModel.reduceTransitionMotion = newValue
        }

    }

    private var catalogPanel: some View {
        StagePanel(padding: 0) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    HStack(alignment: .top, spacing: DesignTokens.Spacing.lg) {
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                            Text(L10n.stageString("animations.tab.transitions", language: viewModel.language))
                                .font(.title2.bold())
                                .foregroundStyle(theme.textPrimary)
                            Text(L10n.stageString("transitions.catalog_subtitle", language: viewModel.language))
                                .font(.subheadline)
                                .foregroundStyle(theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: DesignTokens.Spacing.md)

                        NeumorphicToggle(
                            title: L10n.string("transitions.reduce_motion", language: viewModel.language),
                            isOn: $localReduceMotion
                        )
                        .accessibilityIdentifier("transitions.reduce-motion-toggle")
                    }

                    CatalogSearchField(
                        text: $query,
                        placeholder: L10n.stageString("transitions.search", language: viewModel.language),
                        clearLabel: L10n.string("common.clear_search", language: viewModel.language),
                        expands: true
                    )

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: DesignTokens.Spacing.sm) {
                            FilterChip(
                                title: "\(L10n.stageString("transitions.all_categories", language: viewModel.language)) • \(TransitionPreset.all.count)",
                                isSelected: selectedCategory == nil
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedCategory = nil
                                }
                            }
                            ForEach(TransitionPreset.Category.allCases) { category in
                                FilterChip(
                                    title: category.localizedTitle(language: viewModel.language),
                                    isSelected: selectedCategory == category
                                ) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedCategory = category
                                    }
                                }
                            }
                        }
                    }
                    .contentMargins(.horizontal, DesignTokens.Layout.chipScrollInset, for: .scrollContent)
                }
                .catalogPanelHeaderInset()

                ScrollView(.vertical, showsIndicators: true) {
                    LazyVGrid(columns: DesignTokens.Layout.catalogColumns, spacing: DesignTokens.Layout.gridSpacing) {
                        ForEach(filtered) { preset in
                            transitionCard(preset)
                        }
                    }
                    .catalogGridContentInset()
                }
                .accessibilityIdentifier("transitions.catalog.scroll")
                .overlay {
                    if filtered.isEmpty {
                        Text(L10n.string("catalog.empty", language: viewModel.language))
                            .font(.subheadline)
                            .foregroundStyle(theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(DesignTokens.Spacing.xl)
                    }
                }
            }
        }
    }

    private func transitionCard(_ preset: TransitionPreset) -> some View {
        let active = selected.id == preset.id
        let lang = viewModel.language
        let refPrefix = L10n.stageString("transitions.ref_prefix", language: lang)

        return CatalogCard(isSelected: active, minHeight: 128) {
            selected = preset
            replayTransition()
        } content: {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                HStack(spacing: DesignTokens.Spacing.sm) {
                    BadgeChip(title: String(format: "#%02d", preset.id), isProminent: active)
                    Spacer()
                    BadgeChip(title: preset.motion.localizedBadge(language: lang))
                }

                Text(preset.localizedTitle(language: lang))
                    .font(.headline)
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)

                Text(preset.localizedSubtitle(language: lang))
                    .font(.caption2)
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: DesignTokens.Spacing.xs)

                Text("\(refPrefix): \(preset.reference)")
                    .font(.system(size: DesignTokens.Typography.badgeSize, weight: .medium))
                    .foregroundStyle(active ? theme.accentText : theme.textSecondary)
                    .lineLimit(1)
            }
        }
        .accessibilityLabel(preset.localizedTitle(language: lang))
        .accessibilityIdentifier("transition.preset.\(preset.id)")
    }

    private var iphoneStagePanel: some View {
        let wallpaperTheme = viewModel.windowChromeTheme(isDark: viewModel.iphoneDarkWallpaper)
        let primary = wallpaperTheme.accent
        let secondary = wallpaperTheme.secondaryAccent
        let accent = viewModel.activeColors.dropFirst(2).first ?? wallpaperTheme.accent
        let primaryToken = viewModel.project.tokens.first(where: { $0.role == .primary }) ?? viewModel.project.tokens.first
        let secondaryToken = viewModel.project.tokens.first(where: { $0.role == .secondary }) ?? viewModel.project.tokens.dropFirst().first
        let primaryHex = primaryToken?.hex(forDarkMode: viewModel.iphoneDarkWallpaper) ?? wallpaperTheme.accentHex
        let secondaryHex = secondaryToken?.hex(forDarkMode: viewModel.iphoneDarkWallpaper) ?? wallpaperTheme.secondaryAccentHex
        let colorOrder = TransitionPreviewColorOrder(
            primaryHex: primaryHex,
            secondaryHex: secondaryHex,
            isSwapped: isColorOrderSwapped
        )
        let originColor = colorOrder.originIsPrimary ? primary : secondary
        let destinationColor = colorOrder.originIsPrimary ? secondary : primary
        let originRole = colorOrder.originIsPrimary ? ColorToken.TokenRole.primary : ColorToken.TokenRole.secondary
        let destinationRole = colorOrder.originIsPrimary ? ColorToken.TokenRole.secondary : ColorToken.TokenRole.primary
        let originForeground = colorOrder.originIsPrimary ? wallpaperTheme.onAccent : wallpaperTheme.onSecondaryAccent
        let destinationForeground = colorOrder.originIsPrimary ? wallpaperTheme.onSecondaryAccent : wallpaperTheme.onAccent

        return StagePanel {
            ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                HStack(spacing: DesignTokens.Spacing.sm) {
                    Text("\(L10n.stageString("transitions.iphone_preview", language: viewModel.language)) • \(selected.localizedTitle(language: viewModel.language))")
                        .font(.subheadline.bold())
                        .foregroundStyle(theme.textPrimary)
                        .lineLimit(2)

                    Spacer(minLength: DesignTokens.Spacing.sm)

                    IconButton(
                        systemImage: "curlybraces",
                        label: L10n.string("common.view_and_copy_code", language: viewModel.language)
                    ) {
                        isCodeExpanded = true
                        viewModel.copyCustomCode(
                            generatedTransitionCode,
                            label: L10n.stageString("transitions.toast_copied", language: viewModel.language)
                        )
                    }
                    .accessibilityIdentifier("transitions.view-and-copy-code-button")

                    IconButton(
                        systemImage: viewModel.iphoneDarkWallpaper ? "moon.fill" : "sun.max.fill",
                        label: L10n.stageString("transitions.toggle_iphone_theme", language: viewModel.language),
                        isSelected: viewModel.iphoneDarkWallpaper
                    ) {
                        viewModel.iphoneDarkWallpaper.toggle()
                    }
                }
                .padding(.trailing, DesignTokens.Spacing.md)

                HStack(spacing: DesignTokens.Spacing.sm) {
                    screenOriginBadgeCard(
                        tag: "\(L10n.stageString("transitions.origin", language: viewModel.language)) • \(L10n.stageString("transitions.screen_a", language: viewModel.language))",
                        hex: "\(originRole.localizedName(viewModel.language)) • \(colorOrder.originHex)",
                        color: originColor,
                        foreground: originForeground
                    )

                    Button {
                        swapPreviewColors()
                    } label: {
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.caption.bold())
                            .foregroundStyle(theme.textPrimary)
                            .frame(width: DesignTokens.HitTarget.controlHeight, height: DesignTokens.HitTarget.controlHeight)
                            .neumorphicSurface(
                                shape: Circle(),
                                fill: isSwapHovered ? theme.elevated : theme.card,
                                depth: .control,
                                borderColor: isSwapHovered ? theme.accent : theme.border
                            )
                            .rotationEffect(.degrees(isColorOrderSwapped ? 180 : 0))
                            .scaleEffect(reduceMotion ? 1 : (isSwapHovered ? 1.08 : 1))
                            .contentShape(Circle())
                    }
                    .buttonStyle(MotionPressButtonStyle())
                    .onHover { hovering in
                        isSwapHovered = hovering
                    }
                    .animation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.76), value: isColorOrderSwapped)
                    .animation(reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.78), value: isSwapHovered)
                    .help(L10n.stageString("transitions.swap_colors", language: viewModel.language))
                    .accessibilityLabel(L10n.stageString("transitions.swap_colors", language: viewModel.language))
                    .accessibilityIdentifier("transitions.swap-colors")

                    screenOriginBadgeCard(
                        tag: "\(L10n.stageString("transitions.destination", language: viewModel.language)) • \(L10n.stageString("transitions.screen_b", language: viewModel.language))",
                        hex: "\(destinationRole.localizedName(viewModel.language)) • \(colorOrder.destinationHex)",
                        color: destinationColor,
                        foreground: destinationForeground
                    )
                }

                VStack(spacing: DesignTokens.Spacing.sm) {
                    ScaledIPhonePreview(maxScale: 0.84) {
                        IPhone18MockupFrame(isDarkScreen: viewModel.iphoneDarkWallpaper, showSystemOverlay: true) {
                            ZStack {
                                if viewModel.project.useSolidBackground {
                                    ColorHexConverter.color(from: viewModel.project.customBackgroundHex)
                                } else {
                                    wallpaperTheme.background
                                }

                                Circle()
                                    .fill(originColor.opacity(viewModel.iphoneDarkWallpaper ? 0.30 : 0.18))
                                    .frame(width: 240, height: 240)
                                    .blur(radius: 42)
                                    .offset(x: -70, y: -150)

                                Circle()
                                    .fill(destinationColor.opacity(viewModel.iphoneDarkWallpaper ? 0.25 : 0.16))
                                    .frame(width: 220, height: 220)
                                    .blur(radius: 42)
                                    .offset(x: 80, y: 165)

                                ZStack {
                                    if selected.id >= 102 {
                                        RecipeTransitionDemoView(
                                            preset: selected,
                                            phase: activeScreenIndex == 0 ? .before : .after,
                                            originColor: originColor,
                                            destinationColor: destinationColor,
                                            theme: wallpaperTheme,
                                            language: viewModel.language,
                                            isOrigin: false,
                                            reduceMotion: reduceMotion || localReduceMotion
                                        )
                                    } else if selected.id == 101 {
                                        TokenMatchMorphDemoView(
                                            preset: selected,
                                            phase: activeScreenIndex == 0 ? .before : .after,
                                            originColor: originColor,
                                            destinationColor: destinationColor,
                                            theme: wallpaperTheme,
                                            language: viewModel.language,
                                            isOrigin: false,
                                            reduceMotion: reduceMotion || localReduceMotion
                                        )
                                    } else if activeScreenIndex == 0 {
                                        TransitionDemoScreenA(
                                            preset: selected,
                                            primary: originColor,
                                            secondary: destinationColor,
                                            isDark: viewModel.iphoneDarkWallpaper,
                                            language: viewModel.language
                                        )
                                        .transition((reduceMotion || localReduceMotion) ? .opacity : selected.transition)
                                        .zIndex(1)
                                    } else {
                                        TransitionDemoScreenB(
                                            preset: selected,
                                            primary: destinationColor,
                                            accent: accent,
                                            isDark: viewModel.iphoneDarkWallpaper,
                                            language: viewModel.language
                                        )
                                        .transition((reduceMotion || localReduceMotion) ? .opacity : selected.transition)
                                        .zIndex(2)
                                    }
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    replayTransition()
                                }
                            }
                        }
                    }
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel("\(L10n.stageString("transitions.destination", language: viewModel.language)) • \(L10n.stageString("transitions.replay", language: viewModel.language))")
                    .accessibilityIdentifier("transitions.phone")

                    phoneRoleChip(
                        title: activeScreenIndex == 0
                            ? "\(L10n.stageString("transitions.origin", language: viewModel.language)) • \(L10n.stageString("transitions.screen_a", language: viewModel.language))"
                            : "\(L10n.stageString("transitions.destination", language: viewModel.language)) • \(L10n.stageString("transitions.screen_b", language: viewModel.language))",
                        color: activeScreenIndex == 0 ? originColor : destinationColor,
                        isActive: true
                    )
                }
                .frame(minHeight: 620)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: activeScreenIndex)

                HStack(spacing: DesignTokens.Spacing.sm) {
                    Image(systemName: "timer")
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                    NeumorphicSlider(
                        value: $viewModel.animationDuration,
                        range: 0.1...1.0,
                        step: 0.1,
                        accessibilityLabel: L10n.stageString("animations.speed", language: viewModel.language),
                        accessibilityValueText: String(format: "%.1fs", viewModel.animationDuration)
                    )
                    Text(String(format: "%.1fs", viewModel.animationDuration))
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(theme.textSecondary)
                        .frame(width: 36, alignment: .trailing)
                }
                .padding(.horizontal, DesignTokens.Spacing.md)
                .padding(.vertical, DesignTokens.Spacing.sm)
                .neumorphicSurface(
                    shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
                    fill: theme.well,
                    depth: .inset
                )

                ChromeActionButton(
                    title: L10n.stageString("transitions.replay", language: viewModel.language),
                    systemImage: "play.fill",
                    isProminent: true,
                    expands: true
                ) {
                    replayTransition()
                }
                .accessibilityIdentifier("transition.replay")
                .accessibilityValue(activeScreenIndex == 0 ? "origin-\(replayGeneration)" : "destination-\(replayGeneration)")
            }
            }
            .accessibilityIdentifier("transitions.preview.scroll")
        }
    }

    private func screenOriginBadgeCard(tag: String, hex: String, color: Color, foreground: Color) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
            Text(tag)
                .font(.system(size: DesignTokens.Typography.badgeSize, weight: .bold, design: .monospaced))
                .lineLimit(1)
            Text(hex)
                .font(.system(size: DesignTokens.Typography.badgeSize, weight: .semibold, design: .monospaced))
                .padding(.horizontal, DesignTokens.Spacing.sm)
                .padding(.vertical, DesignTokens.Spacing.xs)
                .background(foreground.opacity(DesignTokens.BorderOpacity.strong), in: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous))
                .lineLimit(1)
        }
        .padding(DesignTokens.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(foreground)
        .neumorphicSurface(
            shape: RoundedRectangle(cornerRadius: DesignTokens.Radius.inner, style: .continuous),
            fill: color,
            depth: .control,
            borderColor: color
        )
    }

    private func phoneRoleChip(title: String, color: Color, isActive: Bool) -> some View {
        HStack(spacing: DesignTokens.Spacing.xs) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .overlay(Circle().stroke(theme.border, lineWidth: DesignTokens.Neumorphic.borderWidth))
            Text(title)
                .font(.system(size: DesignTokens.Typography.badgeSize, weight: .bold, design: .monospaced))
                .lineLimit(1)
        }
        .padding(.horizontal, DesignTokens.Spacing.sm)
        .padding(.vertical, DesignTokens.Spacing.xs)
        .foregroundStyle(isActive ? theme.textPrimary : theme.textSecondary)
        .neumorphicSurface(
            shape: Capsule(),
            fill: isActive ? theme.elevated : theme.well,
            depth: isActive ? .control : .inset,
            borderColor: isActive ? theme.accent : theme.border
        )
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isActive ? [.isSelected] : [])
    }

    private func swapPreviewColors() {
        withAnimation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.82)) {
            isColorOrderSwapped.toggle()
        }
        replayTransition()
    }

    private func replayTransition() {
        let curve = (reduceMotion || localReduceMotion)
            ? Animation.easeInOut(duration: 0.2)
            : (CenturyTransitions.animation(for: selected.id) ?? RenewedTransitions.animation(for: selected.id) ?? .easeInOut(duration: viewModel.animationDuration))
        var resetTransaction = Transaction()
        resetTransaction.disablesAnimations = true
        withTransaction(resetTransaction) {
            activeScreenIndex = 0
        }
        replayGeneration += 1
        let generation = replayGeneration
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(120))
            guard generation == replayGeneration else { return }
            withAnimation(curve) {
                activeScreenIndex = 1
            }
        }
    }


    private func sanitizedTypeName(from raw: String) -> String {
        let parts = raw.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
        let joined = parts.map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined()
        return joined.isEmpty ? "VibeUI" : joined
    }
}
