@testable import BlobsCore
import CoreGraphics
import Testing

@Suite("Blob gaze math")
struct BlobGazeMathTests {
    @Test("Breath and blink are deterministic and bounded")
    func breathAndBlink() {
        #expect(BlobGazeMath.breath(at: 0) == 1)
        #expect(abs(BlobGazeMath.breath(at: .pi / 4) - 1.008) < 1e-12)
        let spec = BlobSpec(seed: "@noah")
        #expect(BlobGazeMath.blink(at: 0, seed: spec.hash) == 0)

        var maxBlink = 0.0
        var minBlink = 1.0
        for step in 0 ..< 600 {
            let time = Double(step) * 0.02
            let value = BlobGazeMath.blink(at: time, seed: spec.hash)
            maxBlink = max(maxBlink, value)
            minBlink = min(minBlink, value)
            #expect(value >= 0 && value <= 1)
        }
        #expect(maxBlink > 0.99)
        #expect(minBlink == 0)
        #expect(BlobGazeMath.blink(at: 1.234, seed: spec.hash) == BlobGazeMath.blink(at: 1.234, seed: spec.hash))
    }

    @Test("Autonomous gaze starts at base gaze and stays in unit circle")
    func autonomousGaze() {
        let spec = BlobSpec(seed: "@maja")
        let start = BlobGazeMath.autonomousGaze(spec: spec, at: 0)
        #expect(abs(start.x - spec.baseGaze.x) < 1e-12)
        #expect(abs(start.y - spec.baseGaze.y) < 1e-12)

        for step in 0 ..< 300 {
            let time = Double(step) * 0.05
            let value = BlobGazeMath.autonomousGaze(spec: spec, at: time)
            #expect(value.length <= 1.000_000_1)
            let again = BlobGazeMath.autonomousGaze(spec: spec, at: time)
            #expect(value == again)
        }
    }

    @Test("Smoothing is time-based and converges")
    func smoothing() {
        let current = BlobVector(x: -1, y: 0)
        let target = BlobVector(x: 1, y: 0)
        #expect(BlobGazeMath.smooth(current: current, target: target, deltaTime: 0) == current)

        let oneFrame = BlobGazeMath.smooth(current: current, target: target, deltaTime: 1.0 / 60.0)
        let expected = -1.0 + 2.0 * 0.12
        #expect(abs(oneFrame.x - expected) < 1e-9)

        let twoHalfFrames = BlobGazeMath.smooth(
            current: BlobGazeMath.smooth(current: current, target: target, deltaTime: 1.0 / 120.0),
            target: target,
            deltaTime: 1.0 / 120.0
        )
        #expect(abs(twoHalfFrames.x - oneFrame.x) < 1e-9)

        var settled = current
        for _ in 0 ..< 20 {
            settled = BlobGazeMath.smooth(current: settled, target: target, deltaTime: 0.1)
        }
        #expect(settled.x > 0.99)
    }

    @Test("Touch gaze follows the finger anywhere and clamps to the unit circle")
    func touchGaze() {
        let frame = CGRect(x: 100, y: 100, width: 100, height: 100)
        let center = BlobGazeMath.touchGaze(point: CGPoint(x: 150, y: 150), in: frame)
        #expect(center == .zero)

        let right = BlobGazeMath.touchGaze(point: CGPoint(x: 200, y: 150), in: frame)
        #expect(abs(right.x - 1) < 1e-12)
        #expect(abs(right.y) < 1e-12)

        let far = BlobGazeMath.touchGaze(point: CGPoint(x: 900, y: 150), in: frame)
        #expect(abs(far.x - 1) < 1e-12)
        #expect(abs(far.y) < 1e-12)
    }

    @Test("Renderer returns an image with expected dimensions")
    func renderer() {
        let spec = BlobSpec(seed: "@noah")
        let image = BlobRenderer.makeImage(
            spec: spec,
            size: CGSize(width: 64, height: 64),
            scale: 2,
            gaze: BlobGaze.rest(base: spec.baseGaze)
        )
        #expect(image?.width == 128)
        #expect(image?.height == 128)

        let cornerAlpha = alpha(of: image, x: 0, y: 0)
        #expect(cornerAlpha == 0)
        let centerAlpha = alpha(of: image, x: 64, y: 64)
        #expect(centerAlpha > 200)
    }

    private func alpha(of image: CGImage?, x: Int, y: Int) -> UInt8 {
        guard let image, let data = image.dataProvider?.data, let bytes = CFDataGetBytePtr(data) else {
            return 0
        }
        let offset = y * image.bytesPerRow + x * 4
        return bytes[offset + 3]
    }
}
