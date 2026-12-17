import Foundation

public struct BlobPoint: Sendable, Equatable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

public struct BlobCubicCurve: Sendable, Equatable {
    public let c1x: Double
    public let c1y: Double
    public let c2x: Double
    public let c2y: Double
    public let x: Double
    public let y: Double
}

public struct BlobUnitPath: Sendable, Equatable {
    public let start: BlobPoint
    public let curves: [BlobCubicCurve]

    public init(start: BlobPoint, curves: [BlobCubicCurve]) {
        self.start = start
        self.curves = curves
    }
}

public enum BlobShapeID: String, CaseIterable, Sendable {
    case blobSquircle = "blob_squircle"
    case softBean = "soft_bean"
    case bloom6 = "bloom_6"
    case bloom5 = "bloom_5"
    case clover4 = "clover_4"
    case circle
    case squircle
    case capsule
    case droplet
}

private struct BlobCloudBloom {
    let lobes: Int
    let rOut: Double
    let rIn: Double
    let handleOut: Double
    let handleIn: Double
    var phase: Double = 0
}

public enum BlobShapes {
    public static func unitPath(for id: BlobShapeID) -> BlobUnitPath {
        switch id {
        case .blobSquircle:
            return blobSquircle
        case .softBean:
            return softBean
        case .bloom6:
            return bloom6
        case .bloom5:
            return bloom5
        case .clover4:
            return clover4
        case .circle:
            return circle
        case .squircle:
            return squircle
        case .capsule:
            return capsule
        case .droplet:
            return droplet
        }
    }

    static func makeSuperellipseUnit(rx: Double, ry: Double, kappa: Double) -> BlobUnitPath {
        let kx = rx * kappa
        let ky = ry * kappa
        return BlobUnitPath(
            start: BlobPoint(x: 0, y: -ry),
            curves: [
                BlobCubicCurve(c1x: kx, c1y: -ry, c2x: rx, c2y: -ky, x: rx, y: 0),
                BlobCubicCurve(c1x: rx, c1y: ky, c2x: kx, c2y: ry, x: 0, y: ry),
                BlobCubicCurve(c1x: -kx, c1y: ry, c2x: -rx, c2y: ky, x: -rx, y: 0),
                BlobCubicCurve(c1x: -rx, c1y: -ky, c2x: -kx, c2y: -ry, x: 0, y: -ry),
            ]
        )
    }

    private static func makeCloudBloomUnit(_ bloom: BlobCloudBloom) -> BlobUnitPath {
        let count = bloom.lobes * 2
        let (points, tangents) = cloudBloomPoints(bloom, count: count)
        let curves = (0 ..< count).map { index -> BlobCubicCurve in
            let next = (index + 1) % count
            let p1 = points[index]
            let t1 = tangents[index]
            let p2 = points[next]
            let t2 = tangents[next]
            return BlobCubicCurve(
                c1x: p1.0 + t1.0,
                c1y: p1.1 + t1.1,
                c2x: p2.0 - t2.0,
                c2y: p2.1 - t2.1,
                x: p2.0,
                y: p2.1
            )
        }
        return BlobUnitPath(start: BlobPoint(x: points[0].0, y: points[0].1), curves: curves)
    }

    private static func cloudBloomPoints(
        _ bloom: BlobCloudBloom,
        count: Int
    ) -> (points: [(Double, Double)], tangents: [(Double, Double)]) {
        var points: [(Double, Double)] = []
        var tangents: [(Double, Double)] = []
        for index in 0 ..< count {
            let angle = Double(index) * .pi / Double(bloom.lobes) - .pi / 2 + bloom.phase
            let isOut = index % 2 == 0
            let radius = isOut ? bloom.rOut : bloom.rIn
            let handle = isOut ? bloom.handleOut : bloom.handleIn
            points.append((cos(angle) * radius, sin(angle) * radius))
            tangents.append((-sin(angle) * handle, cos(angle) * handle))
        }
        return (points, tangents)
    }

    private static let blobSquircle = makeSuperellipseUnit(rx: 0.47, ry: 0.44, kappa: 0.80)
    private static let softBean = BlobUnitPath(
        start: BlobPoint(x: 0, y: -0.45),
        curves: [
            BlobCubicCurve(c1x: 0.34, c1y: -0.45, c2x: 0.46, c2y: -0.22, x: 0.47, y: 0.04),
            BlobCubicCurve(c1x: 0.48, c1y: 0.34, c2x: 0.32, c2y: 0.46, x: 0, y: 0.46),
            BlobCubicCurve(c1x: -0.32, c1y: 0.46, c2x: -0.48, c2y: 0.34, x: -0.47, y: 0.04),
            BlobCubicCurve(c1x: -0.46, c1y: -0.22, c2x: -0.34, c2y: -0.45, x: 0, y: -0.45),
        ]
    )
    private static let bloom6 = makeCloudBloomUnit(
        BlobCloudBloom(lobes: 6, rOut: 0.50, rIn: 0.385, handleOut: 0.132, handleIn: 0.046)
    )
    private static let bloom5 = makeCloudBloomUnit(
        BlobCloudBloom(lobes: 5, rOut: 0.50, rIn: 0.375, handleOut: 0.158, handleIn: 0.054)
    )
    private static let clover4 = makeCloudBloomUnit(
        BlobCloudBloom(
            lobes: 4,
            rOut: 0.50,
            rIn: 0.365,
            handleOut: 0.190,
            handleIn: 0.058,
            phase: .pi / 4
        )
    )
    private static let circle = makeSuperellipseUnit(rx: 0.46, ry: 0.46, kappa: 0.5523)
    private static let squircle = makeSuperellipseUnit(rx: 0.45, ry: 0.45, kappa: 0.86)
    private static let capsule = makeSuperellipseUnit(rx: 0.50, ry: 0.36, kappa: 0.68)
    private static let droplet = BlobUnitPath(
        start: BlobPoint(x: 0, y: -0.48),
        curves: [
            BlobCubicCurve(c1x: 0.22, c1y: -0.48, c2x: 0.46, c2y: -0.15, x: 0.46, y: 0.11),
            BlobCubicCurve(c1x: 0.46, c1y: 0.36, c2x: 0.26, c2y: 0.47, x: 0, y: 0.47),
            BlobCubicCurve(c1x: -0.26, c1y: 0.47, c2x: -0.46, c2y: 0.36, x: -0.46, y: 0.11),
            BlobCubicCurve(c1x: -0.46, c1y: -0.15, c2x: -0.22, c2y: -0.48, x: 0, y: -0.48),
        ]
    )
}
