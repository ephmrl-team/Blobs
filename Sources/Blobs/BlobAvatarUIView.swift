#if canImport(UIKit)
    import BlobsCore
    import UIKit

    @MainActor
    final class BlobAvatarUIView: UIView {
        private var state: BlobRenderState
        private var lastSpec: BlobSpec
        private var lastConfig: BlobConfig
        private var reduceMotion: Bool
        private var gaze: BlobGaze
        private var displayLink: CADisplayLink?
        private var startTime: CFTimeInterval = 0
        private var lastTimestamp: CFTimeInterval = 0
        private var touchPoint: CGPoint?

        init(spec: BlobSpec, config: BlobConfig, reduceMotion: Bool) {
            lastSpec = spec
            lastConfig = config
            state = BlobRenderState(spec: spec, config: config)
            self.reduceMotion = reduceMotion
            gaze = BlobGaze.rest(base: spec.baseGaze)
            super.init(frame: .zero)
            isUserInteractionEnabled = false
            backgroundColor = .clear
            isOpaque = false
            contentMode = .redraw
            layer.needsDisplayOnBoundsChange = true
            clearsContextBeforeDrawing = true
            accessibilityElementsHidden = true
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            nil
        }

        func update(spec: BlobSpec, config: BlobConfig, reduceMotion: Bool) {
            if spec != lastSpec || config != lastConfig {
                lastSpec = spec
                lastConfig = config
                state = BlobRenderState(spec: spec, config: config)
                if touchPoint == nil {
                    gaze = BlobGaze.rest(base: spec.baseGaze)
                }
                setNeedsDisplay()
            }
            if self.reduceMotion != reduceMotion {
                self.reduceMotion = reduceMotion
                if reduceMotion, touchPoint == nil {
                    gaze = BlobGaze.rest(base: state.spec.baseGaze)
                    stopDisplayLink()
                    setNeedsDisplay()
                } else if !reduceMotion {
                    startDisplayLinkIfNeeded()
                }
            }
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window == nil {
                stopDisplayLink()
                BlobTouchTracker.shared.remove(self)
            } else {
                BlobTouchTracker.shared.add(self)
                if !reduceMotion {
                    startDisplayLinkIfNeeded()
                } else {
                    setNeedsDisplay()
                }
            }
        }

        override func draw(_ rect: CGRect) {
            guard let context = UIGraphicsGetCurrentContext() else { return }
            let side = min(bounds.width, bounds.height)
            context.saveGState()
            BlobRenderer.draw(state: state, in: context, size: side, gaze: gaze, includesEyes: true)
            context.restoreGState()
        }

        func touchChanged(_ point: CGPoint?) {
            touchPoint = point
            if reduceMotion {
                if point != nil {
                    startDisplayLinkIfNeeded()
                } else {
                    gaze = BlobGaze.rest(base: state.spec.baseGaze)
                    stopDisplayLink()
                    setNeedsDisplay()
                }
            } else if displayLink == nil {
                startDisplayLinkIfNeeded()
            }
        }

        private func startDisplayLinkIfNeeded() {
            guard displayLink == nil, window != nil else { return }
            let maxRate = window?.screen.maximumFramesPerSecond ?? 60
            let rate = Float(max(60, maxRate))
            let link = CADisplayLink(target: self, selector: #selector(step))
            link.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: rate, preferred: rate)
            link.add(to: .main, forMode: .common)
            displayLink = link
            startTime = CACurrentMediaTime()
            lastTimestamp = 0
        }

        private func stopDisplayLink() {
            displayLink?.invalidate()
            displayLink = nil
            lastTimestamp = 0
        }

        @objc private func step() {
            let now = CACurrentMediaTime()
            let deltaTime = lastTimestamp == 0 ? 1.0 / 60.0 : min(max(now - lastTimestamp, 0), 0.1)
            lastTimestamp = now
            let elapsed = now - startTime
            if reduceMotion {
                updateReduceMotionGaze(deltaTime: deltaTime)
            } else {
                updateAnimatedGaze(deltaTime: deltaTime, elapsed: elapsed)
            }
            setNeedsDisplay()
        }

        private func updateReduceMotionGaze(deltaTime: Double) {
            guard let target = touchTarget() else {
                gaze = BlobGaze.rest(base: state.spec.baseGaze)
                stopDisplayLink()
                return
            }
            let current = BlobVector(x: gaze.dx, y: gaze.dy)
            let next = BlobGazeMath.smooth(current: current, target: target, deltaTime: deltaTime)
            gaze = BlobGaze(dx: next.x, dy: next.y, blink: 0, breath: 1)
        }

        private func updateAnimatedGaze(deltaTime: Double, elapsed: CFTimeInterval) {
            let target = touchTarget() ?? BlobGazeMath.autonomousGaze(spec: state.spec, at: elapsed)
            let current = BlobVector(x: gaze.dx, y: gaze.dy)
            let next = BlobGazeMath.smooth(current: current, target: target, deltaTime: deltaTime)
            gaze = BlobGaze(
                dx: next.x,
                dy: next.y,
                blink: BlobGazeMath.blink(at: elapsed, seed: state.spec.hash),
                breath: BlobGazeMath.breath(at: elapsed)
            )
        }

        private func touchTarget() -> BlobVector? {
            guard let touchPoint else { return nil }
            let local = convert(touchPoint, from: nil)
            return BlobGazeMath.touchGaze(point: local, in: bounds)
        }
    }
#endif
