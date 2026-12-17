import Foundation

public struct BlobPreset: Sendable, Equatable {
    public let id: String
    public let name: String
    public let bgL: Double
    public let bgC: Double
    public let shapeL: Double
    public let shapeC: Double

    public init(id: String, name: String, bgL: Double, bgC: Double, shapeL: Double, shapeC: Double) {
        self.id = id
        self.name = name
        self.bgL = bgL
        self.bgC = bgC
        self.shapeL = shapeL
        self.shapeC = shapeC
    }

    public static let defaults: [BlobPreset] = [
        BlobPreset(id: "vibrant_white", name: "Vibrant / White", bgL: 0.65, bgC: 0.300, shapeL: 1.00, shapeC: 0.000),
        BlobPreset(id: "mono_dark", name: "Mono Dark", bgL: 0.22, bgC: 0.000, shapeL: 1.00, shapeC: 0.000),
        BlobPreset(id: "mono_light", name: "Mono Light", bgL: 0.94, bgC: 0.000, shapeL: 0.20, shapeC: 0.000),
        BlobPreset(id: "vibrant_deep", name: "Vibrant / Deep", bgL: 0.67, bgC: 0.300, shapeL: 0.20, shapeC: 0.240),
        BlobPreset(id: "dark_vibrant", name: "Dark / Vibrant", bgL: 0.22, bgC: 0.000, shapeL: 0.65, shapeC: 0.240),
        BlobPreset(id: "pastel_vibrant", name: "Pastel / Vibrant", bgL: 0.94, bgC: 0.300, shapeL: 0.65, shapeC: 0.240),
    ]
}

public struct BlobPaletteEntry: Sendable, Equatable {
    public let token: String
    public let hex: String
    public let oklch: BlobOKLCh

    public init(token: String, hex: String, oklch: BlobOKLCh) {
        self.token = token
        self.hex = hex
        self.oklch = oklch
    }
}

public enum BlobPalette {
    public static let entries: [BlobPaletteEntry] = [
        entry("blue", "#42A1FF"),
        entry("accentOrange", "#FFB752"),
        entry("accentRed", "#F44343"),
        entry("accentPurple", "#AF52DE"),
        entry("accentGreen", "#34C759"),
        entry("accentCyan", "#30B0C7"),
        entry("accentPink", "#C47FE6"),
        entry("orange", "#FF531B"),
        entry("yellow", "#FF901A"),
        entry("cyan", "#28A8E9"),
        entry("purple", "#A41AFF"),
        entry("pink", "#FF1A45"),
    ]

    private static func entry(_ token: String, _ hex: String) -> BlobPaletteEntry {
        BlobPaletteEntry(token: token, hex: hex, oklch: BlobColorMath.hexToOKLCh(hex))
    }
}
