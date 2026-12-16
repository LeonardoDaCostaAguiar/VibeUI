enum RenewedTransitionExports {
    static func snippet(for id: Int) -> String? {
        switch id {
        case 2:
            return standardSnippet(
                firstTitle: "Home",
                secondTitle: "Sheet",
                transition: """
                .modifier(
                            active: RenewedSheetRiseModifier(fractionY: 1, topCornerRadius: 28, opacity: 1),
                            identity: RenewedSheetRiseModifier(fractionY: 0, topCornerRadius: 0, opacity: 1)
                        )
                """,
                animation: ".spring(response: 0.45, dampingFraction: 0.86)",
                modifierSource: sheetRiseModifierSource
            )
        case 3:
            return directionalSnippet(
                firstTitle: "Tab One",
                secondTitle: "Tab Two",
                forwardTransition: """
                .asymmetric(
                            insertion: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: 0.07, fractionY: 0, opacity: 0, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            ),
                            removal: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: -0.07, fractionY: 0, opacity: 0, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            )
                        )
                """,
                backwardTransition: """
                .asymmetric(
                            insertion: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: -0.07, fractionY: 0, opacity: 0, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            ),
                            removal: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: 0.07, fractionY: 0, opacity: 0, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            )
                        )
                """,
                animation: ".spring(response: 0.36, dampingFraction: 0.92)",
                modifierSource: fractionalMotionModifierSource
            )
        case 11:
            return directionalSnippet(
                firstTitle: "Step One",
                secondTitle: "Step Two",
                forwardTransition: """
                .asymmetric(
                            insertion: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: 1, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            ),
                            removal: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: -1, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            )
                        )
                """,
                backwardTransition: """
                .asymmetric(
                            insertion: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: -1, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            ),
                            removal: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: 1, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            )
                        )
                """,
                animation: ".spring(response: 0.48, dampingFraction: 0.94)",
                modifierSource: fractionalMotionModifierSource
            )
        case 12:
            return standardSnippet(
                firstTitle: "Feed",
                secondTitle: "Banner",
                transition: """
                .modifier(
                            active: RenewedFractionalMotionModifier(fractionX: 0, fractionY: -1, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center),
                            identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                        )
                """,
                animation: ".spring(response: 0.42, dampingFraction: 0.78)",
                modifierSource: fractionalMotionModifierSource
            )
        case 13:
            return standardSnippet(
                firstTitle: "Content",
                secondTitle: "Toast",
                transition: """
                .modifier(
                            active: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0.14, opacity: 0, scale: 0.96, rotationDegrees: 0, anchor: .bottom),
                            identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .bottom)
                        )
                """,
                animation: ".spring(response: 0.38, dampingFraction: 0.72)",
                modifierSource: fractionalMotionModifierSource
            )
        case 14:
            return standardSnippet(
                firstTitle: "Content",
                secondTitle: "Popover",
                transition: """
                .modifier(
                            active: RenewedFractionalMotionModifier(fractionX: 0.04, fractionY: -0.03, opacity: 0, scale: 0.82, rotationDegrees: 0, anchor: .topTrailing),
                            identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .topTrailing)
                        )
                """,
                animation: ".spring(response: 0.32, dampingFraction: 0.82)",
                modifierSource: fractionalMotionModifierSource
            )
        case 15:
            return standardSnippet(
                firstTitle: "Content",
                secondTitle: "Drawer",
                transition: """
                .modifier(
                            active: RenewedFractionalMotionModifier(fractionX: -0.86, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center),
                            identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                        )
                """,
                animation: ".spring(response: 0.45, dampingFraction: 0.88)",
                modifierSource: fractionalMotionModifierSource
            )
        case 16:
            return standardSnippet(
                firstTitle: "Empty State",
                secondTitle: "Content Card",
                transition: """
                .modifier(
                            active: RenewedCardLiftModifier(offsetY: 18, scale: 0.97, shadowRadius: 2, shadowOpacity: 0.04, opacity: 0),
                            identity: RenewedCardLiftModifier(offsetY: 0, scale: 1, shadowRadius: 18, shadowOpacity: 0.18, opacity: 1)
                        )
                """,
                animation: ".spring(response: 0.42, dampingFraction: 0.85)",
                modifierSource: cardLiftModifierSource
            )
        case 17:
            return standardSnippet(
                firstTitle: "Gallery",
                secondTitle: "Photo Detail",
                transition: """
                .modifier(
                            active: RenewedFractionalMotionModifier(fractionX: 0, fractionY: -0.02, opacity: 0, scale: 1.1, rotationDegrees: 0, anchor: .center),
                            identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                        )
                """,
                animation: ".easeOut(duration: 0.45)",
                modifierSource: fractionalMotionModifierSource
            )
        case 18:
            return standardSnippet(
                firstTitle: "Miniplayer",
                secondTitle: "Now Playing",
                transition: """
                .modifier(
                            active: RenewedAnchoredExpandModifier(fractionY: 0.18, scale: 0.88, cornerRadius: 28, opacity: 0, anchor: .bottom),
                            identity: RenewedAnchoredExpandModifier(fractionY: 0, scale: 1, cornerRadius: 0, opacity: 1, anchor: .bottom)
                        )
                """,
                animation: ".spring(response: 0.5, dampingFraction: 0.86)",
                modifierSource: anchoredExpandModifierSource
            )
        case 19:
            return standardSnippet(
                firstTitle: "Card",
                secondTitle: "Card Detail",
                transition: """
                .modifier(
                            active: RenewedInsetClipModifier(insetXFraction: 0.14, insetYFraction: 0.2, cornerRadius: 28, scale: 1.04, opacity: 0.5),
                            identity: RenewedInsetClipModifier(insetXFraction: 0, insetYFraction: 0, cornerRadius: 0, scale: 1, opacity: 1)
                        )
                """,
                animation: ".easeInOut(duration: 0.42)",
                modifierSource: insetClipModifierSource
            )
        case 21:
            return standardSnippet(
                firstTitle: "List",
                secondTitle: "New Row",
                transition: """
                .modifier(
                            active: RenewedRowRevealModifier(progress: 0, offsetY: -8, cornerRadius: 12, opacity: 0),
                            identity: RenewedRowRevealModifier(progress: 1, offsetY: 0, cornerRadius: 0, opacity: 1)
                        )
                """,
                animation: ".easeOut(duration: 0.32)",
                modifierSource: rowRevealModifierSource
            )
        case 22:
            return standardSnippet(
                firstTitle: "Search",
                secondTitle: "Results",
                transition: """
                .modifier(
                            active: RenewedSoftMaskModifier(progress: 0, opacity: 1),
                            identity: RenewedSoftMaskModifier(progress: 1, opacity: 1)
                        )
                """,
                animation: ".easeOut(duration: 0.45)",
                modifierSource: softMaskModifierSource
            )
        case 24:
            return standardSnippet(
                firstTitle: "Muted Photo",
                secondTitle: "Photo",
                transition: """
                .modifier(
                            active: RenewedColorizeModifier(saturation: 0.12, scale: 1.03, opacity: 0),
                            identity: RenewedColorizeModifier(saturation: 1, scale: 1, opacity: 1)
                        )
                """,
                animation: ".easeInOut(duration: 0.5)",
                modifierSource: colorizeModifierSource
            )
        case 25:
            return directionalSnippet(
                firstTitle: "Card One",
                secondTitle: "Card Two",
                forwardTransition: """
                .asymmetric(
                            insertion: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: 0.55, fractionY: 0, opacity: 0, scale: 0.96, rotationDegrees: 3, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            ),
                            removal: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: -0.55, fractionY: 0, opacity: 0, scale: 0.96, rotationDegrees: -3, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            )
                        )
                """,
                backwardTransition: """
                .asymmetric(
                            insertion: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: -0.55, fractionY: 0, opacity: 0, scale: 0.96, rotationDegrees: -3, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            ),
                            removal: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: 0.55, fractionY: 0, opacity: 0, scale: 0.96, rotationDegrees: 3, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            )
                        )
                """,
                animation: ".spring(response: 0.48, dampingFraction: 0.82)",
                modifierSource: fractionalMotionModifierSource
            )
        case 26:
            return standardSnippet(
                firstTitle: "Home",
                secondTitle: "Paywall",
                transition: """
                .modifier(
                            active: RenewedTiltSheetModifier(angleDegrees: 7, fractionY: 0.24, opacity: 0),
                            identity: RenewedTiltSheetModifier(angleDegrees: 0, fractionY: 0, opacity: 1)
                        )
                """,
                animation: ".spring(response: 0.52, dampingFraction: 0.88)",
                modifierSource: tiltSheetModifierSource
            )
        case 27:
            return directionalSnippet(
                firstTitle: "Form Step One",
                secondTitle: "Form Step Two",
                forwardTransition: """
                .asymmetric(
                            insertion: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0.1, opacity: 0, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            ),
                            removal: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: 0, fractionY: -0.06, opacity: 0, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            )
                        )
                """,
                backwardTransition: """
                .asymmetric(
                            insertion: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: 0, fractionY: -0.06, opacity: 0, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            ),
                            removal: .modifier(
                                active: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0.1, opacity: 0, scale: 1, rotationDegrees: 0, anchor: .center),
                                identity: RenewedFractionalMotionModifier(fractionX: 0, fractionY: 0, opacity: 1, scale: 1, rotationDegrees: 0, anchor: .center)
                            )
                        )
                """,
                animation: ".easeInOut(duration: 0.34)",
                modifierSource: fractionalMotionModifierSource
            )
        case 29:
            return standardSnippet(
                firstTitle: "Status",
                secondTitle: "Live Activity",
                transition: """
                .modifier(
                            active: RenewedAnchoredExpandModifier(fractionY: -0.05, scale: 0.86, cornerRadius: 28, opacity: 0, anchor: .top),
                            identity: RenewedAnchoredExpandModifier(fractionY: 0, scale: 1, cornerRadius: 0, opacity: 1, anchor: .top)
                        )
                """,
                animation: ".spring(response: 0.42, dampingFraction: 0.8)",
                modifierSource: anchoredExpandModifierSource
            )
        default:
            return nil
        }
    }

    private static func standardSnippet(
        firstTitle: String,
        secondTitle: String,
        transition: String,
        animation: String,
        modifierSource: String
    ) -> String {
        let example = """
            import SwiftUI

            struct ExampleTransitionView: View {
                @Environment(\\.accessibilityReduceMotion) private var reduceMotion
                @State private var showsSecond = false

                private var activeTransition: AnyTransition {
                    if reduceMotion {
                        return .opacity
                    }
                    return \(transition)
                }

                var body: some View {
                    VStack(spacing: 20) {
                        ZStack {
                            if showsSecond {
                                screen(title: "\(secondTitle)", color: .indigo)
                                    .transition(activeTransition)
                            } else {
                                screen(title: "\(firstTitle)", color: .teal)
                                    .transition(activeTransition)
                            }
                        }
                        .frame(width: 320, height: 480)
                        Button("Toggle screen") {
                            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : \(animation)) {
                                showsSecond.toggle()
                            }
                        }
                    }
                    .padding(24)
                }

                private func screen(title: String, color: Color) -> some View {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(color.gradient)
                        .overlay {
                            Text(title)
                                .font(.title.bold())
                                .foregroundStyle(.white)
                        }
                }
            }
            """
        return example + "\n\n" + modifierSource + "\n"
    }

    private static func directionalSnippet(
        firstTitle: String,
        secondTitle: String,
        forwardTransition: String,
        backwardTransition: String,
        animation: String,
        modifierSource: String
    ) -> String {
        let example = """
            import SwiftUI

            struct ExampleTransitionView: View {
                @Environment(\\.accessibilityReduceMotion) private var reduceMotion
                @State private var showsSecond = false
                @State private var isForward = true

                private var activeTransition: AnyTransition {
                    if reduceMotion {
                        return .opacity
                    }
                    return isForward ? \(forwardTransition) : \(backwardTransition)
                }

                var body: some View {
                    VStack(spacing: 20) {
                        ZStack {
                            if showsSecond {
                                screen(title: "\(secondTitle)", color: .indigo)
                                    .transition(activeTransition)
                            } else {
                                screen(title: "\(firstTitle)", color: .teal)
                                    .transition(activeTransition)
                            }
                        }
                        .frame(width: 320, height: 480)
                        Button("Toggle screen") {
                            isForward = !showsSecond
                            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : \(animation)) {
                                showsSecond.toggle()
                            }
                        }
                    }
                    .padding(24)
                }

                private func screen(title: String, color: Color) -> some View {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(color.gradient)
                        .overlay {
                            Text(title)
                                .font(.title.bold())
                                .foregroundStyle(.white)
                        }
                }
            }
            """
        return example + "\n\n" + modifierSource + "\n"
    }

    private static let sheetRiseModifierSource = """
        nonisolated struct RenewedSheetRiseModifier: ViewModifier, Animatable {
            var fractionY: Double = 0
            var topCornerRadius: Double = 0
            var opacity: Double = 1

            var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
                get { AnimatablePair(fractionY, AnimatablePair(topCornerRadius, opacity)) }
                set {
                    fractionY = newValue.first
                    topCornerRadius = newValue.second.first
                    opacity = newValue.second.second
                }
            }

            func body(content: Content) -> some View {
                content
                    .clipShape(
                        UnevenRoundedRectangle(
                            topLeadingRadius: topCornerRadius,
                            bottomLeadingRadius: 0,
                            bottomTrailingRadius: 0,
                            topTrailingRadius: topCornerRadius,
                            style: .continuous
                        )
                    )
                    .opacity(opacity)
                    .visualEffect { view, proxy in
                        view.offset(x: 0, y: proxy.size.height * fractionY)
                    }
            }
        }
        """

    private static let fractionalMotionModifierSource = """
        nonisolated struct RenewedFractionalMotionModifier: ViewModifier, Animatable {
            var fractionX: Double = 0
            var fractionY: Double = 0
            var opacity: Double = 1
            var scale: Double = 1
            var rotationDegrees: Double = 0
            var anchor: UnitPoint = .center

            var animatableData: AnimatablePair<AnimatablePair<Double, Double>, AnimatablePair<Double, AnimatablePair<Double, Double>>> {
                get {
                    AnimatablePair(
                        AnimatablePair(fractionX, fractionY),
                        AnimatablePair(opacity, AnimatablePair(scale, rotationDegrees))
                    )
                }
                set {
                    fractionX = newValue.first.first
                    fractionY = newValue.first.second
                    opacity = newValue.second.first
                    scale = newValue.second.second.first
                    rotationDegrees = newValue.second.second.second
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
        """

    private static let cardLiftModifierSource = """
        nonisolated struct RenewedCardLiftModifier: ViewModifier, Animatable {
            var offsetY: Double = 0
            var scale: Double = 1
            var shadowRadius: Double = 18
            var shadowOpacity: Double = 0.18
            var opacity: Double = 1

            var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>> {
                get {
                    AnimatablePair(
                        offsetY,
                        AnimatablePair(scale, AnimatablePair(shadowRadius, AnimatablePair(shadowOpacity, opacity)))
                    )
                }
                set {
                    offsetY = newValue.first
                    scale = newValue.second.first
                    shadowRadius = newValue.second.second.first
                    shadowOpacity = newValue.second.second.second.first
                    opacity = newValue.second.second.second.second
                }
            }

            func body(content: Content) -> some View {
                content
                    .scaleEffect(scale)
                    .shadow(color: .black.opacity(shadowOpacity), radius: shadowRadius, x: 0, y: shadowRadius * 0.55)
                    .offset(y: offsetY)
                    .opacity(opacity)
            }
        }
        """

    private static let anchoredExpandModifierSource = """
        nonisolated struct RenewedAnchoredExpandModifier: ViewModifier, Animatable {
            var fractionY: Double = 0
            var scale: Double = 1
            var cornerRadius: Double = 0
            var opacity: Double = 1
            var anchor: UnitPoint = .center

            var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>> {
                get {
                    AnimatablePair(
                        fractionY,
                        AnimatablePair(scale, AnimatablePair(cornerRadius, opacity))
                    )
                }
                set {
                    fractionY = newValue.first
                    scale = newValue.second.first
                    cornerRadius = newValue.second.second.first
                    opacity = newValue.second.second.second
                }
            }

            func body(content: Content) -> some View {
                content
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                    .scaleEffect(scale, anchor: anchor)
                    .opacity(opacity)
                    .visualEffect { view, proxy in
                        view.offset(x: 0, y: proxy.size.height * fractionY)
                    }
            }
        }
        """

    private static let insetClipModifierSource = """
        nonisolated struct RenewedInsetClipShape: Shape, Animatable {
            var insetXFraction: Double = 0
            var insetYFraction: Double = 0
            var cornerRadius: Double = 0

            var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
                get { AnimatablePair(insetXFraction, AnimatablePair(insetYFraction, cornerRadius)) }
                set {
                    insetXFraction = newValue.first
                    insetYFraction = newValue.second.first
                    cornerRadius = newValue.second.second
                }
            }

            func path(in rect: CGRect) -> Path {
                let insetRect = rect.insetBy(dx: rect.width * insetXFraction, dy: rect.height * insetYFraction)
                return Path(roundedRect: insetRect, cornerRadius: cornerRadius, style: .continuous)
            }
        }

        nonisolated struct RenewedInsetClipModifier: ViewModifier, Animatable {
            var insetXFraction: Double = 0
            var insetYFraction: Double = 0
            var cornerRadius: Double = 0
            var scale: Double = 1
            var opacity: Double = 1

            var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>>> {
                get {
                    AnimatablePair(
                        insetXFraction,
                        AnimatablePair(insetYFraction, AnimatablePair(cornerRadius, AnimatablePair(scale, opacity)))
                    )
                }
                set {
                    insetXFraction = newValue.first
                    insetYFraction = newValue.second.first
                    cornerRadius = newValue.second.second.first
                    scale = newValue.second.second.second.first
                    opacity = newValue.second.second.second.second
                }
            }

            func body(content: Content) -> some View {
                content
                    .clipShape(
                        RenewedInsetClipShape(
                            insetXFraction: insetXFraction,
                            insetYFraction: insetYFraction,
                            cornerRadius: cornerRadius
                        )
                    )
                    .scaleEffect(scale)
                    .opacity(opacity)
            }
        }
        """

    private static let rowRevealModifierSource = """
        nonisolated struct RenewedTopRevealShape: Shape, Animatable {
            var progress: Double = 1
            var cornerRadius: Double = 0

            var animatableData: AnimatablePair<Double, Double> {
                get { AnimatablePair(progress, cornerRadius) }
                set {
                    progress = newValue.first
                    cornerRadius = newValue.second
                }
            }

            func path(in rect: CGRect) -> Path {
                let revealedRect = CGRect(
                    x: rect.minX,
                    y: rect.minY,
                    width: rect.width,
                    height: max(rect.height * progress, 0.001)
                )
                return Path(roundedRect: revealedRect, cornerRadius: cornerRadius, style: .continuous)
            }
        }

        nonisolated struct RenewedRowRevealModifier: ViewModifier, Animatable {
            var progress: Double = 1
            var offsetY: Double = 0
            var cornerRadius: Double = 0
            var opacity: Double = 1

            var animatableData: AnimatablePair<Double, AnimatablePair<Double, AnimatablePair<Double, Double>>> {
                get {
                    AnimatablePair(
                        progress,
                        AnimatablePair(offsetY, AnimatablePair(cornerRadius, opacity))
                    )
                }
                set {
                    progress = newValue.first
                    offsetY = newValue.second.first
                    cornerRadius = newValue.second.second.first
                    opacity = newValue.second.second.second
                }
            }

            func body(content: Content) -> some View {
                content
                    .clipShape(RenewedTopRevealShape(progress: progress, cornerRadius: cornerRadius))
                    .offset(y: offsetY)
                    .opacity(opacity)
            }
        }
        """

    private static let softMaskModifierSource = """
        nonisolated struct RenewedSoftMaskModifier: ViewModifier, Animatable {
            var progress: Double = 1
            var opacity: Double = 1

            var animatableData: AnimatablePair<Double, Double> {
                get { AnimatablePair(progress, opacity) }
                set {
                    progress = newValue.first
                    opacity = newValue.second
                }
            }

            func body(content: Content) -> some View {
                content
                    .opacity(opacity)
                    .mask {
                        GeometryReader { proxy in
                            LinearGradient(
                                stops: [
                                    Gradient.Stop(color: .black, location: 0),
                                    Gradient.Stop(color: .black, location: 0.625),
                                    Gradient.Stop(color: .clear, location: 0.875),
                                    Gradient.Stop(color: .clear, location: 1)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .frame(width: proxy.size.width, height: proxy.size.height * 1.6)
                            .offset(y: (progress - 1) * proxy.size.height * 1.4)
                            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                        }
                    }
            }
        }
        """

    private static let colorizeModifierSource = """
        nonisolated struct RenewedColorizeModifier: ViewModifier, Animatable {
            var saturation: Double = 1
            var scale: Double = 1
            var opacity: Double = 1

            var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
                get { AnimatablePair(saturation, AnimatablePair(scale, opacity)) }
                set {
                    saturation = newValue.first
                    scale = newValue.second.first
                    opacity = newValue.second.second
                }
            }

            func body(content: Content) -> some View {
                content
                    .saturation(saturation)
                    .scaleEffect(scale)
                    .opacity(opacity)
            }
        }
        """

    private static let tiltSheetModifierSource = """
        nonisolated struct RenewedTiltSheetModifier: ViewModifier, Animatable {
            var angleDegrees: Double = 0
            var fractionY: Double = 0
            var opacity: Double = 1

            var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
                get { AnimatablePair(angleDegrees, AnimatablePair(fractionY, opacity)) }
                set {
                    angleDegrees = newValue.first
                    fractionY = newValue.second.first
                    opacity = newValue.second.second
                }
            }

            func body(content: Content) -> some View {
                content
                    .rotation3DEffect(
                        .degrees(angleDegrees),
                        axis: (x: 1, y: 0, z: 0),
                        anchor: .bottom,
                        perspective: 0.55
                    )
                    .opacity(opacity)
                    .visualEffect { view, proxy in
                        view.offset(x: 0, y: proxy.size.height * fractionY)
                    }
            }
        }
        """

}
