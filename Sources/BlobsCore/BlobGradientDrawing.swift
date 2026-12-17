import CoreGraphics
import Foundation

struct BlobGradientSpec {
    let colors: [BlobColor]
    let locations: [CGFloat]
    let start: CGPoint
    let end: CGPoint
}

enum BlobGradientDrawing {
    static let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()

    static func draw(_ spec: BlobGradientSpec, in context: CGContext) {
        guard let gradient = CGGradient(
            colorsSpace: colorSpace,
            colors: spec.colors.map { $0.cgColor } as CFArray,
            locations: spec.locations
        ) else {
            return
        }
        context.drawLinearGradient(
            gradient,
            start: spec.start,
            end: spec.end,
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
    }
}
