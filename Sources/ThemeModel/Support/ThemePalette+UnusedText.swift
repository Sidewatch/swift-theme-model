//
//  ThemePalette+UnusedText.swift
//  ThemeModel
//
//  The colour of a variable nothing uses: the page's text, faded.
//
//  Created by David Sherlock on 12/15/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension ThemePalette {
    /// How far an unused name is faded from the text's colour into the page.
    static let unusedTextFade = 0.5

    /// A name in code that nothing uses, in an editor: ``foreground`` faded halfway into ``background``, or less far
    /// where that could not be read (a contrast under 3 to 1, what a diff line's text keeps). A faded name is still
    /// code somebody has to read before taking it out. In a theme whose own text is dim, it keeps two thirds of that
    /// text's contrast instead, or it would look like any other name.
    public var unusedText: String {
        let full = ContrastRatio.between(foreground, background) ?? 0
        let least = min(Self.minimumDiffTextContrast, full / 1.5)
        for step in 0...32 {
            let fade = Self.unusedTextFade * (1 - Double(step) / 32)
            guard let faded = Self.blendHex(foreground, toward: background, fraction: fade) else { return foreground }
            if (ContrastRatio.between(faded, background) ?? 0) >= least { return faded }
        }
        return foreground
    }
}
