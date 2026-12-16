import SwiftUI

struct RenewedAnimationRenderer: View {
    let preset: FullScreenAnimationPreset
    let colors: [Color]
    let backgroundColor: Color

    static let renewedIDs: Set<Int> = Set([2, 3, 5, 7, 8, 10, 11, 13, 15, 16, 17, 18, 19, 21, 22, 23, 26, 28, 29, 30, 31, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 65, 66, 67, 70]).union(73...100)

    var body: some View {
        Group {
            switch preset.id {
            case 2:
                RenewedTopographicContoursView(colors: colors, background: backgroundColor)
            case 3:
                RenewedVoronoiCellsView(colors: colors, background: backgroundColor)
            case 5:
                RenewedSilkRibbonsView(colors: colors, background: backgroundColor)
            case 7:
                RenewedCanvasMeshGradientView(colors: colors, background: backgroundColor)
            case 8:
                RenewedGrainGradientFieldView(colors: colors, background: backgroundColor)
            case 10:
                RenewedDotMatrixWaveView(colors: colors, background: backgroundColor)
            case 11:
                RenewedInterferenceRingsView(colors: colors, background: backgroundColor)
            case 13:
                RenewedConstellationNetworkView(colors: colors, background: backgroundColor)
            case 15:
                RenewedGentleRainView(colors: colors, background: backgroundColor)
            case 16:
                RenewedAmbientEqualizerView(colors: colors, background: backgroundColor)
            case 17:
                RenewedLissajousTraceView(colors: colors, background: backgroundColor)
            case 18:
                RenewedPhyllotaxisBloomView(colors: colors, background: backgroundColor)
            case 19:
                RenewedHoneycombPulseView(colors: colors, background: backgroundColor)
            case 21:
                RenewedIsometricCubeFieldView(colors: colors, background: backgroundColor)
            case 22:
                RenewedDiagonalLightBandsView(colors: colors, background: backgroundColor)
            case 23:
                RenewedPerspectiveGridFloorView(colors: colors, background: backgroundColor)
            case 26:
                RenewedDoubleHelixNodesView(colors: colors, background: backgroundColor)
            case 28:
                RenewedTorusKnotCurveView(colors: colors, background: backgroundColor)
            case 29:
                RenewedSoftBokehDriftView(colors: colors, background: backgroundColor)
            case 30:
                RenewedColumnSkylineView(colors: colors, background: backgroundColor)
            case 31:
                RenewedRadialWaveformView(colors: colors, background: backgroundColor)
            case 33:
                RenewedDawnHorizonGlowView(colors: colors, background: backgroundColor)
            case 34:
                RenewedMountainRidgesView(colors: colors, background: backgroundColor)
            case 35:
                RenewedArmillaryRingsView(colors: colors, background: backgroundColor)
            case 36:
                RenewedOceanCausticsView(colors: colors, background: backgroundColor)
            case 37:
                RenewedPrismBeamsView(colors: colors, background: backgroundColor)
            case 38:
                RenewedStarfieldParallaxView(colors: colors, background: backgroundColor)
            case 39:
                RenewedClockTickRingView(colors: colors, background: backgroundColor)
            case 40:
                RenewedOilWaterRingsView(colors: colors, background: backgroundColor)
            case 41:
                RenewedRiverDeltaView(colors: colors, background: backgroundColor)
            case 42:
                RenewedMoireGratingsView(colors: colors, background: backgroundColor)
            case 43:
                RenewedKaleidoscopeMandalaView(colors: colors, background: backgroundColor)
            case 44:
                RenewedIsometricTileRippleView(colors: colors, background: backgroundColor)
            case 45:
                RenewedLowPolyFacetsView(colors: colors, background: backgroundColor)
            case 46:
                RenewedDipoleFieldLinesView(colors: colors, background: backgroundColor)
            case 47:
                RenewedUnderwaterLightRaysView(colors: colors, background: backgroundColor)
            case 48:
                RenewedStainedGlassPanelsView(colors: colors, background: backgroundColor)
            case 49:
                RenewedDataStreamColumnsView(colors: colors, background: backgroundColor)
            case 50:
                RenewedEclipseCoronaView(colors: colors, background: backgroundColor)
            case 51:
                RenewedWovenThreadsView(colors: colors, background: backgroundColor)
            case 52:
                RenewedStandingWaveStringsView(colors: colors, background: backgroundColor)
            case 53:
                RenewedNodeGraphPulseView(colors: colors, background: backgroundColor)
            case 54:
                RenewedFoldingPanelsView(colors: colors, background: backgroundColor)
            case 55:
                RenewedSymbolFieldDriftView(colors: colors, background: backgroundColor)
            case 56:
                RenewedLiquidPillMorphView(colors: colors, background: backgroundColor)
            case 57:
                RenewedShapeMorphSequenceView(colors: colors, background: backgroundColor)
            case 58:
                RenewedLayeredGlassPanesView(colors: colors, background: backgroundColor)
            case 59:
                RenewedAccordionFoldStripView(colors: colors, background: backgroundColor)
            case 60:
                RenewedZoomTunnelFramesView(colors: colors, background: backgroundColor)
            case 61:
                RenewedTravelingWaveBaselineView(colors: colors, background: backgroundColor)
            case 62:
                RenewedNorthernLightsRaysView(colors: colors, background: backgroundColor)
            case 65:
                RenewedWaterSurfaceLightView(colors: colors, background: backgroundColor)
            case 66:
                RenewedSpringGridWarpView(colors: colors, background: backgroundColor)
            case 67:
                RenewedThinFilmIridescenceView(colors: colors, background: backgroundColor)
            case 70:
                RenewedSparkBurstCelebrationView(colors: colors, background: backgroundColor)
            case 73:
                CenturyTruchetArcTilesView(colors: colors, background: backgroundColor)
            case 74:
                CenturyFibonacciSpiralView(colors: colors, background: backgroundColor)
            case 75:
                CenturyCircuitTracePulsesView(colors: colors, background: backgroundColor)
            case 76:
                CenturySankeyFlowBandsView(colors: colors, background: backgroundColor)
            case 77:
                CenturyChladniPlateView(colors: colors, background: backgroundColor)
            case 78:
                CenturyHypotrochoidGearView(colors: colors, background: backgroundColor)
            case 79:
                CenturySunburstArcChartView(colors: colors, background: backgroundColor)
            case 80:
                CenturyCityBlockGridView(colors: colors, background: backgroundColor)
            case 81:
                CenturyTransitRouteLinesView(colors: colors, background: backgroundColor)
            case 82:
                CenturyLighthouseBeamView(colors: colors, background: backgroundColor)
            case 83:
                CenturyMoonPhaseCycleView(colors: colors, background: backgroundColor)
            case 84:
                CenturyOrreryPlanetOrbitsView(colors: colors, background: backgroundColor)
            case 85:
                CenturySpectrogramWaterfallView(colors: colors, background: backgroundColor)
            case 86:
                CenturyActivityHeatmapGridView(colors: colors, background: backgroundColor)
            case 87:
                CenturyCandlestickMarketView(colors: colors, background: backgroundColor)
            case 88:
                CenturyGaussianClusterFieldView(colors: colors, background: backgroundColor)
            case 89:
                CenturyBellCurveDistributionView(colors: colors, background: backgroundColor)
            case 90:
                CenturyNeuralLayerActivationsView(colors: colors, background: backgroundColor)
            case 91:
                CenturySnowflakeCrystalView(colors: colors, background: backgroundColor)
            case 92:
                CenturyLightningDischargeView(colors: colors, background: backgroundColor)
            case 93:
                CenturyCurlingOceanWaveView(colors: colors, background: backgroundColor)
            case 94:
                CenturyDesertDuneRidgesView(colors: colors, background: backgroundColor)
            case 95:
                CenturyBambooGroveSwayView(colors: colors, background: backgroundColor)
            case 96:
                CenturyCherryBlossomPetalsView(colors: colors, background: backgroundColor)
            case 97:
                CenturyPaperPlaneFlightView(colors: colors, background: backgroundColor)
            case 98:
                CenturyHotAirBalloonsView(colors: colors, background: backgroundColor)
            case 99:
                CenturySatelliteOrbitPassView(colors: colors, background: backgroundColor)
            case 100:
                CenturyMilestoneTimelineView(colors: colors, background: backgroundColor)
            default:
                ZStack {
                    backgroundColor
                    Text(preset.title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct RenewedMicroRenderer: View {
    let preset: MicroInteractionPreset
    let colors: [Color]
    let backgroundColor: Color

    var body: some View {
        Group {
            switch preset.id {
            case 2:
                RenewedSearchFieldExpandView(colors: colors, background: backgroundColor)
            case 4:
                RenewedAsyncSubmitButtonView(colors: colors, background: backgroundColor)
            case 8:
                RenewedUndoDeleteToastView(colors: colors, background: backgroundColor)
            case 9:
                RenewedDragReorderListView(colors: colors, background: backgroundColor)
            case 10:
                RenewedSwipeRowActionsView(colors: colors, background: backgroundColor)
            case 11:
                RenewedStarRatingScrubView(colors: colors, background: backgroundColor)
            case 12:
                RenewedPriceRangeSliderView(colors: colors, background: backgroundColor)
            case 14:
                RenewedCheckoutStepProgressView(colors: colors, background: backgroundColor)
            case 16:
                RenewedOTPCodeEntryView(colors: colors, background: backgroundColor)
            case 17:
                RenewedPasswordStrengthMeterView(colors: colors, background: backgroundColor)
            case 18:
                RenewedDragToggleSwitchView(colors: colors, background: backgroundColor)
            case 19:
                RenewedFilterChipSelectionView(colors: colors, background: backgroundColor)
            case 20:
                RenewedCouponApplyFeedbackView(colors: colors, background: backgroundColor)
            case 21:
                RenewedOnboardingPageSwipeView(colors: colors, background: backgroundColor)
            case 24:
                RenewedLongPressContextMenuView(colors: colors, background: backgroundColor)
            case 28:
                RenewedHabitWeekCheckinView(colors: colors, background: backgroundColor)
            case 29:
                RenewedCommandPaletteSearchView(colors: colors, background: backgroundColor)
            case 30:
                RenewedSidebarCollapseToggleView(colors: colors, background: backgroundColor)
            case 32:
                RenewedToolbarOverflowActionsView(colors: colors, background: backgroundColor)
            case 34:
                RenewedLoadMorePaginationView(colors: colors, background: backgroundColor)
            case 40:
                RenewedStorageQuotaSegmentsView(colors: colors, background: backgroundColor)
            case 42:
                RenewedLongPressReactionPickerView(colors: colors, background: backgroundColor)
            case 44:
                RenewedPhotoGalleryPagerView(colors: colors, background: backgroundColor)
            case 46:
                RenewedAppearancePickerCardsView(colors: colors, background: backgroundColor)
            case 47:
                RenewedGoalProgressRingView(colors: colors, background: backgroundColor)
            case 48:
                RenewedPressableDepthButtonView(colors: colors, background: backgroundColor)
            case 49:
                RenewedSegmentedDragControlView(colors: colors, background: backgroundColor)
            case 50:
                RenewedExpandableReadMoreView(colors: colors, background: backgroundColor)
            case 51:
                RenewedBookmarkSaveToastView(colors: colors, background: backgroundColor)
            case 52:
                RenewedCopyCodeFeedbackView(colors: colors, background: backgroundColor)
            case 53:
                RenewedWeekDayStripPickerView(colors: colors, background: backgroundColor)
            case 54:
                RenewedPaywallBlurRevealView(colors: colors, background: backgroundColor)
            case 57:
                RenewedFocusTimerRingView(colors: colors, background: backgroundColor)
            case 59:
                RenewedAchievementBannerDropView(colors: colors, background: backgroundColor)
            case 60:
                RenewedRubberBandDragCardView(colors: colors, background: backgroundColor)
            case 65:
                RenewedChatTypingIndicatorView(colors: colors, background: backgroundColor)
            case 68:
                RenewedDoubleTapLikePhotoView(colors: colors, background: backgroundColor)
            case 70:
                RenewedPermissionPrimerCardView(colors: colors, background: backgroundColor)
            default:
                ZStack {
                    backgroundColor
                    Text(preset.title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
