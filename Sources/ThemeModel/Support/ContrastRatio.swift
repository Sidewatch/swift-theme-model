//
//  ContrastRatio.swift
//  ThemeModel
//
//  The WCAG 2 contrast ratio between two colours.
//
//  Created by David Sherlock on 12/1/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// The WCAG 2 contrast ratio between two colours: 1 for the same colour, 21 for black on white; text is
/// comfortable at 4.5 and up.
enum ContrastRatio {
    /// The ratio between two `#RRGGBB` colours; nil when either is not one.
    static func between(_ first: String, _ second: String) -> Double? {
        guard let a = relativeLuminance(first), let b = relativeLuminance(second) else { return nil }
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    /// A `#RRGGBB` colour's WCAG relative luminance, 0 to 1; nil for anything else.
    static func relativeLuminance(_ hex: String) -> Double? {
        guard let rgb = ThemePalette.channels(hex) else { return nil }
        let linear = rgb.map { channel -> Double in
            let c = channel / 255
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
    }
}
