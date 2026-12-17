import CoreGraphics
import Foundation

public struct BlobRenderState: Sendable {
    public let spec: BlobSpec
    public let config: BlobConfig
    let unitPath: BlobUnitPath
    let backgroundTop: BlobColor
    let backgroundBottom: BlobColor
    let shapeTop: BlobColor
    let shapeBottom: BlobColor
    let glossTop: BlobColor?
    let rimColors: [BlobColor]
    let rimLocations: [CGFloat]
    let eyeColor: BlobColor

    public init(spec: BlobSpec, config: BlobConfig) {
        self.spec = spec
        self.config = config
        unitPath = BlobShapes.unitPath(for: spec.shape)

        let background = Self.backgroundColors(preset: spec.preset, hue: spec.hue)
        backgroundTop = background.top
        backgroundBottom = background.bottom
        let shape = Self.shapeColors(preset: spec.preset, hue: spec.hue, contrast: config.gradientContrast)
        shapeTop = shape.top
        shapeBottom = shape.bottom
        glossTop = Self.glossColor(intensity: config.glossIntensity)
        let rim = Self.rimColors(opacity: config.rimOpacity)
        rimColors = rim.colors
        rimLocations = rim.locations
        eyeColor = Self.eyeColor(shapeL: spec.preset.shapeL)
    }

    private static func backgroundColors(preset: BlobPreset, hue: Int) -> (top: BlobColor, bottom: BlobColor) {
        let base = BlobColorMath.oklchToSRGB(l: preset.bgL, c: preset.bgC, hDeg: Double(hue))
        let hsl = BlobColorMath.srgbToHSL(r: base.r, g: base.g, b: base.b)
        return (
            BlobColorMath.hslColor(h: hsl.h, s: hsl.s, l: hsl.l + 10),
            BlobColorMath.hslColor(h: hsl.h, s: hsl.s, l: hsl.l)
        )
    }

    private static func shapeColors(
        preset: BlobPreset,
        hue: Int,
        contrast: Double
    ) -> (top: BlobColor, bottom: BlobColor) {
        let hueValue = Double(hue)
        return (
            BlobColorMath.oklchColor(
                l: min(1, preset.shapeL + contrast * 0.35),
                c: preset.shapeC * 0.9,
                hDeg: hueValue,
                alpha: 1
            ),
            BlobColorMath.oklchColor(
                l: max(0, preset.shapeL - contrast * 0.65),
                c: preset.shapeC * 1.05,
                hDeg: hueValue,
                alpha: 1
            )
        )
    }

    private static func glossColor(intensity: Double) -> BlobColor? {
        guard intensity > 0.005 else { return nil }
        let alpha = BlobColorMath.jsFixed(0.40 * intensity, places: 3)
        return BlobColor(r: 1, g: 1, b: 1, a: alpha)
    }

    private static func rimColors(opacity: Double) -> (colors: [BlobColor], locations: [CGFloat]) {
        guard opacity > 0.005 else { return ([], []) }
        let colors = [
            BlobColor(r: 1, g: 1, b: 1, a: BlobColorMath.jsFixed(0.85 * opacity, places: 3)),
            BlobColor(r: 1, g: 1, b: 1, a: BlobColorMath.jsFixed(0.18 * opacity, places: 3)),
            BlobColor(r: 1, g: 1, b: 1, a: BlobColorMath.jsFixed(0.40 * opacity, places: 3)),
        ]
        return (colors, [0, 0.5, 1])
    }

    private static func eyeColor(shapeL: Double) -> BlobColor {
        if shapeL < 0.45 {
            return BlobColor(r: 1, g: 1, b: 1, a: 1)
        }
        return BlobColor(r: 17.0 / 255.0, g: 17.0 / 255.0, b: 19.0 / 255.0, a: 1)
    }
}
