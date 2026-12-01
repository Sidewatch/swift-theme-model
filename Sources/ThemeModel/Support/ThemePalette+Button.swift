//
//  ThemePalette+Button.swift
//  ThemeModel
//
//  ThemePalette: the colours of a surface's main button, explicit or derived.
//
//  Created by David Sherlock on 12/1/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension ThemePalette {
    /// The main button's fill: the palette's ``buttonBackground``, else its ``accent``.
    public var resolvedButtonBackground: String { buttonBackground ?? accent }

    /// The main button's text: the palette's ``buttonForeground``, else whichever of white and a near-black
    /// (black at 85% over the button) has the higher contrast on ``resolvedButtonBackground``.
    public var resolvedButtonForeground: String { buttonForeground ?? Self.readableText(on: resolvedButtonBackground) }

    /// White or a near-black, whichever reads better on `fill` (a `#RRGGBB` colour); white for anything else.
    static func readableText(on fill: String) -> String {
        let white = "#FFFFFF"
        guard let dark = blendHex(fill, toward: "#000000", fraction: 0.85),
            let onWhite = ContrastRatio.between(white, fill), let onDark = ContrastRatio.between(dark, fill)
        else { return white }
        return onDark > onWhite ? dark : white
    }
}
