import SwiftUI

struct IntegratedAnimationRenderer: View {
    let preset: FullScreenAnimationPreset
    let colors: [Color]
    let backgroundColor: Color

    private var shaderPalette: MetalShaderPalette {
        MetalShaderPalette(colors: colors, background: backgroundColor)
    }

    private var particlePalette: ParticlePalette {
        ParticlePalette(colors: colors, background: backgroundColor)
    }

    var body: some View {
        Group {
            switch preset.kind {
            case .shaderAuroraFlow:
                AuroraFlowView(palette: shaderPalette)
            case .shaderHolographicSheen:
                HolographicSheenView(palette: shaderPalette)
            case .canvasFireflies:
                FirefliesView(palette: particlePalette)
            case .canvasSnowfall:
                SnowfallView(palette: particlePalette)
            case .canvasFlowField:
                FlowFieldView(palette: particlePalette)
            case .canvasCursorSwarm:
                MagneticSwarmView(palette: particlePalette)
            default:
                ZStack {
                    backgroundColor
                    Text(preset.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct IntegratedMicroRenderer: View {
    let preset: MicroInteractionPreset
    let colors: [Color]
    let backgroundColor: Color

    private var choreographyPalette: ChoreographyPalette {
        ChoreographyPalette(colors: colors, background: backgroundColor)
    }

    private var shaderPalette: MetalShaderPalette {
        MetalShaderPalette(colors: colors, background: backgroundColor)
    }

    private var particlePalette: ParticlePalette {
        ParticlePalette(colors: colors, background: backgroundColor)
    }

    private var symbolPalette: SymbolPalette {
        SymbolPalette(colors: colors, background: backgroundColor)
    }

    var body: some View {
        Group {
            switch preset.kind {
            case .phaseSuccessSequence:
                SuccessSequenceView(palette: choreographyPalette)
            case .phaseErrorShake:
                ErrorShakeView(palette: choreographyPalette)
            case .keyframeCardDeal:
                CardDealView(palette: choreographyPalette)
            case .canvasConfettiBurst:
                ConfettiBurstView(palette: particlePalette)
                    .frame(width: 280, height: 220)
            case .shaderNoiseDissolve:
                NoiseDissolveView(palette: shaderPalette)
                    .frame(width: 240, height: 180)
            case .symbolBellBounce:
                BellBounceView(palette: symbolPalette)
            case .symbolWifiVariableColor:
                WifiVariableColorView(palette: symbolPalette)
            case .symbolPlayPauseReplace:
                PlayPauseReplaceView(palette: symbolPalette)
            case .symbolVariableValueGauge:
                VariableValueGaugeView(palette: symbolPalette)
            default:
                ZStack {
                    backgroundColor
                    Text(preset.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                }
            }
        }
    }
}
