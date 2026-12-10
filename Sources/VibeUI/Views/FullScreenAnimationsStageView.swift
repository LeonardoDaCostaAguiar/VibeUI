import SwiftUI

struct FullScreenAnimationsStageView: View {
    @EnvironmentObject private var viewModel: StudioViewModel
    @State private var selectedCategory: FullScreenAnimationPreset.Category?
    @State private var selectedEngine: NativeEngineBadge?
    @State private var searchText: String = ""
    @State private var hoveredAnimationID: Int?

    private var filteredPresets: [FullScreenAnimationPreset] {
        FullScreenAnimationPreset.allPresets.filter { preset in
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
            HStack {
                Label(L10n.stageString("animations.library_title", language: viewModel.language), systemImage: "sparkles")
                    .font(.headline)
                Spacer()
            }
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    animationLibraryCatalog.frame(maxWidth: .infinity, maxHeight: .infinity)
                    iphonePreviewStage
                        .frame(width: 400)
                        .frame(maxHeight: .infinity)
                }
                .frame(maxHeight: .infinity)

                SwiftUICodeInspectorSection(
                    title: "\(L10n.stageString("animations.code_title", language: viewModel.language)) (#\(viewModel.selectedAnimation.id) • \(viewModel.selectedAnimation.title))",
                    subtitle: L10n.stageFormat("animations.code_subtitle", language: viewModel.language, viewModel.selectedAnimation.engine.rawValue),
                    code: viewModel.swiftUIAnimationCode,
                    copyButtonLabel: L10n.stageString("animations.copy_code", language: viewModel.language),
                    toastMessage: L10n.stageString("animations.toast_copied", language: viewModel.language),
                    maxCodeHeight: 165
                )
            }
        }
        .sensoryFeedback(.selection, trigger: viewModel.selectedAnimation.id)
        .onAppear {
            if let first = filteredPresets.first {
                viewModel.triggerAnimation(first)
            }
        }
    }

    private var iphonePreviewStage: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.stageString("preview.iphone18", language: viewModel.language))
                        .font(.headline)
                    Text("#\(viewModel.selectedAnimation.id) • \(viewModel.selectedAnimation.title)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
                Button {
                    viewModel.iphoneDarkWallpaper.toggle()
                } label: {
                    Image(systemName: viewModel.iphoneDarkWallpaper ? "moon.fill" : "sun.max.fill")
                        .font(.caption.bold())
                        .frame(width: 30, height: 30)
                        .background(.primary.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)

                Button {
                    if viewModel.isAnimationPlaying {
                        viewModel.isAnimationPlaying = false
                    } else {
                        viewModel.triggerAnimation()
                    }
                } label: {
                    Image(systemName: viewModel.isAnimationPlaying ? "pause.fill" : "play.fill")
                        .font(.caption.bold())
                        .frame(width: 30, height: 30)
                        .background(.primary.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
            }

            AdaptiveIPhone18Preview(isDarkScreen: viewModel.iphoneDarkWallpaper, showSystemOverlay: true) {
                ZStack {
                    if viewModel.project.useSolidBackground
                        && viewModel.selectedAnimation.kind != .taskProgress
                        && viewModel.selectedAnimation.kind != .taskCompletion {
                        ColorHexConverter.color(from: viewModel.project.customBackgroundHex)
                    } else {
                        activeAnimationRenderer
                            .id("\(viewModel.selectedAnimation.id)-\(viewModel.iphoneDarkWallpaper)-\(viewModel.animationTriggerID)")
                    }

                    VStack {
                        Spacer()
                        VStack(alignment: .leading, spacing: 5) {
                            HStack(spacing: 6) {
                                Label(viewModel.selectedAnimation.engine.rawValue.uppercased(), systemImage: viewModel.selectedAnimation.engine.symbolName)
                                    .font(.system(size: 8.5, weight: .bold, design: .default))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(WorkspaceColors.accent.opacity(0.45), in: Capsule())
                                    .foregroundStyle(WorkspaceColors.accentForeground)

                                Text(viewModel.selectedAnimation.category.localizedTitle(viewModel.language).uppercased())
                                    .font(.system(size: 8.5, weight: .bold, design: .default))
                                    .foregroundStyle(.white.opacity(0.75))
                                    .lineLimit(1)
                            }
                            Text(viewModel.selectedAnimation.title)
                                .font(.headline.bold())
                                .foregroundStyle(.white)
                            Text(viewModel.selectedAnimation.localizedSubtitle(viewModel.language))
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.85))
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(.white.opacity(0.28), lineWidth: 1)
                        )
                        .padding(.horizontal, 14)
                        .padding(.bottom, 26)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.triggerAnimation()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 10) {
                Image(systemName: "timer")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(L10n.stageString("animations.speed", language: viewModel.language))
                    .font(.caption.weight(.medium))
                Slider(value: $viewModel.animationDuration, in: 0.1...1.0, step: 0.1)
                Text(String(format: "%.1fs", viewModel.animationDuration))
                    .font(.system(.caption, design: .default))
                    .frame(width: 40, alignment: .trailing)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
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
    private var activeAnimationRenderer: some View {
        let preset = viewModel.selectedAnimation
        let speed = viewModel.animationSpeed
        let playing = viewModel.isAnimationPlaying
        let colors = viewModel.activeColors

        switch preset.engine {
        case .metalShader:
            let modeIndex = preset.nativeRendererIndex ?? 0
            MetalShaderCanvasView(
                mode: MetalShaderCanvasView.ShaderMode(rawValue: modeIndex) ?? .liquidGlassRefraction,
                colors: colors,
                speed: speed,
                isPlaying: playing
            )
        case .spriteKit:
            let sceneIndex = preset.nativeRendererIndex ?? 0
            SpriteKitPhysicsStageView(
                kind: SpriteKitPhysicsStageView.SceneKind(rawValue: sceneIndex) ?? .orbitalOrbs,
                colors: colors,
                speed: speed,
                isPlaying: playing
            )
        case .coreAnimation:
            let layerIndex = preset.nativeRendererIndex ?? 0
            if let layerPreset = CoreAnimationLayerStageView.LayerPreset(rawValue: layerIndex)
                ?? CoreAnimationLayerStageView.LayerPreset(rawValue: 0) {
                CoreAnimationLayerStageView(
                    preset: layerPreset,
                    colors: colors,
                    speed: speed,
                    isPlaying: playing
                )
            } else {
                FullScreenProceduralCanvas(
                    preset: preset,
                    colors: colors,
                    backgroundColor: viewModel.canvasBackgroundColor,
                    speed: speed,
                    isPlaying: playing
                )
            }
        case .realityKit:
            let spatialIndex = preset.nativeRendererIndex ?? 0
            RealityKitSpatialStageView(
                preset: RealityKitSpatialStageView.SpatialPreset(rawValue: spatialIndex) ?? .glassTorusKnot,
                colors: colors,
                speed: speed,
                isPlaying: playing
            )
        case .swiftUICanvas:
            if preset.kind == .taskProgress || preset.kind == .taskCompletion {
                UsefulTaskMotionPreview(
                    kind: preset.kind,
                    color: colors.first ?? .blue,
                    background: viewModel.canvasBackgroundColor,
                    speed: 1 / max(0.1, viewModel.animationDuration),
                    isPlaying: playing,
                    language: viewModel.language
                )
            } else {
                FullScreenProceduralCanvas(
                    preset: preset,
                    colors: colors,
                    backgroundColor: viewModel.canvasBackgroundColor,
                    speed: speed,
                    isPlaying: playing
                )
            }
        }
    }

    struct UsefulTaskMotionPreview: View {
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        let kind: FullScreenAnimationPreset.AnimationKind
        let color: Color
        let background: Color
        let speed: Double
        let isPlaying: Bool
        let language: AppLanguage

        var body: some View {
            TimelineView(.animation(paused: !isPlaying || reduceMotion)) { timeline in
                let phase = timeline.date.timeIntervalSinceReferenceDate * max(0.05, speed)
                let progress = reduceMotion ? 0.75 : phase.truncatingRemainder(dividingBy: 5) / 5
                let completed = reduceMotion || sin(phase) > 0
                ZStack {
                    background
                    VStack(spacing: 18) {
                        if kind == .taskProgress {
                            Image(systemName: "arrow.triangle.2.circlepath.icloud")
                                .font(.system(size: 38, weight: .medium))
                                .foregroundStyle(color)
                            Text(L10n.string("motion.sync", language: language)).font(.headline)
                            ProgressView(value: progress)
                                .tint(color)
                            Text(progress.formatted(.percent.precision(.fractionLength(0))))
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                        } else {
                            Image(systemName: completed ? "checkmark.circle.fill" : "circle.dotted")
                                .font(.system(size: 54))
                                .foregroundStyle(color)
                                .scaleEffect(completed && !reduceMotion ? 1.08 : 1)
                            Text(L10n.string(completed ? "motion.completed" : "motion.processing", language: language))
                                .font(.headline)
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: 235)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
                    .animation(reduceMotion ? nil : .spring(response: 1 / max(0.05, speed), dampingFraction: 0.75), value: completed)
                }
            }
        }
    }

    private var animationLibraryCatalog: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.stageString("animations.catalog_title", language: viewModel.language))
                        .font(.title3.bold())
                    Text(L10n.stageString("animations.catalog_subtitle", language: viewModel.language))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    TextField(L10n.stageString("animations.search", language: viewModel.language), text: $searchText)
                        .textFieldStyle(.plain)
                        .font(.caption)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .frame(width: 220)
                .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    engineChip(title: L10n.stageString("animations.all_engines", language: viewModel.language), engine: nil)
                    ForEach(NativeEngineBadge.allCases) { engine in
                        engineChip(title: engine.rawValue, engine: engine)
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    categoryChip(title: L10n.stageString("animations.all_categories", language: viewModel.language), category: nil)
                    ForEach(FullScreenAnimationPreset.Category.allCases) { category in
                        categoryChip(title: category.localizedTitle(viewModel.language), category: category)
                    }
                }
            }

            ScrollView(.vertical, showsIndicators: true) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 220, maximum: 300), spacing: 10)], spacing: 10) {
                    ForEach(filteredPresets) { preset in
                        animationCard(preset)
                    }
                }
                .padding(.trailing, 4)
                .padding([.top, .leading], 8)
            }
            .accessibilityIdentifier("animations.catalog.scroll")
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

    private func categoryChip(title: String, category: FullScreenAnimationPreset.Category?) -> some View {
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

    private func animationCard(_ preset: FullScreenAnimationPreset) -> some View {
        let isSelected = viewModel.selectedAnimation.id == preset.id
        return Button {
            withAnimation(.easeInOut(duration: viewModel.animationDuration)) {
                viewModel.triggerAnimation(preset)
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
            .scaleEffect(hoveredAnimationID == preset.id ? 1.012 : 1)
            .shadow(color: isSelected ? WorkspaceColors.accent.opacity(0.13) : .clear, radius: 12, y: 5)
        }
        .buttonStyle(MotionPressButtonStyle())
        .accessibilityIdentifier("animations.preset.\(preset.id)")
        .onHover { hovering in
            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                hoveredAnimationID = hovering ? preset.id : nil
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

    struct FullScreenProceduralCanvas: View {
        let preset: FullScreenAnimationPreset
        let colors: [Color]
        let backgroundColor: Color
        let speed: Double
        let isPlaying: Bool

        var body: some View {
            TimelineView(.animation(paused: !isPlaying)) { timeline in
                let clampedSpeed: Double = max(0.05, speed)
                let elapsed: TimeInterval = timeline.date.timeIntervalSinceReferenceDate
                let time: Double = elapsed * clampedSpeed
                Canvas { context, size in
                    drawPreview(in: &context, size: size, time: time)
                }
            }
        }

        private func drawPreview(in context: inout GraphicsContext, size: CGSize, time: Double) {
            let palette: [Color] = colors.isEmpty ? [.blue, .cyan, .purple, .orange] : colors
            let fullRect = CGRect(origin: .zero, size: size)
            context.fill(Path(fullRect), with: .color(backgroundColor))

            if (86...90).contains(preset.id) {
                drawUtilityMotion(in: &context, size: size, time: time, palette: palette)
                return
            }

            let phase: Double = Double(preset.kind.rawValue) * 0.75
            let variation = preset.kind.rawValue
            switch preset.category {
            case .aurora:
                drawAuroraCurtains(in: &context, size: size, time: time, phase: phase, variation: variation, palette: palette)
            case .mesh:
                drawFluidMesh(in: &context, size: size, time: time, phase: phase, variation: variation, palette: palette)
            case .kinetic:
                drawKineticOrbit(in: &context, size: size, time: time, phase: phase, variation: variation, palette: palette)
            case .particles:
                drawParticleField(in: &context, size: size, time: time, phase: phase, variation: variation, palette: palette)
            case .metalShaders, .spriteKitPhysics, .coreAnimation, .realityKit3D:
                drawFluidMesh(in: &context, size: size, time: time, phase: phase, variation: variation, palette: palette)
            }
        }

        private func drawUtilityMotion(
            in context: inout GraphicsContext,
            size: CGSize,
            time: Double,
            palette: [Color]
        ) {
            let centerY = size.height * 0.5
            let accent = palette[0]
            let secondary = palette[1 % palette.count]
            let third = palette[2 % palette.count]
            let panel = CGRect(x: size.width * 0.12, y: centerY - 92, width: size.width * 0.76, height: 184)
            context.fill(Path(roundedRect: panel, cornerRadius: 22), with: .color(.white.opacity(0.08)))
            context.stroke(Path(roundedRect: panel, cornerRadius: 22), with: .color(.white.opacity(0.18)), lineWidth: 1)

            switch preset.kind {
            case .canvasReadingProgress:
                let fraction = 0.16 + (sin(time * 0.55) * 0.5 + 0.5) * 0.78
                drawTrack(in: &context, rect: CGRect(x: panel.minX + 24, y: centerY - 18, width: panel.width - 48, height: 8), fraction: fraction, color: accent)
                drawTextLine(in: &context, from: CGPoint(x: panel.minX + 24, y: centerY - 42), to: CGPoint(x: panel.maxX - 56, y: centerY - 42), color: .white.opacity(0.78), width: 7)
                drawTextLine(in: &context, from: CGPoint(x: panel.minX + 24, y: centerY + 10), to: CGPoint(x: panel.maxX - 42, y: centerY + 10), color: .white.opacity(0.38), width: 5)
                drawTextLine(in: &context, from: CGPoint(x: panel.minX + 24, y: centerY + 30), to: CGPoint(x: panel.maxX - 70, y: centerY + 30), color: .white.opacity(0.38), width: 5)
            case .canvasWorkflowSteps:
                let step = Int(time * 0.42) % 4
                let y = centerY - 34
                var connector = Path()
                connector.move(to: CGPoint(x: panel.minX + 34, y: y))
                connector.addLine(to: CGPoint(x: panel.maxX - 34, y: y))
                context.stroke(connector, with: .color(.white.opacity(0.25)), lineWidth: 3)
                for index in 0..<4 {
                    let point = CGPoint(x: panel.minX + 34 + CGFloat(index) * (panel.width - 68) / 3, y: y)
                    let completed = index <= step
                    let radius: CGFloat = index == step ? 13 : 10
                    let dot = Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
                    context.fill(dot, with: .color(completed ? accent : .white.opacity(0.22)))
                    context.stroke(dot, with: .color(.white.opacity(0.8)), lineWidth: 1.5)
                    drawTextLine(in: &context, from: CGPoint(x: point.x - 18, y: y + 34), to: CGPoint(x: point.x + 18, y: y + 34), color: completed ? .white.opacity(0.8) : .white.opacity(0.3), width: 4)
                }
            case .canvasTimelineScrub:
                let fraction = time.truncatingRemainder(dividingBy: 8) / 8
                let track = CGRect(x: panel.minX + 26, y: centerY - 5, width: panel.width - 52, height: 5)
                drawTrack(in: &context, rect: track, fraction: fraction, color: accent)
                for index in 0..<5 {
                    let point = CGPoint(x: track.minX + CGFloat(index) * track.width / 4, y: track.midY)
                    let marker = Path(ellipseIn: CGRect(x: point.x - 3, y: point.y - 3, width: 6, height: 6))
                    context.fill(marker, with: .color(.white.opacity(0.7)))
                }
                let thumbX = track.minX + track.width * fraction
                let thumb = Path(ellipseIn: CGRect(x: thumbX - 10, y: track.midY - 10, width: 20, height: 20))
                context.fill(thumb, with: .color(.white))
                drawTextLine(in: &context, from: CGPoint(x: panel.minX + 28, y: centerY - 34), to: CGPoint(x: panel.minX + 94, y: centerY - 34), color: .white.opacity(0.65), width: 5)
                drawTextLine(in: &context, from: CGPoint(x: panel.maxX - 92, y: centerY - 34), to: CGPoint(x: panel.maxX - 28, y: centerY - 34), color: .white.opacity(0.65), width: 5)
            case .canvasPermissionStatus:
                let active = Int(time * 0.6) % 3
                for index in 0..<3 {
                    let row = CGRect(x: panel.minX + 20, y: centerY - 54 + CGFloat(index) * 46, width: panel.width - 40, height: 34)
                    context.fill(Path(roundedRect: row, cornerRadius: 10), with: .color(.white.opacity(index == active ? 0.13 : 0.05)))
                    let status = CGRect(x: row.minX + 9, y: row.midY - 6, width: 12, height: 12)
                    context.fill(Path(ellipseIn: status), with: .color([accent, secondary, third][index].opacity(index <= active ? 0.9 : 0.4)))
                    drawTextLine(in: &context, from: CGPoint(x: row.minX + 32, y: row.midY), to: CGPoint(x: row.maxX - 40, y: row.midY), color: .white.opacity(index <= active ? 0.7 : 0.3), width: 5)
                    if index < active {
                        var check = Path()
                        check.move(to: CGPoint(x: row.maxX - 25, y: row.midY))
                        check.addLine(to: CGPoint(x: row.maxX - 21, y: row.midY + 4))
                        check.addLine(to: CGPoint(x: row.maxX - 14, y: row.midY - 5))
                        context.stroke(check, with: .color(.white.opacity(0.85)), style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
                    }
                }
            case .canvasPagination:
                let active = Int(time * 0.5) % 5
                let gap: CGFloat = 38
                for index in 0..<5 {
                    let point = CGPoint(x: size.width * 0.5 + (CGFloat(index) - 2) * gap, y: centerY)
                    let diameter: CGFloat = index == active ? 24 : 14
                    let dot = Path(ellipseIn: CGRect(x: point.x - diameter / 2, y: point.y - diameter / 2, width: diameter, height: diameter))
                    context.fill(dot, with: .color(index == active ? accent : .white.opacity(0.3)))
                }
                let haloCenter = CGPoint(x: size.width * 0.5 + (CGFloat(active) - 2) * gap, y: centerY)
                let halo = Path(ellipseIn: CGRect(x: haloCenter.x - 20, y: haloCenter.y - 20, width: 40, height: 40))
                context.stroke(halo, with: .color(accent.opacity(0.38)), lineWidth: 1.5)
            default:
                break
            }
        }

        private func drawTrack(in context: inout GraphicsContext, rect: CGRect, fraction: Double, color: Color) {
            context.fill(Path(roundedRect: rect, cornerRadius: rect.height / 2), with: .color(.white.opacity(0.16)))
            let filled = CGRect(x: rect.minX, y: rect.minY, width: max(rect.height, rect.width * fraction), height: rect.height)
            context.fill(Path(roundedRect: filled, cornerRadius: rect.height / 2), with: .color(color))
        }

        private func drawTextLine(in context: inout GraphicsContext, from start: CGPoint, to end: CGPoint, color: Color, width: CGFloat) {
            var line = Path()
            line.move(to: start)
            line.addLine(to: end)
            context.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
        }

        private func drawAuroraCurtains(
            in context: inout GraphicsContext,
            size: CGSize,
            time: Double,
            phase: Double,
            variation: Int,
            palette: [Color]
        ) {
            let ribbonCount = 5 + variation % 5
            let ribbonWidth = size.width / CGFloat(ribbonCount)
            for index in 0..<ribbonCount {
                let offset = CGFloat(index) * ribbonWidth
                let sway = CGFloat(sin(time * (0.55 + Double(variation % 5) * 0.08) + Double(index) * 0.55 + phase)) * size.width * 0.08
                var ribbon = Path()
                ribbon.move(to: CGPoint(x: offset, y: size.height))
                ribbon.addLine(to: CGPoint(x: offset, y: size.height * 0.22))
                ribbon.addCurve(
                    to: CGPoint(x: offset + ribbonWidth, y: size.height * 0.22),
                    control1: CGPoint(x: offset + ribbonWidth * 0.35 + sway, y: -size.height * 0.08),
                    control2: CGPoint(x: offset + ribbonWidth * 0.7 - sway, y: size.height * 0.58)
                )
                ribbon.addLine(to: CGPoint(x: offset + ribbonWidth, y: size.height))
                ribbon.closeSubpath()
                let color = palette[index % palette.count]
                context.fill(
                    ribbon,
                    with: .linearGradient(
                        Gradient(colors: [color.opacity(0.02), color.opacity(0.42), color.opacity(0.03)]),
                        startPoint: CGPoint(x: offset, y: size.height),
                        endPoint: CGPoint(x: offset + ribbonWidth, y: 0)
                    )
                )
                context.stroke(
                    ribbon,
                    with: .color(color.opacity(0.65)),
                    lineWidth: 1.5
                )
            }
        }

        private func drawFluidMesh(
            in context: inout GraphicsContext,
            size: CGSize,
            time: Double,
            phase: Double,
            variation: Int,
            palette: [Color]
        ) {
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
            let orbCount = 3 + variation % 5
            for index in 0..<orbCount {
                let step = Double(index)
                let angle = time * (0.32 + step * 0.07) + phase + step * (.pi * 2 / Double(orbCount))
                let spread = min(size.width, size.height) * 0.2
                let radius = min(size.width, size.height) * (0.12 + Double((index + variation) % 4) * 0.035)
                let orbCenter = CGPoint(
                    x: center.x + CGFloat(cos(angle)) * spread,
                    y: center.y + CGFloat(sin(angle * 0.8)) * spread
                )
                let rect = CGRect(
                    x: orbCenter.x - radius,
                    y: orbCenter.y - radius,
                    width: radius * 2,
                    height: radius * 2
                )
                context.fill(
                    Path(ellipseIn: rect),
                    with: .radialGradient(
                        Gradient(colors: [palette[index % palette.count].opacity(0.72), palette[index % palette.count].opacity(0.02)]),
                        center: orbCenter,
                        startRadius: 1,
                        endRadius: radius
                    )
                )
            }
        }

        private func drawKineticOrbit(
            in context: inout GraphicsContext,
            size: CGSize,
            time: Double,
            phase: Double,
            variation: Int,
            palette: [Color]
        ) {
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
            let ringCount = 3 + variation % 5
            for index in 0..<ringCount {
                let radius = min(size.width, size.height) * (0.13 + Double(index) * 0.09)
                let rect = CGRect(
                    x: center.x - radius,
                    y: center.y - radius * 0.72,
                    width: radius * 2,
                    height: radius * 1.44
                )
                let rotation = phase * 0.15 + time * (index.isMultiple(of: 2) ? 0.12 : -0.09)
                let orbit = Path(ellipseIn: rect)
                    .applying(CGAffineTransform(translationX: -center.x, y: -center.y))
                    .applying(CGAffineTransform(rotationAngle: rotation))
                    .applying(CGAffineTransform(translationX: center.x, y: center.y))
                context.stroke(
                    orbit,
                    with: .color(palette[index % palette.count].opacity(0.82)),
                    lineWidth: index == 0 ? 2.5 : 1.5
                )
                let angle = time * (index.isMultiple(of: 2) ? 0.7 : -0.55) + phase + Double(index)
                let marker = CGPoint(
                    x: center.x + cos(angle) * radius,
                    y: center.y + sin(angle) * radius * 0.72
                )
                let markerRadius: CGFloat = 4 + CGFloat(index % 2) * 2
                context.fill(
                    Path(ellipseIn: CGRect(x: marker.x - markerRadius, y: marker.y - markerRadius, width: markerRadius * 2, height: markerRadius * 2)),
                    with: .color(palette[index % palette.count])
                )
            }
        }

        private func drawParticleField(
            in context: inout GraphicsContext,
            size: CGSize,
            time: Double,
            phase: Double,
            variation: Int,
            palette: [Color]
        ) {
            let particleCount = 20 + variation % 25
            for index in 0..<particleCount {
                let seed = Double(index) * 12.9898 + phase
                let x = (sin(seed) * 0.5 + 0.5) * size.width
                let drift = (time * (8 + Double(index % 7) * 3)).truncatingRemainder(dividingBy: max(1, size.height))
                let y = (cos(seed * 1.37) * 0.5 + 0.5) * size.height + drift
                let radius = CGFloat(1.5 + Double(index % 4) * 0.8)
                let rect = CGRect(x: x, y: y.truncatingRemainder(dividingBy: size.height), width: radius * 2, height: radius * 2)
                context.fill(
                    Path(ellipseIn: rect),
                    with: .color(palette[index % palette.count].opacity(0.45 + Double(index % 5) * 0.1))
                )
            }
        }
    }
}

