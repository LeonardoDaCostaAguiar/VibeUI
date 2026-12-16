import Foundation

struct Particle: Identifiable, Hashable {
    let id: Int
    let angle: Double
    let speed: Double
    let size: Double
    let rotationSpeed: Double
    let flutterPhase: Double
    let flutterAmplitude: Double
    let colorIndex: Int
    let lifetime: Double
    let delay: Double

    func localTime(at time: Double) -> Double {
        max(time - delay, 0)
    }

    func position(at time: Double, origin: CGPoint, gravity: Double = 520, drag: Double = 0.9) -> CGPoint {
        let local = localTime(at: time)
        let travel = drag > 0 ? (1 - exp(-drag * local)) / drag : local
        let flutter = sin(local * 7 + flutterPhase) * flutterAmplitude * min(local, 1)
        let x = origin.x + cos(angle) * speed * travel + flutter
        let y = origin.y + sin(angle) * speed * travel + 0.5 * gravity * local * local
        return CGPoint(x: x, y: y)
    }

    func opacity(at time: Double) -> Double {
        let local = localTime(at: time)
        guard local > 0, local < lifetime else { return 0 }
        let fadeIn = min(local / 0.05, 1)
        let fadeOutStart = lifetime * 0.7
        let fadeOut = local <= fadeOutStart ? 1 : max(1 - (local - fadeOutStart) / (lifetime - fadeOutStart), 0)
        return min(fadeIn, fadeOut)
    }

    func rotation(at time: Double) -> Double {
        flutterPhase + rotationSpeed * localTime(at: time)
    }

    func flipScaleY(at time: Double) -> Double {
        cos(rotation(at: time))
    }
}

enum ParticleField {
    static func makeBurst(seed: UInt64, count: Int, lifetime: Double = 2.2, colorCount: Int = 4) -> [Particle] {
        var random = SeededRandom(seed: seed)
        return (0..<count).map { index in
            Particle(
                id: index,
                angle: random.next(in: (-Double.pi * 0.92)...(-Double.pi * 0.08)),
                speed: random.next(in: 160...420),
                size: random.next(in: 5...11),
                rotationSpeed: random.next(in: -9...9),
                flutterPhase: random.next(in: 0...(2 * Double.pi)),
                flutterAmplitude: random.next(in: 4...16),
                colorIndex: Int(random.nextUnit() * Double(max(colorCount, 1))) % max(colorCount, 1),
                lifetime: lifetime * random.next(in: 0.75...1),
                delay: random.next(in: 0...0.12)
            )
        }
    }

    static func makeAmbient(seed: UInt64, count: Int, colorCount: Int = 4) -> [AmbientParticle] {
        var random = SeededRandom(seed: seed)
        return (0..<count).map { index in
            AmbientParticle(
                id: index,
                baseX: random.nextUnit(),
                baseY: random.nextUnit(),
                size: random.next(in: 2...5.5),
                driftPhase: random.next(in: 0...(2 * Double.pi)),
                driftSpeed: random.next(in: 0.25...0.8),
                fallSpeed: random.next(in: 0.03...0.09),
                colorIndex: Int(random.nextUnit() * Double(max(colorCount, 1))) % max(colorCount, 1)
            )
        }
    }

    static func flowPosition(base: CGPoint, at time: Double) -> CGPoint {
        let x = base.x + sin(time * 0.35 + base.y * 0.021) * 34 + cos(time * 0.22 + base.x * 0.013) * 18
        let y = base.y + cos(time * 0.3 + base.x * 0.017) * 28 + sin(time * 0.26 + base.y * 0.011) * 14
        return CGPoint(x: x, y: y)
    }
}

struct AmbientParticle: Identifiable, Hashable {
    let id: Int
    let baseX: Double
    let baseY: Double
    let size: Double
    let driftPhase: Double
    let driftSpeed: Double
    let fallSpeed: Double
    let colorIndex: Int

    func fireflyPosition(at time: Double, size: CGSize) -> CGPoint {
        let x = (baseX + sin(time * driftSpeed + driftPhase) * 0.035) * size.width
        let y = (baseY + cos(time * driftSpeed * 0.8 + driftPhase * 1.7) * 0.045) * size.height
        return CGPoint(x: x, y: y)
    }

    func fireflyOpacity(at time: Double) -> Double {
        0.35 + 0.65 * (0.5 + 0.5 * sin(time * driftSpeed * 2.4 + driftPhase * 3.1))
    }

    func snowPosition(at time: Double, size: CGSize) -> CGPoint {
        let cycle = (baseY + time * fallSpeed).truncatingRemainder(dividingBy: 1)
        let x = (baseX + sin(time * driftSpeed + driftPhase) * 0.02) * size.width
        let y = cycle * (size.height + 24) - 12
        return CGPoint(x: x, y: y)
    }
}
