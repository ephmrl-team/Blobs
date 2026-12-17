#if canImport(UIKit)
    import UIKit

    @MainActor
    final class BlobTouchRecognizer: UIGestureRecognizer, UIGestureRecognizerDelegate {
        var onTouch: ((CGPoint?) -> Void)?
        private weak var activeTouch: UITouch?

        init() {
            super.init(target: nil, action: nil)
            cancelsTouchesInView = false
            delaysTouchesBegan = false
            delaysTouchesEnded = false
            delegate = self
        }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            if activeTouch == nil {
                activeTouch = touches.first
            }
            reportActiveTouch()
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
            reportActiveTouch()
        }

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
            if let activeTouch, touches.contains(activeTouch) {
                self.activeTouch = nil
            }
            reportActiveTouch()
        }

        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
            activeTouch = nil
            onTouch?(nil)
        }

        override func reset() {
            super.reset()
            activeTouch = nil
            onTouch?(nil)
        }

        private func reportActiveTouch() {
            guard let activeTouch, let window = view?.window else {
                onTouch?(nil)
                return
            }
            onTouch?(activeTouch.location(in: window))
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            true
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            false
        }
    }
#endif
