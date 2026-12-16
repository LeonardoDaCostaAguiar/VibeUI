import SwiftUI
import AppKit
import MetalKit
import SpriteKit
import QuartzCore
import SceneKit

enum NativeEngineBadge: String, CaseIterable, Codable, Identifiable {
    case swiftUICanvas = "SwiftUI Canvas"
    case coreAnimation = "Core Animation"
    case metalShader = "Metal GPU"
    case spriteKit = "SpriteKit Physics"
    case realityKit = "SceneKit 3D"

    var id: String { rawValue }

    func localizedTitle(language: AppLanguage) -> String {
        switch self {
        case .swiftUICanvas:
            return L10n.string("engine.swiftui_canvas", language: language)
        case .coreAnimation:
            return L10n.string("engine.core_animation", language: language)
        case .metalShader:
            return L10n.string("engine.metal", language: language)
        case .spriteKit:
            return L10n.string("engine.spritekit", language: language)
        case .realityKit:
            return L10n.string("engine.realitykit", language: language)
        }
    }

    var symbolName: String {
        switch self {
        case .swiftUICanvas: return "paintbrush.pointed.fill"
        case .coreAnimation: return "square.stack.3d.forward.dottedline.fill"
        case .metalShader: return "cpu.fill"
        case .spriteKit: return "sparkles.rectangle.stack.fill"
        case .realityKit: return "cube.transparent.fill"
        }
    }
}

private func hexSignature(for colors: [Color]) -> String {
    let source = colors.isEmpty ? [Color.blue, .cyan, .purple, .orange] : colors
    return source.map { color in
        guard let ns = NSColor(color).usingColorSpace(.sRGB) else { return "?" }
        return ColorHexConverter.hex(r: Double(ns.redComponent), g: Double(ns.greenComponent), b: Double(ns.blueComponent))
    }.joined(separator: "|")
}

struct MetalShaderCanvasView: NSViewRepresentable {
    enum ShaderMode: Int {
        case liquidGlassRefraction = 0
        case plasmaIridescence = 1
        case holographicFoil = 2
        case raymarchedMetaballs = 3
        case magneticAuroraFlow = 4
        case crystalCausticPrism = 5
        case volumetricNebula = 6
        case chromaticTesseract = 7
        case curlFluidTurbulence = 8
        case supernovaHorizon = 9
    }

    let mode: ShaderMode
    let colors: [Color]
    let speed: Double
    let isPlaying: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var effectiveIsPlaying: Bool { isPlaying && !reduceMotion }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> MTKView {
        let mtkView = InteractiveMTKView()
        mtkView.device = MTLCreateSystemDefaultDevice()
        mtkView.clearColor = MTLClearColor(red: 0.04, green: 0.05, blue: 0.08, alpha: 1.0)
        mtkView.colorPixelFormat = .bgra8Unorm
        mtkView.framebufferOnly = false
        mtkView.enableSetNeedsDisplay = false
        mtkView.isPaused = !effectiveIsPlaying
        mtkView.preferredFramesPerSecond = 30
        mtkView.delegate = context.coordinator
        mtkView.onPointerMove = { pt in
            context.coordinator.pointer = pt
        }
        context.coordinator.setupPipeline(device: mtkView.device)
        context.coordinator.refreshColors()
        return mtkView
    }

    func updateNSView(_ nsView: MTKView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.refreshColors()
        nsView.isPaused = !effectiveIsPlaying
    }

    final class InteractiveMTKView: MTKView {
        var onPointerMove: ((SIMD2<Float>) -> Void)?

        override func mouseDown(with event: NSEvent) {
            updatePointer(with: event)
        }

        override func mouseDragged(with event: NSEvent) {
            updatePointer(with: event)
        }

        private func updatePointer(with event: NSEvent) {
            let loc = convert(event.locationInWindow, from: nil)
            let nx = Float(max(0.0, min(1.0, loc.x / max(1.0, bounds.width))))
            let ny = Float(max(0.0, min(1.0, loc.y / max(1.0, bounds.height))))
            onPointerMove?(SIMD2<Float>(nx, ny))
        }
    }

    final class Coordinator: NSObject, MTKViewDelegate {
        var parent: MetalShaderCanvasView
        var pointer: SIMD2<Float> = SIMD2<Float>(0.5, 0.5)
        private var commandQueue: MTLCommandQueue?
        private var pipelineState: MTLRenderPipelineState?
        private var accumulatedTime: Double = 0
        private var lastFrameTime: CFAbsoluteTime = CFAbsoluteTimeGetCurrent()
        private var cachedColors: [SIMD4<Float>] = []
        private static let fallbackColors: [SIMD4<Float>] = [
            SIMD4<Float>(0, 0, 1, 1),
            SIMD4<Float>(0, 1, 1, 1),
            SIMD4<Float>(0.5, 0, 0.5, 1),
            SIMD4<Float>(1, 0.5, 0, 1)
        ]
        private static let pipelineCacheLock = NSLock()
        nonisolated(unsafe) private static var sharedPipelines: [ObjectIdentifier: MTLRenderPipelineState] = [:]

        struct Uniforms {
            var time: Float
            var mode: Float
            var aspect: Float
            var pointerX: Float
            var pointerY: Float
            var pad0: Float
            var pad1: Float
            var pad2: Float
            var color0: SIMD4<Float>
            var color1: SIMD4<Float>
            var color2: SIMD4<Float>
            var color3: SIMD4<Float>
        }

        init(_ parent: MetalShaderCanvasView) {
            self.parent = parent
            super.init()
        }

        func setupPipeline(device: MTLDevice?) {
            guard let device else { return }
            commandQueue = device.makeCommandQueue()

            let deviceID = ObjectIdentifier(device as AnyObject)
            Self.pipelineCacheLock.lock()
            let cached = Self.sharedPipelines[deviceID]
            Self.pipelineCacheLock.unlock()
            if let cached {
                pipelineState = cached
                return
            }

            let shaderSource = """
            #include <metal_stdlib>
            using namespace metal;

            struct VertexOut {
                float4 position [[position]];
                float2 uv;
            };

            struct Uniforms {
                float time;
                float mode;
                float aspect;
                float pointerX;
                float pointerY;
                float pad0;
                float pad1;
                float pad2;
                float4 color0;
                float4 color1;
                float4 color2;
                float4 color3;
            };

            vertex VertexOut vertex_main(uint vid [[vertex_id]]) {
                float2 positions[6] = {
                    float2(-1.0, -1.0), float2( 1.0, -1.0), float2(-1.0,  1.0),
                    float2(-1.0,  1.0), float2( 1.0, -1.0), float2( 1.0,  1.0)
                };
                VertexOut out;
                out.position = float4(positions[vid], 0.0, 1.0);
                out.uv = positions[vid] * 0.5 + 0.5;
                return out;
            }

            float hash21(float2 p) {
                p = fract(p * float2(123.34, 456.21));
                p += dot(p, p + 45.32);
                return fract(p.x * p.y);
            }

            float noise(float2 p) {
                float2 i = floor(p);
                float2 f = fract(p);
                float2 u = f * f * (3.0 - 2.0 * f);
                float a = hash21(i);
                float b = hash21(i + float2(1.0, 0.0));
                float c = hash21(i + float2(0.0, 1.0));
                float d = hash21(i + float2(1.0, 1.0));
                return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
            }

            float fbm(float2 p) {
                float v = 0.0;
                float amp = 0.5;
                for (int i = 0; i < 5; i++) {
                    v += amp * noise(p);
                    p = p * 2.03 + float2(1.7, 9.2);
                    amp *= 0.5;
                }
                return v;
            }

            float2 rot2(float2 p, float a) {
                float c = cos(a);
                float s = sin(a);
                return float2(p.x * c - p.y * s, p.x * s + p.y * c);
            }

            float sdBox(float3 p, float3 b) {
                float3 q = abs(p) - b;
                return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0);
            }

            fragment float4 fragment_main(VertexOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
                float2 uv = in.uv;
                float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
                float2 ptr = (float2(u.pointerX, u.pointerY) - 0.5) * float2(u.aspect, 1.0);
                float t = u.time;
                int m = int(u.mode + 0.5);

                float3 c0 = u.color0.rgb;
                float3 c1 = u.color1.rgb;
                float3 c2 = u.color2.rgb;
                float3 c3 = u.color3.rgb;
                float3 col = float3(0.04, 0.05, 0.08);

                if (m == 0) {
                    float distPtr = length(p - ptr);
                    float ripple = sin(distPtr * 26.0 - t * 4.5) * exp(-distPtr * 3.2) * 0.08;
                    float2 warped = p + normalize(p - ptr + 0.001) * ripple;
                    float2 q = float2(fbm(warped * 2.3 + t * 0.25), fbm(warped * 2.3 - t * 0.20));
                    float2 r = float2(fbm(warped * 3.1 + 3.6 * q + t * 0.18), fbm(warped * 3.1 + 2.9 * q - t * 0.15));
                    float f = fbm(warped * 2.6 + r);
                    float fresnel = pow(1.0 - saturate(length(p) * 1.12), 2.2);
                    float spec = pow(saturate(dot(normalize(float3(r - 0.5, 0.42)), normalize(float3(0.4, 0.6, 0.8)))), 16.0);
                    col = mix(c0, c1, saturate(f * 1.35));
                    col = mix(col, c2, saturate(length(q) * 0.9));
                    col += c3 * spec * 0.95 + float3(0.24) * fresnel * spec;
                } else if (m == 1) {
                    float angle = atan2(p.y, p.x);
                    float rad = length(p);
                    float wave = sin(rad * 14.0 - t * 2.6 + sin(angle * 5.0 + t) * 1.9);
                    float band = 0.5 + 0.5 * cos(wave * 2.4);
                    col = mix(c0, c1, 0.5 + 0.5 * sin(wave + t));
                    col = mix(col, c2, 0.5 + 0.5 * cos(wave * 1.5 - t * 0.8));
                    col += c3 * pow(saturate(band), 3.5) * 0.65;
                } else if (m == 2) {
                    float diag = dot(p, float2(0.75, 0.85)) * 6.5 + t * 1.5;
                    float micro = sin(p.x * 32.0 + t) * cos(p.y * 32.0 - t) * 0.38;
                    float shift = fract((diag + micro) * 0.25);
                    float3 irid = mix(mix(c0, c1, smoothstep(0.0, 0.33, shift)), mix(c2, c3, smoothstep(0.33, 0.85, shift)), step(0.33, shift));
                    float sheen = pow(saturate(1.0 - abs(sin(diag * 0.85))), 6.0);
                    col = irid * (0.8 + 0.48 * sheen) + float3(0.28) * sheen;
                } else if (m == 3) {
                    float field = 0.0;
                    for (int i = 0; i < 6; i++) {
                        float fi = float(i);
                        float2 center = (i == 0)
                            ? ptr
                            : float2(sin(t * (0.7 + fi * 0.13) + fi * 1.7) * 0.24, cos(t * (0.6 + fi * 0.11) + fi * 2.3) * 0.36);
                        float d = length(p - center) + 0.038;
                        field += 0.044 / (d * d);
                    }
                    float blob = smoothstep(0.95, 1.32, field);
                    float rim = smoothstep(0.86, 1.05, field) - smoothstep(1.05, 1.30, field);
                    float3 bg = mix(c0 * 0.20, c1 * 0.26, uv.y);
                    float3 liquid = mix(c1, c2, saturate(field * 0.36));
                    col = mix(bg, liquid, blob) + c3 * rim * 1.25;
                } else if (m == 4) {
                    float curtain = sin(p.x * 5.8 + t * 1.15 + fbm(p * 3.2 + t * 0.3) * 3.2);
                    float vertical = exp(-abs(p.y - curtain * 0.22) * 4.0);
                    float ribbon2 = exp(-abs(p.y + curtain * 0.18 - 0.16) * 4.8);
                    col = mix(c0 * 0.14, c1, vertical * 0.95) + c2 * ribbon2 * 0.8 + c3 * pow(vertical, 3.0) * 0.55;
                } else if (m == 5) {
                    float2 g = p * 4.8;
                    float v1 = sin(g.x + t) + cos(g.y - t * 0.85);
                    float v2 = sin((g.x + g.y) * 0.85 - t * 1.25);
                    float caustic = pow(saturate(1.0 - abs(v1 + v2) * 0.44), 3.0);
                    col = mix(c0 * 0.32, c1, uv.y) + mix(c2, c3, caustic) * caustic * 1.05;
                } else if (m == 6) {
                    float3 ro = float3(0.0, 0.0, t * 0.45);
                    float3 rd = normalize(float3(p, 1.15));
                    rd.xy = rot2(rd.xy, t * 0.12);
                    float acc = 0.0;
                    float3 nebulaCol = float3(0.0);
                    for (int i = 0; i < 14; i++) {
                        float fi = float(i) * 0.18;
                        float3 pos = ro + rd * (0.6 + fi * 2.2);
                        float d = fbm(pos.xy * 1.8 + pos.z * 0.7);
                        float glow = smoothstep(0.42, 0.88, d);
                        float3 tint = mix(c0, mix(c1, c2, sin(fi * 3.0 + t) * 0.5 + 0.5), d);
                        nebulaCol += tint * glow * 0.14;
                        acc += glow * 0.08;
                    }
                    float star = pow(hash21(floor(uv * 240.0)), 26.0) * (0.5 + 0.5 * sin(t * 4.0 + uv.x * 40.0));
                    col = nebulaCol + c3 * acc * 0.35 + float3(star);
                } else if (m == 7) {
                    float3 accum = float3(0.0);
                    for (int ch = 0; ch < 3; ch++) {
                        float shift = (float(ch) - 1.0) * 0.018;
                        float2 cp = p + float2(shift, -shift * 0.5);
                        float3 ro = float3(0.0, 0.0, -2.4);
                        float3 rd = normalize(float3(cp, 1.35));
                        float dist = 0.0;
                        float glow = 0.0;
                        for (int step = 0; step < 24; step++) {
                            float3 q = ro + rd * dist;
                            q.xz = rot2(q.xz, t * 0.85);
                            q.xy = rot2(q.xy, t * 0.55);
                            float boxOuter = abs(sdBox(q, float3(0.56))) - 0.015;
                            float boxInner = abs(sdBox(q, float3(0.28))) - 0.012;
                            float d = min(boxOuter, boxInner);
                            glow += 0.014 / (abs(d) + 0.022);
                            dist += max(0.04, d * 0.65);
                        }
                        float3 baseTint = (ch == 0) ? c0 : ((ch == 1) ? c1 : c2);
                        accum += baseTint * glow * 0.28;
                    }
                    col = accum + c3 * 0.08;
                } else if (m == 8) {
                    float2 q = p * 2.2;
                    for (int i = 0; i < 4; i++) {
                        float fi = float(i) + 1.0;
                        q += 0.32 / fi * float2(
                            sin(fi * q.y + t * 1.2 + 0.3 * fi),
                            cos(fi * q.x + t * 1.1 + 0.5 * fi)
                        );
                    }
                    float rib = 0.5 + 0.5 * sin(q.x * 3.0 + q.y * 2.5);
                    float rib2 = 0.5 + 0.5 * cos(q.y * 3.5 - t);
                    col = mix(c0, c1, rib);
                    col = mix(col, c2, rib2 * 0.75);
                    col += c3 * pow(rib * rib2, 3.0) * 0.85;
                } else {
                    float r = length(p);
                    float a = atan2(p.y, p.x);
                    float disk = exp(-abs(r - 0.24) * 18.0);
                    float swirl = sin(a * 4.0 - t * 3.2 + 2.4 / (r + 0.08));
                    float jets = exp(-abs(p.x) * 26.0) * exp(-abs(p.y) * 2.2);
                    float horizon = smoothstep(0.11, 0.14, r);
                    float3 glowCol = mix(c1, c2, 0.5 + 0.5 * swirl) * disk * 1.35;
                    glowCol += c3 * jets * 0.85 + c0 * (0.045 / (r + 0.05));
                    col = glowCol * horizon;
                }

                return float4(saturate(col), 1.0);
            }
            """

            do {
                let library = try device.makeLibrary(source: shaderSource, options: nil)
                let descriptor = MTLRenderPipelineDescriptor()
                descriptor.vertexFunction = library.makeFunction(name: "vertex_main")
                descriptor.fragmentFunction = library.makeFunction(name: "fragment_main")
                descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
                let state = try device.makeRenderPipelineState(descriptor: descriptor)
                pipelineState = state
                Self.pipelineCacheLock.lock()
                Self.sharedPipelines[deviceID] = state
                Self.pipelineCacheLock.unlock()
            } catch {
                pipelineState = nil
            }
        }

        func refreshColors() {
            let source = parent.colors.isEmpty ? [Color.blue, .cyan, .purple, .orange] : parent.colors
            cachedColors = (0..<4).map { index in
                simdColor(source[index % source.count])
            }
        }

        private func simdColor(_ color: Color) -> SIMD4<Float> {
            let ns = NSColor(color).usingColorSpace(.sRGB) ?? NSColor.systemBlue
            return SIMD4<Float>(Float(ns.redComponent), Float(ns.greenComponent), Float(ns.blueComponent), 1.0)
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

        func draw(in view: MTKView) {
            guard let pipelineState,
                  let commandQueue,
                  let drawable = view.currentDrawable,
                  let passDescriptor = view.currentRenderPassDescriptor else { return }

            let now = CFAbsoluteTimeGetCurrent()
            let dt = min(0.05, now - lastFrameTime)
            lastFrameTime = now
            if parent.effectiveIsPlaying {
                accumulatedTime += dt * max(0.1, parent.speed)
            }

            let aspect = Float(max(1.0, view.drawableSize.width) / max(1.0, view.drawableSize.height))
            let cols = cachedColors.count == 4 ? cachedColors : Self.fallbackColors

            var uniforms = Uniforms(
                time: Float(accumulatedTime),
                mode: Float(parent.mode.rawValue),
                aspect: aspect,
                pointerX: pointer.x,
                pointerY: pointer.y,
                pad0: 0,
                pad1: 0,
                pad2: 0,
                color0: cols[0],
                color1: cols[1],
                color2: cols[2],
                color3: cols[3]
            )

            guard let commandBuffer = commandQueue.makeCommandBuffer(),
                  let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: passDescriptor) else { return }

            encoder.setRenderPipelineState(pipelineState)
            encoder.setFragmentBytes(&uniforms, length: MemoryLayout<Uniforms>.stride, index: 0)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
            encoder.endEncoding()

            commandBuffer.present(drawable)
            commandBuffer.commit()
        }
    }
}

struct SpriteKitPhysicsStageView: View {
    enum SceneKind: Int {
        case orbitalOrbs = 0
        case stardustGravityField = 1
        case magneticAuroraSwarm = 2
        case confettiCelebration = 3
        case liquidBubbles = 4
        case newtonsCradle = 5
        case softBodyJelly = 6
        case pendulumWave = 7
        case zeroGCrystalShatter = 8
    }

    let kind: SceneKind
    let colors: [Color]
    let speed: Double
    let isPlaying: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var effectiveIsPlaying: Bool { isPlaying && !reduceMotion }

    @State private var scene: InteractivePhysicsScene?
    @State private var sceneSignature = ""

    private var signature: String {
        "\(kind.rawValue)-\(hexSignature(for: colors))"
    }

    var body: some View {
        Group {
            if let scene {
                SpriteView(scene: scene, isPaused: !effectiveIsPlaying)
            } else {
                Color.clear
            }
        }
        .onAppear { rebuildSceneIfNeeded() }
        .onChange(of: signature) { _, _ in rebuildSceneIfNeeded() }
        .onChange(of: speed) { _, newSpeed in
            scene?.speed = CGFloat(max(0.1, newSpeed))
        }
    }

    private func rebuildSceneIfNeeded() {
        guard scene == nil || sceneSignature != signature else { return }
        sceneSignature = signature
        scene = makeScene()
    }

    private func makeScene() -> InteractivePhysicsScene {
        let scene = InteractivePhysicsScene(size: CGSize(width: 312, height: 676))
        scene.scaleMode = .resizeFill
        scene.backgroundColor = .clear
        scene.sceneKind = kind
        scene.nsColors = (colors.isEmpty ? [Color.blue, .cyan, .purple, .orange] : colors).map {
            NSColor($0).usingColorSpace(.sRGB) ?? .systemBlue
        }
        scene.speed = CGFloat(max(0.1, speed))
        return scene
    }
}

final class InteractivePhysicsScene: SKScene {
    var sceneKind: SpriteKitPhysicsStageView.SceneKind = .orbitalOrbs
    var nsColors: [NSColor] = [.systemBlue, .systemCyan, .systemPurple, .systemOrange]
    private var gravityField: SKFieldNode?

    override func didMove(to view: SKView) {
        removeAllChildren()
        physicsWorld.removeAllJoints()
        backgroundColor = NSColor(red: 0.04, green: 0.05, blue: 0.09, alpha: 1.0)
        physicsWorld.gravity = .zero

        switch sceneKind {
        case .orbitalOrbs:
            setupOrbitalOrbs()
        case .stardustGravityField:
            setupStardustField()
        case .magneticAuroraSwarm:
            setupMagneticSwarm()
        case .confettiCelebration:
            setupConfettiEmitter()
        case .liquidBubbles:
            setupLiquidBubbles()
        case .newtonsCradle:
            setupNewtonsCradle()
        case .softBodyJelly:
            setupSoftBodyJelly()
        case .pendulumWave:
            setupPendulumWave()
        case .zeroGCrystalShatter:
            setupZeroGCrystalShatter()
        }
    }

    private func setupOrbitalOrbs() {
        physicsBody = SKPhysicsBody(edgeLoopFrom: frame.insetBy(dx: 8, dy: 8))
        physicsBody?.restitution = 0.96

        let radial = SKFieldNode.radialGravityField()
        radial.position = CGPoint(x: size.width * 0.5, y: size.height * 0.48)
        radial.strength = 0.85
        radial.falloff = 0.2
        addChild(radial)
        gravityField = radial

        for i in 0..<18 {
            let radius = CGFloat(14 + (i % 4) * 7)
            let node = SKShapeNode(circleOfRadius: radius)
            let c = nsColors[i % nsColors.count]
            node.fillColor = c.withAlphaComponent(0.78)
            node.strokeColor = NSColor.white.withAlphaComponent(0.55)
            node.lineWidth = 1.5
            node.glowWidth = 8.0
            node.position = CGPoint(
                x: CGFloat.random(in: 40...(max(80, size.width - 40))),
                y: CGFloat.random(in: 80...(max(140, size.height - 80)))
            )
            let body = SKPhysicsBody(circleOfRadius: radius)
            body.restitution = 0.95
            body.friction = 0.02
            body.linearDamping = 0.08
            body.velocity = CGVector(dx: CGFloat.random(in: -90...90), dy: CGFloat.random(in: -90...90))
            node.physicsBody = body
            addChild(node)
        }
    }

    private func setupStardustField() {
        let vortex = SKFieldNode.vortexField()
        vortex.position = CGPoint(x: size.width * 0.5, y: size.height * 0.48)
        vortex.strength = 0.65
        addChild(vortex)
        gravityField = vortex

        let emitter = SKEmitterNode()
        emitter.position = CGPoint(x: size.width * 0.5, y: size.height * 0.48)
        emitter.particleBirthRate = 85
        emitter.particleLifetime = 4.2
        emitter.particleSpeed = 68
        emitter.particleSpeedRange = 45
        emitter.emissionAngleRange = .pi * 2
        emitter.particleScale = 0.14
        emitter.particleScaleSpeed = -0.02
        emitter.particleAlpha = 0.9
        emitter.particleAlphaSpeed = -0.2
        emitter.particleColor = nsColors[0]
        emitter.particleColorBlendFactor = 1.0
        emitter.particleBlendMode = .add
        emitter.particleTexture = Self.makeGlowTexture()
        emitter.fieldBitMask = 0xFFFFFFFF
        addChild(emitter)
    }

    private func setupMagneticSwarm() {
        let noiseField = SKFieldNode.noiseField(withSmoothness: 0.85, animationSpeed: 0.7)
        noiseField.strength = 1.8
        addChild(noiseField)

        for i in 0..<42 {
            let dot = SKShapeNode(circleOfRadius: CGFloat(3.5 + Double(i % 3) * 1.8))
            dot.fillColor = nsColors[i % nsColors.count]
            dot.strokeColor = .clear
            dot.glowWidth = 5.0
            dot.position = CGPoint(
                x: CGFloat.random(in: 20...(max(40, size.width - 20))),
                y: CGFloat.random(in: 40...(max(80, size.height - 40)))
            )
            let body = SKPhysicsBody(circleOfRadius: 4)
            body.linearDamping = 0.45
            body.fieldBitMask = 0xFFFFFFFF
            dot.physicsBody = body
            addChild(dot)
        }
    }

    private func setupConfettiEmitter() {
        physicsWorld.gravity = CGVector(dx: 0, dy: -1.8)
        for (idx, color) in nsColors.prefix(4).enumerated() {
            let emitter = SKEmitterNode()
            emitter.position = CGPoint(x: size.width * (0.2 + CGFloat(idx) * 0.2), y: size.height * 0.88)
            emitter.particleBirthRate = 22
            emitter.particleLifetime = 4.8
            emitter.particleSpeed = 120
            emitter.particleSpeedRange = 60
            emitter.emissionAngle = -.pi / 2
            emitter.emissionAngleRange = .pi / 3
            emitter.particleRotationSpeed = 3.5
            emitter.particleScale = 0.16
            emitter.particleColor = color
            emitter.particleColorBlendFactor = 1.0
            emitter.particleTexture = Self.makeGlowTexture()
            emitter.yAcceleration = -85
            addChild(emitter)
        }
    }

    private func setupLiquidBubbles() {
        physicsWorld.gravity = CGVector(dx: 0, dy: 0.45)
        physicsBody = SKPhysicsBody(edgeLoopFrom: frame.insetBy(dx: 6, dy: 6))
        for i in 0..<14 {
            let r = CGFloat(18 + (i % 4) * 9)
            let bubble = SKShapeNode(circleOfRadius: r)
            let c = nsColors[i % nsColors.count]
            bubble.fillColor = c.withAlphaComponent(0.28)
            bubble.strokeColor = NSColor.white.withAlphaComponent(0.65)
            bubble.lineWidth = 1.6
            bubble.position = CGPoint(x: CGFloat.random(in: 40...270), y: CGFloat.random(in: 60...600))
            let body = SKPhysicsBody(circleOfRadius: r)
            body.restitution = 0.92
            body.linearDamping = 0.15
            bubble.physicsBody = body
            addChild(bubble)
        }
    }

    private func setupNewtonsCradle() {
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8)
        let ballCount = 5
        let radius: CGFloat = 19.0
        let spacing = radius * 2.02
        let anchorY = size.height * 0.72
        let rodLength: CGFloat = 185.0
        let startX = size.width * 0.5 - CGFloat(ballCount - 1) * spacing * 0.5

        let bar = SKShapeNode(rectOf: CGSize(width: CGFloat(ballCount) * spacing + 36, height: 8), cornerRadius: 4)
        bar.fillColor = NSColor.white.withAlphaComponent(0.35)
        bar.strokeColor = .clear
        bar.position = CGPoint(x: size.width * 0.5, y: anchorY)
        addChild(bar)

        for i in 0..<ballCount {
            let ax = startX + CGFloat(i) * spacing
            let anchor = SKNode()
            anchor.position = CGPoint(x: ax, y: anchorY)
            let anchorBody = SKPhysicsBody(circleOfRadius: 2)
            anchorBody.isDynamic = false
            anchor.physicsBody = anchorBody
            addChild(anchor)

            let ball = SKShapeNode(circleOfRadius: radius)
            let c = nsColors[i % nsColors.count]
            ball.fillColor = c
            ball.strokeColor = NSColor.white.withAlphaComponent(0.75)
            ball.lineWidth = 1.8
            ball.glowWidth = 6.0

            if i == 0 {
                ball.position = CGPoint(x: ax - rodLength * 0.78, y: anchorY - rodLength * 0.62)
            } else {
                ball.position = CGPoint(x: ax, y: anchorY - rodLength)
            }

            let body = SKPhysicsBody(circleOfRadius: radius)
            body.restitution = 1.0
            body.friction = 0.0
            body.linearDamping = 0.0
            body.angularDamping = 0.0
            body.mass = 1.0
            ball.physicsBody = body
            addChild(ball)

            let pin = SKPhysicsJointPin.joint(withBodyA: anchorBody, bodyB: body, anchor: anchor.position)
            physicsWorld.add(pin)

            let rope = SKShapeNode()
            rope.strokeColor = NSColor.white.withAlphaComponent(0.35)
            rope.lineWidth = 1.2
            addChild(rope)

            let updateAction = SKAction.run { [weak anchor, weak ball, weak rope] in
                guard let a = anchor, let b = ball, let r = rope else { return }
                let path = CGMutablePath()
                path.move(to: a.position)
                path.addLine(to: b.position)
                r.path = path
            }
            rope.run(SKAction.repeatForever(SKAction.sequence([updateAction, SKAction.wait(forDuration: 1.0 / 60.0)])))
        }
    }

    private func setupSoftBodyJelly() {
        physicsWorld.gravity = CGVector(dx: 0, dy: -2.5)
        physicsBody = SKPhysicsBody(edgeLoopFrom: frame.insetBy(dx: 12, dy: 24))
        physicsBody?.restitution = 0.85

        let rows = 4
        let cols = 4
        let step: CGFloat = 42.0
        let originX = size.width * 0.5 - CGFloat(cols - 1) * step * 0.5
        let originY = size.height * 0.52

        var grid: [[SKPhysicsBody]] = []
        for r in 0..<rows {
            var rowBodies: [SKPhysicsBody] = []
            for c in 0..<cols {
                let node = SKShapeNode(circleOfRadius: 11)
                let color = nsColors[(r + c) % nsColors.count]
                node.fillColor = color.withAlphaComponent(0.88)
                node.strokeColor = NSColor.white.withAlphaComponent(0.7)
                node.lineWidth = 1.5
                node.glowWidth = 5.0
                node.position = CGPoint(x: originX + CGFloat(c) * step, y: originY + CGFloat(r) * step)

                let body = SKPhysicsBody(circleOfRadius: 11)
                body.restitution = 0.82
                body.linearDamping = 0.25
                body.allowsRotation = false
                node.physicsBody = body
                addChild(node)
                rowBodies.append(body)
            }
            grid.append(rowBodies)
        }

        for r in 0..<rows {
            for c in 0..<cols {
                let bA = grid[r][c]
                if c + 1 < cols {
                    let bB = grid[r][c + 1]
                    guard let anchorA = bA.node?.position, let anchorB = bB.node?.position else { continue }
                    let spring = SKPhysicsJointSpring.joint(withBodyA: bA, bodyB: bB, anchorA: anchorA, anchorB: anchorB)
                    spring.frequency = 5.5
                    spring.damping = 0.25
                    physicsWorld.add(spring)
                }
                if r + 1 < rows {
                    let bB = grid[r + 1][c]
                    guard let anchorA = bA.node?.position, let anchorB = bB.node?.position else { continue }
                    let spring = SKPhysicsJointSpring.joint(withBodyA: bA, bodyB: bB, anchorA: anchorA, anchorB: anchorB)
                    spring.frequency = 5.5
                    spring.damping = 0.25
                    physicsWorld.add(spring)
                }
                if r + 1 < rows && c + 1 < cols {
                    let bB = grid[r + 1][c + 1]
                    guard let anchorA = bA.node?.position, let anchorB = bB.node?.position else { continue }
                    let spring = SKPhysicsJointSpring.joint(withBodyA: bA, bodyB: bB, anchorA: anchorA, anchorB: anchorB)
                    spring.frequency = 4.5
                    spring.damping = 0.3
                    physicsWorld.add(spring)
                }
            }
        }
    }

    private func setupPendulumWave() {
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8)
        let count = 9
        let anchorY = size.height * 0.78
        for i in 0..<count {
            let x = 34.0 + CGFloat(i) * ((size.width - 68.0) / CGFloat(count - 1))
            let len = 130.0 + CGFloat(i) * 26.0

            let anchor = SKNode()
            anchor.position = CGPoint(x: x, y: anchorY)
            let anchorBody = SKPhysicsBody(circleOfRadius: 2)
            anchorBody.isDynamic = false
            anchor.physicsBody = anchorBody
            addChild(anchor)

            let bob = SKShapeNode(circleOfRadius: 11)
            bob.fillColor = nsColors[i % nsColors.count]
            bob.strokeColor = NSColor.white.withAlphaComponent(0.7)
            bob.lineWidth = 1.4
            bob.glowWidth = 5.0
            bob.position = CGPoint(x: x + len * 0.42, y: anchorY - len * 0.90)

            let body = SKPhysicsBody(circleOfRadius: 11)
            body.linearDamping = 0.0
            body.angularDamping = 0.0
            body.collisionBitMask = 0
            bob.physicsBody = body
            addChild(bob)

            let pin = SKPhysicsJointPin.joint(withBodyA: anchorBody, bodyB: body, anchor: anchor.position)
            physicsWorld.add(pin)
        }
    }

    private func setupZeroGCrystalShatter() {
        physicsWorld.gravity = .zero
        physicsBody = SKPhysicsBody(edgeLoopFrom: frame.insetBy(dx: 10, dy: 10))
        physicsBody?.restitution = 1.0

        for i in 0..<16 {
            let sides = 3 + (i % 4)
            let radius = CGFloat(16 + (i % 3) * 8)
            let path = CGMutablePath()
            for s in 0..<sides {
                let angle = (CGFloat(s) / CGFloat(sides)) * .pi * 2
                let pt = CGPoint(x: cos(angle) * radius, y: sin(angle) * radius)
                if s == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
            }
            path.closeSubpath()

            let shard = SKShapeNode(path: path)
            let c = nsColors[i % nsColors.count]
            shard.fillColor = c.withAlphaComponent(0.45)
            shard.strokeColor = NSColor.white.withAlphaComponent(0.85)
            shard.lineWidth = 1.5
            shard.glowWidth = 4.0
            shard.position = CGPoint(x: CGFloat.random(in: 50...260), y: CGFloat.random(in: 100...560))

            let body = SKPhysicsBody(polygonFrom: path)
            body.restitution = 1.0
            body.friction = 0.0
            body.linearDamping = 0.0
            body.angularDamping = 0.0
            body.velocity = CGVector(dx: CGFloat.random(in: -120...120), dy: CGFloat.random(in: -120...120))
            body.angularVelocity = CGFloat.random(in: -3.5...3.5)
            shard.physicsBody = body
            addChild(shard)
        }
    }

    override func mouseDown(with event: NSEvent) {
        let loc = event.location(in: self)
        gravityField?.position = loc
        for node in children {
            if let body = node.physicsBody, body.isDynamic, let targetNode = body.node {
                let dx = targetNode.position.x - loc.x
                let dy = targetNode.position.y - loc.y
                let dist = max(25.0, hypot(dx, dy))
                body.applyImpulse(CGVector(dx: (dx / dist) * 26.0, dy: (dy / dist) * 26.0))
            }
        }
    }

    private static func makeGlowTexture() -> SKTexture {
        let texSize = CGSize(width: 32, height: 32)
        let image = NSImage(size: texSize)
        image.lockFocus()
        if let ctx = NSGraphicsContext.current?.cgContext {
            let colors = [NSColor.white.cgColor, NSColor.white.withAlphaComponent(0.0).cgColor] as CFArray
            if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0]) {
                ctx.drawRadialGradient(
                    grad,
                    startCenter: CGPoint(x: 16, y: 16),
                    startRadius: 0,
                    endCenter: CGPoint(x: 16, y: 16),
                    endRadius: 16,
                    options: []
                )
            }
        }
        image.unlockFocus()
        return SKTexture(image: image)
    }
}

struct CoreAnimationLayerStageView: NSViewRepresentable {
    enum LayerPreset: Int {
        case replicatorPulseHalo = 0
        case emitterPrismSparkles = 1
        case gradientSweepMesh = 2
        case gyroscopic3DOrbit = 3
        case elasticGlassCardStack = 4
        case perspective3DCarousel = 5
        case dnaHelixReplicator = 6
        case bezierLiquidWave = 7
    }

    let preset: LayerPreset
    let colors: [Color]
    let speed: Double
    let isPlaying: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var effectiveIsPlaying: Bool { isPlaying && !reduceMotion }

    func makeNSView(context: Context) -> CoreAnimationHostNSView {
        let view = CoreAnimationHostNSView()
        view.wantsLayer = true
        view.configure(preset: preset, colors: colors, speed: speed, isPlaying: effectiveIsPlaying)
        return view
    }

    func updateNSView(_ nsView: CoreAnimationHostNSView, context: Context) {
        nsView.configure(preset: preset, colors: colors, speed: speed, isPlaying: effectiveIsPlaying)
    }
}

final class CoreAnimationHostNSView: NSView {
    private var lastColorSignature: String = ""

    func configure(preset: CoreAnimationLayerStageView.LayerPreset, colors: [Color], speed: Double, isPlaying: Bool) {
        guard let rootLayer = self.layer else { return }
        let nsColors = (colors.isEmpty ? [Color.blue, .cyan, .purple, .orange] : colors).map {
            NSColor($0).usingColorSpace(.sRGB) ?? .systemBlue
        }
        let sig = "\(preset.rawValue)-\(nsColors.map { $0.description }.joined(separator: "|"))"

        if sig != lastColorSignature {
            lastColorSignature = sig
            rootLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
            rootLayer.backgroundColor = NSColor(red: 0.04, green: 0.05, blue: 0.09, alpha: 1.0).cgColor

            switch preset {
            case .replicatorPulseHalo:
                buildReplicatorRings(in: rootLayer, colors: nsColors)
            case .emitterPrismSparkles:
                buildParticleEmitter(in: rootLayer, colors: nsColors)
            case .gradientSweepMesh:
                buildGradientSweep(in: rootLayer, colors: nsColors)
            case .gyroscopic3DOrbit:
                buildGyroscopic3D(in: rootLayer, colors: nsColors)
            case .elasticGlassCardStack:
                buildGlassLayers(in: rootLayer, colors: nsColors)
            case .perspective3DCarousel:
                build3DCarousel(in: rootLayer, colors: nsColors)
            case .dnaHelixReplicator:
                buildDNAHelixReplicator(in: rootLayer, colors: nsColors)
            case .bezierLiquidWave:
                buildBezierLiquidWave(in: rootLayer, colors: nsColors)
            }
        }

        rootLayer.speed = isPlaying ? Float(max(0.1, speed)) : 0.0
    }

    private func buildReplicatorRings(in root: CALayer, colors: [NSColor]) {
        let replicator = CAReplicatorLayer()
        replicator.frame = CGRect(x: 0, y: 0, width: 312, height: 676)
        replicator.instanceCount = 8
        replicator.instanceDelay = 0.35
        replicator.instanceTransform = CATransform3DMakeRotation(.pi / 4.0, 0, 0, 1)

        let ring = CAShapeLayer()
        ring.frame = CGRect(x: 56, y: 238, width: 200, height: 200)
        ring.path = CGPath(ellipseIn: CGRect(x: 10, y: 10, width: 180, height: 180), transform: nil)
        ring.fillColor = NSColor.clear.cgColor
        ring.strokeColor = colors[0].withAlphaComponent(0.75).cgColor
        ring.lineWidth = 3.0

        let scaleAnim = CABasicAnimation(keyPath: "transform.scale")
        scaleAnim.fromValue = 0.25
        scaleAnim.toValue = 1.45
        scaleAnim.duration = 2.8
        scaleAnim.repeatCount = .infinity
        scaleAnim.timingFunction = CAMediaTimingFunction(name: .easeOut)

        let opacityAnim = CABasicAnimation(keyPath: "opacity")
        opacityAnim.fromValue = 0.95
        opacityAnim.toValue = 0.0
        opacityAnim.duration = 2.8
        opacityAnim.repeatCount = .infinity

        ring.add(scaleAnim, forKey: "pulseScale")
        ring.add(opacityAnim, forKey: "pulseOpacity")
        replicator.addSublayer(ring)
        root.addSublayer(replicator)
    }

    private func buildParticleEmitter(in root: CALayer, colors: [NSColor]) {
        let emitter = CAEmitterLayer()
        emitter.frame = CGRect(x: 0, y: 0, width: 312, height: 676)
        emitter.emitterPosition = CGPoint(x: 156, y: 340)
        emitter.emitterShape = .circle
        emitter.emitterSize = CGSize(width: 140, height: 140)
        emitter.renderMode = .additive

        var cells: [CAEmitterCell] = []
        for (idx, color) in colors.prefix(3).enumerated() {
            let cell = CAEmitterCell()
            cell.birthRate = 24
            cell.lifetime = 3.6
            cell.velocity = CGFloat(55 + idx * 18)
            cell.velocityRange = 30
            cell.emissionRange = .pi * 2
            cell.scale = 0.35
            cell.scaleSpeed = -0.06
            cell.alphaSpeed = -0.25
            cell.color = color.cgColor
            cell.contents = makeCircleCGImage()
            cells.append(cell)
        }
        emitter.emitterCells = cells
        root.addSublayer(emitter)
    }

    private func buildGradientSweep(in root: CALayer, colors: [NSColor]) {
        let grad = CAGradientLayer()
        grad.frame = CGRect(x: 0, y: 0, width: 312, height: 676)
        grad.colors = colors.prefix(4).map { $0.cgColor }
        grad.startPoint = CGPoint(x: 0.0, y: 0.0)
        grad.endPoint = CGPoint(x: 1.0, y: 1.0)

        let startAnim = CABasicAnimation(keyPath: "startPoint")
        startAnim.fromValue = NSValue(point: NSPoint(x: 0.0, y: 0.0))
        startAnim.toValue = NSValue(point: NSPoint(x: 1.0, y: 0.2))
        startAnim.duration = 3.2
        startAnim.autoreverses = true
        startAnim.repeatCount = .infinity
        startAnim.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        let endAnim = CABasicAnimation(keyPath: "endPoint")
        endAnim.fromValue = NSValue(point: NSPoint(x: 1.0, y: 1.0))
        endAnim.toValue = NSValue(point: NSPoint(x: 0.1, y: 0.9))
        endAnim.duration = 3.2
        endAnim.autoreverses = true
        endAnim.repeatCount = .infinity

        grad.add(startAnim, forKey: "startMove")
        grad.add(endAnim, forKey: "endMove")
        root.addSublayer(grad)
    }

    private func buildGyroscopic3D(in root: CALayer, colors: [NSColor]) {
        let container = CATransformLayer()
        container.frame = CGRect(x: 0, y: 0, width: 312, height: 676)
        var perspective = CATransform3DIdentity
        perspective.m34 = -1.0 / 500.0
        container.sublayerTransform = perspective

        for idx in 0..<4 {
            let ring = CAShapeLayer()
            let size = CGFloat(130 + idx * 34)
            ring.frame = CGRect(x: (312 - size) / 2, y: (676 - size) / 2, width: size, height: size)
            ring.path = CGPath(ellipseIn: CGRect(x: 0, y: 0, width: size, height: size), transform: nil)
            ring.fillColor = NSColor.clear.cgColor
            ring.strokeColor = colors[idx % colors.count].cgColor
            ring.lineWidth = 3.0

            let rot = CABasicAnimation(keyPath: "transform")
            rot.fromValue = NSValue(caTransform3D: CATransform3DMakeRotation(0, 1, 0.5, 0.2))
            rot.toValue = NSValue(caTransform3D: CATransform3DMakeRotation(.pi * 2, idx % 2 == 0 ? 1 : 0, 1, 0.4))
            rot.duration = Double(3.5 + Double(idx) * 0.8)
            rot.repeatCount = .infinity
            ring.add(rot, forKey: "rot3d")
            container.addSublayer(ring)
        }
        root.addSublayer(container)
    }

    private func buildGlassLayers(in root: CALayer, colors: [NSColor]) {
        for idx in 0..<4 {
            let card = CALayer()
            let yPos = CGFloat(130 + idx * 105)
            card.frame = CGRect(x: 42, y: yPos, width: 228, height: 84)
            card.cornerRadius = 20
            card.backgroundColor = colors[idx % colors.count].withAlphaComponent(0.32).cgColor
            card.borderColor = NSColor.white.withAlphaComponent(0.55).cgColor
            card.borderWidth = 1.2

            let floatAnim = CASpringAnimation(keyPath: "position.y")
            floatAnim.fromValue = yPos - 10
            floatAnim.toValue = yPos + 10
            floatAnim.damping = 8
            floatAnim.stiffness = 60
            floatAnim.duration = 2.4 + Double(idx) * 0.3
            floatAnim.autoreverses = true
            floatAnim.repeatCount = .infinity
            card.add(floatAnim, forKey: "floatSpring")
            root.addSublayer(card)
        }
    }

    private func build3DCarousel(in root: CALayer, colors: [NSColor]) {
        let stage = CATransformLayer()
        stage.frame = CGRect(x: 0, y: 0, width: 312, height: 676)
        var persp = CATransform3DIdentity
        persp.m34 = -1.0 / 600.0
        stage.sublayerTransform = persp

        let count = 6
        for i in 0..<count {
            let card = CALayer()
            card.frame = CGRect(x: 96, y: 248, width: 120, height: 170)
            card.cornerRadius = 22
            card.backgroundColor = colors[i % colors.count].withAlphaComponent(0.68).cgColor
            card.borderColor = NSColor.white.withAlphaComponent(0.65).cgColor
            card.borderWidth = 1.5

            let baseAngle = (CGFloat(i) / CGFloat(count)) * .pi * 2
            var t = CATransform3DIdentity
            t = CATransform3DRotate(t, baseAngle, 0, 1, 0)
            t = CATransform3DTranslate(t, 0, 0, 115)
            card.transform = t

            let orbit = CABasicAnimation(keyPath: "transform")
            var endT = CATransform3DIdentity
            endT = CATransform3DRotate(endT, baseAngle + .pi * 2, 0, 1, 0)
            endT = CATransform3DTranslate(endT, 0, 0, 115)
            orbit.fromValue = NSValue(caTransform3D: t)
            orbit.toValue = NSValue(caTransform3D: endT)
            orbit.duration = 8.0
            orbit.repeatCount = .infinity
            card.add(orbit, forKey: "carouselOrbit")
            stage.addSublayer(card)
        }
        root.addSublayer(stage)
    }

    private func buildDNAHelixReplicator(in root: CALayer, colors: [NSColor]) {
        let replicator = CAReplicatorLayer()
        replicator.frame = CGRect(x: 0, y: 60, width: 312, height: 556)
        replicator.instanceCount = 18
        replicator.instanceDelay = 0.08
        var stepTransform = CATransform3DMakeTranslation(0, 28, 0)
        stepTransform = CATransform3DRotate(stepTransform, 0.35, 0, 1, 0)
        replicator.instanceTransform = stepTransform

        let bar = CALayer()
        bar.frame = CGRect(x: 86, y: 12, width: 140, height: 10)
        bar.cornerRadius = 5
        bar.backgroundColor = colors[0].withAlphaComponent(0.8).cgColor

        let swing = CABasicAnimation(keyPath: "transform.scale.x")
        swing.fromValue = -1.0
        swing.toValue = 1.0
        swing.duration = 1.6
        swing.autoreverses = true
        swing.repeatCount = .infinity
        swing.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        bar.add(swing, forKey: "dnaSwing")
        replicator.addSublayer(bar)
        root.addSublayer(replicator)
    }

    private func buildBezierLiquidWave(in root: CALayer, colors: [NSColor]) {
        for layerIdx in 0..<3 {
            let shape = CAShapeLayer()
            shape.frame = CGRect(x: 0, y: 0, width: 312, height: 676)
            shape.fillColor = colors[layerIdx % colors.count].withAlphaComponent(0.42).cgColor

            let yBase = CGFloat(240 + layerIdx * 70)
            let p1 = CGMutablePath()
            p1.move(to: CGPoint(x: 0, y: 0))
            p1.addLine(to: CGPoint(x: 0, y: yBase))
            p1.addCurve(to: CGPoint(x: 312, y: yBase), control1: CGPoint(x: 104, y: yBase + 75), control2: CGPoint(x: 208, y: yBase - 75))
            p1.addLine(to: CGPoint(x: 312, y: 0))
            p1.closeSubpath()

            let p2 = CGMutablePath()
            p2.move(to: CGPoint(x: 0, y: 0))
            p2.addLine(to: CGPoint(x: 0, y: yBase))
            p2.addCurve(to: CGPoint(x: 312, y: yBase), control1: CGPoint(x: 104, y: yBase - 75), control2: CGPoint(x: 208, y: yBase + 75))
            p2.addLine(to: CGPoint(x: 312, y: 0))
            p2.closeSubpath()

            shape.path = p1
            let morph = CABasicAnimation(keyPath: "path")
            morph.fromValue = p1
            morph.toValue = p2
            morph.duration = 2.6 + Double(layerIdx) * 0.5
            morph.autoreverses = true
            morph.repeatCount = .infinity
            morph.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            shape.add(morph, forKey: "waveMorph")
            root.addSublayer(shape)
        }
    }

    private func makeCircleCGImage() -> CGImage? {
        let size = CGSize(width: 24, height: 24)
        let img = NSImage(size: size)
        img.lockFocus()
        NSColor.white.setFill()
        NSBezierPath(ovalIn: CGRect(origin: .zero, size: size)).fill()
        img.unlockFocus()
        return img.cgImage(forProposedRect: nil, context: nil, hints: nil)
    }
}

struct RealityKitSpatialStageView: NSViewRepresentable {
    enum SpatialPreset: Int {
        case glassTorusKnot = 0
        case visionOSOrbs = 1
        case cubeWaveMatrix = 2
        case metallicHelix = 3
        case holographicGlobe = 4
    }

    let preset: SpatialPreset
    let colors: [Color]
    let speed: Double
    let isPlaying: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var effectiveIsPlaying: Bool { isPlaying && !reduceMotion }

    private var signature: String {
        "\(preset.rawValue)-\(Int(max(0.1, speed) * 100))-\(hexSignature(for: colors))"
    }

    func makeNSView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.allowsCameraControl = true
        scnView.autoenablesDefaultLighting = false
        scnView.antialiasingMode = .multisampling4X
        scnView.backgroundColor = NSColor(red: 0.04, green: 0.05, blue: 0.09, alpha: 1.0)
        scnView.scene = buildScene(preset: preset, colors: colors, speed: speed)
        scnView.scene?.isPaused = !effectiveIsPlaying
        context.coordinator.lastSignature = signature
        return scnView
    }

    final class Coordinator {
        var lastSignature = ""
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func updateNSView(_ nsView: SCNView, context: Context) {
        nsView.isPlaying = effectiveIsPlaying
        nsView.scene?.isPaused = !effectiveIsPlaying

        if context.coordinator.lastSignature != signature {
            context.coordinator.lastSignature = signature
            nsView.scene = buildScene(preset: preset, colors: colors, speed: speed)
            nsView.scene?.isPaused = !effectiveIsPlaying
        }
    }

    private func buildScene(preset: SpatialPreset, colors: [Color], speed: Double) -> SCNScene {
        let scene = SCNScene()
        let nsColors = (colors.isEmpty ? [Color.blue, .cyan, .purple, .orange] : colors).map {
            NSColor($0).usingColorSpace(.sRGB) ?? .systemBlue
        }
        let durationScale = 1.0 / max(0.1, speed)

        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.wantsHDR = true
        cameraNode.camera?.bloomIntensity = 0.65
        cameraNode.camera?.bloomThreshold = 0.85
        cameraNode.position = SCNVector3(0, 0, 5.2)
        scene.rootNode.addChildNode(cameraNode)

        let keyLight = SCNNode()
        keyLight.light = SCNLight()
        keyLight.light?.type = .omni
        keyLight.light?.intensity = 1400
        keyLight.light?.color = nsColors[0]
        keyLight.position = SCNVector3(3, 4, 5)
        scene.rootNode.addChildNode(keyLight)

        let rimLight = SCNNode()
        rimLight.light = SCNLight()
        rimLight.light?.type = .omni
        rimLight.light?.intensity = 1100
        rimLight.light?.color = nsColors[1 % nsColors.count]
        rimLight.position = SCNVector3(-4, -3, 3)
        scene.rootNode.addChildNode(rimLight)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 280
        scene.rootNode.addChildNode(ambient)

        let rootAnchor = SCNNode()
        scene.rootNode.addChildNode(rootAnchor)

        switch preset {
        case .glassTorusKnot:
            let torus = SCNTorus(ringRadius: 1.25, pipeRadius: 0.36)
            torus.ringSegmentCount = 64
            torus.pipeSegmentCount = 32
            let mat = SCNMaterial()
            mat.lightingModel = .physicallyBased
            mat.diffuse.contents = nsColors[0]
            mat.metalness.contents = 0.15
            mat.roughness.contents = 0.08
            mat.transparency = 0.84
            mat.emission.contents = nsColors[1 % nsColors.count].withAlphaComponent(0.28)
            torus.materials = [mat]

            let torusNode = SCNNode(geometry: torus)
            torusNode.runAction(.repeatForever(.rotateBy(x: 1.2, y: 2.1, z: 0.7, duration: 6.0 * durationScale)))
            rootAnchor.addChildNode(torusNode)

            let core = SCNSphere(radius: 0.45)
            let coreMat = SCNMaterial()
            coreMat.lightingModel = .physicallyBased
            coreMat.diffuse.contents = nsColors[2 % nsColors.count]
            coreMat.emission.contents = nsColors[2 % nsColors.count]
            core.materials = [coreMat]
            let coreNode = SCNNode(geometry: core)
            rootAnchor.addChildNode(coreNode)

        case .visionOSOrbs:
            for i in 0..<7 {
                let r = CGFloat(i == 0 ? 0.65 : 0.24 + Double(i % 3) * 0.08)
                let sphere = SCNSphere(radius: r)
                let mat = SCNMaterial()
                mat.lightingModel = .physicallyBased
                mat.diffuse.contents = nsColors[i % nsColors.count]
                mat.metalness.contents = 0.65
                mat.roughness.contents = 0.14
                sphere.materials = [mat]

                let pivot = SCNNode()
                let orbNode = SCNNode(geometry: sphere)
                if i > 0 {
                    orbNode.position = SCNVector3(Float(1.1 + Double(i) * 0.22), Float((i % 2 == 0 ? 1 : -1) * 0.35), 0)
                    pivot.runAction(.repeatForever(.rotateBy(x: 0.2, y: .pi * 2, z: 0.15, duration: (3.5 + Double(i) * 0.7) * durationScale)))
                }
                pivot.addChildNode(orbNode)
                rootAnchor.addChildNode(pivot)
            }

        case .cubeWaveMatrix:
            for row in -2...2 {
                for col in -2...2 {
                    let box = SCNBox(width: 0.34, height: 0.34, length: 0.34, chamferRadius: 0.06)
                    let idx = abs(row + col)
                    let mat = SCNMaterial()
                    mat.lightingModel = .physicallyBased
                    mat.diffuse.contents = nsColors[idx % nsColors.count]
                    mat.metalness.contents = 0.75
                    mat.roughness.contents = 0.18
                    box.materials = [mat]

                    let node = SCNNode(geometry: box)
                    node.position = SCNVector3(Float(col) * 0.48, Float(row) * 0.48, 0)
                    let delay = Double(idx) * 0.18
                    let pulse = SCNAction.sequence([
                        .wait(duration: delay * durationScale),
                        .repeatForever(.sequence([
                            .moveBy(x: 0, y: 0, z: 0.55, duration: 0.8 * durationScale),
                            .moveBy(x: 0, y: 0, z: -0.55, duration: 0.8 * durationScale)
                        ]))
                    ])
                    node.runAction(pulse)
                    rootAnchor.addChildNode(node)
                }
            }
            rootAnchor.eulerAngles = SCNVector3(-0.35, 0.35, 0)

        case .metallicHelix:
            for i in 0..<24 {
                let angle = Float(i) * 0.45
                let y = Float(i - 12) * 0.22
                let capsule = SCNCapsule(capRadius: 0.07, height: 1.3)
                let mat = SCNMaterial()
                mat.lightingModel = .physicallyBased
                mat.diffuse.contents = nsColors[i % nsColors.count]
                mat.metalness.contents = 0.85
                mat.roughness.contents = 0.12
                capsule.materials = [mat]

                let node = SCNNode(geometry: capsule)
                node.position = SCNVector3(0, y, 0)
                node.eulerAngles = SCNVector3(0, angle, .pi / 2)
                rootAnchor.addChildNode(node)
            }
            rootAnchor.runAction(.repeatForever(.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 5.0 * durationScale)))

        case .holographicGlobe:
            let globe = SCNSphere(radius: 1.15)
            globe.segmentCount = 36
            let mat = SCNMaterial()
            mat.lightingModel = .physicallyBased
            mat.diffuse.contents = nsColors[0].withAlphaComponent(0.35)
            mat.emission.contents = nsColors[1 % nsColors.count].withAlphaComponent(0.35)
            mat.fillMode = .lines
            globe.materials = [mat]
            let globeNode = SCNNode(geometry: globe)
            globeNode.runAction(.repeatForever(.rotateBy(x: 0.15, y: .pi * 2, z: 0, duration: 9.0 * durationScale)))
            rootAnchor.addChildNode(globeNode)

            let ring = SCNTorus(ringRadius: 1.55, pipeRadius: 0.025)
            let ringMat = SCNMaterial()
            ringMat.emission.contents = nsColors[2 % nsColors.count]
            ring.materials = [ringMat]
            let ringNode = SCNNode(geometry: ring)
            ringNode.eulerAngles = SCNVector3(0.4, 0.2, 0.3)
            ringNode.runAction(.repeatForever(.rotateBy(x: 0, y: .pi * 2, z: 0.5, duration: 4.5 * durationScale)))
            rootAnchor.addChildNode(ringNode)
        }

        return scene
    }
}
