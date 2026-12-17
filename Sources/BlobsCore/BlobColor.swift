import CoreGraphics
import Foundation

public struct BlobOKLCh: Sendable, Equatable {
    public let l: Double
    public let c: Double
    public let h: Double

    public init(l: Double, c: Double, h: Double) {
        self.l = l
        self.c = c
        self.h = h
    }
}

public struct BlobRGB: Sendable, Equatable {
    public let r: Double
    public let g: Double
    public let b: Double

    public init(r: Double, g: Double, b: Double) {
        self.r = r
        self.g = g
        self.b = b
    }
}

public struct BlobHSL: Sendable, Equatable {
    public let h: Double
    public let s: Double
    public let l: Double

    public init(h: Double, s: Double, l: Double) {
        self.h = h
        self.s = s
        self.l = l
    }
}

public struct BlobColor: Sendable, Equatable {
    public let r: Double
    public let g: Double
    public let b: Double
    public let a: Double

    public init(r: Double, g: Double, b: Double, a: Double = 1) {
        self.r = r
        self.g = g
        self.b = b
        self.a = a
    }

    public var cgColor: CGColor {
        CGColor(srgbRed: CGFloat(r), green: CGFloat(g), blue: CGFloat(b), alpha: CGFloat(a))
    }
}

public enum BlobColorMath {
    public static func hexToOKLCh(_ hex: String) -> BlobOKLCh {
        let clean = hex.replacingOccurrences(of: "#", with: "")
        let r = srgbToLinear(Double(Int(clean.prefix(2), radix: 16) ?? 0) / 255)
        let g = srgbToLinear(Double(Int(clean.dropFirst(2).prefix(2), radix: 16) ?? 0) / 255)
        let b = srgbToLinear(Double(Int(clean.dropFirst(4).prefix(2), radix: 16) ?? 0) / 255)

        let l = cbrt(0.412_221_470_8 * r + 0.536_332_536_3 * g + 0.051_445_992_9 * b)
        let m = cbrt(0.211_903_498_2 * r + 0.680_699_545_1 * g + 0.107_396_956_6 * b)
        let s = cbrt(0.088_302_461_9 * r + 0.281_718_837_6 * g + 0.629_978_700_5 * b)

        let lightness = 0.210_454_255_3 * l + 0.793_617_785_0 * m - 0.004_072_046_8 * s
        let a = 1.977_998_495_1 * l - 2.428_592_205_0 * m + 0.450_593_709_9 * s
        let bb = 0.025_904_037_1 * l + 0.782_771_766_2 * m - 0.808_675_766_0 * s

        let chroma = hypot(a, bb)
        let hue = (atan2(bb, a) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
        return BlobOKLCh(l: lightness, c: chroma, h: hue)
    }

    public static func oklchToSRGB(l: Double, c: Double, hDeg: Double) -> BlobRGB {
        let clampedL = max(0, min(1, l))
        let hRad = ((hDeg.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)) * .pi / 180
        var rgb = oklchToLinearRGB(clampedL, max(0, c), hRad)

        if rgb.contains(where: { $0 < 0 || $0 > 1 }) {
            var lo = 0.0
            var hi = c
            for _ in 0 ..< 8 {
                let mid = (lo + hi) * 0.5
                let test = oklchToLinearRGB(clampedL, mid, hRad)
                if test.allSatisfy({ $0 >= 0 && $0 <= 1 }) {
                    lo = mid
                    rgb = test
                } else {
                    hi = mid
                }
            }
        }

        return BlobRGB(r: linearToSRGB(rgb[0]), g: linearToSRGB(rgb[1]), b: linearToSRGB(rgb[2]))
    }

    public static func oklchColor(l: Double, c: Double, hDeg: Double, alpha: Double = 1) -> BlobColor {
        let rgb = oklchToSRGB(l: l, c: c, hDeg: hDeg)
        return BlobColor(
            r: jsByte(rgb.r),
            g: jsByte(rgb.g),
            b: jsByte(rgb.b),
            a: jsFixed(alpha, places: 3)
        )
    }

    public static func srgbToHSL(r: Double, g: Double, b: Double) -> BlobHSL {
        let maximum = max(r, g, b)
        let minimum = min(r, g, b)
        let l = (maximum + minimum) / 2
        var h = 0.0
        var s = 0.0
        if maximum != minimum {
            let d = maximum - minimum
            s = l > 0.5 ? d / (2 - maximum - minimum) : d / (maximum + minimum)
            if maximum == r {
                h = (g - b) / d + (g < b ? 6 : 0)
            } else if maximum == g {
                h = (b - r) / d + 2
            } else {
                h = (r - g) / d + 4
            }
            h /= 6
        }
        return BlobHSL(h: h * 360, s: s * 100, l: l * 100)
    }

    public static func hslColor(h: Double, s: Double, l: Double, alpha: Double = 1) -> BlobColor {
        let hq = jsFixed(h, places: 1)
        let sq = jsFixed(max(0, min(100, s)), places: 1)
        let lq = jsFixed(max(0, min(100, l)), places: 1)
        let rgb = hslToRGB(h: hq, s: sq, l: lq)
        return BlobColor(
            r: jsByte(rgb.r),
            g: jsByte(rgb.g),
            b: jsByte(rgb.b),
            a: jsFixed(alpha, places: 3)
        )
    }

    static func jsFixed(_ value: Double, places: Int) -> Double {
        let factor = pow(10.0, Double(places))
        return (value * factor).rounded(.toNearestOrAwayFromZero) / factor
    }

    static func jsByte(_ value: Double) -> Double {
        (value * 255).rounded() / 255
    }

    private static func srgbToLinear(_ c: Double) -> Double {
        c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
    }

    private static func linearToSRGB(_ v: Double) -> Double {
        let c = max(0, min(1, v))
        return c <= 0.0031308 ? 12.92 * c : 1.055 * pow(c, 1 / 2.4) - 0.055
    }

    private static func oklchToLinearRGB(_ lightness: Double, _ chroma: Double, _ hRad: Double) -> [Double] {
        let a = chroma * cos(hRad)
        let b = chroma * sin(hRad)

        let ll = lightness + 0.396_337_777_4 * a + 0.215_803_757_3 * b
        let mm = lightness - 0.105_561_345_8 * a - 0.063_854_172_8 * b
        let ss = lightness - 0.089_484_177_5 * a - 1.291_485_548_0 * b

        let l = ll * ll * ll
        let m = mm * mm * mm
        let s = ss * ss * ss

        return [
            4.076_741_662_1 * l - 3.307_711_591_3 * m + 0.230_969_929_2 * s,
            -1.268_438_004_6 * l + 2.609_757_401_1 * m - 0.341_319_396_5 * s,
            -0.004_196_086_3 * l - 0.703_418_614_7 * m + 1.707_614_701_0 * s,
        ]
    }

    private static func hslToRGB(h: Double, s: Double, l: Double) -> BlobRGB {
        let hue = ((h.truncatingRemainder(dividingBy: 360)) + 360).truncatingRemainder(dividingBy: 360) / 360
        let sat = max(0, min(1, s / 100))
        let light = max(0, min(1, l / 100))
        guard sat != 0 else { return BlobRGB(r: light, g: light, b: light) }

        let q = light < 0.5 ? light * (1 + sat) : light + sat - light * sat
        let p = 2 * light - q
        return BlobRGB(
            r: hueComponent(p: p, q: q, t: hue + 1 / 3),
            g: hueComponent(p: p, q: q, t: hue),
            b: hueComponent(p: p, q: q, t: hue - 1 / 3)
        )
    }

    private static func hueComponent(p: Double, q: Double, t: Double) -> Double {
        var value = t
        if value < 0 {
            value += 1
        }
        if value > 1 {
            value -= 1
        }
        if value < 1 / 6 {
            return p + (q - p) * 6 * value
        }
        if value < 1 / 2 {
            return q
        }
        if value < 2 / 3 {
            return p + (q - p) * (2 / 3 - value) * 6
        }
        return p
    }
}
