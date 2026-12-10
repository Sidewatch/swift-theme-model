//
//  PaneColoursTests.swift
//  ThemeModelTests
//
//  The line between panes, the sidebar's selected row and its text, and what reads on the accent.
//
//  Created by David Sherlock on 12/11/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class PaneColoursTests: XCTestCase {
    private func bare(_ palette: ThemePalette = BuiltInThemes.oneDark) -> ThemePalette {
        var copy = palette
        copy.paneDivider = nil
        copy.sidebarSelection = nil
        copy.sidebarSelectionText = nil
        return copy
    }

    /// Left out, the divider is the system's separator for the appearance; a theme's own wins, alpha and all.
    func testThePaneDividerIsTheSystemSeparatorUnlessTheThemeNamesOne() {
        var palette = bare()
        XCTAssertEqual(palette.resolvedPaneDivider, "#FFFFFF1F")
        XCTAssertEqual(palette.resolvedHex(for: .paneDivider), "#FFFFFF1F")
        palette.appearance = "light"
        XCTAssertEqual(palette.resolvedPaneDivider, "#0000001A")
        palette.paneDivider = "#FF00FF80"
        XCTAssertEqual(palette.resolvedPaneDivider, "#FF00FF80")
        XCTAssertEqual(palette.hex(for: .paneDivider), "#FF00FF80")
        XCTAssertTrue(ThemeFile.isColor("#FF00FF80"), "a theme file may write one with an alpha")
    }

    /// Left out, the sidebar's selected row is the selection colour; its text shows as the sidebar's text.
    func testTheSidebarSelectionFollowsTheSelectionUnlessTheThemeNamesOne() {
        var palette = bare()
        XCTAssertEqual(palette.resolvedSidebarSelection, palette.selection)
        XCTAssertEqual(palette.resolvedSidebarSelectionText, palette.sidebarText)
        palette.sidebarSelection = "#112233"
        palette.sidebarSelectionText = "#445566"
        XCTAssertEqual(palette.resolvedSidebarSelection, "#112233")
        XCTAssertEqual(palette.resolvedSidebarSelectionText, "#445566")
        XCTAssertEqual(palette.resolvedHex(for: .sidebarSelection), "#112233")
        XCTAssertEqual(palette.resolvedHex(for: .sidebarSelectionText), "#445566")
        XCTAssertNotEqual(palette.selection, "#112233", "the text selection is its own colour still")
    }

    /// No built-in looks different for the new colours: each names the divider a split view draws by itself and
    /// the selection it already had, and leaves a selected row's text alone.
    func testNoBuiltInChangesForTheNewColours() {
        for theme in BuiltInThemes.all {
            XCTAssertEqual(theme.paneDivider, bare(theme).resolvedPaneDivider, theme.name)
            XCTAssertEqual(theme.sidebarSelection?.uppercased(), theme.selection.uppercased(), theme.name)
            XCTAssertNil(theme.sidebarSelectionText, theme.name)
        }
    }

    /// All three are optional: a file written before them decodes, one that sets them reads back, and a file
    /// that stops setting one goes back to deriving it.
    func testAThemeFileMayLeaveThemOutOrSetThem() throws {
        let old = String(decoding: try JSONEncoder().encode(bare()), as: UTF8.self)
        for key in ["paneDivider", "sidebarSelection", "sidebarSelectionText"] { XCTAssertFalse(old.contains(key), key) }
        let decoded = try JSONDecoder().decode(ThemePalette.self, from: Data(old.utf8))
        XCTAssertEqual(decoded, bare())
        for key in [ThemeColorKey.paneDivider, .sidebarSelection, .sidebarSelectionText] {
            XCTAssertFalse(key.isRequired, key.rawValue)
            XCTAssertFalse(ThemeColorKey.required.contains(key), key.rawValue)
        }

        var set = bare()
        set.paneDivider = "#00000000"
        set.sidebarSelection = "#CCFF00"
        set.sidebarSelectionText = "#101010"
        let file = String(decoding: try JSONEncoder().encode(set), as: UTF8.self)
        XCTAssertEqual(ThemeFile.palette(from: file, over: BuiltInThemes.carbon), set)
        // The same text read over a palette that has all three: what the text leaves out is derived, not kept.
        XCTAssertEqual(ThemeFile.palette(from: old, over: set).sidebarSelectionText, nil)
        XCTAssertEqual(ThemeFile.palette(from: old, over: set).sidebarSelection, nil)
        XCTAssertEqual(ThemeFile.palette(from: old, over: set).paneDivider, nil)
    }

    /// A selected row's text is the one colour that is not "missing" from a file: written in, the row would
    /// stop keeping its own colours.
    func testSelectedRowTextIsNeverAddedAsAMissingColour() throws {
        XCTAssertEqual(ThemeColorKey.allCases.filter(\.isOptIn), [.sidebarSelectionText])
        let file = String(decoding: try JSONEncoder().encode(bare()), as: UTF8.self)
        let missing = ThemeFile.missingKeys(in: file)
        XCTAssertTrue(missing.contains(.paneDivider))
        XCTAssertTrue(missing.contains(.sidebarSelection))
        XCTAssertFalse(missing.contains(.sidebarSelectionText))
        // Asked for by name it is still written, with the colour shown for it.
        XCTAssertNotNil(ThemeFile.adding(.sidebarSelectionText, hex: bare().resolvedSidebarSelectionText, to: file))
    }

    /// What is drawn on the accent: a soft black past a luma of 0.6, white up to it and for anything unreadable.
    func testWhatReadsOnTheAccent() {
        func onAccent(_ accent: String) -> String {
            var palette = bare()
            palette.accent = accent
            return "\(palette.onAccent.hex) \(palette.onAccent.opacity)"
        }
        XCTAssertEqual(onAccent("#CCFF00"), "#000000 0.85")
        XCTAssertEqual(onAccent("#3B9EFF"), "#FFFFFF 1.0")
        XCTAssertEqual(onAccent("#999999"), "#FFFFFF 1.0", "a luma of exactly 0.6 is not past it")
        XCTAssertEqual(onAccent("#9A9A9A"), "#000000 0.85")
        XCTAssertEqual(onAccent("#0000FF"), "#FFFFFF 1.0", "blue weighs little")
        XCTAssertEqual(onAccent("#00FF00"), "#000000 0.85", "green weighs most")
        XCTAssertEqual(onAccent("nonsense"), "#FFFFFF 1.0")
    }
}
