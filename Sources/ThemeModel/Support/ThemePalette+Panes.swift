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

    /// A switch's knob over the accent: white, as a switch's knob is, unless white reads under
    /// ``knobContrastFloor`` there (a lime, a mint, a pale pink), where it is a soft black. A knob is a shape
    /// and reads at far less contrast than text, so a mid blue keeps a white one. The app's switch decides
    /// the same way.
    public var switchKnob: (hex: String, opacity: Double) {
        guard let ratio = ContrastRatio.between("#FFFFFF", accent), ratio < Self.knobContrastFloor else { return ("#FFFFFF", 1) }
        return ("#000000", 0.85)
    }

    /// The least a white knob may read against the accent, as a WCAG contrast ratio.
    static let knobContrastFloor = 2.0
}
