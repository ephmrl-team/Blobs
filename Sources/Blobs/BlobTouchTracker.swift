#if canImport(UIKit)
    import UIKit

    @MainActor
    final class BlobTouchTracker {
        static let shared = BlobTouchTracker()

        private let targets = NSHashTable<BlobAvatarUIView>.weakObjects()
        private var recognizer: BlobTouchRecognizer?
        private weak var hostView: UIView?
        private(set) var touchPoint: CGPoint?

        private init() {}

        func add(_ view: BlobAvatarUIView) {
            targets.add(view)
            ensureRecognizer()
        }

        func remove(_ view: BlobAvatarUIView) {
            targets.remove(view)
            if targets.allObjects.isEmpty {
                detachRecognizer()
            }
        }

        private func ensureRecognizer() {
            guard recognizer == nil, let window = keyWindow() else { return }
            let recognizer = BlobTouchRecognizer()
            recognizer.onTouch = { [weak self] point in
                self?.handleTouch(point)
            }
            let host = window.rootViewController?.view ?? window
            host.addGestureRecognizer(recognizer)
            self.recognizer = recognizer
            hostView = host
        }

        private func detachRecognizer() {
            if let recognizer, let hostView {
                hostView.removeGestureRecognizer(recognizer)
            }
            recognizer = nil
            hostView = nil
            handleTouch(nil)
        }

        private func handleTouch(_ point: CGPoint?) {
            touchPoint = point
            for view in targets.allObjects {
                view.touchChanged(point)
            }
        }

        private func keyWindow() -> UIWindow? {
            let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            let windows = scenes.flatMap(\.windows)
            return windows.first(where: \.isKeyWindow) ?? windows.first
        }
    }
#endif
