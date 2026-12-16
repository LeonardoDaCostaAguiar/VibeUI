import Foundation

struct SmoothValueState: Equatable, Sendable {
    var value: Double
    var velocity: Double
    var target: Double

    init(value: Double, velocity: Double = 0, target: Double? = nil) {
        self.value = value
        self.velocity = velocity
        self.target = target ?? value
    }
}

enum SmoothValueMath {
    static let fixedStep: Double = 1.0 / 240.0
    static let maxFrameStep: Double = 0.1
    static let stiffness: Double = 64
    static let dampingRatio: Double = 0.92
    static let settleDistance: Double = 0.0005
    static let settleVelocity: Double = 0.005

    static var damping: Double {
        2 * dampingRatio * stiffness.squareRoot()
    }

    static func retargeted(_ state: SmoothValueState, to newTarget: Double) -> SmoothValueState {
        SmoothValueState(value: state.value, velocity: state.velocity, target: newTarget)
    }

    static func snapped(_ state: SmoothValueState, to newTarget: Double) -> SmoothValueState {
        SmoothValueState(value: newTarget, velocity: 0, target: newTarget)
    }

    static func isSettled(_ state: SmoothValueState) -> Bool {
        state.value == state.target && state.velocity == 0
    }

    static func stepped(_ state: SmoothValueState, dt: Double) -> SmoothValueState {
        guard dt > 0, !isSettled(state) else { return state }
        var next = state
        var remaining = min(dt, maxFrameStep)
        while remaining > 0 {
            let h = min(fixedStep, remaining)
            let acceleration = stiffness * (next.target - next.value) - damping * next.velocity
            next.velocity += acceleration * h
            next.value += next.velocity * h
            remaining -= h
        }
        if abs(next.target - next.value) < settleDistance, abs(next.velocity) < settleVelocity {
            next.value = next.target
            next.velocity = 0
        }
        return next
    }
}
