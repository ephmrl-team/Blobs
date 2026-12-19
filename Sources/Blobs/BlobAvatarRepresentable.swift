#if canImport(UIKit)
    import BlobsCore
    import SwiftUI
    import UIKit

    @MainActor
    struct BlobAvatarRepresentable: UIViewRepresentable {
        let spec: BlobSpec
        let config: BlobConfig
        let size: CGFloat
        let reduceMotion: Bool

        func makeUIView(context: Context) -> BlobAvatarUIView {
            BlobAvatarUIView(spec: spec, config: config, reduceMotion: reduceMotion)
        }

        func updateUIView(_ uiView: BlobAvatarUIView, context: Context) {
            uiView.update(spec: spec, config: config, reduceMotion: reduceMotion)
        }

        func sizeThatFits(
            _ proposal: ProposedViewSize,
            uiView: BlobAvatarUIView,
            context: Context
        ) -> CGSize? {
            CGSize(width: size, height: size)
        }
    }
#endif

#if canImport(AppKit)
    import AppKit
    import BlobsCore
    import SwiftUI

    @MainActor
    struct BlobAvatarRepresentable: NSViewRepresentable {
        let spec: BlobSpec
        let config: BlobConfig
        let size: CGFloat
        let reduceMotion: Bool

        func makeNSView(context: Context) -> BlobAvatarNSView {
            BlobAvatarNSView(spec: spec, config: config, reduceMotion: reduceMotion)
        }

        func updateNSView(_ nsView: BlobAvatarNSView, context: Context) {
            nsView.update(spec: spec, config: config, reduceMotion: reduceMotion)
        }

        func sizeThatFits(
            _ proposal: ProposedViewSize,
            nsView: BlobAvatarNSView,
            context: Context
        ) -> CGSize? {
            CGSize(width: size, height: size)
        }
    }
#endif
