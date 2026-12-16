import Foundation

enum NeumorphicSliderMath {
    static func fraction(value: Double, range: ClosedRange<Double>) -> Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        return min(1, max(0, (value - range.lowerBound) / span))
    }

    static func value(fraction: Double, range: ClosedRange<Double>, step: Double?) -> Double {
        let clampedFraction = min(1, max(0, fraction))
        let raw = range.lowerBound + clampedFraction * (range.upperBound - range.lowerBound)
        return snapped(raw, range: range, step: step)
    }

    static func adjusted(value: Double, range: ClosedRange<Double>, step: Double?, direction: Double) -> Double {
        let increment = step ?? (range.upperBound - range.lowerBound) / 20
        guard increment > 0 else { return min(range.upperBound, max(range.lowerBound, value)) }
        return snapped(value + direction * increment, range: range, step: step)
    }

    static func snapped(_ value: Double, range: ClosedRange<Double>, step: Double?) -> Double {
        let clamped = min(range.upperBound, max(range.lowerBound, value))
        guard let step, step > 0 else { return clamped }
        let steps = ((clamped - range.lowerBound) / step).rounded()
        return min(range.upperBound, max(range.lowerBound, range.lowerBound + steps * step))
    }
}

struct TransitionPreviewColorOrder: Equatable, Sendable {
    let primaryHex: String
    let secondaryHex: String
    var isSwapped: Bool

    var originHex: String {
        isSwapped ? secondaryHex : primaryHex
    }

    var destinationHex: String {
        isSwapped ? primaryHex : secondaryHex
    }

    var originIsPrimary: Bool {
        !isSwapped
    }

    mutating func swap() {
        isSwapped.toggle()
    }
}
