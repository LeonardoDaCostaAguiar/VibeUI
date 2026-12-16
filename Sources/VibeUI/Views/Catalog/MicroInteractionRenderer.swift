import SwiftUI

struct MicroInteractionRenderer: View {
    let preset: MicroInteractionPreset
    let colors: [Color]
    let isDarkScreen: Bool
    @Binding var isTriggered: Bool
    var replayID: Int = 0
    @EnvironmentObject private var viewModel: StudioViewModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var primary: Color { colors.first ?? .blue }
    private var secondary: Color { colors.dropFirst().first ?? .cyan }
    private var accent: Color { colors.dropFirst(2).first ?? .orange }

    var body: some View {
        Group {
            switch preset.kind {
            case .metalLiquidGlassPill:
                metalLiquidGlassPillView
            case .metalHolographicPassCard:
                metalHoloPassView
            case .coreAnimSpecularBorderButton:
                coreAnimSpecularCtaView
            case .coreAnimPulseRadarBeacon:
                coreAnimBeaconView
            case .activityRouteElevationFlyover:
                routeElevationFlyoverView
            case .mapPricePillMorph:
                mapPricePinView
            case .coreAnim3DFlipTicketPass:
                coreAnimBoardingPassView
            case .openSourceHeroZoomTransition:
                heroZoomTransitionView
            case .glassBottomSheetDrawer:
                glassDetentSheetView
            case .dynamicIslandLiveActivity:
                dynamicIslandView
            case .driverEtaMorph:
                driverEtaView
            case .nowPlayingWave:
                nowPlayingPlayerView
            case .biometricPaymentMorph:
                biometricPayView
            case .slideToUnlockConfirm:
                slideToConfirmView
            case .skeletonShimmerLoader:
                skeletonShimmerView
            case .tactileNeumorphicDial:
                rotaryDialView
            case .floatingActionRadialMenu:
                radialFabView
            case .holdToConfirmProgressRing:
                holdProgressRingView
            case .notificationStackExpand:
                notificationStackView
            case .voiceWaveformRecorder:
                voiceWaveformView
            case .passcodeDotShakeSuccess:
                passcodeView
            case .smartDownloadMorphButton:
                downloadMorphView
            case .volumeHudVerticalSlider:
                volumeSliderView
            case .renewedSearchFieldExpand,
                 .renewedAsyncSubmitButton,
                 .renewedUndoDeleteToast,
                 .renewedDragReorderList,
                 .renewedSwipeRowActions,
                 .renewedStarRatingScrub,
                 .renewedPriceRangeSlider,
                 .renewedCheckoutStepProgress,
                 .renewedOTPCodeEntry,
                 .renewedPasswordStrengthMeter,
                 .renewedDragToggleSwitch,
                 .renewedFilterChipSelection,
                 .renewedCouponApplyFeedback,
                 .renewedOnboardingPageSwipe,
                 .renewedLongPressContextMenu,
                 .renewedHabitWeekCheckin,
                 .renewedCommandPaletteSearch,
                 .renewedSidebarCollapseToggle,
                 .renewedToolbarOverflowActions,
                 .renewedLoadMorePagination,
                 .renewedStorageQuotaSegments,
                 .renewedLongPressReactionPicker,
                 .renewedPhotoGalleryPager,
                 .renewedAppearancePickerCards,
                 .renewedGoalProgressRing,
                 .renewedPressableDepthButton,
                 .renewedSegmentedDragControl,
                 .renewedExpandableReadMore,
                 .renewedBookmarkSaveToast,
                 .renewedCopyCodeFeedback,
                 .renewedWeekDayStripPicker,
                 .renewedPaywallBlurReveal,
                 .renewedFocusTimerRing,
                 .renewedAchievementBannerDrop,
                 .renewedRubberBandDragCard,
                 .renewedChatTypingIndicator,
                 .renewedDoubleTapLikePhoto,
                 .renewedPermissionPrimerCard:
                RenewedMicroRenderer(
                    preset: preset,
                    colors: colors,
                    backgroundColor: viewModel.canvasBackgroundColor
                )
            case .physicsMagneticLean, .physicsStretchingBottomBar, .physicsGlidingTooltip,
                 .physicsSquashingSlider, .physicsPullCordTheme, .physicsMentionRise,
                 .physicsCharacterRing, .physicsRollingPrice,
                 .physicsStretchingRefreshList, .physicsCropFrameCorners,
                 .physicsGlidingValue:
                PhysicsMicroRenderer(
                    preset: preset,
                    colors: colors,
                    backgroundColor: viewModel.canvasBackgroundColor
                )
            case .recipeSegmentIconScrub, .recipeCometTrail,
                 .recipeThinkingPill, .recipeChapterSeekBar:
                RecipeMicroRenderer(
                    preset: preset,
                    colors: colors,
                    backgroundColor: viewModel.canvasBackgroundColor
                )
            case .phaseSuccessSequence, .phaseErrorShake,
                 .keyframeCardDeal,
                 .canvasConfettiBurst, .shaderNoiseDissolve,
                 .symbolBellBounce, .symbolWifiVariableColor,
                 .symbolPlayPauseReplace,
                 .symbolVariableValueGauge:
                IntegratedMicroRenderer(
                    preset: preset,
                    colors: colors,
                    backgroundColor: viewModel.canvasBackgroundColor
                )
            }
        }
        .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.78), value: isTriggered)
        .id(replayID)
    }

    private var metalLiquidGlassPillView: some View {
        ZStack {
            MetalShaderCanvasView(mode: .liquidGlassRefraction, colors: colors, speed: isTriggered ? 1.6 : 0.8, isPlaying: !reduceMotion)
                .frame(width: isTriggered ? 276 : 230, height: isTriggered ? 92 : 64)
                .clipShape(RoundedRectangle(cornerRadius: isTriggered ? 28 : 99, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: isTriggered ? 28 : 99, style: .continuous)
                        .stroke(
                            LinearGradient(colors: [.white.opacity(0.75), .white.opacity(0.15), .white.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 1.5
                        )
                )
                .shadow(color: primary.opacity(0.35), radius: 18, y: 8)

            HStack(spacing: 12) {
                Image(systemName: isTriggered ? "sparkles" : "drop.fill")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 2) {
                    Text(isTriggered ? L10n.stageString("micro.metal.liquid_gpu", language: viewModel.language) : L10n.stageString("micro.metal.liquid_pill", language: viewModel.language))
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                    if isTriggered {
                        Text(L10n.stageString("micro.metal.fbm_border", language: viewModel.language))
                            .font(.system(size: 9.5))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 18)
            .frame(width: isTriggered ? 276 : 230)
        }
    }

    private var metalHoloPassView: some View {
        ZStack {
            MetalShaderCanvasView(mode: .holographicFoil, colors: colors, speed: isTriggered ? 1.8 : 0.7, isPlaying: !reduceMotion)
                .frame(width: 272, height: 168)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(LinearGradient(colors: [.white.opacity(0.8), .white.opacity(0.15), .white.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
                )

            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Label("VIBEUI PASS", systemImage: "cpu.fill")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                    Spacer()
                    Text("METAL 60FPS")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(.black.opacity(0.35), in: Capsule())
                }
                Text(isTriggered ? L10n.stageString("micro.pass.unlocked", language: viewModel.language) : L10n.stageString("micro.pass.tap_tilt", language: viewModel.language))
                    .font(.subheadline.bold())
                HStack {
                    Text("TIER • FOUNDER")
                        .font(.system(size: 10, design: .monospaced))
                    Spacer()
                    Image(systemName: "wave.3.right")
                }
            }
            .foregroundStyle(.white)
            .padding(20)
            .frame(width: 272, height: 168)
        }
        .rotation3DEffect(.degrees(isTriggered ? 11 : -5), axis: (x: 0.35, y: 1.0, z: 0))
    }

    private var coreAnimSpecularCtaView: some View {
        ZStack {
            CoreAnimationLayerStageView(preset: .gradientSweepMesh, colors: [primary, secondary, accent, primary], speed: isTriggered ? 2.0 : 1.0, isPlaying: !reduceMotion)
                .frame(width: 256, height: 58)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.65), lineWidth: 1.5))
                .shadow(color: primary.opacity(0.45), radius: 14, y: 6)

            HStack(spacing: 10) {
                Image(systemName: isTriggered ? "checkmark.seal.fill" : "wand.and.stars")
                    .font(.headline)
                Text(isTriggered ? L10n.stageString("micro.cta.gpu_rendered", language: viewModel.language) : L10n.stageString("micro.cta.continue_glass", language: viewModel.language))
                    .font(.subheadline.bold())
            }
            .foregroundStyle(.white)
        }
        .scaleEffect(isTriggered ? 1.04 : 0.98)
    }

    private var coreAnimBeaconView: some View {
        ZStack {
            CoreAnimationLayerStageView(preset: .replicatorPulseHalo, colors: [primary, secondary], speed: isTriggered ? 1.8 : 0.9, isPlaying: !reduceMotion)
                .frame(width: 240, height: 240)
                .clipShape(Circle())

            Circle()
                .fill(primary)
                .frame(width: 54, height: 54)
                .overlay(Image(systemName: "location.north.fill").foregroundStyle(.white).font(.title3.bold()))
                .shadow(color: primary.opacity(0.6), radius: 12)
        }
    }

    private var glassDetentSheetView: some View {
        VStack(spacing: 12) {
            Capsule()
                .fill(.primary.opacity(0.28))
                .frame(width: 38, height: 5)
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.stageString("micro.sheet.title", language: viewModel.language))
                        .font(.subheadline.bold())
                    Text(isTriggered ? L10n.stageString("micro.sheet.expanded", language: viewModel.language) : L10n.stageString("micro.sheet.tap_expand", language: viewModel.language))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: isTriggered ? "chevron.down.circle.fill" : "chevron.up.circle.fill")
                    .font(.title3)
                    .foregroundStyle(primary)
            }
            if isTriggered {
                Divider()
                HStack(spacing: 10) {
                    ForEach(["micro.sheet.brightness", "micro.sheet.refraction", "micro.sheet.shadow"], id: \.self) { tag in
                        Text(L10n.stageString(tag, language: viewModel.language))
                            .font(.caption2.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .frame(maxWidth: .infinity)
                            .background(primary.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
        .padding(16)
        .frame(width: 274)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(LinearGradient(colors: [.white.opacity(0.6), .white.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.2)
        )
    }

    private var dynamicIslandView: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "timer")
                    .font(.title3.bold())
                    .foregroundStyle(accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(isTriggered ? L10n.stageString("micro.island.focus_active", language: viewModel.language) : L10n.stageString("micro.island.paused", language: viewModel.language))
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                    if isTriggered {
                        Text(L10n.stageString("micro.island.remaining", language: viewModel.language))
                            .font(.system(size: 10))
                            .foregroundStyle(.white.opacity(0.75))
                    }
                }
                Spacer()
                Text(isTriggered ? "LIVE" : "15m")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(accent.opacity(0.3), in: Capsule())
                    .foregroundStyle(accent)
            }
            if isTriggered {
                HStack(spacing: 8) {
                    Capsule().fill(accent).frame(height: 5)
                    Capsule().fill(.white.opacity(0.2)).frame(width: 48, height: 5)
                }
            }
        }
        .padding(14)
        .frame(width: isTriggered ? 276 : 210)
        .background(Color.black, in: RoundedRectangle(cornerRadius: isTriggered ? 26 : 99, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: isTriggered ? 26 : 99, style: .continuous).stroke(.white.opacity(0.2), lineWidth: 1))
    }

    private var driverEtaView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isTriggered ? L10n.stageString("micro.ride.arriving", language: viewModel.language) : L10n.stageString("micro.ride.on_way", language: viewModel.language))
                        .font(.subheadline.bold())
                    Text("Model 3 • ABC-1D23")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("4.9 ★")
                    .font(.caption.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(primary.opacity(0.18), in: Capsule())
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(.primary.opacity(0.12)).frame(height: 6)
                    Capsule().fill(primary).frame(width: geo.size.width * (isTriggered ? 0.88 : 0.42), height: 6)
                }
            }
            .frame(height: 6)
            if isTriggered {
                HStack {
                    Label(L10n.stageString("micro.ride.message", language: viewModel.language), systemImage: "message.fill")
                    Spacer()
                    Label(L10n.stageString("micro.ride.share", language: viewModel.language), systemImage: "location.fill")
                }
                .font(.caption2.weight(.semibold))
                .foregroundStyle(primary)
            }
        }
        .padding(16)
        .frame(width: 274)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.25), lineWidth: 1))
    }

    private var nowPlayingPlayerView: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LinearGradient(colors: [primary, accent], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 52, height: 52)
                    .overlay(Image(systemName: "music.note").font(.title3.bold()).foregroundStyle(.white))
                    .rotationEffect(.degrees(isTriggered ? 6 : 0))

                VStack(alignment: .leading, spacing: 3) {
                    Text("Midnight Groove")
                        .font(.subheadline.bold())
                    Text("Studio Sessions")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: isTriggered ? "pause.circle.fill" : "play.circle.fill")
                    .font(.title)
                    .foregroundStyle(primary)
            }
            HStack(spacing: 4) {
                ForEach(0..<16, id: \.self) { bar in
                    Capsule()
                        .fill(bar < (isTriggered ? 11 : 5) ? primary : Color.primary.opacity(0.18))
                        .frame(width: 11, height: isTriggered ? CGFloat(10 + (bar % 4) * 7) : 8)
                }
            }
        }
        .padding(16)
        .frame(width: 274)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var biometricPayView: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(isTriggered ? Color.green : primary, lineWidth: 4)
                    .frame(width: 82, height: 82)
                Image(systemName: isTriggered ? "checkmark" : "faceid")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(isTriggered ? Color.green : primary)
            }
            Text(isTriggered ? L10n.stageString("micro.pay.approved", language: viewModel.language) : L10n.stageString("micro.pay.hold_to_pay", language: viewModel.language))
                .font(.subheadline.bold())
            Text("R$ 149,90")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(22)
        .frame(width: 250)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    private var slideToConfirmView: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(.ultraThinMaterial)
                .frame(width: 268, height: 56)
            Capsule()
                .fill(primary.opacity(0.35))
                .frame(width: isTriggered ? 268 : 56, height: 56)
            Text(isTriggered ? L10n.stageString("micro.slide.confirmed", language: viewModel.language) : L10n.stageString("micro.slide.prompt", language: viewModel.language))
                .font(.caption.bold())
                .frame(maxWidth: .infinity)
            Circle()
                .fill(primary)
                .frame(width: 46, height: 46)
                .overlay(Image(systemName: isTriggered ? "checkmark" : "chevron.right").foregroundStyle(.white).bold())
                .padding(.leading, isTriggered ? 216 : 5)
        }
        .frame(width: 268)
    }

    private var skeletonShimmerView: some View {
        VStack(alignment: .leading, spacing: 10) {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(colors: [.primary.opacity(0.08), primary.opacity(isTriggered ? 0.35 : 0.14), .primary.opacity(0.08)], startPoint: isTriggered ? .trailing : .leading, endPoint: isTriggered ? .leading : .trailing))
                .frame(height: 84)
            RoundedRectangle(cornerRadius: 6)
                .fill(.primary.opacity(0.14))
                .frame(width: 180, height: 14)
            RoundedRectangle(cornerRadius: 6)
                .fill(.primary.opacity(0.10))
                .frame(width: 130, height: 12)
        }
        .padding(16)
        .frame(width: 266)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var rotaryDialView: some View {
        ZStack {
            Circle()
                .stroke(.primary.opacity(0.15), lineWidth: 12)
                .frame(width: 150, height: 150)
            Circle()
                .trim(from: 0, to: isTriggered ? 0.78 : 0.32)
                .stroke(primary, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 150, height: 150)
            VStack(spacing: 2) {
                Text(isTriggered ? "78 dB" : "32 dB")
                    .font(.title3.bold())
                Text("GAIN")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var radialFabView: some View {
        ZStack {
            if isTriggered {
                ForEach(0..<3, id: \.self) { idx in
                    let angle = -Double.pi * (0.25 + Double(idx) * 0.25)
                    Circle()
                        .fill(secondary)
                        .frame(width: 42, height: 42)
                        .overlay(Image(systemName: ["camera.fill", "mic.fill", "doc.fill"][idx]).foregroundStyle(.white).font(.caption))
                        .offset(x: cos(angle) * 74, y: sin(angle) * 74)
                }
            }
            Circle()
                .fill(primary)
                .frame(width: 58, height: 58)
                .overlay(Image(systemName: "plus").font(.title2.bold()).foregroundStyle(.white).rotationEffect(.degrees(isTriggered ? 45 : 0)))
        }
    }

    private var holdProgressRingView: some View {
        ZStack {
            Circle()
                .stroke(.primary.opacity(0.14), lineWidth: 10)
                .frame(width: 118, height: 118)
            Circle()
                .trim(from: 0, to: isTriggered ? 1.0 : 0.25)
                .stroke(accent, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 118, height: 118)
            Text(isTriggered ? "100%" : L10n.stageString("micro.hold", language: viewModel.language))
                .font(.headline.bold())
        }
    }

    private var notificationStackView: some View {
        VStack(spacing: isTriggered ? 8 : -26) {
            ForEach(0..<3, id: \.self) { idx in
                HStack {
                    Circle().fill(primary).frame(width: 24, height: 24)
                    Text(L10n.stageFormat("micro.notification_item", language: viewModel.language, idx + 1))
                        .font(.caption.weight(.semibold))
                    Spacer()
                }
                .padding(12)
                .frame(width: 256)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .scaleEffect(isTriggered ? 1.0 : 1.0 - CGFloat(idx) * 0.05)
            }
        }
    }

    private var voiceWaveformView: some View {
        HStack(spacing: 4) {
            Image(systemName: "mic.fill")
                .foregroundStyle(.red)
            ForEach(0..<14, id: \.self) { idx in
                Capsule()
                    .fill(primary)
                    .frame(width: 4, height: isTriggered ? CGFloat(12 + ((idx * 7) % 26)) : 8)
            }
            Text(isTriggered ? "0:14" : "0:00")
                .font(.system(.caption2, design: .monospaced))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private var passcodeView: some View {
        VStack(spacing: 14) {
            Text(isTriggered ? L10n.stageString("micro.pin.unlocked", language: viewModel.language) : L10n.stageString("micro.pin.enter", language: viewModel.language))
                .font(.caption.bold())
            HStack(spacing: 12) {
                ForEach(0..<4, id: \.self) { idx in
                    Circle()
                        .fill(isTriggered || idx < 2 ? primary : Color.primary.opacity(0.2))
                        .frame(width: 14, height: 14)
                }
            }
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var downloadMorphView: some View {
        HStack(spacing: 8) {
            Image(systemName: isTriggered ? "checkmark.circle.fill" : "arrow.down.circle.fill")
            Text(isTriggered ? L10n.stageString("micro.get.installed", language: viewModel.language) : L10n.stageString("micro.get.action", language: viewModel.language))
                .font(.caption.bold())
        }
        .padding(.horizontal, isTriggered ? 18 : 26)
        .padding(.vertical, 11)
        .background(isTriggered ? Color.green : primary, in: Capsule())
        .foregroundStyle(.white)
    }

    private var volumeSliderView: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .frame(width: isTriggered ? 68 : 54, height: 170)
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.white)
                .frame(width: isTriggered ? 60 : 46, height: isTriggered ? 136 : 74)
                .padding(.bottom, 4)
            Image(systemName: "speaker.wave.3.fill")
                .foregroundStyle(.black)
                .padding(.bottom, 14)
        }
    }

    private var routeElevationFlyoverView: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(L10n.stageString("micro.route.header", language: viewModel.language), systemImage: "figure.run")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(.orange)
                Spacer()
                Text(isTriggered ? "PR ★ 4:12/km" : "10.42 km")
                    .font(.caption2.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.orange.opacity(0.22), in: Capsule())
                    .foregroundStyle(.orange)
            }

            GeometryReader { geo in
                ZStack {
                    Path { p in
                        p.move(to: CGPoint(x: 10, y: geo.size.height * 0.75))
                        p.addCurve(
                            to: CGPoint(x: geo.size.width - 10, y: geo.size.height * 0.25),
                            control1: CGPoint(x: geo.size.width * 0.35, y: geo.size.height * 0.1),
                            control2: CGPoint(x: geo.size.width * 0.65, y: geo.size.height * 0.9)
                        )
                    }
                    .trim(from: 0, to: isTriggered ? 1.0 : 0.58)
                    .stroke(LinearGradient(colors: [.orange, accent], startPoint: .leading, endPoint: .trailing), style: StrokeStyle(lineWidth: 4, lineCap: .round))

                    Circle()
                        .fill(Color.orange)
                        .frame(width: 10, height: 10)
                        .position(
                            x: isTriggered ? geo.size.width - 10 : geo.size.width * 0.56,
                            y: isTriggered ? geo.size.height * 0.25 : geo.size.height * 0.54
                        )
                }
            }
            .frame(height: 62)

            HStack {
                VStack(alignment: .leading) {
                    Text(L10n.stageString("micro.route.time", language: viewModel.language))
                        .font(.system(size: 8.5, design: .monospaced))
                        .foregroundStyle(.secondary)
                    Text(isTriggered ? "43m 51s" : "25m 10s")
                        .font(.caption.bold())
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text(L10n.stageString("micro.route.elevation", language: viewModel.language))
                        .font(.system(size: 8.5, design: .monospaced))
                        .foregroundStyle(.secondary)
                    Text(isTriggered ? "+312 m" : "+184 m")
                        .font(.caption.bold())
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("BPM")
                        .font(.system(size: 8.5, design: .monospaced))
                        .foregroundStyle(.secondary)
                    Text(isTriggered ? "168 bpm" : "152 bpm")
                        .font(.caption.bold())
                }
            }
        }
        .padding(16)
        .frame(width: 274)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.orange.opacity(0.35), lineWidth: 1))
    }

    private var mapPricePinView: some View {
        VStack(spacing: 10) {
            if isTriggered {
                VStack(alignment: .leading, spacing: 8) {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(colors: [primary, secondary], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(height: 86)
                        .overlay(
                            HStack {
                                Label(L10n.stageString("micro.stay.guest_favorite", language: viewModel.language), systemImage: "star.fill")
                                    .font(.system(size: 9.5, weight: .bold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.ultraThinMaterial, in: Capsule())
                                Spacer()
                            }
                            .padding(8),
                            alignment: .topLeading
                        )
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.stageString("micro.stay.listing", language: viewModel.language))
                                .font(.caption.bold())
                            Text("\(L10n.stageString("micro.stay.night", language: viewModel.language)) • ★ 4.98")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.pink)
                    }
                }
                .padding(12)
                .frame(width: 266)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            }

            Text(L10n.stageString("micro.stay.pin", language: viewModel.language))
                .font(.caption.bold())
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isTriggered ? Color.primary : Color.primary.opacity(0.08), in: Capsule())
                .foregroundStyle(isTriggered ? .white : Color.primary)
                .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
        }
    }

    private var coreAnimBoardingPassView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("GRU → HND")
                    .font(.headline.bold())
                Spacer()
                Image(systemName: "airplane")
                    .foregroundStyle(primary)
            }
            Divider()
            HStack {
                VStack(alignment: .leading) {
                    Text(L10n.stageString("micro.pass.gate", language: viewModel.language)).font(.system(size: 8.5, design: .monospaced)).foregroundStyle(.secondary)
                    Text("E14").font(.caption.bold())
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text(L10n.stageString("micro.pass.seat", language: viewModel.language)).font(.system(size: 8.5, design: .monospaced)).foregroundStyle(.secondary)
                    Text("02A").font(.caption.bold())
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text(L10n.stageString("micro.pass.status", language: viewModel.language)).font(.system(size: 8.5, design: .monospaced)).foregroundStyle(.secondary)
                    Text(isTriggered ? L10n.stageString("micro.pass.boarding", language: viewModel.language) : L10n.stageString("micro.pass.on_time", language: viewModel.language)).font(.caption.bold()).foregroundStyle(.green)
                }
            }
        }
        .padding(18)
        .frame(width: 268)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .rotation3DEffect(.degrees(isTriggered ? 180 : 0), axis: (x: 0, y: 1, z: 0))
    }


    private var heroZoomTransitionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(LinearGradient(colors: [primary, secondary], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: isTriggered ? 268 : 164, height: isTriggered ? 132 : 88)
                .overlay(
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                )
            Text(isTriggered ? L10n.stageString("micro.hero.expanded", language: viewModel.language) : L10n.stageString("micro.hero.thumb", language: viewModel.language))
                .font(.caption.bold())
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

}
