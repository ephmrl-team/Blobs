import CoreGraphics
import Foundation

public enum BlobRenderer {
    public static func makeImage(
        spec: BlobSpec,
        config: BlobConfig = .standard,
        size: CGSize,
        scale: CGFloat = 1,
        gaze: BlobGaze? = nil,
        includesEyes: Bool = true
    ) -> CGImage? {
        let state = BlobRenderState(spec: spec, config: config)
        return makeImage(state: state, size: size, scale: scale, gaze: gaze, includesEyes: includesEyes)
    }

    public static func makeImage(
        state: BlobRenderState,
        size: CGSize,
        scale: CGFloat = 1,
        gaze: BlobGaze? = nil,
        includesEyes: Bool = true
    ) -> CGImage? {
        let pixelWidth = max(1, Int((size.width * scale).rounded()))
        let pixelHeight = max(1, Int((size.height * scale).rounded()))
        guard let context = CGContext(
            data: nil,
            width: pixelWidth,
            height: pixelHeight,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: BlobGradientDrawing.colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }
        context.scaleBy(
            x: CGFloat(pixelWidth) / max(size.width, 1),
            y: CGFloat(pixelHeight) / max(size.height, 1)
        )
        context.translateBy(x: 0, y: size.height)
        context.scaleBy(x: 1, y: -1)
        draw(state: state, in: context, size: min(size.width, size.height), gaze: gaze, includesEyes: includesEyes)
        return context.makeImage()
    }

    public static func draw(
        state: BlobRenderState,
        in context: CGContext,
        size: CGFloat,
        gaze: BlobGaze? = nil,
        includesEyes: Bool = true
    ) {
        let side = size
        let breath = gaze?.breath ?? 1.0
        let baseScale = state.config.shapeScale * breath
        let rotationRad = state.spec.rotationDeg * .pi / 180
        let transform = BlobPathTransform(spec: state.spec, scale: baseScale, rotationRad: rotationRad)
        let shapePath = BlobPath.normalized(unit: state.unitPath, transform: transform, size: side)

        context.saveGState()
        context.addPath(BlobPath.container(state.config.container, size: side))
        context.clip()
        BlobGradientDrawing.draw(
            BlobGradientSpec(
                colors: [state.backgroundTop, state.backgroundBottom],
                locations: [0, 1],
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 0, y: side)
            ),
            in: context
        )
        drawShape(state: state, path: shapePath, side: side, in: context)
        if includesEyes {
            BlobEyeRenderer.draw(state: state, in: context, side: side, gaze: gaze)
        }
        context.restoreGState()
    }

    private static func drawShape(
        state: BlobRenderState,
        path: CGPath,
        side: CGFloat,
        in context: CGContext
    ) {
        context.saveGState()
        context.addPath(path)
        context.clip()
        drawShapeFill(state: state, side: side, in: context)
        drawGloss(state: state, side: side, in: context)
        drawRim(state: state, path: path, side: side, in: context)
        context.restoreGState()
    }

    private static func drawShapeFill(state: BlobRenderState, side: CGFloat, in context: CGContext) {
        BlobGradientDrawing.draw(
            BlobGradientSpec(
                colors: [state.shapeTop, state.shapeBottom],
                locations: [0, 1],
                start: CGPoint(x: 0, y: side * 0.15),
                end: CGPoint(x: 0, y: side * 0.85)
            ),
            in: context
        )
    }

    private static func drawGloss(state: BlobRenderState, side: CGFloat, in context: CGContext) {
        guard let glossTop = state.glossTop else { return }
        BlobGradientDrawing.draw(
            BlobGradientSpec(
                colors: [glossTop, BlobColor(r: 1, g: 1, b: 1, a: 0)],
                locations: [0, 1],
                start: CGPoint(x: 0, y: side * 0.16),
                end: CGPoint(x: 0, y: side * 0.50)
            ),
            in: context
        )
    }

    private static func drawRim(
        state: BlobRenderState,
        path: CGPath,
        side: CGFloat,
        in context: CGContext
    ) {
        guard !state.rimColors.isEmpty else { return }
        let lineWidth = max(1.25, side * 0.024)
        let stroked = path.copy(
            strokingWithWidth: lineWidth,
            lineCap: .butt,
            lineJoin: .miter,
            miterLimit: 10,
            transform: .identity
        )
        context.saveGState()
        context.addPath(stroked)
        context.clip()
        BlobGradientDrawing.draw(
            BlobGradientSpec(
                colors: state.rimColors,
                locations: state.rimLocations,
                start: CGPoint(x: 0, y: side * 0.14),
                end: CGPoint(x: 0, y: side * 0.86)
            ),
            in: context
        )
        context.restoreGState()
    }
}
