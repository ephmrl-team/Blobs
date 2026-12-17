import CoreGraphics
import Foundation

private struct BlobEyeMetrics {
    let rotationRad: Double
    let spacing: Double
    let pillWidth: Double
    let pillHeight: Double
    let gx: Double
    let gy: Double
    let cy: Double
}

enum BlobEyeRenderer {
    static func draw(state: BlobRenderState, in context: CGContext, side: CGFloat, gaze: BlobGaze?) {
        let sideValue = Double(side)
        let metrics = metrics(state: state, side: sideValue, gaze: gaze)
        context.saveGState()
        context.translateBy(
            x: CGFloat((0.5 + state.spec.offsetX) * sideValue),
            y: CGFloat((0.5 + state.spec.offsetY) * sideValue)
        )
        context.rotate(by: CGFloat(metrics.rotationRad * 0.85))
        context.setFillColor(state.eyeColor.cgColor)
        drawPill(cx: -metrics.spacing * sideValue + metrics.gx, cy: metrics.cy, metrics: metrics, in: context)
        drawPill(cx: metrics.spacing * sideValue + metrics.gx, cy: metrics.cy, metrics: metrics, in: context)
        context.restoreGState()
    }

    private static func drawPill(cx: Double, cy: Double, metrics: BlobEyeMetrics, in context: CGContext) {
        context.addPath(BlobPath.pill(cx: cx, cy: cy, width: metrics.pillWidth, height: metrics.pillHeight))
        context.fillPath()
    }

    private static func metrics(state: BlobRenderState, side: Double, gaze: BlobGaze?) -> BlobEyeMetrics {
        let dx = gaze?.dx ?? 0
        let dy = gaze?.dy ?? 0
        let blink = gaze?.blink ?? 0
        let breath = gaze?.breath ?? 1.0
        let baseScale = state.config.shapeScale * breath
        let scaleRatio = baseScale / 0.65
        let eyeYOffset = state.spec.shape == .droplet ? 0.01 : -0.055
        let spacing = 0.092 * scaleRatio
        let pillWidth = max(1.8, side * 0.052 * scaleRatio)
        let pillHeightBase = max(3.2, side * 0.118 * scaleRatio)
        let pillHeight = max(pillWidth * 0.35, pillHeightBase * (1 - blink * 0.88))
        let gx = dx * side * 0.032
        let gy = dy * side * 0.026
        return BlobEyeMetrics(
            rotationRad: state.spec.rotationDeg * .pi / 180,
            spacing: spacing,
            pillWidth: pillWidth,
            pillHeight: pillHeight,
            gx: gx,
            gy: gy,
            cy: eyeYOffset * side + gy
        )
    }
}
