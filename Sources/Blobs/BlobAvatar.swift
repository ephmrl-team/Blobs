import BlobsCore
import SwiftUI

@MainActor
public struct BlobAvatar: View {
    public let seed: String
    public let size: CGFloat?
    public let container: BlobContainerShape
    public let animated: Bool
    public let config: BlobConfig

    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        seed: String,
        size: CGFloat? = nil,
        container: BlobContainerShape = .circle,
        animated: Bool = false,
        config: BlobConfig = .standard
    ) {
        self.seed = seed
        self.size = size
        self.container = container
        self.animated = animated
        self.config = config
    }

    public var body: some View {
        if let size {
            content(side: size)
        } else {
            GeometryReader { proxy in
                let side = max(proxy.size.width, proxy.size.height)
                content(side: side)
                    .frame(width: side, height: side)
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
            }
        }
    }

    private var effectiveConfig: BlobConfig {
        var value = config
        value.container = container
        return value
    }

    @ViewBuilder
    private func content(side: CGFloat) -> some View {
        let config = effectiveConfig
        let spec = BlobSpec(seed: seed, config: config)
        if animated {
            #if canImport(UIKit) || canImport(AppKit)
                BlobAvatarRepresentable(spec: spec, config: config, size: side, reduceMotion: reduceMotion)
                    .frame(width: side, height: side)
            #else
                staticContent(spec: spec, config: config, side: side)
            #endif
        } else {
            staticContent(spec: spec, config: config, side: side)
        }
    }

    @ViewBuilder
    private func staticContent(spec: BlobSpec, config: BlobConfig, side: CGFloat) -> some View {
        if let image = BlobImageCache.shared.image(
            for: spec,
            config: config,
            size: side,
            scale: displayScale
        ) {
            Image(decorative: image, scale: displayScale, orientation: .up)
                .resizable()
                .frame(width: side, height: side)
        } else {
            Color.clear
                .frame(width: side, height: side)
        }
    }
}
