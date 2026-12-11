//
//  ThemeMockupCanvas+Sidebar.swift
//  ThemeModel
//
//  ThemeMockupCanvas: the sidebar: a file tree with git's colours, and the Changes section with both buttons.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

extension ThemeMockupCanvas {
    private typealias Layout = ThemeMockupLayout

    mutating func drawSidebar() {
        let side = Layout.sidebar
        let rows = TreeRow.rows(selected: sample.fileName)
        fill(.sidebarBackground, "sidebar", side)
        fill(.paneDivider, "pane divider", CGRect(x: side.maxX - 1, y: side.minY, width: 1, height: side.height))
        label(.comment, "sidebar heading", "FILTER-BANK", x: side.minX + 12, baseline: side.minY + 19, size: 9.5, weight: .semibold)
        for (index, row) in rows.enumerated() { drawTreeRow(row, top: side.minY + 28 + Double(index) * 20) }
        drawChanges(top: side.minY + 38 + Double(rows.count) * 20)
    }

    private mutating func drawTreeRow(_ row: TreeRow, top: Double) {
        let side = Layout.sidebar
        let x = side.minX + 12 + Double(row.level) * 12
        if row.selected {
            fill(.sidebarSelection, "selected row", CGRect(x: side.minX, y: top, width: side.width - 1, height: 20))
            fill(.accent, "selected row bar", CGRect(x: side.minX, y: top, width: 3, height: 20), opacity: 0.8)
        }
        switch row.folder {
        case true?:
            polygon(
                .sidebarText, "disclosure", [CGPoint(x: x, y: top + 8), CGPoint(x: x + 8, y: top + 8), CGPoint(x: x + 4, y: top + 13)],
                opacity: 0.7)
        case false?:
            polygon(
                .sidebarText, "disclosure",
                [CGPoint(x: x + 2, y: top + 6), CGPoint(x: x + 7, y: top + 10), CGPoint(x: x + 2, y: top + 14)], opacity: 0.7)
        case nil:
            fill(
                row.selected ? .sidebarSelectionText : .sidebarText, row.selected ? "selected file icon" : "file icon",
                CGRect(x: x, y: top + 5, width: 8, height: 10), radius: 1.5, opacity: 0.45)
        }
        // A selected row's text is the theme's selected-row text; where it names none the row keeps its own.
        if row.selected {
            label(.sidebarSelectionText, "selected file name", row.name, x: x + 14, baseline: top + 14, size: 11.5)
        } else {
            label(
                row.git ?? .sidebarText, row.git == nil ? "file name" : "changed file name", row.name, x: x + 14, baseline: top + 14,
                size: 11.5)
        }
        if let git = row.git {
            label(git, "git letter", row.letter, x: side.maxX - 12, baseline: top + 14, size: 9.5, weight: .semibold, anchor: .end)
        }
    }

    /// The Changes section: its switch, the message field (the page colour inside a border), the main and a secondary
    /// button, and the changed files with the lines between rows.
    private mutating func drawChanges(top: Double) {
        let side = Layout.sidebar
        let left = side.minX + 12
        let right = side.maxX - 12
        fill(.border, "section divider", CGRect(x: side.minX, y: top, width: side.width - 1, height: 1))
        label(.comment, "sidebar heading", "CHANGES", x: left, baseline: top + 19, size: 9.5, weight: .semibold)
        fill(.accent, "switch", CGRect(x: right - 22, y: top + 9, width: 22, height: 12), radius: 6)
        // The knob is white unless white is lost on the accent, as the app's switch decides it.
        fixed(
            "window-buttons", "switch knob", CGRect(x: right - 11, y: top + 10, width: 10, height: 10), hex: palette.switchKnob.hex,
            opacity: palette.switchKnob.opacity, key: .accent, ellipse: true)
        let field = CGRect(x: left, y: top + 30, width: right - left, height: 38)
        fill(.background, "message field", field, radius: 4)
        outline(.border, "message field edge", field, radius: 4)
        label(.comment, "placeholder", "Message", x: field.minX + 8, baseline: field.minY + 16, size: 11)
        drawButtons(top: field.maxY + 8, left: left, width: field.width)
        for (index, row) in TreeRow.rows(selected: "").filter({ $0.git != nil }).enumerated() {
            let rowTop = field.maxY + 40 + Double(index) * 20
            label(row.git ?? .sidebarText, "changed file name", row.name, x: left, baseline: rowTop + 14, size: 11.5)
            label(
                row.git ?? .sidebarText, "git letter", row.letter, x: right, baseline: rowTop + 14, size: 9.5, weight: .semibold,
                anchor: .end)
            fill(.foreground, "row line", CGRect(x: left, y: rowTop + 20, width: right - left, height: 1), opacity: hairlineOpacity)
        }
    }

    private mutating func drawButtons(top: Double, left: Double, width: Double) {
        let half = (width - 6) / 2
        let commit = CGRect(x: left, y: top, width: half, height: 22)
        let push = CGRect(x: left + half + 6, y: top, width: half, height: 22)
        fill(.buttonBackground, "main button", commit, radius: 5)
        label(
            .buttonForeground, "main button title", "Commit", x: commit.midX, baseline: commit.midY + 4, size: 11, weight: .semibold,
            anchor: .middle)
        fill(.secondaryButtonBackground, "secondary button", push, radius: 5)
        label(
            .secondaryButtonForeground, "secondary button title", "Push", x: push.midX, baseline: push.midY + 4, size: 11, weight: .medium,
            anchor: .middle)
    }
}

/// A row of the mockup's file tree: a folder (open or closed) or a file, how deep, and its git state.
private struct TreeRow {
    let name: String
    let level: Int
    /// True for an open folder, false for a closed one, nil for a file.
    var folder: Bool?
    var git: ThemeColorKey?
    var letter = ""
    var selected = false

    /// The tree, with the file the editor shows as its selected row.
    static func rows(selected: String) -> [TreeRow] {
        [
            TreeRow(name: "src", level: 0, folder: true), TreeRow(name: "dsp", level: 1, folder: true),
            TreeRow(name: "biquad.ts", level: 2, git: .gitModified, letter: "M"),
            TreeRow(name: selected, level: 2, selected: true),
            TreeRow(name: "saturator.ts", level: 2, git: .gitAdded, letter: "A"),
            TreeRow(name: "legacy-eq.ts", level: 2, git: .gitDeleted, letter: "D"),
            TreeRow(name: "test", level: 0, folder: false), TreeRow(name: "README.md", level: 0), TreeRow(name: "package.json", level: 0),
        ]
    }
}
