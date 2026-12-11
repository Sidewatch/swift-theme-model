//
//  VSCodePaneImportTests.swift
//  ThemeModelTests
//
//  What a VS Code theme gives the pane divider and the sidebar's selected row.
//
//  Created by David Sherlock on 12/11/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest
@testable import ThemeModel

final class VSCodePaneImportTests: XCTestCase {
    /// A dark theme with a near-black page, a darker sidebar and whatever `extra` sets.
    private func palette(_ extra: [String: String]) throws -> ThemePalette {
        var colors = ["editor.background": "#101010", "editor.foreground": "#F0F0F0", "sideBar.background": "#000000"]
        colors.merge(extra) { _, new in new }
        let data = try JSONSerialization.data(withJSONObject: ["name": "P", "type": "dark", "colors": colors])
        return try XCTUnwrap(VSCodeThemeImporter.palette(from: data, fallbackName: "x"))
    }

    /// A published theme's own file, as its extension ships it.
    private func published(_ name: String) throws -> ThemePalette {
        let url = try XCTUnwrap(Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "Fixtures"))
        return try XCTUnwrap(VSCodeThemeImporter.palette(from: Data(contentsOf: url), fallbackName: name))
    }

    /// The sidebar's selected row is the theme's selected item in a list that has the keyboard, its text the
    /// colour the theme puts on that item.
    func testTheSidebarSelectionIsTheActiveListSelectionAndItsText() throws {
        let both = try palette(["list.activeSelectionBackground": "#804020", "list.activeSelectionForeground": "#F8F8F2"])
        XCTAssertEqual(both.sidebarSelection, "#804020")
        XCTAssertEqual(both.sidebarSelectionText, "#F8F8F2")
        XCTAssertEqual(both.resolvedSidebarSelection, "#804020")
        XCTAssertNotEqual(both.sidebarSelection, both.selection, "not the editor's selection")
    }

    /// An alpha is laid over what the colour is drawn on: the row over the sidebar, its text over the row.
    func testAnAlphaIsLaidOverTheSidebarAndTheTextOverTheRow() throws {
        let row = try palette(["list.activeSelectionBackground": "#FFFFFF80"])
        XCTAssertEqual(row.sidebarSelection, "#808080", "half-white over the black sidebar, not over the #101010 page")
        let text = try palette(["list.activeSelectionBackground": "#404040", "list.activeSelectionForeground": "#FFFFFF80"])
        XCTAssertEqual(
            text.sidebarSelectionText, ThemePalette.blendHex("#404040", toward: "#FFFFFF", fraction: Double(0x80) / 255),
            "half-white over the row")
        XCTAssertNotEqual(text.sidebarSelectionText, "#808080", "not over the black sidebar")
    }

    /// VS Code draws white on a selected item whose theme names no colour for it, in dark and light themes alike.
    func testARowWithNoTextNamedTakesVSCodesWhite() throws {
        XCTAssertEqual(try palette(["list.activeSelectionBackground": "#804020"]).sidebarSelectionText, "#FFFFFF")
        XCTAssertEqual(VSCodeThemeImporter.listSelectionTextDefault, "#FFFFFF")
    }

    /// The two travel together: with no row named the palette's own selection stands, and a text colour chosen
    /// for another row is not put on it.
    func testAThemeThatNamesNoRowGivesNeither() throws {
        let none = try palette([:])
        XCTAssertNil(none.sidebarSelection)
        XCTAssertNil(none.sidebarSelectionText)
        XCTAssertEqual(none.resolvedSidebarSelection, none.selection)
        let textOnly = try palette(["list.activeSelectionForeground": "#FF0000"])
        XCTAssertNil(textOnly.sidebarSelection)
        XCTAssertNil(textOnly.sidebarSelectionText)
        let inactiveOnly = try palette(["list.inactiveSelectionBackground": "#333333", "list.inactiveSelectionForeground": "#EEEEEE"])
        XCTAssertNil(inactiveOnly.sidebarSelection, "the unfocused list's row is another look")
        XCTAssertNil(inactiveOnly.sidebarSelectionText)
        XCTAssertNil(try palette(["list.activeSelectionBackground": "navy"]).sidebarSelection, "not a hex colour")
    }

    /// The pane divider is the first line VS Code draws between panes that the theme names: the sidebar's edge
    /// toward the editor, the line between editor groups, the panel's edge.
    func testThePaneDividerIsTheFirstBorderBetweenPanesTheThemeNames() throws {
        let all = ["sideBar.border": "#111111", "editorGroup.border": "#222222", "panel.border": "#333333"]
        XCTAssertEqual(try palette(all).paneDivider, "#111111")
        XCTAssertEqual(try palette(all.filter { $0.key != "sideBar.border" }).paneDivider, "#222222")
        XCTAssertEqual(try palette(["panel.border": "#333333"]).paneDivider, "#333333")
        let none = try palette([:])
        XCTAssertNil(none.paneDivider)
        XCTAssertEqual(none.resolvedPaneDivider, ThemePalette.systemSeparatorDark, "left to the palette: the system's separator")
        XCTAssertEqual(try palette(["sideBar.border": "#FFFFFF80"]).paneDivider, "#888888", "half-white over the #101010 page")
        XCTAssertEqual(try palette(["sideBar.border": "#00000000"]).paneDivider, "#101010", "a clear border is the page: no line")
    }

    /// The border keeps its own sources; the divider does not replace it.
    func testTheBorderIsReadAsBefore() throws {
        let p = try palette(["sideBar.border": "#111111", "editorGroup.border": "#222222"])
        XCTAssertEqual(p.border, "#222222")
    }

    /// Published themes' own files: the names are VS Code's, so a key renamed there fails here.
    func testPublishedThemesGiveTheirOwnListAndBorderColours() throws {
        let expected: [(file: String, row: String?, text: String?, divider: String?)] = [
            ("abyss", "#08286B", "#FFFFFF", "#2B2B4A"),
            ("kimbie-dark", "#7C5021", "#FFFFFF", nil),
            ("monokai", "#75715E", "#FFFFFF", "#34352F"),
            ("onedark", "#2C313A", "#D7DAE0", "#181A1F"),
            ("quietlight", "#C4D9B1", "#6C6C6C", nil),
            ("solarized-light", "#DFCA88", "#6C6C6C", "#DDD6C1"),
            // Winter is Coming names the sidebar's own edge, apart from the line between its editor groups.
            ("winterlight", "#219FD5", "#FFFFFF", "#E3E3E3"),
        ]
        for theme in expected {
            let p = try published(theme.file)
            XCTAssertEqual(p.sidebarSelection?.uppercased(), theme.row, theme.file)
            XCTAssertEqual(p.sidebarSelectionText?.uppercased(), theme.text, theme.file)
            XCTAssertEqual(p.paneDivider?.uppercased(), theme.divider, theme.file)
        }
        // Night Owl writes its row with an alpha and hides the sidebar's edge by naming it the page colour.
        let nightOwl = try published("nightowl")
        XCTAssertEqual(
            nightOwl.sidebarSelection?.uppercased(),
            ThemePalette.blendHex("#011627", toward: "#234D70", fraction: Double(0x8C) / 255)?.uppercased())
        XCTAssertEqual(nightOwl.sidebarSelectionText?.uppercased(), "#FFFFFF")
        XCTAssertEqual(nightOwl.paneDivider?.uppercased(), "#011627")
        XCTAssertEqual(nightOwl.paneDivider?.uppercased(), nightOwl.background.uppercased(), "as Night Owl draws it: no line")
    }

    /// What the importer gives is written to a theme file and read back, the opt-in text included.
    func testAnImportedRowAndDividerRoundTripThroughAThemeFile() throws {
        let p = try published("onedark")
        let back = try JSONDecoder().decode(ThemePalette.self, from: JSONEncoder().encode(p))
        XCTAssertEqual(back.sidebarSelection, p.sidebarSelection)
        XCTAssertEqual(back.sidebarSelectionText, p.sidebarSelectionText)
        XCTAssertEqual(back.paneDivider, p.paneDivider)
    }
}
