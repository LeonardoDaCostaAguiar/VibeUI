import SwiftUI

struct MicroInteractionsStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedCategory: MicroInteractionPreset.Category?
    @State private var selectedEngine: NativeEngineBadge?
    @State private var searchText: String = ""
    @State private var isTriggered: Bool = false
    @State private var hoveredInteractionID: Int?

    private var filteredPresets: [MicroInteractionPreset] {
        MicroInteractionPreset.allPresets.filter { preset in
            let matchesCategory = selectedCategory == nil || preset.category == selectedCategory
            let matchesEngine = selectedEngine == nil || preset.engine == selectedEngine
            let matchesSearch = searchText.isEmpty
                || preset.title.localizedCaseInsensitiveContains(searchText)
                || preset.subtitle.localizedCaseInsensitiveContains(searchText)
                || preset.localizedSubtitle(viewModel.language).localizedCaseInsensitiveContains(searchText)
                || preset.engine.rawValue.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesEngine && matchesSearch
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                interactionsCatalog
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                iphoneInteractiveStage
                    .frame(width: 400)
                    .frame(maxHeight: .infinity)
            }
            .frame(maxHeight: .infinity)

            SwiftUICodeInspectorSection(
                title: "\(L10n.stageString("micro.code_title", language: viewModel.language)) (#\(viewModel.selectedInteraction.id) • \(viewModel.selectedInteraction.title))",
                subtitle: L10n.stageFormat("micro.code_subtitle", language: viewModel.language, viewModel.selectedInteraction.engine.rawValue),
                code: viewModel.swiftUIMicroInteractionCode,
                copyButtonLabel: L10n.stageString("micro.copy_code", language: viewModel.language),
                toastMessage: L10n.stageString("micro.toast_copied", language: viewModel.language),
                maxCodeHeight: 165
            )
        }
        .sensoryFeedback(.selection, trigger: viewModel.selectedInteraction.id)
        .sensoryFeedback(.success, trigger: isTriggered)
        .onAppear {
            if let first = filteredPresets.first {
                isTriggered = false
                viewModel.selectedInteraction = first
            }
        }
    }

    private var iphoneInteractiveStage: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.stageString("preview.iphone18", language: viewModel.language))
                        .font(.headline)
                    Text("\(viewModel.selectedInteraction.engine.rawValue) • \(viewModel.selectedInteraction.category.localizedTitle(viewModel.language))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Button {
                    viewModel.iphoneDarkWallpaper.toggle()
                } label: {
                    Label(L10n.string(viewModel.iphoneDarkWallpaper ? "variant.dark" : "variant.light", language: viewModel.language), systemImage: viewModel.iphoneDarkWallpaper ? "moon.fill" : "sun.max.fill")
                        .font(.caption2.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.primary.opacity(0.08), in: Capsule())
                }
                .buttonStyle(.plain)
            }

            AdaptiveIPhone18Preview(isDarkScreen: viewModel.iphoneDarkWallpaper, showSystemOverlay: true) {
                ZStack {
                    iphoneWallpaperBackground

                    VStack(spacing: 14) {
                        Spacer()

                        MicroInteractionRenderer(
                            preset: viewModel.selectedInteraction,
                            colors: viewModel.activeColors,
                            isDarkScreen: viewModel.iphoneDarkWallpaper,
                            isTriggered: $isTriggered
                        )
                        .id("\(viewModel.selectedInteraction.id)-\(viewModel.iphoneDarkWallpaper)")

                        Spacer()

                        Text(L10n.string("micro.tap_hint", language: viewModel.language))
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(viewModel.iphoneDarkWallpaper ? .white.opacity(0.6) : .black.opacity(0.55))
                            .padding(.bottom, 22)
                    }
                    .padding(.horizontal, 16)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Button {
                withAnimation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.68)) {
                    isTriggered.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: isTriggered ? "arrow.counterclockwise" : "hand.tap.fill")
                    Text(L10n.string(isTriggered ? "micro.reset_state" : "micro.trigger", language: viewModel.language))
                        .font(.subheadline.weight(.semibold))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(WorkspaceColors.accent, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .foregroundStyle(WorkspaceColors.accentForeground)
                .neumorphicSurface(cornerRadius: 12)
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .neumorphicSurface(cornerRadius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.primary.opacity(0.1), lineWidth: 1)
        )
        .frame(maxHeight: .infinity)
    }

    @ViewBuilder
    private var iphoneWallpaperBackground: some View {
        if viewModel.project.useSolidBackground {
            ColorHexConverter.color(from: viewModel.project.customBackgroundHex)
        } else {
            let c1 = viewModel.activeColors.first ?? .blue
            let c2 = viewModel.activeColors.dropFirst().first ?? .cyan
            let bg = viewModel.canvasBackgroundColor
            ZStack {
                bg
                Circle()
                    .fill(c1.opacity(viewModel.iphoneDarkWallpaper ? 0.30 : 0.20))
                    .frame(width: 260, height: 260)
                    .blur(radius: 45)
                    .offset(x: -70, y: -150)
                Circle()
                    .fill(c2.opacity(viewModel.iphoneDarkWallpaper ? 0.25 : 0.18))
                    .frame(width: 240, height: 240)
                    .blur(radius: 45)
                    .offset(x: 80, y: 170)
            }
        }
    }

    private var interactionsCatalog: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.string("micro.catalog_title", language: viewModel.language))
                        .font(.title3.bold())
                    Text(L10n.string("micro.catalog_subtitle", language: viewModel.language))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    TextField(L10n.string("micro.search", language: viewModel.language), text: $searchText)
                        .textFieldStyle(.plain)
                        .font(.caption)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .frame(width: 200)
                .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    engineChip(title: L10n.string("micro.all_engines", language: viewModel.language), engine: nil)
                    ForEach(NativeEngineBadge.allCases) { engine in
                        engineChip(title: engine.rawValue, engine: engine)
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    categoryChip(title: L10n.string("micro.all_categories", language: viewModel.language), category: nil)
                    ForEach(MicroInteractionPreset.Category.allCases) { category in
                        categoryChip(title: category.localizedTitle(viewModel.language), category: category)
                    }
                }
            }

            ScrollView(.vertical, showsIndicators: true) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 230, maximum: 310), spacing: 10)], spacing: 10) {
                    ForEach(filteredPresets) { preset in
                        interactionCard(preset)
                    }
                }
                .padding(.trailing, 4)
                .padding([.top, .leading], 8)
            }
            .accessibilityIdentifier("interactions.catalog.scroll")
        }
        .padding(16)
        .neumorphicSurface(cornerRadius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.primary.opacity(0.1), lineWidth: 1)
        )
    }

    private func engineChip(title: String, engine: NativeEngineBadge?) -> some View {
        let isSelected = selectedEngine == engine
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedEngine = engine
            }
        } label: {
            HStack(spacing: 5) {
                if let eng = engine {
                    Image(systemName: eng.symbolName)
                        .font(.system(size: 10))
                }
                Text(title)
                    .font(.caption2.weight(.bold))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(isSelected ? Color.indigo : Color.primary.opacity(0.06), in: Capsule())
            .foregroundStyle(isSelected ? WorkspaceColors.accentForeground : .primary)
        }
        .buttonStyle(.plain)
    }

    private func categoryChip(title: String, category: MicroInteractionPreset.Category?) -> some View {
        let isSelected = selectedCategory == category
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedCategory = category
            }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? WorkspaceColors.accent : Color.primary.opacity(0.07), in: Capsule())
                .foregroundStyle(isSelected ? WorkspaceColors.accentForeground : .primary)
        }
        .buttonStyle(.plain)
    }

    private func interactionCard(_ preset: MicroInteractionPreset) -> some View {
        let isSelected = viewModel.selectedInteraction.id == preset.id
        return Button {
            isTriggered = false
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                viewModel.selectedInteraction = preset
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(String(format: "#%02d", preset.id))
                        .font(.system(.caption2, design: .default).bold())
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(isSelected ? WorkspaceColors.accent : Color.primary.opacity(0.08), in: Capsule())
                        .foregroundStyle(isSelected ? WorkspaceColors.accentForeground : .secondary)

                    Spacer()

                    Label(preset.engine.rawValue, systemImage: preset.engine.symbolName)
                        .font(.system(size: 9.5, weight: .bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2.5)
                        .background(engineBadgeTint(preset.engine).opacity(0.18), in: Capsule())
                        .foregroundStyle(engineBadgeTint(preset.engine))
                }

                Text(preset.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(preset.localizedSubtitle(viewModel.language))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? WorkspaceColors.accent.opacity(0.16) : Color.primary.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? WorkspaceColors.accent : Color.primary.opacity(0.08), lineWidth: isSelected ? 1.5 : 1)
            )
            .scaleEffect(hoveredInteractionID == preset.id ? 1.012 : 1)
            .shadow(color: isSelected ? WorkspaceColors.accent.opacity(0.13) : .clear, radius: 12, y: 5)
        }
        .buttonStyle(MotionPressButtonStyle())
        .accessibilityIdentifier("interactions.preset.\(preset.id)")
        .onHover { hovering in
            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                hoveredInteractionID = hovering ? preset.id : nil
            }
        }
    }

    private func engineBadgeTint(_ engine: NativeEngineBadge) -> Color {
        switch engine {
        case .metalShader: return .purple
        case .spriteKit: return .orange
        case .coreAnimation: return .pink
        case .realityKit: return .mint
        case .swiftUICanvas: return .blue
        }
    }
}

struct MicroInteractionRenderer: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let preset: MicroInteractionPreset
    let colors: [Color]
    let isDarkScreen: Bool
    @Binding var isTriggered: Bool

    private var primary: Color { colors.first ?? .blue }
    private var secondary: Color { colors.dropFirst().first ?? .cyan }
    private var accent: Color { colors.dropFirst(2).first ?? .orange }

    var body: some View {
        Group {
            switch preset.kind {
            case .metalLiquidGlassPill:
                metalLiquidGlassPillView
            case .metalRefractiveActionDock:
                metalRefractiveDockView
            case .metalHolographicPassCard:
                metalHoloPassView
            case .coreAnimSpecularBorderButton:
                coreAnimSpecularCtaView
            case .coreAnimPulseRadarBeacon:
                coreAnimBeaconView
            case .spriteKitPhysicsCoinBurst:
                spriteKitBurstView
            case .spriteKitMagneticOrbSwitch:
                spriteKitMagneticOrbView
            case .realityKitSpatialProductBadge:
                realityKitSpatialBadgeView
            case .realityKit3DInteractiveTrophy:
                realityKitTrophyView
            case .stravaActivityRouteFlyover:
                stravaRouteFlyoverView
            case .stravaSegmentEffortRing:
                stravaSegmentRingView
            case .airbnbMapPricePillMorph:
                airbnbMapPinView
            case .netflixPreviewTrailerCard:
                netflixPreviewCardView
            case .spotifyLiveLyricsCard:
                spotifyLiveLyricsView
            case .shazamSoundwaveFingerprint:
                shazamFingerprintView
            case .spriteKitPinballBumperButton:
                spriteKitBumperView
            case .coreAnim3DFlipTicketPass:
                coreAnimBoardingPassView
            case .metalRippleTouchButton:
                metalRippleCtaView
            case .openSourceGooeyFabMenu:
                gooeyFabMenuView
            case .openSourceFlipClockCounter:
                flipClockCounterView
            case .openSourceLiquidSwipeDeck:
                liquidSwipeOnboardingView
            case .openSourceSpringWobbleCard:
                springWobbleCardView
            case .openSourceRiveStateMachineOrb:
                riveStateMachineOrbView
            case .openSourceCardFlipTransition:
                cardFlipTransitionView
            case .openSourceRamotionFoldingTab:
                ramotionAnimatedTabView
            case .openSourceLiquidBacksplashPill:
                liquidBacksplashPillView
            case .openSourcePathMorphShape:
                pathMorphShapeView
            case .openSourceVibrancyBlurStack:
                vibrancyBlurStackView
            case .openSourceFoldingCellTicket:
                foldingCellTicketView
            case .openSourceHeroZoomTransition:
                heroZoomTransitionView
            case .openSourceFluidTabIndicator:
                fluidTabIndicatorView
            case .glassBottomSheetDrawer:
                glassDetentSheetView
            case .dynamicIslandLiveActivity:
                dynamicIslandView
            case .shazamAcousticPulse:
                shazamView
            case .uberDriverEtaMorph:
                uberEtaView
            case .spotifyNowPlayingWave:
                spotifyPlayerView
            case .applePayBiometricMorph:
                applePayView
            case .duolingoStreakCelebration:
                duolingoStreakView
            case .stripeCard3DTilt:
                stripeCardView
            case .airbnbWishlistHeartPop:
                airbnbHeartView
            case .linearCommandPalette:
                linearCommandView
            case .arcBrowserTabMorph:
                arcSpaceSwitcherView
            case .slideToUnlockConfirm:
                slideToConfirmView
            case .elasticMorphingTabBar:
                morphingTabBarView
            case .skeletonShimmerLoader:
                skeletonShimmerView
            case .liquidPullToRefresh:
                pullToRefreshView
            case .tactileNeumorphicDial:
                rotaryDialView
            case .floatingActionRadialMenu:
                radialFabView
            case .swipeableCardStack:
                cardStackView
            case .holdToConfirmProgressRing:
                holdProgressRingView
            case .magneticPillSegmentedControl:
                segmentedPillView
            case .notificationStackExpand:
                notificationStackView
            case .voiceWaveformRecorder:
                voiceWaveformView
            case .batteryChargingLiquidFill:
                batteryLiquidView
            case .passcodeDotShakeSuccess:
                passcodeView
            case .stepperCounterSpring:
                stepperView
            case .reactionEmojiBurst:
                reactionBurstView
            case .smartDownloadMorphButton:
                downloadMorphView
            case .spatialVisionCardParallax:
                visionCardView
            case .volumeHudVerticalSlider:
                volumeSliderView
            case .toggleSwitchDayNightMorph:
                dayNightToggleView
            case .confettiSuccessBadge:
                confettiBadgeView
            case .expandableDetails:
                expandableDetailsView
            case .bookmarkToggle:
                bookmarkToggleView
            }
        }
        .onTapGesture {
            withAnimation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.68)) {
                isTriggered.toggle()
            }
        }
    }

    private var expandableDetailsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "doc.text.fill").foregroundStyle(primary)
                Text(L10n.string("motion.details", language: viewModel.language)).font(.headline)
                Spacer()
                Image(systemName: "chevron.down")
                    .rotationEffect(.degrees(isTriggered ? 180 : 0))
            }
            if isTriggered {
                Text(L10n.string("motion.details_body", language: viewModel.language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private var bookmarkToggleView: some View {
        HStack(spacing: 14) {
            Image(systemName: isTriggered ? "bookmark.fill" : "bookmark")
                .font(.title2)
                .foregroundStyle(primary)
                .scaleEffect(isTriggered && !reduceMotion ? 1.12 : 1)
            VStack(alignment: .leading, spacing: 4) {
                Text(L10n.string(isTriggered ? "motion.saved" : "motion.save", language: viewModel.language))
                    .font(.headline)
                Text(L10n.string("motion.save_hint", language: viewModel.language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private var metalLiquidGlassPillView: some View {
        ZStack {
            MetalShaderCanvasView(mode: .liquidGlassRefraction, colors: colors, speed: isTriggered ? 1.6 : 0.8, isPlaying: true)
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
                    Text(L10n.string(isTriggered ? "micro.metal.liquid_gpu" : "micro.card.metal_refraction", language: viewModel.language))
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                    if isTriggered {
                        Text(L10n.string("micro.card.metal_shader_desc", language: viewModel.language))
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

    private var metalRefractiveDockView: some View {
        let icons = ["house.fill", "magnifyingglass", "sparkles", "gearshape.fill"]
        return ZStack {
            MetalShaderCanvasView(mode: .crystalCausticPrism, colors: colors, speed: 1.1, isPlaying: true)
                .frame(width: 268, height: 68)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.55), lineWidth: 1.2))

            HStack(spacing: 18) {
                ForEach(0..<icons.count, id: \.self) { idx in
                    let active = (isTriggered ? 2 : 0) == idx
                    Image(systemName: icons[idx])
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(active ? .white.opacity(0.28) : .clear, in: Circle())
                        .overlay(Circle().stroke(active ? .white.opacity(0.75) : .clear, lineWidth: 1))
                        .scaleEffect(active ? 1.12 : 0.96)
                }
            }
        }
    }

    private var metalHoloPassView: some View {
        ZStack {
            MetalShaderCanvasView(mode: .holographicFoil, colors: colors, speed: isTriggered ? 1.8 : 0.7, isPlaying: true)
                .frame(width: 272, height: 168)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(LinearGradient(colors: [.white.opacity(0.8), .white.opacity(0.15), .white.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
                )

            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Label("VIBEUI PASS", systemImage: "cpu.fill")
                        .font(.system(size: 10, weight: .bold, design: .default))
                    Spacer()
                    Text("METAL 60FPS")
                        .font(.system(size: 9, weight: .bold, design: .default))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(.black.opacity(0.35), in: Capsule())
                }
                Text(isTriggered ? L10n.string("micro.card.access_unlocked", language: viewModel.language) : L10n.string("micro.card.tap_to_tilt", language: viewModel.language))
                    .font(.subheadline.bold())
                HStack {
                    Text(L10n.string("micro.founder_tier", language: viewModel.language))
                        .font(.system(size: 10, design: .default))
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
            CoreAnimationLayerStageView(preset: .gradientSweepMesh, colors: [primary, secondary, accent, primary], speed: isTriggered ? 2.0 : 1.0, isPlaying: true)
                .frame(width: 256, height: 58)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.65), lineWidth: 1.5))
                .shadow(color: primary.opacity(0.45), radius: 14, y: 6)

            HStack(spacing: 10) {
                Image(systemName: isTriggered ? "checkmark.seal.fill" : "wand.and.stars")
                    .font(.headline)
                Text(isTriggered ? L10n.string("micro.card.gpu_rendered", language: viewModel.language) : L10n.string("micro.card.continue_glass", language: viewModel.language))
                    .font(.subheadline.bold())
            }
            .foregroundStyle(.white)
        }
        .scaleEffect(isTriggered ? 1.04 : 0.98)
    }

    private var coreAnimBeaconView: some View {
        ZStack {
            CoreAnimationLayerStageView(preset: .replicatorPulseHalo, colors: [primary, secondary], speed: isTriggered ? 1.8 : 0.9, isPlaying: true)
                .frame(width: 240, height: 240)
                .clipShape(Circle())

            Circle()
                .fill(primary)
                .frame(width: 54, height: 54)
                .overlay(Image(systemName: "location.north.fill").foregroundStyle(.white).font(.title3.bold()))
                .shadow(color: primary.opacity(0.6), radius: 12)
        }
    }

    private var spriteKitBurstView: some View {
        ZStack {
            SpriteKitPhysicsStageView(kind: .confettiCelebration, colors: colors, speed: isTriggered ? 1.5 : 0.6, isPlaying: true)
                .frame(width: 274, height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.25), lineWidth: 1))

            VStack(spacing: 6) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.yellow)
                Text(isTriggered ? L10n.string("micro.card.xp_burst", language: viewModel.language) : "SpriteKit Physics")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                Text(L10n.string("micro.card.real_gravity", language: viewModel.language))
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private var spriteKitMagneticOrbView: some View {
        ZStack {
            SpriteKitPhysicsStageView(kind: .orbitalOrbs, colors: colors, speed: isTriggered ? 1.5 : 0.8, isPlaying: true)
                .frame(width: 266, height: 190)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.3), lineWidth: 1))

            VStack(spacing: 4) {
                Text(L10n.string("micro.card.grav_field", language: viewModel.language))
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                Text(L10n.string("micro.card.repel_orbs", language: viewModel.language))
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: Capsule())
        }
    }

    private var glassDetentSheetView: some View {
        VStack(spacing: 12) {
            Capsule()
                .fill(.primary.opacity(0.28))
                .frame(width: 38, height: 5)
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.string("micro.card.glass_panel", language: viewModel.language))
                        .font(.subheadline.bold())
                    Text(isTriggered ? L10n.string("micro.card.detent_expanded", language: viewModel.language) : L10n.string("micro.card.tap_expand_drawer", language: viewModel.language))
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
                    ForEach(["micro.card.glow", "micro.card.refraction", "micro.card.shadow"], id: \.self) { tag in
                        Text(L10n.string(tag, language: viewModel.language))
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
                    Text(isTriggered ? L10n.string("micro.card.focus_active", language: viewModel.language) : L10n.string("micro.card.timer_paused", language: viewModel.language))
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                    if isTriggered {
                        Text(L10n.string("micro.card.focus_remaining", language: viewModel.language))
                            .font(.system(size: 10))
                            .foregroundStyle(.white.opacity(0.75))
                    }
                }
                Spacer()
                Text(isTriggered ? L10n.string("micro.live", language: viewModel.language) : "15m")
                    .font(.system(size: 10, weight: .bold, design: .default))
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

    private var shazamView: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { idx in
                Circle()
                    .stroke(primary.opacity(isTriggered ? 0.5 : 0.2), lineWidth: 2)
                    .frame(width: CGFloat(105 + idx * 42), height: CGFloat(105 + idx * 42))
                    .scaleEffect(isTriggered ? 1.15 : 0.94)
            }
            Circle()
                .fill(LinearGradient(colors: [primary, secondary], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 96, height: 96)
                .overlay(
                    Image(systemName: isTriggered ? "waveform.circle.fill" : "dot.radiowaves.left.and.right")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(.white)
                )
                .shadow(color: primary.opacity(0.5), radius: 18)
        }
    }

    private var uberEtaView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isTriggered ? L10n.string("micro.card.arriving_2m", language: viewModel.language) : L10n.string("micro.card.driver_way", language: viewModel.language))
                        .font(.subheadline.bold())
                    Text(L10n.string("micro.card.vehicle", language: viewModel.language))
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
                    Label(L10n.string("micro.card.message", language: viewModel.language), systemImage: "message.fill")
                    Spacer()
                    Label(L10n.string("micro.card.share", language: viewModel.language), systemImage: "location.fill")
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

    private var spotifyPlayerView: some View {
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

    private var applePayView: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(isTriggered ? Color.green : primary, lineWidth: 4)
                    .frame(width: 82, height: 82)
                Image(systemName: isTriggered ? "checkmark" : "faceid")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(isTriggered ? Color.green : primary)
            }
            Text(isTriggered ? L10n.string("micro.card.payment_approved", language: viewModel.language) : L10n.string("micro.card.tap_to_pay", language: viewModel.language))
                .font(.subheadline.bold())
            Text("R$ 149,90")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(22)
        .frame(width: 250)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    private var duolingoStreakView: some View {
        VStack(spacing: 10) {
            Image(systemName: "flame.fill")
                .font(.system(size: isTriggered ? 64 : 46))
                .foregroundStyle(LinearGradient(colors: [.yellow, .orange, .red], startPoint: .top, endPoint: .bottom))
                .scaleEffect(isTriggered ? 1.15 : 0.95)
            Text(isTriggered ? L10n.string("micro.card.streak_15", language: viewModel.language) : L10n.string("micro.card.streak_14", language: viewModel.language))
                .font(.title3.bold())
            Text(L10n.string("micro.card.daily_streak", language: viewModel.language))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(22)
        .frame(width: 250)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var stripeCardView: some View {
        VStack(alignment: .leading, spacing: 26) {
            HStack {
                Image(systemName: "wave.3.right")
                    .font(.headline)
                Spacer()
                Text("BLACK METAL")
                    .font(.system(size: 10, weight: .bold, design: .default))
            }
            Text("••••  ••••  ••••  4829")
                .font(.system(.callout, design: .default).bold())
            HStack {
                Text("LEONARDO AGUIAR")
                    .font(.system(size: 10, weight: .semibold, design: .default))
                Spacer()
                Text("09/29")
                    .font(.system(size: 10, design: .default))
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(width: 270, height: 164)
        .background(
            LinearGradient(colors: [primary, secondary, .black], startPoint: isTriggered ? .bottomTrailing : .topLeading, endPoint: isTriggered ? .topLeading : .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.45), lineWidth: 1.2))
        .rotation3DEffect(.degrees(isTriggered ? 12 : -6), axis: (x: 0.4, y: 1.0, z: 0))
    }

    private var airbnbHeartView: some View {
        ZStack {
            if isTriggered {
                ForEach(0..<8, id: \.self) { idx in
                    let angle = Double(idx) * (.pi / 4)
                    Circle()
                        .fill(Color.pink)
                        .frame(width: 7, height: 7)
                        .offset(x: cos(angle) * 52, y: sin(angle) * 52)
                }
            }
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 84, height: 84)
                .overlay(
                    Image(systemName: isTriggered ? "heart.fill" : "heart")
                        .font(.system(size: 36))
                        .foregroundStyle(isTriggered ? .pink : .primary)
                        .scaleEffect(isTriggered ? 1.22 : 1.0)
                )
        }
    }

    private var linearCommandView: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "command")
                    .foregroundStyle(primary)
                Text(isTriggered ? L10n.string("micro.card.new_token", language: viewModel.language) : L10n.string("micro.card.quick_action", language: viewModel.language))
                    .font(.caption.weight(.medium))
                Spacer()
                Text("⌘K")
                    .font(.system(size: 10, design: .default))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 5))
            }
            Divider()
            ForEach(["micro.card.export_swiftui", "export.choose_format.title", "micro.card.new_metal_preset"], id: \.self) { item in
                HStack {
                    Circle().fill(primary).frame(width: 6, height: 6)
                    Text(L10n.string(item, language: viewModel.language)).font(.caption2)
                    Spacer()
                }
            }
        }
        .padding(14)
        .frame(width: 266)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var arcSpaceSwitcherView: some View {
        HStack(spacing: 10) {
            ForEach(["micro.space.design", "micro.space.code", "micro.space.tokens"], id: \.self) { space in
                let active = (space == "micro.space.code" && isTriggered) || (space == "micro.space.design" && !isTriggered)
                Text(L10n.string(space, language: viewModel.language))
                    .font(.caption.bold())
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(active ? primary : Color.primary.opacity(0.08), in: Capsule())
                    .foregroundStyle(active ? .white : .primary)
            }
        }
        .padding(8)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private var slideToConfirmView: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(.ultraThinMaterial)
                .frame(width: 268, height: 56)
            Capsule()
                .fill(primary.opacity(0.35))
                .frame(width: isTriggered ? 268 : 56, height: 56)
            Text(isTriggered ? L10n.string("micro.card.confirmed", language: viewModel.language) : L10n.string("micro.card.slide_confirm", language: viewModel.language))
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

    private var morphingTabBarView: some View {
        let icons = ["house.fill", "safari.fill", "sparkles", "person.fill"]
        return HStack(spacing: 18) {
            ForEach(0..<icons.count, id: \.self) { idx in
                let active = (isTriggered ? 2 : 0) == idx
                Image(systemName: icons[idx])
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(active ? .white : .secondary)
                    .frame(width: 42, height: 42)
                    .background(active ? primary : Color.clear, in: Circle())
                    .offset(y: active ? -6 : 0)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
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

    private var pullToRefreshView: some View {
        VStack(spacing: 12) {
            Circle()
                .fill(primary)
                .frame(width: isTriggered ? 44 : 28, height: isTriggered ? 44 : 52)
                .overlay(Image(systemName: "arrow.clockwise").foregroundStyle(.white).rotationEffect(.degrees(isTriggered ? 360 : 0)))
            Text(isTriggered ? L10n.string("micro.card.feed_updated", language: viewModel.language) : L10n.string("micro.card.pull_refresh", language: viewModel.language))
                .font(.caption.bold())
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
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
                Text(L10n.string("micro.gain", language: viewModel.language))
                    .font(.system(size: 9, weight: .bold, design: .default))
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

    private var cardStackView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(secondary.opacity(0.35))
                .frame(width: 220, height: 150)
                .offset(y: 12)
                .scaleEffect(0.92)
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(LinearGradient(colors: [primary, secondary], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 220, height: 150)
                .overlay(Text(L10n.string(isTriggered ? "micro.match" : "micro.card.swipe", language: viewModel.language)).font(.headline.bold()).foregroundStyle(.white))
                .offset(x: isTriggered ? 34 : 0)
                .rotationEffect(.degrees(isTriggered ? 8 : 0))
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
            Text(isTriggered ? "100%" : L10n.string("micro.hold", language: viewModel.language))
                .font(.headline.bold())
        }
    }

    private var segmentedPillView: some View {
        HStack(spacing: 4) {
            ForEach(["micro.card.day", "micro.card.week", "micro.card.month"], id: \.self) { label in
                let active = (label == "micro.card.month" && isTriggered) || (label == "micro.card.day" && !isTriggered)
                Text(L10n.string(label, language: viewModel.language))
                    .font(.caption.bold())
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(active ? primary : Color.clear, in: Capsule())
                    .foregroundStyle(active ? .white : .primary)
            }
        }
        .padding(4)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private var notificationStackView: some View {
        VStack(spacing: isTriggered ? 8 : -26) {
            ForEach(0..<3, id: \.self) { idx in
                HStack {
                    Circle().fill(primary).frame(width: 24, height: 24)
                    Text("\(L10n.string("micro.card.notification", language: viewModel.language)) #\(idx + 1)")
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
                .font(.system(.caption2, design: .default))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private var batteryLiquidView: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.primary.opacity(0.3), lineWidth: 2)
                .frame(width: 96, height: 168)
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(LinearGradient(colors: [.green, secondary], startPoint: .bottom, endPoint: .top))
                .frame(width: 88, height: isTriggered ? 148 : 64)
                .padding(.bottom, 4)
            Text(isTriggered ? "92%" : "38%")
                .font(.headline.bold())
                .padding(.bottom, 16)
        }
    }

    private var passcodeView: some View {
        VStack(spacing: 14) {
            Text(isTriggered ? L10n.string("micro.card.unlocked", language: viewModel.language) : L10n.string("micro.card.enter_pin", language: viewModel.language))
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

    private var stepperView: some View {
        HStack(spacing: 18) {
            Image(systemName: "minus.circle.fill")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("\(isTriggered ? 24 : 12)")
                .font(.title.bold().monospacedDigit())
            Image(systemName: "plus.circle.fill")
                .font(.title2)
                .foregroundStyle(primary)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private var reactionBurstView: some View {
        HStack(spacing: 12) {
            ForEach(["flame.fill", "paperplane.fill", "diamond.fill", "hands.clap.fill"], id: \.self) { symbol in
                Image(systemName: symbol)
                    .font(.title2)
                    .scaleEffect(isTriggered ? 1.28 : 1.0)
                    .offset(y: isTriggered ? -8 : 0)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private var downloadMorphView: some View {
        HStack(spacing: 8) {
            Image(systemName: isTriggered ? "checkmark.circle.fill" : "arrow.down.circle.fill")
            Text(L10n.string(isTriggered ? "micro.card.installed" : "micro.card.get_app", language: viewModel.language))
                .font(.caption.bold())
        }
        .padding(.horizontal, isTriggered ? 18 : 26)
        .padding(.vertical, 11)
        .background(isTriggered ? Color.green : primary, in: Capsule())
        .foregroundStyle(.white)
    }

    private var visionCardView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "visionpro")
                    .foregroundStyle(primary)
                Spacer()
                Text("SPATIAL UI")
                    .font(.system(size: 9, weight: .bold, design: .default))
            }
            Text(L10n.string("micro.card.refractive_depth", language: viewModel.language))
                .font(.subheadline.bold())
            Text(L10n.string("micro.card.specular_elev", language: viewModel.language))
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(width: 256)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.45), lineWidth: 1.2))
        .scaleEffect(isTriggered ? 1.06 : 0.98)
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

    private var dayNightToggleView: some View {
        ZStack(alignment: isTriggered ? .trailing : .leading) {
            Capsule()
                .fill(isTriggered ? Color(red: 0.12, green: 0.15, blue: 0.28) : Color(red: 0.35, green: 0.72, blue: 0.98))
                .frame(width: 132, height: 60)
            Circle()
                .fill(isTriggered ? Color(red: 0.92, green: 0.94, blue: 0.98) : Color.yellow)
                .frame(width: 48, height: 48)
                .overlay(Image(systemName: isTriggered ? "moon.stars.fill" : "sun.max.fill").foregroundStyle(isTriggered ? .indigo : .orange))
                .padding(6)
        }
    }

    private var confettiBadgeView: some View {
        ZStack {
            if isTriggered {
                ForEach(0..<12, id: \.self) { idx in
                    let angle = Double(idx) * (.pi / 6)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(colors[idx % colors.count])
                        .frame(width: 8, height: 4)
                        .rotationEffect(.radians(angle))
                        .offset(x: cos(angle) * 68, y: sin(angle) * 68)
                }
            }
            VStack(spacing: 6) {
                Image(systemName: "rosette")
                    .font(.system(size: 38))
                    .foregroundStyle(accent)
                Text(isTriggered ? L10n.string("micro.card.completed", language: viewModel.language) : L10n.string("micro.card.celebrate", language: viewModel.language))
                    .font(.caption.bold())
            }
            .padding(20)
            .background(.ultraThinMaterial, in: Circle())
        }
    }

    private var realityKitSpatialBadgeView: some View {
        ZStack {
            RealityKitSpatialStageView(preset: .glassTorusKnot, colors: colors, speed: isTriggered ? 1.6 : 0.8, isPlaying: true)
                .frame(width: 266, height: 196)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.35), lineWidth: 1.2))

            VStack {
                Spacer()
                HStack {
                    Label("RealityKit 3D PBR", systemImage: "cube.transparent.fill")
                        .font(.caption2.bold())
                        .foregroundStyle(.white)
                    Spacer()
                    Text(L10n.string("micro.card.drag_360", language: viewModel.language))
                        .font(.system(size: 9, design: .default))
                        .foregroundStyle(.white.opacity(0.75))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(10)
            }
            .frame(width: 266, height: 196)
        }
    }

    private var realityKitTrophyView: some View {
        ZStack {
            RealityKitSpatialStageView(preset: .visionOSOrbs, colors: colors, speed: isTriggered ? 1.8 : 0.9, isPlaying: true)
                .frame(width: 266, height: 196)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.35), lineWidth: 1.2))

            VStack {
                Spacer()
                Text(isTriggered ? L10n.string("micro.card.achievement_3d", language: viewModel.language) : L10n.string("micro.card.spatial_orbit", language: viewModel.language))
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.bottom, 12)
            }
            .frame(width: 266, height: 196)
        }
    }

    private var stravaRouteFlyoverView: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(L10n.string("micro.card.morning_run", language: viewModel.language), systemImage: "figure.run")
                    .font(.system(size: 10, weight: .bold, design: .default))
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
                    Text(L10n.string("micro.card.time", language: viewModel.language))
                        .font(.system(size: 8.5, design: .default))
                        .foregroundStyle(.secondary)
                    Text(isTriggered ? "43m 51s" : "25m 10s")
                        .font(.caption.bold())
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text(L10n.string("micro.card.elevation", language: viewModel.language))
                        .font(.system(size: 8.5, design: .default))
                        .foregroundStyle(.secondary)
                    Text(isTriggered ? "+312 m" : "+184 m")
                        .font(.caption.bold())
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("BPM")
                        .font(.system(size: 8.5, design: .default))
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

    private var stravaSegmentRingView: some View {
        ZStack {
            Circle()
                .stroke(Color.orange.opacity(0.2), lineWidth: 12)
                .frame(width: 136, height: 136)
            Circle()
                .trim(from: 0, to: isTriggered ? 1.0 : 0.68)
                .stroke(LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 136, height: 136)
            VStack(spacing: 2) {
                Image(systemName: isTriggered ? "crown.fill" : "flame.fill")
                    .font(.title3)
                    .foregroundStyle(.orange)
                Text(isTriggered ? "PR #1" : "68%")
                    .font(.headline.bold())
                Text(L10n.string("micro.card.hill_climb", language: viewModel.language))
                    .font(.system(size: 9.5))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(.ultraThinMaterial, in: Circle())
    }

    private var airbnbMapPinView: some View {
        VStack(spacing: 10) {
            if isTriggered {
                VStack(alignment: .leading, spacing: 8) {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(colors: [primary, secondary], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(height: 86)
                        .overlay(
                            HStack {
                                Label(L10n.string("micro.card.guest_favorite", language: viewModel.language), systemImage: "star.fill")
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
                            Text(L10n.string("micro.airbnb.listing", language: viewModel.language))
                                .font(.caption.bold())
                            Text(L10n.string("micro.night_price", language: viewModel.language))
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

            Text("R$ 680")
                .font(.caption.bold())
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isTriggered ? Color.primary : Color(.windowBackgroundColor), in: Capsule())
                .foregroundStyle(isTriggered ? Color(.windowBackgroundColor) : Color.primary)
                .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
        }
    }

    private var netflixPreviewCardView: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(LinearGradient(colors: [.red.opacity(0.85), .black], startPoint: .topTrailing, endPoint: .bottomLeading))
                    .frame(height: isTriggered ? 124 : 88)

                VStack(alignment: .leading, spacing: 3) {
                    Text(L10n.string("micro.card.top_today", language: viewModel.language))
                        .font(.system(size: 8.5, weight: .black, design: .default))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red, in: RoundedRectangle(cornerRadius: 4))
                    Text("CYBER HORIZON")
                        .font(.subheadline.bold())
                }
                .foregroundStyle(.white)
                .padding(10)
            }

            HStack(spacing: 8) {
                Text(L10n.string("micro.card.match_score", language: viewModel.language))
                    .font(.caption2.bold())
                    .foregroundStyle(.green)
                Text("4K HDR")
                    .font(.system(size: 9, weight: .bold))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .overlay(RoundedRectangle(cornerRadius: 3).stroke(.secondary, lineWidth: 1))
                Spacer()
                Label(isTriggered ? L10n.string("micro.card.watching", language: viewModel.language) : L10n.string("micro.card.watch", language: viewModel.language), systemImage: "play.fill")
                    .font(.caption2.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.white, in: Capsule())
                    .foregroundStyle(.black)
            }
        }
        .padding(12)
        .frame(width: 270)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var spotifyLiveLyricsView: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "music.mic")
                    .foregroundStyle(.green)
                Text(L10n.string("micro.card.synced_lyrics", language: viewModel.language))
                    .font(.system(size: 9.5, weight: .bold, design: .default))
                Spacer()
                Text(L10n.string("micro.live", language: viewModel.language))
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.green)
            }
            Text(isTriggered ? L10n.string("micro.card.lyric_1", language: viewModel.language) : L10n.string("micro.card.lyric_2", language: viewModel.language))
                .font(.subheadline.bold())
                .foregroundStyle(.white)
            Text(isTriggered ? L10n.string("micro.card.lyric_3", language: viewModel.language) : L10n.string("micro.card.lyric_1", language: viewModel.language))
                .font(.caption)
                .foregroundStyle(.white.opacity(0.48))
        }
        .padding(16)
        .frame(width: 272)
        .background(
            LinearGradient(colors: [primary.opacity(0.85), Color.green.opacity(0.45)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
    }

    private var shazamFingerprintView: some View {
        VStack(spacing: 12) {
            HStack(spacing: 5) {
                ForEach(0..<12, id: \.self) { idx in
                    Capsule()
                        .fill(LinearGradient(colors: [primary, secondary], startPoint: .bottom, endPoint: .top))
                        .frame(width: 6, height: isTriggered ? CGFloat(18 + ((idx * 11) % 34)) : 12)
                }
            }
            Text(isTriggered ? L10n.string("micro.card.song_identified", language: viewModel.language) : L10n.string("micro.card.listening_spectrum", language: viewModel.language))
                .font(.caption.bold())
            if isTriggered {
                Text(L10n.string("micro.card.identified_track", language: viewModel.language))
                    .font(.caption2)
                    .foregroundStyle(primary)
            }
        }
        .padding(18)
        .frame(width: 256)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var spriteKitBumperView: some View {
        ZStack {
            SpriteKitPhysicsStageView(kind: .zeroGCrystalShatter, colors: colors, speed: isTriggered ? 1.6 : 0.7, isPlaying: true)
                .frame(width: 266, height: 186)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

            Text(isTriggered ? L10n.string("micro.card.physics_impulse", language: viewModel.language) : L10n.string("micro.card.elastic_collision", language: viewModel.language))
                .font(.caption.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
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
                    Text(L10n.string("micro.card.gate", language: viewModel.language)).font(.system(size: 8.5, design: .default)).foregroundStyle(.secondary)
                    Text("E14").font(.caption.bold())
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text(L10n.string("micro.card.seat", language: viewModel.language)).font(.system(size: 8.5, design: .default)).foregroundStyle(.secondary)
                    Text("02A").font(.caption.bold())
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("STATUS").font(.system(size: 8.5, design: .default)).foregroundStyle(.secondary)
                    Text(isTriggered ? L10n.string("micro.card.boarding", language: viewModel.language) : L10n.string("micro.card.on_time", language: viewModel.language)).font(.caption.bold()).foregroundStyle(.green)
                }
            }
        }
        .padding(18)
        .frame(width: 268)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .rotation3DEffect(.degrees(isTriggered ? 180 : 0), axis: (x: 0, y: 1, z: 0))
        .rotation3DEffect(.degrees(isTriggered ? 180 : 0), axis: (x: 0, y: 1, z: 0))
    }

    private var metalRippleCtaView: some View {
        ZStack {
            MetalShaderCanvasView(mode: .liquidGlassRefraction, colors: colors, speed: isTriggered ? 2.2 : 0.9, isPlaying: true)
                .frame(width: 256, height: 60)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.65), lineWidth: 1.5))

            Label(isTriggered ? L10n.string("micro.card.caustic_wave", language: viewModel.language) : L10n.string("micro.card.tap_ripple_gpu", language: viewModel.language), systemImage: "water.waves")
                .font(.caption.bold())
                .foregroundStyle(.white)
        }
        .scaleEffect(isTriggered ? 1.05 : 0.98)
    }

    private var gooeyFabMenuView: some View {
        ZStack {
            if isTriggered {
                ForEach(0..<4, id: \.self) { idx in
                    let angle = -Double.pi * (0.15 + Double(idx) * 0.23)
                    Circle()
                        .fill(LinearGradient(colors: [primary, secondary], startPoint: .top, endPoint: .bottom))
                        .frame(width: 44, height: 44)
                        .overlay(Image(systemName: ["wand.and.stars", "camera.fill", "square.and.arrow.up", "bookmark.fill"][idx]).foregroundStyle(.white).font(.caption))
                        .offset(x: cos(angle) * 78, y: sin(angle) * 78)
                }
            }
            Circle()
                .fill(primary)
                .frame(width: 60, height: 60)
                .overlay(Image(systemName: "plus").font(.title2.bold()).foregroundStyle(.white).rotationEffect(.degrees(isTriggered ? 135 : 0)))
        }
    }

    private var flipClockCounterView: some View {
        HStack(spacing: 10) {
            ForEach(isTriggered ? ["1", "0"] : ["0", "9"], id: \.self) { digit in
                Text(digit)
                    .font(.system(size: 38, weight: .black, design: .default))
                    .frame(width: 62, height: 82)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(Rectangle().fill(.black.opacity(0.25)).frame(height: 1.5))
            }
        }
    }

    private var liquidSwipeOnboardingView: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(isTriggered ? "02 / 03" : "01 / 03")
                    .font(.system(size: 10, weight: .bold, design: .default))
                    .foregroundStyle(primary)
                Spacer()
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title3)
                    .foregroundStyle(primary)
            }
            Text(L10n.string(isTriggered ? "micro.shaders_60fps" : "micro.card.adaptive_ds", language: viewModel.language))
                .font(.subheadline.bold())
            Text(L10n.string("micro.card.liquid_swipe_desc", language: viewModel.language))
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(width: 268)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }


    private var springWobbleCardView: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [primary, accent], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 64, height: 64)
                Image(systemName: isTriggered ? "bolt.fill" : "sparkles")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
            }
            .scaleEffect(x: isTriggered ? 1.18 : 0.94, y: isTriggered ? 0.86 : 1.04)
            .rotationEffect(.degrees(isTriggered ? -6 : 4))

            Text(L10n.string(isTriggered ? "micro.card.spring_pop" : "micro.card.spring_ready", language: viewModel.language))
                .font(.subheadline.bold())
            Text(L10n.string("micro.spring_values", language: viewModel.language))
                .font(.system(size: 10, design: .default))
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(width: 258)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(primary.opacity(0.45), lineWidth: 1.2))
        .offset(y: isTriggered ? -8 : 0)
    }

    private var riveStateMachineOrbView: some View {
        VStack(spacing: 12) {
            ZStack {
                ForEach(0..<3, id: \.self) { ring in
                    Circle()
                        .stroke(
                            AngularGradient(colors: [primary, secondary, accent, primary], center: .center),
                            lineWidth: isTriggered ? 4 : 2
                        )
                        .frame(width: CGFloat(66 + ring * 26), height: CGFloat(66 + ring * 26))
                        .rotationEffect(.degrees(isTriggered ? Double(ring + 1) * 120 : 0))
                }
                Circle()
                    .fill(isTriggered ? secondary : primary)
                    .frame(width: 48, height: 48)
                    .overlay(Image(systemName: isTriggered ? "play.fill" : "cpu").foregroundStyle(.white).bold())
            }
            Text(L10n.string(isTriggered ? "micro.state_active" : "micro.state_idle", language: viewModel.language))
                .font(.system(size: 11, weight: .bold, design: .default))
            Text(L10n.string("micro.card.state_machine", language: viewModel.language))
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(width: 262)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var cardFlipTransitionView: some View {
        VStack(spacing: 10) {
            HStack {
                Label(isTriggered ? L10n.string("micro.card.back_details", language: viewModel.language) : L10n.string("micro.card.front_gallery", language: viewModel.language), systemImage: "rectangle.portrait.on.rectangle.portrait.angled.fill")
                    .font(.system(size: 9.5, weight: .bold, design: .default))
                    .foregroundStyle(primary)
                Spacer()
            }
            Text(isTriggered ? "UIViewControllerAnimatedTransitioning" : L10n.string("micro.custom_flip", language: viewModel.language))
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(L10n.string("micro.card.flip_desc", language: viewModel.language))
                .font(.caption2)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .frame(width: 264, height: 146)
        .background(
            LinearGradient(colors: [primary.opacity(0.28), secondary.opacity(0.18)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.45), lineWidth: 1.2))
        .rotation3DEffect(.degrees(isTriggered ? 16 : -12), axis: (x: 0.15, y: 1.0, z: 0))
    }

    private var ramotionAnimatedTabView: some View {
        let items: [(String, String)] = [
            ("house.fill", "micro.card.tab_home"),
            ("flame.fill", "micro.card.tab_trending"),
            ("bell.fill", "micro.card.tab_alerts"),
            ("person.fill", "micro.card.tab_profile")
        ]
        return HStack(spacing: 14) {
            ForEach(0..<items.count, id: \.self) { idx in
                let active = (isTriggered ? 1 : 0) == idx
                VStack(spacing: 4) {
                    Image(systemName: items[idx].0)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(active ? primary : .secondary)
                        .rotationEffect(.degrees(active ? 18 : 0))
                        .scaleEffect(active ? 1.25 : 0.95)
                    Text(L10n.string(items[idx].1, language: viewModel.language))
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(active ? primary : .secondary)
                }
                .frame(width: 50, height: 48)
                .background(active ? primary.opacity(0.16) : Color.clear, in: RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var liquidBacksplashPillView: some View {
        ZStack {
            Circle()
                .fill(primary.opacity(0.28))
                .frame(width: isTriggered ? 185 : 150, height: isTriggered ? 140 : 165)
                .rotationEffect(.degrees(isTriggered ? 48 : 0))
            Circle()
                .fill(secondary.opacity(0.36))
                .frame(width: isTriggered ? 155 : 175, height: isTriggered ? 175 : 135)
                .rotationEffect(.degrees(isTriggered ? -65 : 15))
            Circle()
                .fill(LinearGradient(colors: [primary, secondary], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 132, height: 132)
            VStack(spacing: 2) {
                Text(L10n.string("micro.card.fluid_background", language: viewModel.language))
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                Text(L10n.string("micro.card.fluid_background", language: viewModel.language))
                    .font(.system(size: 9, design: .default))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }

    private var pathMorphShapeView: some View {
        VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: isTriggered ? 22 : 68, style: .continuous)
                .fill(LinearGradient(colors: [primary, accent], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: isTriggered ? 236 : 136, height: isTriggered ? 112 : 136)
                .overlay(
                    VStack(spacing: 4) {
                        Image(systemName: isTriggered ? "rectangle.roundedtop.fill" : "circle.hexagongrid.fill")
                            .font(.title2.bold())
                        Text(L10n.string(isTriggered ? "micro.rounded_path" : "micro.circle_path", language: viewModel.language))
                            .font(.caption2.bold())
                    }
                    .foregroundStyle(.white)
                )
            Text(L10n.string("micro.card.shape_morph", language: viewModel.language))
                .font(.system(size: 9.5, design: .default))
                .foregroundStyle(.secondary)
        }
    }

    private var vibrancyBlurStackView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LinearGradient(colors: [primary, secondary, accent], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 256, height: 154)

            VStack(alignment: .leading, spacing: 6) {
                Label("SystemChromeMaterial", systemImage: "square.2.layers.3d.top.filled")
                    .font(.caption.bold())
                Text(L10n.string("micro.vibrancy_layers", language: viewModel.language))
                    .font(.subheadline.bold())
                Text(L10n.string("micro.card.layered_blur", language: viewModel.language))
                    .font(.system(size: 9.5, design: .default))
                    .opacity(0.8)
            }
            .padding(16)
            .frame(width: 236)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.5), lineWidth: 1))
            .offset(y: isTriggered ? -14 : 6)
        }
    }

    private var foldingCellTicketView: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.string("micro.card.conf_ios", language: viewModel.language))
                        .font(.system(size: 9, weight: .bold, design: .default))
                        .foregroundStyle(primary)
                    Text(L10n.string("micro.card.vip_ticket", language: viewModel.language))
                        .font(.subheadline.bold())
                }
                Spacer()
                Image(systemName: isTriggered ? "chevron.up" : "chevron.down")
                    .font(.caption.bold())
            }
            .padding(14)
            .background(.ultraThinMaterial)

            if isTriggered {
                Divider()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.string("micro.card.date", language: viewModel.language)).font(.system(size: 8.5, design: .default)).foregroundStyle(.secondary)
                        Text(L10n.string("micro.card.date_val", language: viewModel.language)).font(.caption2.bold())
                    }
                    Spacer()
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.string("micro.card.code", language: viewModel.language)).font(.system(size: 8.5, design: .default)).foregroundStyle(.secondary)
                        Text("#CC-2026").font(.caption2.bold())
                    }
                }
                .padding(14)
                .background(primary.opacity(0.14))
            }
        }
        .frame(width: 266)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.35), lineWidth: 1))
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
            Text(isTriggered ? L10n.string("micro.card.hero_expanded", language: viewModel.language) : "Hero Thumbnail")
                .font(.caption.bold())
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var fluidTabIndicatorView: some View {
        let tabs = ["micro.card.tab_explore", "micro.card.tab_collection", "workspace.studio"]
        return VStack(spacing: 6) {
            HStack(spacing: 18) {
                ForEach(0..<tabs.count, id: \.self) { idx in
                    let active = (isTriggered ? 2 : 0) == idx
                    Text(L10n.string(tabs[idx], language: viewModel.language))
                        .font(.caption.bold())
                        .foregroundStyle(active ? primary : .secondary)
                }
            }
            ZStack(alignment: isTriggered ? .trailing : .leading) {
                Capsule()
                    .fill(.primary.opacity(0.12))
                    .frame(width: 210, height: 5)
                Capsule()
                    .fill(LinearGradient(colors: [primary, secondary], startPoint: .leading, endPoint: .trailing))
                    .frame(width: isTriggered ? 64 : 72, height: 5)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial, in: Capsule())
    }

}
