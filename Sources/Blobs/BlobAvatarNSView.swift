#if canImport(AppKit)
    import AppKit
    import BlobsCore
    import QuartzCore

    @MainActor
    final class BlobAvatarNSView: NSView {
        private var state: BlobRenderState
        private var lastSpec: BlobSpec
        private var lastConfig: BlobConfig
        private var reduceMotion: Bool
        private var gaze: BlobGaze
        private var frameLink: CADisplayLink?
        private var startTime: CFTimeInterval = 0
        private var lastTimestamp: CFTimeInterval = 0
        private var pointerPoint: CGPoint?

        override var isFlipped: Bool {
            true
        }

        override var isOpaque: Bool {
            false
        }

        init(spec: BlobSpec, config: BlobConfig, reduceMotion: Bool) {
            lastSpec = spec
            lastConfig = config
            state = BlobRenderState(spec: spec, config: config)
            self.reduceMotion = reduceMotion
            gaze = BlobGaze.rest(base: spec.baseGaze)
            super.init(frame: .zero)
            wantsLayer = true
            layer?.backgroundColor = NSColor.clear.cgColor
            layer?.needsDisplayOnBoundsChange = true
            setAccessibilityElement(false)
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
                if pointerPoint == nil {
                    gaze = BlobGaze.rest(base: spec.baseGaze)
                }
                needsDisplay = true
            }
            if self.reduceMotion != reduceMotion {
                self.reduceMotion = reduceMotion
                if reduceMotion, pointerPoint == nil {
                    gaze = BlobGaze.rest(base: state.spec.baseGaze)
                    stopDisplayLink()
                    needsDisplay = true
                } else if !reduceMotion {
                    startDisplayLinkIfNeeded()
                }
            }
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if window == nil {
                stopDisplayLink()
                BlobPointerTracker.shared.remove(self)
            } else {
                window?.acceptsMouseMovedEvents = true
                BlobPointerTracker.shared.add(self)
                if !reduceMotion {
                    startDisplayLinkIfNeeded()
                } else {
                    needsDisplay = true
                }
            }
        }

        override func draw(_ dirtyRect: NSRect) {
            guard let context = NSGraphicsContext.current?.cgContext else { return }
            let side = min(bounds.width, bounds.height)
            context.saveGState()
            BlobRenderer.draw(state: state, in: context, size: side, gaze: gaze, includesEyes: true)
            context.restoreGState()
        }

        func pointerChanged(_ point: CGPoint?) {
            pointerPoint = point
            if reduceMotion {
                if point != nil {
                    startDisplayLinkIfNeeded()
                } else {
                    gaze = BlobGaze.rest(base: state.spec.baseGaze)
                    stopDisplayLink()
                    needsDisplay = true
                }
            } else if frameLink == nil {
                startDisplayLinkIfNeeded()
            }
        }

        private func startDisplayLinkIfNeeded() {
            guard frameLink == nil, window != nil else { return }
            let maxRate = window?.screen?.maximumFramesPerSecond ?? 60
            let rate = Float(max(60, maxRate))
            let link = displayLink(target: self, selector: #selector(step(_:)))
            link.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: rate, preferred: rate)
            link.add(to: .main, forMode: .common)
            frameLink = link
            startTime = CACurrentMediaTime()
            lastTimestamp = 0
        }

        private func stopDisplayLink() {
            frameLink?.invalidate()
            frameLink = nil
            lastTimestamp = 0
        }

        @objc private func step(_ link: CADisplayLink) {
            refreshPointerPoint()
            let now = CACurrentMediaTime()
            let deltaTime = lastTimestamp == 0 ? 1.0 / 60.0 : min(max(now - lastTimestamp, 0), 0.1)
            lastTimestamp = now
            let elapsed = now - startTime
            if reduceMotion {
                updateReduceMotionGaze(deltaTime: deltaTime)
            } else {
                updateAnimatedGaze(deltaTime: deltaTime, elapsed: elapsed)
            }
            needsDisplay = true
        }

        private func updateReduceMotionGaze(deltaTime: Double) {
            guard let target = pointerTarget() else {
                gaze = BlobGaze.rest(base: state.spec.baseGaze)
                stopDisplayLink()
                return
            }
            let current = BlobVector(x: gaze.dx, y: gaze.dy)
            let next = BlobGazeMath.smooth(current: current, target: target, deltaTime: deltaTime)
            gaze = BlobGaze(dx: next.x, dy: next.y, blink: 0, breath: 1)
        }

        private func updateAnimatedGaze(deltaTime: Double, elapsed: CFTimeInterval) {
            let target = pointerTarget() ?? BlobGazeMath.autonomousGaze(spec: state.spec, at: elapsed)
            let current = BlobVector(x: gaze.dx, y: gaze.dy)
            let next = BlobGazeMath.smooth(current: current, target: target, deltaTime: deltaTime)
            gaze = BlobGaze(
                dx: next.x,
                dy: next.y,
                blink: BlobGazeMath.blink(at: elapsed, seed: state.spec.hash),
                breath: BlobGazeMath.breath(at: elapsed)
            )
        }

        private func refreshPointerPoint() {
            guard let window else {
                pointerPoint = nil
                return
            }
            let screenPoint = NSEvent.mouseLocation
            guard window.frame.contains(screenPoint) else {
                pointerPoint = nil
                return
            }
            pointerPoint = window.convertPoint(fromScreen: screenPoint)
        }

        private func pointerTarget() -> BlobVector? {
            guard let pointerPoint else { return nil }
            let local = convert(pointerPoint, from: nil)
            return BlobGazeMath.touchGaze(point: local, in: bounds)
        }
    }
#endif
