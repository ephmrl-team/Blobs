import CoreGraphics
import Foundation

struct BlobPathTransform {
    let scaleX: Double
    let scaleY: Double
    let rotationRad: Double
    let offsetX: Double
    let offsetY: Double

    static let identity = BlobPathTransform(
        scaleX: 1,
        scaleY: 1,
        rotationRad: 0,
        offsetX: 0,
        offsetY: 0
    )

    init(spec: BlobSpec, scale: Double, rotationRad: Double) {
        scaleX = scale * spec.aspectX
        scaleY = scale * spec.aspectY
        self.rotationRad = rotationRad
        offsetX = spec.offsetX
        offsetY = spec.offsetY
    }

    private init(scaleX: Double, scaleY: Double, rotationRad: Double, offsetX: Double, offsetY: Double) {
        self.scaleX = scaleX
        self.scaleY = scaleY
        self.rotationRad = rotationRad
        self.offsetX = offsetX
        self.offsetY = offsetY
    }
}

enum BlobPath {
    static func container(_ shape: BlobContainerShape, size: CGFloat) -> CGPath {
        switch shape {
        case .rectangle:
            return CGPath(rect: CGRect(x: 0, y: 0, width: size, height: size), transform: nil)
        case .circle, .squircle:
            let kappa = shape == .squircle ? 0.90 : 0.55228475
            let unit = BlobShapes.makeSuperellipseUnit(rx: 0.5, ry: 0.5, kappa: kappa)
            return normalized(unit: unit, transform: .identity, size: size)
        }
    }

    static func normalized(unit: BlobUnitPath, transform: BlobPathTransform, size: CGFloat) -> CGPath {
        let cosR = cos(transform.rotationRad)
        let sinR = sin(transform.rotationRad)
        let cx = 0.5 + transform.offsetX
        let cy = 0.5 + transform.offsetY
        let side = Double(size)

        func point(_ x: Double, _ y: Double) -> CGPoint {
            let sx = x * transform.scaleX
            let sy = y * transform.scaleY
            return CGPoint(
                x: (cx + sx * cosR - sy * sinR) * side,
                y: (cy + sx * sinR + sy * cosR) * side
            )
        }

        let path = CGMutablePath()
        path.move(to: point(unit.start.x, unit.start.y))
        for curve in unit.curves {
            path.addCurve(
                to: point(curve.x, curve.y),
                control1: point(curve.c1x, curve.c1y),
                control2: point(curve.c2x, curve.c2y)
            )
        }
        path.closeSubpath()
        return path
    }

    static func pill(cx: Double, cy: Double, width: Double, height: Double) -> CGPath {
        let radius = min(width, height) * 0.5
        let rect = CGRect(x: cx - width * 0.5, y: cy - height * 0.5, width: width, height: height)
        return CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    }
}
