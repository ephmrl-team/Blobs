import BlobsCore
import CoreGraphics
import Foundation

private final class BlobCachedImage: NSObject {
    let image: CGImage

    init(image: CGImage) {
        self.image = image
    }
}

@MainActor
final class BlobImageCache {
    static let shared = BlobImageCache()

    private let cache = NSCache<NSString, BlobCachedImage>()

    private init() {
        cache.countLimit = 256
        cache.totalCostLimit = 24 * 1024 * 1024
    }

    func image(for spec: BlobSpec, config: BlobConfig, size: CGFloat, scale: CGFloat) -> CGImage? {
        let key = cacheKey(for: spec, config: config, size: size, scale: scale)
        if let cached = cache.object(forKey: key) {
            return cached.image
        }
        guard let image = BlobRenderer.makeImage(
            spec: spec,
            config: config,
            size: CGSize(width: size, height: size),
            scale: scale,
            gaze: BlobGaze.rest(base: spec.baseGaze),
            includesEyes: true
        ) else {
            return nil
        }
        cache.setObject(BlobCachedImage(image: image), forKey: key, cost: image.width * image.height * 4)
        return image
    }

    private func cacheKey(for spec: BlobSpec, config: BlobConfig, size: CGFloat, scale: CGFloat) -> NSString {
        let pixelSize = Int((size * scale).rounded())
        return "\(specKey(spec))|\(configKey(config))|\(pixelSize)" as NSString
    }

    private func specKey(_ spec: BlobSpec) -> String {
        let preset = spec.preset
        return [
            spec.seed,
            String(spec.hash),
            spec.shape.rawValue,
            spec.colorToken,
            String(spec.hue),
            String(spec.presetIndex),
            String(preset.bgL),
            String(preset.bgC),
            String(preset.shapeL),
            String(preset.shapeC),
            String(spec.rotationDeg),
            String(spec.aspectX),
            String(spec.aspectY),
            String(spec.offsetX),
            String(spec.offsetY),
            String(spec.baseGaze.x),
            String(spec.baseGaze.y),
        ].joined(separator: "|")
    }

    private func configKey(_ config: BlobConfig) -> String {
        [
            config.container.rawValue,
            String(config.shapeScale),
            String(config.gradientContrast),
            String(config.rimOpacity),
            String(config.glossIntensity),
        ].joined(separator: "|")
    }
}
