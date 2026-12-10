//
//  ThemeMockup.swift
//  ThemeModel
//
//  A theme drawn as the window it paints, every colour key in the place it shows.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

/// A theme drawn as the window it paints: title bar, file tree, tabs, an editor of real code, a minimap, a
/// terminal, the status bar and both kinds of button, with the list of every key beneath. Each element is in
/// the group of the key that paints it, so a viewer can say what is under the pointer and a design tool can
/// recolour one key in one move (``ThemeMockupSVG``).
public enum ThemeMockup {
    /// The groups from the bottom up: fills first, then the faint surfaces laid over them, then text, then
    /// the page furniture that sits on top. A group's elements keep the order they were drawn in.
    public static let groupOrder: [String] =
        ["page"]
        + [
            ThemeColorKey.tabBarBackground, .sidebarBackground, .statusBackground, .background, .gutterBackground, .border, .paneDivider,
            .selection, .sidebarSelection,
            .accent, .indentGuide, .activeIndentGuide, .buttonBackground, .secondaryButtonBackground, .foreground, .comment, .string,
            .keyword, .type, .number, .function, .variable, .property, .identifier, .selectionText, .gutterText, .gutterActiveText,
            .gitAdded, .gitModified, .gitDeleted, .tabText, .tabActiveText, .sidebarText, .sidebarSelectionText, .statusText,
            .buttonForeground,
            .secondaryButtonForeground,
        ].map(\.rawValue) + ThemeColorKey.ansi.dropFirst().map(\.rawValue)
        + [ThemeColorKey.ansiBlack.rawValue, ThemeColorKey.cursor.rawValue, "window-buttons", "key-names"]

    /// `palette` as a scene, its editor showing `sample`.
    public static func scene(for palette: ThemePalette, sample: ThemeMockupSample = ThemeMockupSamples.all[0]) -> ThemeMockupScene {
        var canvas = ThemeMockupCanvas(palette: palette, sample: sample)
        canvas.drawPage()
        canvas.drawTitleBar()
        canvas.drawSidebar()
        canvas.drawTabs()
        canvas.drawBreadcrumb()
        canvas.drawEditor()
        canvas.drawTerminal()
        canvas.drawStatusBar()
        canvas.drawKeyList()
        let known = Set(groupOrder)
        let ordered = groupOrder.flatMap { group in canvas.elements.filter { $0.group == group } }
        return ThemeMockupScene(
            size: ThemeMockupLayout.size, pageHex: canvas.pageHex, elements: ordered + canvas.elements.filter { !known.contains($0.group) })
    }
}
