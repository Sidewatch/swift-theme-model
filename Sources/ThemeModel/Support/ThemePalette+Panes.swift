//
//  ThemePalette+Panes.swift
//  ThemeModel
//
//  The colours of the window's panes a theme may leave out: the line between two panes, and the selected
//  row of a sidebar list with its text.
//
//  Created by David Sherlock on 12/11/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension ThemePalette {
    /// The system's separator as a colour with an alpha: white at 12 % on a dark window, black at 10 % on a
    /// light one. It is what a split view draws its divider in when nothing says otherwise.
    static let systemSeparatorDark = "#FFFFFF1F"
    static let systemSeparatorLight = "#0000001A"

    /// The line between two panes: the palette's ``paneDivider``, else the system's separator for its
    /// appearance, so a theme that names none looks as a split view does by itself. It may carry an alpha.
    public var resolvedPaneDivider: String { paneDivider ?? (isDark ? Self.systemSeparatorDark : Self.systemSeparatorLight) }

    /// The fill behind the selected row of a sidebar list: the palette's ``sidebarSelection``, else its
    /// ``selection``.
    public var resolvedSidebarSelection: String { sidebarSelection ?? selection }

    /// The colour to show for a selected sidebar row's text: the palette's ``sidebarSelectionText``, else its
    /// ``sidebarText``, which a plain row's name wears. Painting reads ``sidebarSelectionText`` itself: left
    /// out, a selected row keeps every colour it had, and no one colour stands for those.
    public var resolvedSidebarSelectionText: String { sidebarSelectionText ?? sidebarText }

    /// What is drawn ON the accent (a switch's knob, a selected segment's title): a soft black over a light
    /// accent, white over any other. The app's controls decide the same way, by the accent's luma.
    public var onAccent: (hex: String, opacity: Double) {
        guard let luma = Self.luma(accent), luma > Self.lightAccentLuma else { return ("#FFFFFF", 1) }
        return ("#000000", 0.85)
    }

    /// The luma past which an accent counts as light.
    static let lightAccentLuma = 0.6

    /// The luma of a `#RRGGBB` colour, on its channels as written; nil for anything else.
    static func luma(_ hex: String) -> Double? {
        guard let rgb = channels(hex) else { return nil }
        return (0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2]) / 255
    }
}
