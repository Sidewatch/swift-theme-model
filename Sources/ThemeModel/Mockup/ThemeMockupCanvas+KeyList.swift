//
//  ThemeMockupCanvas+KeyList.swift
//  ThemeModel
//
//  ThemeMockupCanvas: the list of every key under the window, each with its swatch and its colour.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

extension ThemeMockupCanvas {
    private typealias Layout = ThemeMockupLayout

    /// The list's three columns, each a run of headed sections. Every key is in exactly one.
    static let keyColumns: [(width: Double, sections: [(title: String, keys: [ThemeColorKey])])] = [
        (
            224,
            [
                ("Editor", [.background, .foreground, .cursor, .selection, .selectionText, .indentGuide, .activeIndentGuide]),
                ("Syntax", [.comment, .string, .keyword, .type, .number, .function, .variable, .property, .identifier]),
                ("Gutter", [.gutterBackground, .gutterText, .gutterActiveText]),
            ]
        ),
        (
            248,
            [
                ("Git", [.gitAdded, .gitModified, .gitDeleted]),
                ("Chrome", [.accent, .border, .paneDivider, .tabBarBackground, .tabText, .tabActiveText]),
                ("Sidebar", [.sidebarBackground, .sidebarText, .sidebarSelection, .sidebarSelectionText]),
                ("Status bar", [.statusBackground, .statusText]),
            ]
        ),
        (
            224,
            [
                ("Terminal", ThemeColorKey.ansi),
                ("Buttons", [.buttonBackground, .buttonForeground, .secondaryButtonBackground, .secondaryButtonForeground]),
            ]
        ),
    ]

    mutating func drawKeyList() {
        let card = Layout.keyCard
        fixed("page", "key list", card, hex: cardHex, radius: 8)
        fixedLabel(
            "key-names", "key list title", "The keys", hex: inkHex, x: card.minX + 16, baseline: card.minY + 26, size: 13, weight: .semibold
        )
        fixedLabel(
            "key-names", "key list note", "A dimmed key is left out of the file and derived from the rest.", hex: quietHex,
            x: card.maxX - 16, baseline: card.minY + 26, size: 10, anchor: .end)
        var x = card.minX + 16
        for column in Self.keyColumns {
            var top = card.minY + 40
            for section in column.sections {
                fixedLabel(
                    "key-names", "key list heading", section.title.uppercased(), hex: quietHex, x: x, baseline: top + 14, size: 9,
                    weight: .semibold)
                top += 22
                for key in section.keys {
                    drawKeyRow(key, x: x, top: top, width: column.width - 14)
                    top += 16
                }
            }
            x += column.width
        }
    }

    /// One key: its swatch on a well that outlines it, its name (dimmed when the palette leaves it to be
    /// derived) and the colour it paints in.
    private mutating func drawKeyRow(_ key: ThemeColorKey, x: Double, top: Double, width: Double) {
        let derived = palette.hex(for: key) == nil
        let hex = Self.colour(palette.resolvedHex(for: key)).hex
        fixed("page", "swatch well", CGRect(x: x, y: top + 2, width: 24, height: 12), hex: inkHex, radius: 3, opacity: 0.28, key: key)
        fill(key, "swatch", CGRect(x: x + 1, y: top + 3, width: 22, height: 10), radius: 2)
        fixedLabel(
            "key-names", "key name", key.rawValue, hex: inkHex, x: x + 32, baseline: top + 12, size: 10, mono: true,
            opacity: derived ? 0.5 : 1, key: key)
        fixedLabel(
            "key-names", "key colour", hex, hex: quietHex, x: x + width, baseline: top + 12, size: 9.5, mono: true, anchor: .end,
            opacity: derived ? 0.6 : 1, key: key)
    }
}
