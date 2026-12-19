#if canImport(AppKit)
    import AppKit

    /// Tracks the pointer across app windows, so every visible blob can look at it.
    @MainActor
    final class BlobPointerTracker {
        static let shared = BlobPointerTracker()

        private let targets = NSHashTable<BlobAvatarNSView>.weakObjects()
        private var monitors: [Any] = []
        private(set) var pointerPoint: CGPoint?

        private init() {}

        func add(_ view: BlobAvatarNSView) {
            targets.add(view)
            ensureMonitors()
        }

        func remove(_ view: BlobAvatarNSView) {
            targets.remove(view)
            if targets.allObjects.isEmpty {
                detachMonitors()
            }
        }

        private func ensureMonitors() {
            guard monitors.isEmpty else { return }
            let localEvents: NSEvent.EventTypeMask = [
                .mouseMoved, .leftMouseDragged, .rightMouseDragged,
                .leftMouseDown, .rightMouseDown, .leftMouseUp, .rightMouseUp,
            ]
            if let monitor = NSEvent.addLocalMonitorForEvents(matching: localEvents, handler: { [weak self] event in
                self?.handle(event: event)
                return event
            }) {
                monitors.append(monitor)
            }
            if let monitor = NSEvent.addGlobalMonitorForEvents(
                matching: [.mouseMoved, .leftMouseDragged, .rightMouseDragged],
                handler: { [weak self] event in
                    self?.handle(event: event)
                }
            ) {
                monitors.append(monitor)
            }
        }

        private func detachMonitors() {
            for monitor in monitors {
                NSEvent.removeMonitor(monitor)
            }
            monitors.removeAll()
            handle(point: nil)
        }

        private func handle(event: NSEvent) {
            let screenPoint = NSEvent.mouseLocation
            guard let window = window(containing: screenPoint) else {
                handle(point: nil)
                return
            }
            handle(point: window.convertPoint(fromScreen: screenPoint))
        }

        private func window(containing screenPoint: CGPoint) -> NSWindow? {
            let windows = NSApp.windows.filter(\.isVisible)
            return windows.first { $0.frame.contains(screenPoint) } ?? windows.first { $0.isKeyWindow }
        }

        private func handle(point: CGPoint?) {
            pointerPoint = point
            for view in targets.allObjects {
                view.pointerChanged(point)
            }
        }
    }
#endif
