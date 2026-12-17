import Foundation

public enum BlobContainerShape: String, Sendable, Equatable, CaseIterable {
    case circle
    case squircle
    case rectangle
}

public enum BlobPresetMode: Sendable, Equatable {
    case auto
    case index(Int)
}

public struct BlobConfig: Sendable, Equatable {
    public var container: BlobContainerShape
    public var presetMode: BlobPresetMode
    public var presets: [BlobPreset]
    public var shapeScale: Double
    public var gradientContrast: Double
    public var rimOpacity: Double
    public var glossIntensity: Double
    public var maxRotation: Double

    public init(
        container: BlobContainerShape = .circle,
        presetMode: BlobPresetMode = .auto,
        presets: [BlobPreset] = BlobPreset.defaults,
        shapeScale: Double = 0.65,
        gradientContrast: Double = 0,
        rimOpacity: Double = 0,
        glossIntensity: Double = 0.18,
        maxRotation: Double = 15
    ) {
        self.container = container
        self.presetMode = presetMode
        self.presets = presets
        self.shapeScale = shapeScale
        self.gradientContrast = gradientContrast
        self.rimOpacity = rimOpacity
        self.glossIntensity = glossIntensity
        self.maxRotation = maxRotation
    }

    public static let standard = BlobConfig()
}

public struct BlobVector: Sendable, Equatable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public static let zero = BlobVector(x: 0, y: 0)

    public var length: Double {
        (x * x + y * y).squareRoot()
    }

    public func clampedToUnitCircle() -> BlobVector {
        let length = length
        guard length > 1 else { return self }
        return BlobVector(x: x / length, y: y / length)
    }
}

public struct BlobSpec: Sendable, Equatable {
    public let seed: String
    public let hash: UInt32
    public let shape: BlobShapeID
    public let colorToken: String
    public let colorHex: String
    public let hue: Int
    public let presetIndex: Int
    public let preset: BlobPreset
    public let rotationDeg: Double
    public let aspectX: Double
    public let aspectY: Double
    public let offsetX: Double
    public let offsetY: Double
    public let baseGaze: BlobVector

    public var hashHex: String {
        String(format: "0x%08X", hash)
    }

    public init(seed: String, config: BlobConfig = .standard) {
        let effectiveSeed = Self.normalizedSeed(seed)
        let hash = BlobHash.fnv1a32(effectiveSeed)
        var random = BlobMulberry32(seed: hash)

        let shape = Self.drawShape(&random)
        let colorEntry = Self.drawColor(&random)
        let presets = config.presets.isEmpty ? BlobPreset.defaults : config.presets
        let presetChoice = Self.drawPreset(&random, config: config, presets: presets)
        let rotationDeg = Self.drawRotation(&random, maxRotation: config.maxRotation)
        let aspect = Self.drawAspect(&random)
        let offsets = Self.drawOffsets(&random)
        let baseGaze = Self.drawGaze(&random)

        self.seed = effectiveSeed
        self.hash = hash
        self.shape = shape
        self.colorToken = colorEntry.token
        self.colorHex = colorEntry.hex
        self.hue = Int(colorEntry.oklch.h.rounded())
        self.presetIndex = presetChoice.index
        self.preset = presetChoice.preset
        self.rotationDeg = rotationDeg
        self.aspectX = aspect.x
        self.aspectY = aspect.y
        self.offsetX = offsets.x
        self.offsetY = offsets.y
        self.baseGaze = baseGaze
    }

    private static func normalizedSeed(_ seed: String) -> String {
        let cleaned = seed.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? "bloom" : cleaned
    }

    private static func drawShape(_ random: inout BlobMulberry32) -> BlobShapeID {
        let index = Int(random.next() * Double(BlobShapeID.allCases.count))
        return BlobShapeID.allCases[min(index, BlobShapeID.allCases.count - 1)]
    }

    private static func drawColor(_ random: inout BlobMulberry32) -> BlobPaletteEntry {
        let index = Int(random.next() * Double(BlobPalette.entries.count))
        return BlobPalette.entries[min(index, BlobPalette.entries.count - 1)]
    }

    private static func drawPreset(
        _ random: inout BlobMulberry32,
        config: BlobConfig,
        presets: [BlobPreset]
    ) -> (index: Int, preset: BlobPreset) {
        let hashedIndex = Int(random.next() * Double(presets.count))
        let requested: Int
        switch config.presetMode {
        case .auto:
            requested = hashedIndex
        case let .index(value):
            requested = value
        }
        let index = presets.indices.contains(requested) ? requested : 0
        return (index, presets[index])
    }

    private static func drawRotation(_ random: inout BlobMulberry32, maxRotation: Double) -> Double {
        (random.next() * 2 - 1) * maxRotation
    }

    private static func drawAspect(_ random: inout BlobMulberry32) -> BlobVector {
        let jitter = 1 + (random.next() * 2 - 1) * 0.035
        return BlobVector(x: jitter, y: 1 / jitter)
    }

    private static func drawOffsets(_ random: inout BlobMulberry32) -> BlobVector {
        BlobVector(x: (random.next() * 2 - 1) * 0.022, y: (random.next() * 2 - 1) * 0.022)
    }

    private static func drawGaze(_ random: inout BlobMulberry32) -> BlobVector {
        BlobVector(x: random.next() * 2 - 1, y: random.next() * 2 - 1).clampedToUnitCircle()
    }
}
