//
//  ColorDifference.swift
//  ThemeModel
//
//  How different two colours look: CIEDE2000 over CIELAB (D65).
//
//  Created by David Sherlock on 12/1/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// How different two colours look to a person: the CIEDE2000 difference of their CIELAB values (sRGB,
/// D65 white). About 2 is the smallest difference seen side by side; marks a few points wide, read at a
/// glance, need ten times that.
enum ColorDifference {
    /// A colour in CIELAB: lightness 0 to 100, and its two opponent axes.
    typealias Lab = (l: Double, a: Double, b: Double)

    /// The CIEDE2000 difference between two `#RRGGBB` colours; nil when either is not one.
    static func ciede2000(_ first: String, _ second: String) -> Double? {
        guard let a = lab(first), let b = lab(second) else { return nil }
        return ciede2000(a, b)
    }

    /// `#RRGGBB` in CIELAB; nil for anything else.
    static func lab(_ hex: String) -> Lab? {
        guard let rgb = ThemePalette.channels(hex) else { return nil }
        let linear = rgb.map { channel -> Double in
            let c = channel / 255
            return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        let x = (linear[0] * 0.4124564 + linear[1] * 0.3575761 + linear[2] * 0.1804375) / 0.95047
        let y = linear[0] * 0.2126729 + linear[1] * 0.7151522 + linear[2] * 0.0721750
        let z = (linear[0] * 0.0193339 + linear[1] * 0.1191920 + linear[2] * 0.9503041) / 1.08883
        func f(_ t: Double) -> Double { t > 216.0 / 24389 ? cbrt(t) : (24389.0 / 27 * t + 16) / 116 }
        return (116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z)))
    }

    /// The CIEDE2000 difference (Sharma, Wu and Dalal's formulation, kL = kC = kH = 1).
    static func ciede2000(_ one: Lab, _ two: Lab) -> Double {
        let pow7 = { (x: Double) in pow(x, 7) }
        let meanC = (hypot(one.a, one.b) + hypot(two.a, two.b)) / 2
        let g = 0.5 * (1 - sqrt(pow7(meanC) / (pow7(meanC) + pow7(25))))
        let a1 = (1 + g) * one.a, a2 = (1 + g) * two.a
        let c1 = hypot(a1, one.b), c2 = hypot(a2, two.b)
        let h1 = hueDegrees(one.b, a1), h2 = hueDegrees(two.b, a2)

        let deltaL = two.l - one.l
        let deltaC = c2 - c1
        var deltaHue = 0.0
        if c1 * c2 != 0 {
            deltaHue = h2 - h1
            if deltaHue > 180 { deltaHue -= 360 } else if deltaHue < -180 { deltaHue += 360 }
        }
        let deltaH = 2 * sqrt(c1 * c2) * sin(radians(deltaHue / 2))

        let meanL = (one.l + two.l) / 2
        let meanCPrime = (c1 + c2) / 2
        var meanH = h1 + h2
        if c1 * c2 != 0 {
            meanH = abs(h1 - h2) <= 180 ? (h1 + h2) / 2 : (h1 + h2 < 360 ? (h1 + h2 + 360) / 2 : (h1 + h2 - 360) / 2)
        }
        let t =
            1 - 0.17 * cos(radians(meanH - 30)) + 0.24 * cos(radians(2 * meanH)) + 0.32 * cos(radians(3 * meanH + 6))
            - 0.20 * cos(radians(4 * meanH - 63))
        let deltaTheta = 30 * exp(-pow((meanH - 275) / 25, 2))
        let rC = 2 * sqrt(pow7(meanCPrime) / (pow7(meanCPrime) + pow7(25)))
        let sL = 1 + 0.015 * pow(meanL - 50, 2) / sqrt(20 + pow(meanL - 50, 2))
        let sC = 1 + 0.045 * meanCPrime
        let sH = 1 + 0.015 * meanCPrime * t
        let rT = -sin(radians(2 * deltaTheta)) * rC
        let l = deltaL / sL, c = deltaC / sC, h = deltaH / sH
        return sqrt(l * l + c * c + h * h + rT * c * h)
    }

    /// The hue angle of (`a`, `b`), 0 to 360 degrees; 0 for a grey.
    private static func hueDegrees(_ b: Double, _ a: Double) -> Double {
        guard a != 0 || b != 0 else { return 0 }
        let degrees = atan2(b, a) * 180 / .pi
        return degrees < 0 ? degrees + 360 : degrees
    }

    private static func radians(_ degrees: Double) -> Double { degrees * .pi / 180 }
}
