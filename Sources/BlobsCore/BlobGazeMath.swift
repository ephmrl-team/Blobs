import CoreGraphics
import Foundation

public struct BlobGaze: Sendable, Equatable {
    public var dx: Double
    public var dy: Double
    public var blink: Double
    public var breath: Double

    public init(dx: Double = 0, dy: Double = 0, blink: Double = 0, breath: Double = 1) {
        self.dx = dx
        self.dy = dy
        self.blink = blink
        self.breath = breath
    }

    public static func rest(base: BlobVector) -> BlobGaze {
        BlobGaze(dx: base.x, dy: base.y, blink: 0, breath: 1)
    }
}

public enum BlobGazeMath {
    public static let gazeRate: Double = -log(1.0 - 0.12) * 60.0

    public static func breath(at time: TimeInterval) -> Double {
        1 + sin(time * 2.0) * 0.008
    }

    public static func blink(at time: TimeInterval, seed: UInt32) -> Double {
        let period = 2.6 + Double(seed % 1000) / 1000.0 * 3.4
        let duration = 0.160
        let fraction = Double((seed >> 16) % 10000) / 10000.0
        let offset = duration + fraction * (period - duration)
        var phase = (time + offset).truncatingRemainder(dividingBy: period)
        if phase < 0 {
            phase += period
        }
        guard phase < duration else { return 0 }
        return sin(phase / duration * .pi)
    }

    public static func autonomousGaze(spec: BlobSpec, at time: TimeInterval) -> BlobVector {
        let duration = 2.4 + Double((spec.hash >> 8) % 1000) / 1000.0 * 1.8
        let elapsed = max(time, 0)
        let index = Int(elapsed / duration)
        let local = (elapsed - Double(index) * duration) / duration
        let eased = local * local * (3 - 2 * local)
        let from = targetGaze(for: spec, index: index)
        let to = targetGaze(for: spec, index: index + 1)
        return BlobVector(
            x: from.x + (to.x - from.x) * eased,
            y: from.y + (to.y - from.y) * eased
        ).clampedToUnitCircle()
    }

    public static func targetGaze(for spec: BlobSpec, index: Int) -> BlobVector {
        guard index > 0 else { return spec.baseGaze }
        let mixedSeed = spec.hash ^ (UInt32(truncatingIfNeeded: index) &* 0x9E37_79B9)
        var random = BlobMulberry32(seed: mixedSeed)
        let x = random.next() * 2 - 1
        let y = random.next() * 2 - 1
        return BlobVector(x: x, y: y).clampedToUnitCircle()
    }

    public static func smooth(
        current: BlobVector,
        target: BlobVector,
        deltaTime: Double,
        rate: Double = gazeRate
    ) -> BlobVector {
        let step = min(max(deltaTime, 0), 0.1)
        let alpha = 1 - exp(-rate * step)
        return BlobVector(
            x: current.x + (target.x - current.x) * alpha,
            y: current.y + (target.y - current.y) * alpha
        )
    }

    public static func touchGaze(point: CGPoint, in frame: CGRect) -> BlobVector {
        let half = max(min(frame.width, frame.height) / 2, 1)
        let dx = (point.x - frame.midX) / half
        let dy = (point.y - frame.midY) / half
        return BlobVector(x: Double(dx), y: Double(dy)).clampedToUnitCircle()
    }
}
