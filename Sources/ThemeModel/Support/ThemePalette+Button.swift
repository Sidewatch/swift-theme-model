//
//  ThemePalette+Button.swift
//  ThemeModel
//
//  ThemePalette: the colours of a surface's main button and of every other button, explicit or derived.
//
//  Created by David Sherlock on 12/1/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension ThemePalette {
    /// How far apart (CIEDE2000) a main button must stand from the page to be seen as one. A theme's own
    /// button closer than that (Dracula's and Poimandres' greys, under 10) gives way to the accent; every
    /// coloured button measured stands 24 or more off.
    static let minimumButtonDifference = 20.0
    /// The least WCAG contrast a button's own label colour must have on the fill drawn under it.
    static let minimumLabelContrast = 3.0
    /// How far apart (CIEDE2000) a theme's own secondary button must stand from the page. VS Code themes
    /// shade it for their sidebars, often a hair off the page (One Dark's 2.8, GitHub Light's 4.4), and on a
    /// raised card such a button all but vanishes; the five built-ins that pass stand 16 or more off.
    static let minimumSecondaryButtonDifference = 15.0
    /// How far from the page toward the text colour a derived secondary button's fill stands.
    static let derivedSecondaryButtonStrengthDark = 0.22
    static let derivedSecondaryButtonStrengthLight = 0.16

    /// The main button's fill: the palette's ``buttonBackground`` when it stands off the page, else its
    /// ``accent``.
    public var resolvedButtonBackground: String {
        guard let own = buttonBackground, (ColorDifference.ciede2000(own, background) ?? 0) >= Self.minimumButtonDifference
        else { return accent }
        return own
    }

    /// The main button's text: the palette's ``buttonForeground`` when it reads on the fill, else whichever
    /// of white and a near-black reads better there.
    public var resolvedButtonForeground: String { Self.label(buttonForeground, on: resolvedButtonBackground) }

    /// Every other button's fill: the palette's ``secondaryButtonBackground`` when it stands off the page,
    /// else an opaque fill a step from the page toward the text colour.
    public var resolvedSecondaryButtonBackground: String {
        if let own = secondaryButtonBackground,
            (ColorDifference.ciede2000(own, background) ?? 0) >= Self.minimumSecondaryButtonDifference
        {
            return own
        }
        let strength = isDark ? Self.derivedSecondaryButtonStrengthDark : Self.derivedSecondaryButtonStrengthLight
        return Self.blendHex(background, toward: foreground, fraction: strength) ?? background
    }

    /// Every other button's text: the palette's ``secondaryButtonForeground``, else its text colour, either
    /// one when it reads on the fill, else white or a near-black.
    public var resolvedSecondaryButtonForeground: String {
        Self.label(secondaryButtonForeground ?? foreground, on: resolvedSecondaryButtonBackground)
    }

    /// `own` when it reads at ``minimumLabelContrast`` on `fill`, else ``readableText(on:)``.
    static func label(_ own: String?, on fill: String) -> String {
        guard let own, (ContrastRatio.between(own, fill) ?? 0) >= minimumLabelContrast else { return readableText(on: fill) }
        return own
    }

    /// White or a near-black, whichever reads better on `fill` (a `#RRGGBB` colour); white for anything else.
    static func readableText(on fill: String) -> String {
        let white = "#FFFFFF"
        guard let dark = blendHex(fill, toward: "#000000", fraction: 0.85),
            let onWhite = ContrastRatio.between(white, fill), let onDark = ContrastRatio.between(dark, fill)
        else { return white }
        return onDark > onWhite ? dark : white
    }
}
