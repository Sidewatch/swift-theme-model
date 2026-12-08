//
//  ThemePalette+IndentGuide.swift
//  ThemeModel
//
//  ThemePalette: the colour of the editor's indent guides, explicit or derived.
//
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension ThemePalette {
    /// How far from the ``background`` toward the ``foreground`` a derived guide stands.
    static let derivedIndentGuideStrength = 0.09

    /// The colour of the editor's indent guides on the ``background``. The palette's own ``indentGuide``
    /// when it sets one; else the background a little of the way toward the ``foreground``, a line that
    /// reads on any scheme without competing with the text.
    public var resolvedIndentGuide: String {
        indentGuide ?? Self.blendHex(background, toward: foreground, fraction: Self.derivedIndentGuideStrength) ?? foreground
    }

    /// How far from the guide colour toward the ``foreground`` a derived active guide stands: about
    /// where theme authors put theirs (One Dark's 35 %, Monokai's 27 %).
    static let derivedActiveIndentGuideStrength = 0.3

    /// The colour of the guide of the block the caret is in. The palette's own ``activeIndentGuide``
    /// when it sets one; else the guide colour a little of the way toward the ``foreground``.
    public var resolvedActiveIndentGuide: String {
        activeIndentGuide
            ?? Self.blendHex(resolvedIndentGuide, toward: foreground, fraction: Self.derivedActiveIndentGuideStrength)
            ?? foreground
    }

    /// ``resolvedActiveIndentGuide`` as a colour to lay over whatever a line is painted with, as
    /// ``indentGuideOverlay`` is.
    public var activeIndentGuideOverlay: ThemeOverlay {
        Self.overlay(producing: resolvedActiveIndentGuide, over: background)
            ?? ThemeOverlay(hex: resolvedActiveIndentGuide, opacity: 1)
    }

    /// ``resolvedIndentGuide`` as a colour to lay over whatever a line is painted with: at this opacity
    /// over the plain ``background`` it is exactly the guide colour, and over a selection or a tinted row
    /// it shifts that surface the same way instead of cutting a page-coloured line through it.
    public var indentGuideOverlay: ThemeOverlay {
        Self.overlay(producing: resolvedIndentGuide, over: background) ?? ThemeOverlay(hex: resolvedIndentGuide, opacity: 1)
    }

    /// The most transparent colour that, laid over `background`, gives `target` (both `#RRGGBB`): each
    /// channel is pushed as far as it will go, and the opacity is what the furthest-pushed one needs.
    /// Nil when either is not a six-digit hex colour.
    static func overlay(producing target: String, over background: String) -> ThemeOverlay? {
        guard let page = channels(background), let wanted = channels(target) else { return nil }
        var opacity = 0.0
        for (from, to) in zip(page, wanted) where to != from {
            let room = to > from ? 255 - from : from
            opacity = max(opacity, abs(to - from) / room)
        }
        guard opacity > 0 else { return ThemeOverlay(hex: target, opacity: 0) }
        let laid = zip(page, wanted).map { from, to in Int(min(255, max(0, from + (to - from) / opacity)).rounded()) }
        return ThemeOverlay(hex: String(format: "#%02X%02X%02X", laid[0], laid[1], laid[2]), opacity: opacity)
    }

    /// The red, green and blue of a `#RRGGBB` colour, 0 to 255; nil for anything else.
    static func channels(_ hex: String) -> [Double]? {
        let digits = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        guard digits.count == 6, let value = UInt32(digits, radix: 16) else { return nil }
        return [Double((value >> 16) & 0xFF), Double((value >> 8) & 0xFF), Double(value & 0xFF)]
    }
}
