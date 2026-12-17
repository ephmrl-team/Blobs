@testable import BlobsCore
import Testing

private struct GoldenSpec {
    let seed: String
    let effectiveSeed: String
    let hash: UInt32
    let hashHex: String
    let shape: BlobShapeID
    let colorToken: String
    let colorHex: String
    let hue: Int
    let presetIndex: Int
    let rotationDeg: Double
    let aspectX: Double
    let aspectY: Double
    let offsetX: Double
    let offsetY: Double
    let gazeX: Double
    let gazeY: Double
}

private let goldenSpecs: [GoldenSpec] = [
    GoldenSpec(
        seed: "@noah", effectiveSeed: "@noah", hash: 1_368_429_397, hashHex: "0x51909355",
        shape: .squircle, colorToken: "blue", colorHex: "#42A1FF", hue: 251, presetIndex: 0,
        rotationDeg: 0.968_540_681_060_403_6, aspectX: 1.002_659_485_561_307_6,
        aspectY: 0.997_347_568_541_857_7, offsetX: -0.016_422_562_381_252_646,
        offsetY: -0.009_498_625_362_291_931, gazeX: -0.867_531_444_411_724_8,
        gazeY: -0.302_954_866_550_862_8
    ),
    GoldenSpec(
        seed: "@ephmrl", effectiveSeed: "@ephmrl", hash: 3_393_253_375, hashHex: "0xCA40EFFF",
        shape: .circle, colorToken: "accentGreen", colorHex: "#34C759", hue: 147, presetIndex: 2,
        rotationDeg: 10.126_452_678_814_53, aspectX: 1.004_412_678_850_349_1,
        aspectY: 0.995_606_707_339_258_3, offsetX: 0.020_737_094_874_493_777,
        offsetY: 0.001_482_622_586_190_700_4, gazeX: 0.810_262_965_038_418_8,
        gazeY: 0.183_991_148_602_217_44
    ),
    GoldenSpec(
        seed: "alain00", effectiveSeed: "alain00", hash: 4_187_178_080, hashHex: "0xF9934460",
        shape: .clover4, colorToken: "cyan", colorHex: "#28A8E9", hue: 237, presetIndex: 3,
        rotationDeg: -3.309_067_210_648_209, aspectX: 0.982_088_539_181_277_1,
        aspectY: 1.018_238_132_412_842_2, offsetX: -0.019_171_406_939_625_74,
        offsetY: -0.015_783_273_953_013_12, gazeX: -0.509_986_232_500_523_3,
        gazeY: -0.087_013_853_713_870_05
    ),
    GoldenSpec(
        seed: "@maja", effectiveSeed: "@maja", hash: 2_254_410_436, hashHex: "0x865F92C4",
        shape: .clover4, colorToken: "accentPink", colorHex: "#C47FE6", hue: 314, presetIndex: 5,
        rotationDeg: 8.783_616_547_007_114, aspectX: 1.025_974_511_280_655_8,
        aspectY: 0.974_683_083_258_829_2, offsetX: 0.007_696_520_195_342_6,
        offsetY: 0.020_355_343_490_839_003, gazeX: 0.898_542_852_998_757_2,
        gazeY: -0.438_885_795_309_957_4
    ),
    GoldenSpec(
        seed: "@user_123", effectiveSeed: "@user_123", hash: 407_221_575, hashHex: "0x1845B547",
        shape: .droplet, colorToken: "accentRed", colorHex: "#F44343", hue: 26, presetIndex: 0,
        rotationDeg: 12.633_009_434_212, aspectX: 0.978_962_912_866_845_8,
        aspectY: 1.021_489_156_388_517_3, offsetX: 0.011_022_630_340_419_708,
        offsetY: 0.016_538_977_812_044_32, gazeX: -0.134_195_026_475_936_17,
        gazeY: -0.591_360_433_958_470_8
    ),
    GoldenSpec(
        seed: "", effectiveSeed: "bloom", hash: 3_840_843_484, hashHex: "0xE4EE9EDC",
        shape: .softBean, colorToken: "accentGreen", colorHex: "#34C759", hue: 147, presetIndex: 0,
        rotationDeg: 10.113_496_812_991_798, aspectX: 0.997_530_374_366_324_4,
        aspectY: 1.002_475_739_784_108_6, offsetX: 0.018_903_896_694_071_59,
        offsetY: 0.021_628_299_122_676_25, gazeX: 0.101_704_760_454_595_09,
        gazeY: -0.305_512_557_737_529_3
    ),
    GoldenSpec(
        seed: "   ", effectiveSeed: "bloom", hash: 3_840_843_484, hashHex: "0xE4EE9EDC",
        shape: .softBean, colorToken: "accentGreen", colorHex: "#34C759", hue: 147, presetIndex: 0,
        rotationDeg: 10.113_496_812_991_798, aspectX: 0.997_530_374_366_324_4,
        aspectY: 1.002_475_739_784_108_6, offsetX: 0.018_903_896_694_071_59,
        offsetY: 0.021_628_299_122_676_25, gazeX: 0.101_704_760_454_595_09,
        gazeY: -0.305_512_557_737_529_3
    ),
    GoldenSpec(
        seed: "@кириллица", effectiveSeed: "@кириллица", hash: 3_646_389_631, hashHex: "0xD9577D7F",
        shape: .softBean, colorToken: "accentPurple", colorHex: "#AF52DE", hue: 312, presetIndex: 2,
        rotationDeg: 11.799_825_523_048_64, aspectX: 0.993_846_689_900_383_4,
        aspectY: 1.006_191_407_751_464_7, offsetX: 0.006_171_077_886_596_322,
        offsetY: -0.015_792_530_783_452_094, gazeX: -0.109_274_029_731_750_49,
        gazeY: -0.328_716_407_530_009_75
    ),
    GoldenSpec(
        seed: "😀", effectiveSeed: "😀", hash: 3_409_036_472, hashHex: "0xCB31C4B8",
        shape: .droplet, colorToken: "accentPink", colorHex: "#C47FE6", hue: 314, presetIndex: 2,
        rotationDeg: -13.034_789_962_694_049, aspectX: 1.032_977_628_470_398_4,
        aspectY: 0.968_075_176_498_032_5, offsetX: -0.017_377_907_592_803_24,
        offsetY: -0.013_067_197_596_654_295, gazeX: 0.611_841_925_885_528_3,
        gazeY: -0.058_428_225_107_491_016
    ),
    GoldenSpec(
        seed: "@liam", effectiveSeed: "@liam", hash: 3_720_776_922, hashHex: "0xDDC68CDA",
        shape: .squircle, colorToken: "pink", colorHex: "#FF1A45", hue: 21, presetIndex: 1,
        rotationDeg: -5.637_984_203_640_372, aspectX: 0.973_802_910_493_686_8,
        aspectY: 1.026_901_839_400_985_2, offsetX: 0.000_135_959_723_964_333_53,
        offsetY: 0.015_875_780_851_580_2, gazeX: 0.700_639_022_048_562_8,
        gazeY: 0.167_639_692_313_969_14
    ),
]

@Suite("BlobSpec golden vectors")
struct BlobSpecGoldenTests {
    @Test("Spec generation matches HTML engine for every seed")
    func matchesGoldenVectors() {
        for golden in goldenSpecs {
            let spec = BlobSpec(seed: golden.seed)
            #expect(spec.seed == golden.effectiveSeed)
            #expect(spec.hash == golden.hash)
            #expect(spec.hashHex == golden.hashHex)
            #expect(spec.shape == golden.shape)
            #expect(spec.colorToken == golden.colorToken)
            #expect(spec.colorHex == golden.colorHex)
            #expect(spec.hue == golden.hue)
            #expect(spec.presetIndex == golden.presetIndex)
            #expect(spec.preset.id == BlobPreset.defaults[golden.presetIndex].id)
            #expect(abs(spec.rotationDeg - golden.rotationDeg) < 1e-9)
            #expect(abs(spec.aspectX - golden.aspectX) < 1e-12)
            #expect(abs(spec.aspectY - golden.aspectY) < 1e-12)
            #expect(abs(spec.offsetX - golden.offsetX) < 1e-12)
            #expect(abs(spec.offsetY - golden.offsetY) < 1e-12)
            #expect(abs(spec.baseGaze.x - golden.gazeX) < 1e-12)
            #expect(abs(spec.baseGaze.y - golden.gazeY) < 1e-12)
        }
    }

    @Test("Palette, presets and shape catalog keep HTML order")
    func keepsCatalogOrder() {
        #expect(BlobPalette.entries.map(\.token) == [
            "blue", "accentOrange", "accentRed", "accentPurple", "accentGreen", "accentCyan",
            "accentPink", "orange", "yellow", "cyan", "purple", "pink",
        ])
        #expect(BlobPreset.defaults.map(\.id) == [
            "vibrant_white", "mono_dark", "mono_light", "vibrant_deep", "dark_vibrant", "pastel_vibrant",
        ])
        #expect(BlobShapeID.allCases.map(\.rawValue) == [
            "blob_squircle", "soft_bean", "bloom_6", "bloom_5", "clover_4",
            "circle", "squircle", "capsule", "droplet",
        ])
        #expect(BlobConfig.standard.container == .circle)
        #expect(BlobConfig.standard.shapeScale == 0.65)
        #expect(BlobConfig.standard.glossIntensity == 0.18)
        #expect(BlobConfig.standard.maxRotation == 15)
    }
}
