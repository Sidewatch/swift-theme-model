//
//  ThemePalette+DiffColors.swift
//  ThemeModel
//
//  ThemePalette: the colours of a diff's added and removed lines, from the palette's git colours.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension ThemePalette {
    /// How much of its git colour an added or a removed line of a diff lays over the page behind its text.
    public static let diffLineTint = 0.12
    /// How much more of it lies over the words that changed inside the line, on top of the line's own tint.
    public static let diffWordTint = 0.34
    /// The least contrast (WCAG) a diff line's text keeps over its tint: what a button's label keeps over
    /// its fill. A git colour is chosen for a thin bar in the gutter, and some are too dim to read a whole
    /// line in.
    static let minimumDiffTextContrast = 3.0

    /// The text of an added line in a diff: ``resolvedGitAdded`` where that reads over the line's tint,
    /// else the nearest shade of it that does (see ``diffText(_:on:)``).
    public var diffAddedText: String { Self.diffText(resolvedGitAdded, on: background) }

    /// The text of a removed line in a diff: ``resolvedGitDeleted``, or the nearest shade of it that reads.
    public var diffRemovedText: String { Self.diffText(resolvedGitDeleted, on: background) }

    /// `colour` as the text of a diff line on `page`, both `#RRGGBB`. The line is tinted with the colour
    /// itself (``diffLineTint``); where the colour reads over that tint at ``minimumDiffTextContrast`` it is
    /// returned as written. Where it does not, it is moved toward white or black, whichever stands further
    /// from the tint, by the fewest sixty-fourths that make it read: the hue stays the theme's. Anything
    /// that is not a six-digit hex colour is returned as it is.
    static func diffText(_ colour: String, on page: String) -> String {
        guard let tint = blendHex(page, toward: colour, fraction: diffLineTint) else { return colour }
        func contrast(_ candidate: String) -> Double { ContrastRatio.between(candidate, tint) ?? 0 }
        if contrast(colour) >= minimumDiffTextContrast { return colour }
        let end = contrast("#FFFFFF") >= contrast("#000000") ? "#FFFFFF" : "#000000"
        for step in 1...64 {
            if let moved = blendHex(colour, toward: end, fraction: Double(step) / 64), contrast(moved) >= minimumDiffTextContrast {
                return moved
            }
        }
        return end
    }
}
