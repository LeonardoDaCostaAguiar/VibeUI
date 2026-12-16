import SwiftUI

enum CenturyTransitions {
    static func transition(for id: Int) -> AnyTransition? {
        switch id {
        case 31:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyDepthModifier(fractionX: 1, scale: 1, blurRadius: 0, brightness: 0, opacity: 1),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyDepthModifier(fractionX: -0.28, scale: 0.96, blurRadius: 0, brightness: -0.08, opacity: 1),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            )
                        )
        case 32:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyDepthModifier(fractionX: 0, scale: 0.98, blurRadius: 0, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyDepthModifier(fractionX: 0, scale: 0.94, blurRadius: 3, brightness: -0.12, opacity: 1),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            )
                        )
        case 33:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyCardModifier(fractionY: 0.02, scale: 0.82, cornerRadius: 36, shadowRadius: 24, shadowOpacity: 0.22, brightness: 0, opacity: 0),
                                identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyCardModifier(fractionY: 0, scale: 1.05, cornerRadius: 0, shadowRadius: 0, shadowOpacity: 0, brightness: 0, opacity: 0),
                                identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                            )
                        )
        case 34:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyDepthModifier(fractionX: 0.18, scale: 1, blurRadius: 7, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyDepthModifier(fractionX: -0.18, scale: 1, blurRadius: 7, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            )
                        )
        case 35:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 1, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1),
                                identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 0.99, fractionX: 0, fractionY: 0, opacity: 0),
                                identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                            )
                        )
        case 36:
            return .modifier(
                            active: CenturySidePanelModifier(fractionX: 1, leadingCornerRadius: 20, trailingCornerRadius: 0, shadowRadius: 26, shadowOpacity: 0.24, opacity: 1),
                            identity: CenturySidePanelModifier(fractionX: 0, leadingCornerRadius: 0, trailingCornerRadius: 0, shadowRadius: 20, shadowOpacity: 0.2, opacity: 1)
                        )
        case 37:
            return .modifier(
                            active: CenturyCardModifier(fractionY: 0.06, scale: 0.9, cornerRadius: 44, shadowRadius: 30, shadowOpacity: 0.26, brightness: -0.05, opacity: 0, anchor: .bottom),
                            identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                        )
        case 38:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyCardModifier(fractionY: 0, scale: 0.97, cornerRadius: 24, shadowRadius: 20, shadowOpacity: 0.2, brightness: -0.06, opacity: 1),
                                identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 0, shadowOpacity: 0, brightness: 0, opacity: 1),
                                identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                            )
                        )
        case 39:
            return .modifier(
                            active: CenturyCardModifier(fractionY: 0.01, scale: 0.86, cornerRadius: 20, shadowRadius: 34, shadowOpacity: 0.3, brightness: 0, opacity: 0),
                            identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                        )
        case 40:
            return .modifier(
                            active: CenturySheetModifier(fractionY: 1, topCornerRadius: 20, bottomCornerRadius: 0, scale: 0.97, shadowRadius: 28, shadowOpacity: 0.26, opacity: 1),
                            identity: CenturySheetModifier(fractionY: 0, topCornerRadius: 0, bottomCornerRadius: 0, scale: 1, shadowRadius: 18, shadowOpacity: 0.18, opacity: 1)
                        )
        case 41:
            return .modifier(
                            active: CenturyStretchModifier(scaleX: 1, scaleY: 0.52, opacity: 1, fractionX: 0, fractionY: 0, cornerRadius: 28, anchor: .bottom),
                            identity: CenturyStretchModifier(scaleX: 1, scaleY: 1, opacity: 1, fractionX: 0, fractionY: 0, cornerRadius: 0)
                        )
        case 42:
            return .modifier(
                            active: CenturyCardModifier(fractionY: -0.05, scale: 0.58, cornerRadius: 16, shadowRadius: 22, shadowOpacity: 0.22, brightness: 0, opacity: 0, anchor: .top),
                            identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                        )
        case 43:
            return .modifier(
                            active: CenturyCardModifier(fractionY: -0.02, scale: 0.9, cornerRadius: 18, shadowRadius: 30, shadowOpacity: 0.28, brightness: 0.03, opacity: 0),
                            identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                        )
        case 44:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyDepthModifier(fractionX: 0, scale: 0.96, blurRadius: 9, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            )
                        )
        case 45:
            return .modifier(
                            active: CenturyCardModifier(fractionY: -0.2, scale: 0.94, cornerRadius: 22, shadowRadius: 28, shadowOpacity: 0.26, brightness: 0, opacity: 0),
                            identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                        )
        case 46:
            return .modifier(
                            active: CenturyClipModifier(insetTop: 1, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 16, scale: 1, fractionX: 0, fractionY: 0.06, opacity: 1),
                            identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                        )
        case 47:
            return .modifier(
                            active: CenturyColorModifier(saturation: 1, brightness: -0.02, contrast: 1, hueDegrees: 0, scale: 0.985, blurRadius: 0, opacity: 0, rotationDegrees: 0),
                            identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                        )
        case 48:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyDepthModifier(fractionX: 0.045, scale: 1, blurRadius: 10, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyDepthModifier(fractionX: -0.045, scale: 1, blurRadius: 10, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            )
                        )
        case 49:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 1, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 0),
                                identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 1, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 0),
                                identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                            )
                        )
        case 50:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyColorModifier(saturation: 0.55, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 0, rotationDegrees: 0),
                                identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                            ),
                            removal: .modifier(
                                active: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 0, rotationDegrees: 0),
                                identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                            )
                        )
        case 51:
            return .modifier(
                            active: CenturyDepthModifier(fractionX: 0, scale: 1.045, blurRadius: 12, brightness: 0.03, opacity: 0),
                            identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                        )
        case 52:
            return .modifier(
                            active: CenturyClipModifier(insetTop: 0, insetBottom: 1, insetLeading: 0, insetTrailing: 0, cornerRadius: 12, scale: 1, fractionX: -0.12, fractionY: 0, opacity: 0),
                            identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                        )
        case 53:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 0, rotationDegrees: 0),
                                identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                            ),
                            removal: .modifier(
                                active: CenturyColorModifier(saturation: 0, brightness: -0.05, contrast: 1, hueDegrees: 0, scale: 0.98, blurRadius: 0, opacity: 0, rotationDegrees: 0),
                                identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                            )
                        )
        case 54:
            return .modifier(
                            active: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0.74, cornerRadius: 22, scale: 1, fractionX: 0, fractionY: 0, opacity: 0),
                            identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                        )
        case 55:
            return .modifier(
                            active: CenturyMotionModifier(fractionX: 0, fractionY: -0.34, opacity: 0, scale: 0.9, rotationDegrees: 0, anchor: .topLeading),
                            identity: CenturyMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0)
                        )
        case 56:
            return .modifier(
                            active: CenturyDepthModifier(fractionX: 0, scale: 0.92, blurRadius: 5, brightness: 0, opacity: 0),
                            identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                        )
        case 57:
            return .modifier(
                            active: CenturyClipModifier(insetTop: 0, insetBottom: 0.85, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: -0.1, opacity: 1),
                            identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                        )
        case 58:
            return .modifier(
                            active: CenturyMotionModifier(fractionX: 0, fractionY: 0.05, opacity: 0, scale: 0.95, rotationDegrees: -2, anchor: .center),
                            identity: CenturyMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0)
                        )
        case 59:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyCardModifier(fractionY: 0, scale: 0.94, cornerRadius: 18, shadowRadius: 18, shadowOpacity: 0.18, brightness: 0, opacity: 1),
                                identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyCardModifier(fractionY: 0, scale: 0.94, cornerRadius: 18, shadowRadius: 18, shadowOpacity: 0.18, brightness: -0.04, opacity: 1),
                                identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                            )
                        )
        case 60:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyDepthModifier(fractionX: 0, scale: 0.94, blurRadius: 0, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyDepthModifier(fractionX: 0, scale: 1.12, blurRadius: 7, brightness: -0.1, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            )
                        )
        case 61:
            return .modifier(
                            active: CenturyClipModifier(insetTop: 0.3, insetBottom: 0.3, insetLeading: 0, insetTrailing: 0, cornerRadius: 14, scale: 1, fractionX: 0, fractionY: 0, opacity: 1),
                            identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                        )
        case 62:
            return .modifier(
                            active: CenturyIrisModifier(progress: 0.02, centerX: 0.5, centerY: 0.42, scale: 1.05, brightness: 0, saturation: 1, opacity: 1),
                            identity: CenturyIrisModifier(progress: 1, centerX: 0.5, centerY: 0.5, scale: 1, brightness: 0, saturation: 1, opacity: 1)
                        )
        case 63:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 1, insetTrailing: 0, cornerRadius: 0, scale: 1.03, fractionX: 0, fractionY: 0, opacity: 1),
                                identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 1, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1),
                                identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                            )
                        )
        case 64:
            return .modifier(
                            active: CenturyMaskModifier(progress: 0, opacity: 1, saturation: 1.15, horizontal: true, reversed: false),
                            identity: CenturyMaskModifier(progress: 1, opacity: 1, saturation: 1)
                        )
        case 65:
            return .modifier(
                            active: CenturyColorModifier(saturation: 1.25, brightness: 0.02, contrast: 1.05, hueDegrees: 0, scale: 1.06, blurRadius: 3, opacity: 1, rotationDegrees: 0),
                            identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                        )
        case 66:
            return .modifier(
                            active: CenturySheetModifier(fractionY: 1, topCornerRadius: 14, bottomCornerRadius: 0, scale: 1, shadowRadius: 16, shadowOpacity: 0.18, opacity: 1),
                            identity: CenturySheetModifier(fractionY: 0, topCornerRadius: 0, bottomCornerRadius: 0, scale: 1, shadowRadius: 18, shadowOpacity: 0.18, opacity: 1)
                        )
        case 67:
            return .modifier(
                            active: CenturyMotionModifier(fractionX: 0.035, fractionY: 0, opacity: 0, scale: 1, rotationDegrees: 0, anchor: .center),
                            identity: CenturyMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0)
                        )
        case 68:
            return .modifier(
                            active: CenturyColorModifier(saturation: 0.4, brightness: 0.08, contrast: 1, hueDegrees: 0, scale: 0.9, blurRadius: 0, opacity: 0, rotationDegrees: 0),
                            identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                        )
        case 69:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 0.99, blurRadius: 14, opacity: 1, rotationDegrees: 0),
                                identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                            ),
                            removal: .modifier(
                                active: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 0, rotationDegrees: 0),
                                identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                            )
                        )
        case 70:
            return .modifier(
                            active: CenturyIrisModifier(progress: 0.03, centerX: 0.5, centerY: 0.5, scale: 1, brightness: 0.06, saturation: 0.6, opacity: 1),
                            identity: CenturyIrisModifier(progress: 1, centerX: 0.5, centerY: 0.5, scale: 1, brightness: 0, saturation: 1, opacity: 1)
                        )
        case 71:
            return .modifier(
                            active: CenturyClipModifier(insetTop: 0, insetBottom: 1, insetLeading: 0, insetTrailing: 0, cornerRadius: 14, scale: 1, fractionX: 0, fractionY: -0.03, opacity: 0),
                            identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                        )
        case 72:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0.55, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0.16, fractionY: 0, opacity: 0),
                                identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0.55, cornerRadius: 0, scale: 1, fractionX: -0.16, fractionY: 0, opacity: 0),
                                identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                            )
                        )
        case 73:
            return .modifier(
                            active: CenturyWaveClipModifier(progress: 0, amplitude: 0.045, opacity: 1),
                            identity: CenturyWaveClipModifier(progress: 1, amplitude: 0.04, opacity: 1)
                        )
        case 74:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyMotionModifier(fractionX: 0.42, fractionY: 0.04, opacity: 0, scale: 0.94, rotationDegrees: 6, anchor: .bottom),
                                identity: CenturyMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0)
                            ),
                            removal: .modifier(
                                active: CenturyMotionModifier(fractionX: -0.42, fractionY: 0.04, opacity: 0, scale: 0.94, rotationDegrees: -6, anchor: .bottom),
                                identity: CenturyMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0)
                            )
                        )
        case 75:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyDepthModifier(fractionX: 0, scale: 0.97, blurRadius: 6, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            )
                        )
        case 76:
            return .modifier(
                            active: CenturyStretchModifier(scaleX: 1, scaleY: 0.35, opacity: 0, fractionX: 0, fractionY: 0, cornerRadius: 18, anchor: .top),
                            identity: CenturyStretchModifier(scaleX: 1, scaleY: 1, opacity: 1, fractionX: 0, fractionY: 0, cornerRadius: 0)
                        )
        case 77:
            return .modifier(
                            active: CenturyVignetteModifier(progress: 0.12, scale: 1.02, opacity: 1),
                            identity: CenturyVignetteModifier(progress: 1, scale: 1, opacity: 1)
                        )
        case 78:
            return .modifier(
                            active: CenturyCardModifier(fractionY: 0.04, scale: 0.88, cornerRadius: 48, shadowRadius: 32, shadowOpacity: 0.26, brightness: 0.02, opacity: 0),
                            identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                        )
        case 79:
            return .modifier(
                            active: CenturyMotionModifier(fractionX: 0, fractionY: 0.1, opacity: 0, scale: 0.78, rotationDegrees: 0, anchor: .bottom),
                            identity: CenturyMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0)
                        )
        case 80:
            return .modifier(
                            active: CenturyMotionModifier(fractionX: 0, fractionY: -1, opacity: 1, scale: 1, rotationDegrees: -1.2, anchor: .top),
                            identity: CenturyMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0)
                        )
        case 81:
            return .modifier(
                            active: CenturyCardModifier(fractionY: 0.65, scale: 0.97, cornerRadius: 16, shadowRadius: 20, shadowOpacity: 0.22, brightness: 0, opacity: 0, anchor: .bottom),
                            identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                        )
        case 82:
            return .modifier(
                            active: CenturyColorModifier(saturation: 0, brightness: -0.06, contrast: 0.92, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 0, rotationDegrees: 0),
                            identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                        )
        case 83:
            return .modifier(
                            active: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0.42, insetTrailing: 0.42, cornerRadius: 999, scale: 1, fractionX: 0, fractionY: 0, opacity: 0),
                            identity: CenturyClipModifier(insetTop: 0, insetBottom: 0, insetLeading: 0, insetTrailing: 0, cornerRadius: 0, scale: 1, fractionX: 0, fractionY: 0, opacity: 1)
                        )
        case 84:
            return .modifier(
                            active: CenturyCardModifier(fractionY: -0.07, scale: 0.94, cornerRadius: 28, shadowRadius: 24, shadowOpacity: 0.22, brightness: 0, opacity: 0, anchor: .top),
                            identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                        )
        case 85:
            return .modifier(
                            active: CenturyMotionModifier(fractionX: 0.06, fractionY: -0.06, opacity: 0, scale: 0.45, rotationDegrees: 0, anchor: .topTrailing),
                            identity: CenturyMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0)
                        )
        case 86:
            return .modifier(
                            active: CenturyTiltModifier(angleXDegrees: 0, angleYDegrees: 72, fractionX: 0, fractionY: 0, scale: 0.96, opacity: 0, anchor: .center),
                            identity: CenturyTiltModifier(angleXDegrees: 0, angleYDegrees: 0, fractionX: 0, fractionY: 0, scale: 1, opacity: 1)
                        )
        case 87:
            return .modifier(
                            active: CenturyCardModifier(fractionY: 0.14, scale: 0.95, cornerRadius: 26, shadowRadius: 26, shadowOpacity: 0.24, brightness: 0, opacity: 0, anchor: .bottom),
                            identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                        )
        case 88:
            return .modifier(
                            active: CenturyAccordionModifier(progress: 0, parallax: 0.14, opacity: 0),
                            identity: CenturyAccordionModifier(progress: 1, parallax: 0.12, opacity: 1)
                        )
        case 89:
            return .modifier(
                            active: CenturyCardModifier(fractionY: 0.1, scale: 0.34, cornerRadius: 28, shadowRadius: 22, shadowOpacity: 0.24, brightness: 0, opacity: 0, anchor: .bottom),
                            identity: CenturyCardModifier(fractionY: 0, scale: 1, cornerRadius: 0, shadowRadius: 16, shadowOpacity: 0.16, brightness: 0, opacity: 1)
                        )
        case 90:
            return .modifier(
                            active: CenturyDiagonalClipModifier(progress: 0, slope: 0.3, rotationDegrees: 1, opacity: 1),
                            identity: CenturyDiagonalClipModifier(progress: 1, slope: 0.35, rotationDegrees: 0, opacity: 1)
                        )
        case 91:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyStretchModifier(scaleX: 1, scaleY: 0.68, opacity: 0, fractionX: 0, fractionY: 0, cornerRadius: 0, anchor: .top),
                                identity: CenturyStretchModifier(scaleX: 1, scaleY: 1, opacity: 1, fractionX: 0, fractionY: 0, cornerRadius: 0)
                            ),
                            removal: .modifier(
                                active: CenturyStretchModifier(scaleX: 1, scaleY: 1, opacity: 0, fractionX: 0, fractionY: 0, cornerRadius: 0, anchor: .top),
                                identity: CenturyStretchModifier(scaleX: 1, scaleY: 1, opacity: 1, fractionX: 0, fractionY: 0, cornerRadius: 0)
                            )
                        )
        case 92:
            return .asymmetric(
                            insertion: .modifier(
                                active: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            ),
                            removal: .modifier(
                                active: CenturyDepthModifier(fractionX: 0, scale: 1.09, blurRadius: 2, brightness: -0.09, opacity: 0),
                                identity: CenturyDepthModifier(fractionX: 0, scale: 1, blurRadius: 0, brightness: 0, opacity: 1)
                            )
                        )
        case 93:
            return .modifier(
                            active: CenturyColorModifier(saturation: 0.15, brightness: 0.04, contrast: 0.9, hueDegrees: 0, scale: 0.992, blurRadius: 16, opacity: 1, rotationDegrees: 0),
                            identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                        )
        case 94:
            return .modifier(
                            active: CenturyColorModifier(saturation: 0.3, brightness: 0, contrast: 1, hueDegrees: 0, scale: 0.68, blurRadius: 0, opacity: 0, rotationDegrees: -32),
                            identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                        )
        case 95:
            return .modifier(
                            active: CenturyMotionModifier(fractionX: 0, fractionY: 0.09, opacity: 0, scale: 0.92, rotationDegrees: -3, anchor: .center),
                            identity: CenturyMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0)
                        )
        case 96:
            return .modifier(
                            active: CenturyDiagonalClipModifier(progress: 0, slope: 0.42, rotationDegrees: 0, opacity: 1),
                            identity: CenturyDiagonalClipModifier(progress: 1, slope: 0.35, rotationDegrees: 0, opacity: 1)
                        )
        case 97:
            return .modifier(
                            active: CenturyColorModifier(saturation: 1.35, brightness: 0.05, contrast: 1, hueDegrees: 42, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0),
                            identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                        )
        case 98:
            return .modifier(
                            active: CenturyColorModifier(saturation: 0, brightness: -0.05, contrast: 0.94, hueDegrees: 0, scale: 1.008, blurRadius: 0, opacity: 1, rotationDegrees: 0),
                            identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                        )
        case 99:
            return .modifier(
                            active: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 0.992, blurRadius: 0, opacity: 0, rotationDegrees: 0),
                            identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                        )
        case 100:
            return .modifier(
                            active: CenturyColorModifier(saturation: 1.1, brightness: 0.1, contrast: 1, hueDegrees: 0, scale: 1.15, blurRadius: 20, opacity: 1, rotationDegrees: 0),
                            identity: CenturyColorModifier(saturation: 1, brightness: 0, contrast: 1, hueDegrees: 0, scale: 1, blurRadius: 0, opacity: 1, rotationDegrees: 0)
                        )
        case 101, 102, 103, 104, 105:
            return .opacity
        default:
            return nil
        }
    }

    static func animation(for id: Int) -> Animation? {
        switch id {
        case 31:
            return .spring(response: 0.46, dampingFraction: 0.94)
        case 32:
            return .spring(response: 0.5, dampingFraction: 0.9)
        case 33:
            return .spring(response: 0.48, dampingFraction: 0.88)
        case 34:
            return .easeInOut(duration: 0.34)
        case 35:
            return .easeOut(duration: 0.38)
        case 36:
            return .spring(response: 0.44, dampingFraction: 0.9)
        case 37:
            return .spring(response: 0.52, dampingFraction: 0.86)
        case 38:
            return .spring(response: 0.42, dampingFraction: 0.92)
        case 39:
            return .spring(response: 0.36, dampingFraction: 0.78)
        case 40:
            return .spring(response: 0.46, dampingFraction: 0.8)
        case 41:
            return .spring(response: 0.44, dampingFraction: 0.88)
        case 42:
            return .spring(response: 0.34, dampingFraction: 0.8)
        case 43:
            return .spring(response: 0.38, dampingFraction: 0.82)
        case 44:
            return .spring(response: 0.48, dampingFraction: 0.88)
        case 45:
            return .spring(response: 0.4, dampingFraction: 0.66)
        case 46:
            return .easeOut(duration: 0.36)
        case 47:
            return .easeInOut(duration: 0.28)
        case 48:
            return .easeInOut(duration: 0.3)
        case 49:
            return .easeInOut(duration: 0.32)
        case 50:
            return .easeInOut(duration: 0.3)
        case 51:
            return .spring(response: 0.46, dampingFraction: 0.9)
        case 52:
            return .easeOut(duration: 0.34)
        case 53:
            return .easeInOut(duration: 0.36)
        case 54:
            return .spring(response: 0.42, dampingFraction: 0.9)
        case 55:
            return .spring(response: 0.4, dampingFraction: 0.72)
        case 56:
            return .easeOut(duration: 0.4)
        case 57:
            return .easeOut(duration: 0.38)
        case 58:
            return .spring(response: 0.44, dampingFraction: 0.8)
        case 59:
            return .spring(response: 0.46, dampingFraction: 0.92)
        case 60:
            return .easeOut(duration: 0.36)
        case 61:
            return .easeInOut(duration: 0.44)
        case 62:
            return .easeInOut(duration: 0.5)
        case 63:
            return .easeInOut(duration: 0.34)
        case 64:
            return .easeOut(duration: 0.55)
        case 65:
            return .easeOut(duration: 0.5)
        case 66:
            return .spring(response: 0.4, dampingFraction: 0.9)
        case 67:
            return .spring(response: 0.34, dampingFraction: 0.42)
        case 68:
            return .spring(response: 0.42, dampingFraction: 0.76)
        case 69:
            return .easeInOut(duration: 0.3)
        case 70:
            return .spring(response: 0.52, dampingFraction: 0.88)
        case 71:
            return .easeOut(duration: 0.36)
        case 72:
            return .easeInOut(duration: 0.38)
        case 73:
            return .easeInOut(duration: 0.6)
        case 74:
            return .spring(response: 0.5, dampingFraction: 0.84)
        case 75:
            return .easeInOut(duration: 0.32)
        case 76:
            return .spring(response: 0.44, dampingFraction: 0.82)
        case 77:
            return .easeInOut(duration: 0.55)
        case 78:
            return .spring(response: 0.56, dampingFraction: 0.86)
        case 79:
            return .spring(response: 0.38, dampingFraction: 0.6)
        case 80:
            return .spring(response: 0.4, dampingFraction: 0.74)
        case 81:
            return .spring(response: 0.42, dampingFraction: 0.84)
        case 82:
            return .easeInOut(duration: 0.34)
        case 83:
            return .spring(response: 0.4, dampingFraction: 0.8)
        case 84:
            return .spring(response: 0.46, dampingFraction: 0.86)
        case 85:
            return .spring(response: 0.32, dampingFraction: 0.55)
        case 86:
            return .easeInOut(duration: 0.5)
        case 87:
            return .spring(response: 0.48, dampingFraction: 0.88)
        case 88:
            return .easeInOut(duration: 0.42)
        case 89:
            return .spring(response: 0.46, dampingFraction: 0.82)
        case 90:
            return .easeInOut(duration: 0.48)
        case 91:
            return .easeInOut(duration: 0.36)
        case 92:
            return .easeOut(duration: 0.42)
        case 93:
            return .easeInOut(duration: 0.5)
        case 94:
            return .spring(response: 0.44, dampingFraction: 0.72)
        case 95:
            return .spring(response: 0.48, dampingFraction: 0.7)
        case 96:
            return .easeInOut(duration: 0.55)
        case 97:
            return .easeInOut(duration: 0.45)
        case 98:
            return .easeInOut(duration: 0.5)
        case 99:
            return .easeInOut(duration: 0.25)
        case 100:
            return .easeOut(duration: 0.62)
        case 101:
            return .spring(response: 0.55, dampingFraction: 0.82)
        case 102:
            return .spring(response: 0.44, dampingFraction: 0.72)
        case 103:
            return .easeInOut(duration: 0.9)
        case 104:
            return .spring(response: 0.72, dampingFraction: 0.84)
        case 105:
            return .spring(response: 0.46, dampingFraction: 0.78)
        default:
            return nil
        }
    }
}

nonisolated struct CenturyDepthModifier: ViewModifier, Animatable {
    var fractionX: Double = 0
    var scale: Double = 1
    var blurRadius: Double = 0
    var brightness: Double = 0
    var opacity: Double = 1

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>> {
        get { AnimatablePair(fractionX, AnimatablePair(scale, AnimatablePair(blurRadius, AnimatablePair(brightness, opacity)))) }
        set {
            fractionX = newValue.first
            scale = newValue.second.first
            blurRadius = newValue.second.second.first
            brightness = newValue.second.second.second.first
            opacity = newValue.second.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .blur(radius: blurRadius)
            .brightness(brightness)
            .opacity(opacity)
            .visualEffect { view, proxy in
                view.offset(x: proxy.size.width * fractionX, y: 0)
            }
    }
}

nonisolated struct CenturyCardModifier: ViewModifier, Animatable {
    var fractionY: Double = 0
    var scale: Double = 1
    var cornerRadius: Double = 0
    var shadowRadius: Double = 0
    var shadowOpacity: Double = 0
    var brightness: Double = 0
    var opacity: Double = 1
    var anchor: UnitPoint = .center

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>>>> {
        get { AnimatablePair(fractionY, AnimatablePair(scale, AnimatablePair(cornerRadius, AnimatablePair(shadowRadius, AnimatablePair(shadowOpacity, AnimatablePair(brightness, opacity)))))) }
        set {
            fractionY = newValue.first
            scale = newValue.second.first
            cornerRadius = newValue.second.second.first
            shadowRadius = newValue.second.second.second.first
            shadowOpacity = newValue.second.second.second.second.first
            brightness = newValue.second.second.second.second.second.first
            opacity = newValue.second.second.second.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .scaleEffect(scale, anchor: anchor)
            .brightness(brightness)
            .shadow(color: .black.opacity(shadowOpacity), radius: shadowRadius, x: 0, y: shadowRadius * 0.5)
            .opacity(opacity)
            .visualEffect { view, proxy in
                view.offset(x: 0, y: proxy.size.height * fractionY)
            }
    }
}

nonisolated struct CenturyInsetClipShape: Shape, Animatable {
    var insetTop: Double = 0
    var insetBottom: Double = 0
    var insetLeading: Double = 0
    var insetTrailing: Double = 0
    var cornerRadius: Double = 0

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>> {
        get { AnimatablePair(insetTop, AnimatablePair(insetBottom, AnimatablePair(insetLeading, AnimatablePair(insetTrailing, cornerRadius)))) }
        set {
            insetTop = newValue.first
            insetBottom = newValue.second.first
            insetLeading = newValue.second.second.first
            insetTrailing = newValue.second.second.second.first
            cornerRadius = newValue.second.second.second.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let x = rect.minX + rect.width * insetLeading
        let y = rect.minY + rect.height * insetTop
        let width = max(rect.width * (1 - insetLeading - insetTrailing), 0.001)
        let height = max(rect.height * (1 - insetTop - insetBottom), 0.001)
        let clipRect = CGRect(x: x, y: y, width: width, height: height)
        return Path(roundedRect: clipRect, cornerRadius: cornerRadius, style: .continuous)
    }
}

nonisolated struct CenturyClipModifier: ViewModifier, Animatable {
    var insetTop: Double = 0
    var insetBottom: Double = 0
    var insetLeading: Double = 0
    var insetTrailing: Double = 0
    var cornerRadius: Double = 0
    var scale: Double = 1
    var fractionX: Double = 0
    var fractionY: Double = 0
    var opacity: Double = 1

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>>>>>> {
        get { AnimatablePair(insetTop, AnimatablePair(insetBottom, AnimatablePair(insetLeading, AnimatablePair(insetTrailing, AnimatablePair(cornerRadius, AnimatablePair(scale, AnimatablePair(fractionX, AnimatablePair(fractionY, opacity)))))))) }
        set {
            insetTop = newValue.first
            insetBottom = newValue.second.first
            insetLeading = newValue.second.second.first
            insetTrailing = newValue.second.second.second.first
            cornerRadius = newValue.second.second.second.second.first
            scale = newValue.second.second.second.second.second.first
            fractionX = newValue.second.second.second.second.second.second.first
            fractionY = newValue.second.second.second.second.second.second.second.first
            opacity = newValue.second.second.second.second.second.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .clipShape(
                CenturyInsetClipShape(
                    insetTop: insetTop,
                    insetBottom: insetBottom,
                    insetLeading: insetLeading,
                    insetTrailing: insetTrailing,
                    cornerRadius: cornerRadius
                )
            )
            .scaleEffect(scale)
            .opacity(opacity)
            .visualEffect { view, proxy in
                view.offset(x: proxy.size.width * fractionX, y: proxy.size.height * fractionY)
            }
    }
}

nonisolated struct CenturySidePanelModifier: ViewModifier, Animatable {
    var fractionX: Double = 0
    var leadingCornerRadius: Double = 0
    var trailingCornerRadius: Double = 0
    var shadowRadius: Double = 0
    var shadowOpacity: Double = 0
    var opacity: Double = 1

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>>> {
        get { AnimatablePair(fractionX, AnimatablePair(leadingCornerRadius, AnimatablePair(trailingCornerRadius, AnimatablePair(shadowRadius, AnimatablePair(shadowOpacity, opacity))))) }
        set {
            fractionX = newValue.first
            leadingCornerRadius = newValue.second.first
            trailingCornerRadius = newValue.second.second.first
            shadowRadius = newValue.second.second.second.first
            shadowOpacity = newValue.second.second.second.second.first
            opacity = newValue.second.second.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: leadingCornerRadius,
                    bottomLeadingRadius: leadingCornerRadius,
                    bottomTrailingRadius: trailingCornerRadius,
                    topTrailingRadius: trailingCornerRadius,
                    style: .continuous
                )
            )
            .shadow(color: .black.opacity(shadowOpacity), radius: shadowRadius, x: -shadowRadius * 0.4, y: 0)
            .opacity(opacity)
            .visualEffect { view, proxy in
                view.offset(x: proxy.size.width * fractionX, y: 0)
            }
    }
}

nonisolated struct CenturySheetModifier: ViewModifier, Animatable {
    var fractionY: Double = 0
    var topCornerRadius: Double = 0
    var bottomCornerRadius: Double = 0
    var scale: Double = 1
    var shadowRadius: Double = 0
    var shadowOpacity: Double = 0
    var opacity: Double = 1

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>>>> {
        get { AnimatablePair(fractionY, AnimatablePair(topCornerRadius, AnimatablePair(bottomCornerRadius, AnimatablePair(scale, AnimatablePair(shadowRadius, AnimatablePair(shadowOpacity, opacity)))))) }
        set {
            fractionY = newValue.first
            topCornerRadius = newValue.second.first
            bottomCornerRadius = newValue.second.second.first
            scale = newValue.second.second.second.first
            shadowRadius = newValue.second.second.second.second.first
            shadowOpacity = newValue.second.second.second.second.second.first
            opacity = newValue.second.second.second.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: topCornerRadius,
                    bottomLeadingRadius: bottomCornerRadius,
                    bottomTrailingRadius: bottomCornerRadius,
                    topTrailingRadius: topCornerRadius,
                    style: .continuous
                )
            )
            .scaleEffect(scale, anchor: .bottom)
            .shadow(color: .black.opacity(shadowOpacity), radius: shadowRadius, x: 0, y: -shadowRadius * 0.35)
            .opacity(opacity)
            .visualEffect { view, proxy in
                view.offset(x: 0, y: proxy.size.height * fractionY)
            }
    }
}

nonisolated struct CenturyStretchModifier: ViewModifier, Animatable {
    var scaleX: Double = 1
    var scaleY: Double = 1
    var opacity: Double = 1
    var fractionX: Double = 0
    var fractionY: Double = 0
    var cornerRadius: Double = 0
    var anchor: UnitPoint = .center

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>>> {
        get { AnimatablePair(scaleX, AnimatablePair(scaleY, AnimatablePair(opacity, AnimatablePair(fractionX, AnimatablePair(fractionY, cornerRadius))))) }
        set {
            scaleX = newValue.first
            scaleY = newValue.second.first
            opacity = newValue.second.second.first
            fractionX = newValue.second.second.second.first
            fractionY = newValue.second.second.second.second.first
            cornerRadius = newValue.second.second.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .scaleEffect(x: scaleX, y: scaleY, anchor: anchor)
            .opacity(opacity)
            .visualEffect { view, proxy in
                view.offset(x: proxy.size.width * fractionX, y: proxy.size.height * fractionY)
            }
    }
}

nonisolated struct CenturyColorModifier: ViewModifier, Animatable {
    var saturation: Double = 1
    var brightness: Double = 0
    var contrast: Double = 1
    var hueDegrees: Double = 0
    var scale: Double = 1
    var blurRadius: Double = 0
    var opacity: Double = 1
    var rotationDegrees: Double = 0

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>>>>> {
        get { AnimatablePair(saturation, AnimatablePair(brightness, AnimatablePair(contrast, AnimatablePair(hueDegrees, AnimatablePair(scale, AnimatablePair(blurRadius, AnimatablePair(opacity, rotationDegrees))))))) }
        set {
            saturation = newValue.first
            brightness = newValue.second.first
            contrast = newValue.second.second.first
            hueDegrees = newValue.second.second.second.first
            scale = newValue.second.second.second.second.first
            blurRadius = newValue.second.second.second.second.second.first
            opacity = newValue.second.second.second.second.second.second.first
            rotationDegrees = newValue.second.second.second.second.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .saturation(saturation)
            .brightness(brightness)
            .contrast(contrast)
            .hueRotation(.degrees(hueDegrees))
            .blur(radius: blurRadius)
            .scaleEffect(scale)
            .rotationEffect(.degrees(rotationDegrees))
            .opacity(opacity)
    }
}

nonisolated struct CenturyMotionModifier: ViewModifier, Animatable {
    var fractionX: Double = 0
    var fractionY: Double = 0
    var opacity: Double = 1
    var scale: Double = 1
    var rotationDegrees: Double = 0
    var anchor: UnitPoint = .center

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>> {
        get { AnimatablePair(fractionX, AnimatablePair(fractionY, AnimatablePair(opacity, AnimatablePair(scale, rotationDegrees)))) }
        set {
            fractionX = newValue.first
            fractionY = newValue.second.first
            opacity = newValue.second.second.first
            scale = newValue.second.second.second.first
            rotationDegrees = newValue.second.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale, anchor: anchor)
            .rotationEffect(.degrees(rotationDegrees), anchor: anchor)
            .opacity(opacity)
            .visualEffect { view, proxy in
                view.offset(x: proxy.size.width * fractionX, y: proxy.size.height * fractionY)
            }
    }
}

nonisolated struct CenturyIrisModifier: ViewModifier, Animatable {
    var progress: Double = 1
    var centerX: Double = 0.5
    var centerY: Double = 0.5
    var scale: Double = 1
    var brightness: Double = 0
    var saturation: Double = 1
    var opacity: Double = 1

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>>>> {
        get { AnimatablePair(progress, AnimatablePair(centerX, AnimatablePair(centerY, AnimatablePair(scale, AnimatablePair(brightness, AnimatablePair(saturation, opacity)))))) }
        set {
            progress = newValue.first
            centerX = newValue.second.first
            centerY = newValue.second.second.first
            scale = newValue.second.second.second.first
            brightness = newValue.second.second.second.second.first
            saturation = newValue.second.second.second.second.second.first
            opacity = newValue.second.second.second.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .brightness(brightness)
            .saturation(saturation)
            .opacity(opacity)
            .mask {
                GeometryReader { proxy in
                    let diagonal = sqrt(proxy.size.width * proxy.size.width + proxy.size.height * proxy.size.height)
                    let diameter = max(diagonal * progress, 0.001)
                    Circle()
                        .frame(width: diameter, height: diameter)
                        .position(x: proxy.size.width * centerX, y: proxy.size.height * centerY)
                }
            }
    }
}

nonisolated struct CenturyMaskModifier: ViewModifier, Animatable {
    var progress: Double = 1
    var opacity: Double = 1
    var saturation: Double = 1
    var horizontal: Bool = false
    var reversed: Bool = false

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
        get { AnimatablePair(progress, AnimatablePair(opacity, saturation)) }
        set {
            progress = newValue.first
            opacity = newValue.second.first
            saturation = newValue.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .saturation(saturation)
            .opacity(opacity)
            .mask {
                GeometryReader { proxy in
                    let span = horizontal ? proxy.size.width : proxy.size.height
                    LinearGradient(
                        stops: [
                            Gradient.Stop(color: .black, location: 0),
                            Gradient.Stop(color: .black, location: 0.625),
                            Gradient.Stop(color: .clear, location: 0.875),
                            Gradient.Stop(color: .clear, location: 1)
                        ],
                        startPoint: horizontal ? (reversed ? .trailing : .leading) : .top,
                        endPoint: horizontal ? (reversed ? .leading : .trailing) : .bottom
                    )
                    .frame(
                        width: horizontal ? proxy.size.width * 1.6 : proxy.size.width,
                        height: horizontal ? proxy.size.height : proxy.size.height * 1.6
                    )
                    .offset(
                        x: horizontal ? (reversed ? (1 - progress) : (progress - 1)) * span * 1.4 : 0,
                        y: horizontal ? 0 : (progress - 1) * span * 1.4
                    )
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                }
            }
    }
}

nonisolated struct CenturyWaveClipShape: Shape, Animatable {
    var progress: Double = 1
    var amplitude: Double = 0.04

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(progress, amplitude) }
        set {
            progress = newValue.first
            amplitude = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let baseY = rect.maxY - rect.height * progress
        let steps = 48
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        for step in 0...steps {
            let t = Double(step) / Double(steps)
            let x = rect.minX + rect.width * t
            let y = baseY + sin(t * Double.pi * 2) * rect.height * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

nonisolated struct CenturyWaveClipModifier: ViewModifier, Animatable {
    var progress: Double = 1
    var amplitude: Double = 0.04
    var opacity: Double = 1

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
        get { AnimatablePair(progress, AnimatablePair(amplitude, opacity)) }
        set {
            progress = newValue.first
            amplitude = newValue.second.first
            opacity = newValue.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .clipShape(CenturyWaveClipShape(progress: progress, amplitude: amplitude))
            .opacity(opacity)
    }
}

nonisolated struct CenturyVignetteModifier: ViewModifier, Animatable {
    var progress: Double = 1
    var scale: Double = 1
    var opacity: Double = 1

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
        get { AnimatablePair(progress, AnimatablePair(scale, opacity)) }
        set {
            progress = newValue.first
            scale = newValue.second.first
            opacity = newValue.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .opacity(opacity)
            .mask {
                GeometryReader { proxy in
                    let diagonal = sqrt(proxy.size.width * proxy.size.width + proxy.size.height * proxy.size.height)
                    RadialGradient(
                        stops: [
                            Gradient.Stop(color: .black, location: 0),
                            Gradient.Stop(color: .black, location: 0.55),
                            Gradient.Stop(color: .clear, location: 1)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: max(diagonal * 0.72 * progress, 0.001)
                    )
                    .frame(width: proxy.size.width, height: proxy.size.height)
                }
            }
    }
}

nonisolated struct CenturyTiltModifier: ViewModifier, Animatable {
    var angleXDegrees: Double = 0
    var angleYDegrees: Double = 0
    var fractionX: Double = 0
    var fractionY: Double = 0
    var scale: Double = 1
    var opacity: Double = 1
    var anchor: UnitPoint = .center

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>>> {
        get { AnimatablePair(angleXDegrees, AnimatablePair(angleYDegrees, AnimatablePair(fractionX, AnimatablePair(fractionY, AnimatablePair(scale, opacity))))) }
        set {
            angleXDegrees = newValue.first
            angleYDegrees = newValue.second.first
            fractionX = newValue.second.second.first
            fractionY = newValue.second.second.second.first
            scale = newValue.second.second.second.second.first
            opacity = newValue.second.second.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale, anchor: anchor)
            .rotation3DEffect(
                .degrees(angleXDegrees),
                axis: (x: 1, y: 0, z: 0),
                anchor: anchor,
                perspective: 0.55
            )
            .rotation3DEffect(
                .degrees(angleYDegrees),
                axis: (x: 0, y: 1, z: 0),
                anchor: anchor,
                perspective: 0.55
            )
            .opacity(opacity)
            .visualEffect { view, proxy in
                view.offset(x: proxy.size.width * fractionX, y: proxy.size.height * fractionY)
            }
    }
}


nonisolated struct CenturyAccordionModifier: ViewModifier, Animatable {
    var progress: Double = 1
    var parallax: Double = 0.12
    var opacity: Double = 1

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
        get { AnimatablePair(progress, AnimatablePair(parallax, opacity)) }
        set {
            progress = newValue.first
            parallax = newValue.second.first
            opacity = newValue.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .opacity(opacity)
            .visualEffect { view, proxy in
                view.offset(x: 0, y: (1 - progress) * proxy.size.height * parallax)
            }
            .clipShape(
                CenturyInsetClipShape(
                    insetTop: (1 - progress) * 0.5,
                    insetBottom: (1 - progress) * 0.5,
                    insetLeading: 0,
                    insetTrailing: 0,
                    cornerRadius: 16 * (1 - progress)
                )
            )
    }
}

nonisolated struct CenturyDiagonalClipShape: Shape, Animatable {
    var progress: Double = 1
    var slope: Double = 0.35

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(progress, slope) }
        set {
            progress = newValue.first
            slope = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let reach = rect.width * (1 + slope)
        let edge = rect.minX - rect.width * slope + reach * progress
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: edge, y: rect.minY))
        path.addLine(to: CGPoint(x: edge - rect.width * slope, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

nonisolated struct CenturyDiagonalClipModifier: ViewModifier, Animatable {
    var progress: Double = 1
    var slope: Double = 0.35
    var rotationDegrees: Double = 0
    var opacity: Double = 1

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>> {
        get { AnimatablePair(progress, AnimatablePair(slope, AnimatablePair(rotationDegrees, opacity))) }
        set {
            progress = newValue.first
            slope = newValue.second.first
            rotationDegrees = newValue.second.second.first
            opacity = newValue.second.second.second
        }
    }

    func body(content: Content) -> some View {
        content
            .clipShape(CenturyDiagonalClipShape(progress: progress, slope: slope))
            .rotationEffect(.degrees(rotationDegrees))
            .opacity(opacity)
    }
}
