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
            // Gelato's selection is its lime, under black text; a sidebar's grey names need a dark row of that lime.
            if theme.name == "Gelato" {
                XCTAssertEqual(theme.sidebarSelection, "#2E3A00")
            } else if FriendDesignedThemes.names.contains(theme.name) {
                XCTAssertNotNil(theme.sidebarSelection, "\(theme.name): a row its names read on, chosen for it")
            } else {
                XCTAssertEqual(theme.sidebarSelection?.uppercased(), theme.selection.uppercased(), theme.name)
            }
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

    /// A switch's knob over the accent: white down to 2 to 1 against it, a soft black under that, and white for
    /// anything unreadable.
    func testTheSwitchKnobIsWhiteUnlessWhiteIsLostOnTheAccent() {
        func knob(_ accent: String) -> String {
            var palette = bare()
            palette.accent = accent
            return "\(palette.switchKnob.hex) \(palette.switchKnob.opacity)"
        }
        XCTAssertEqual(knob("#CCFF00"), "#000000 0.85", "a lime: white reads at 1.2 to 1")
        XCTAssertEqual(knob("#FFAFC5"), "#000000 0.85", "a pale pink: 1.7 to 1")
        XCTAssertEqual(knob("#3B9EFF"), "#FFFFFF 1.0")
        XCTAssertEqual(knob("#61AFEF"), "#FFFFFF 1.0", "a mid blue keeps the white knob a switch has: 2.4 to 1")
        XCTAssertEqual(knob("#B7B7B7"), "#FFFFFF 1.0", "2.01 to 1 is not under the floor")
        XCTAssertEqual(knob("#B8B8B8"), "#000000 0.85", "1.98 to 1 is")
        XCTAssertEqual(knob("#0000FF"), "#FFFFFF 1.0")
        XCTAssertEqual(knob("#FFFFFF"), "#000000 0.85")
        XCTAssertEqual(knob("nonsense"), "#FFFFFF 1.0")
    }

    /// Over the built-ins: a white knob reads at 2 to 1 or better on its accent, and the dark ones are the
    /// themes whose accent is a lime, a mint, a gold or a pale pink. A new accent that moves a theme across
    /// the floor shows here.
    func testEveryBuiltInsKnobReadsOnItsAccent() throws {
        var dark: [String] = []
        for palette in BuiltInThemes.all {
            let white = try XCTUnwrap(ContrastRatio.between("#FFFFFF", palette.accent), palette.name)
            if palette.switchKnob.hex == "#000000" {
                dark.append(palette.name)
                XCTAssertLessThan(white, 2, palette.name)
            } else {
                XCTAssertGreaterThanOrEqual(white, 2, palette.name)
            }
        }
        XCTAssertEqual(
            dark.sorted(),
            ["Beacon", "Blackout", "Gelato", "Houston", "Meridian", "Neon", "Orchid", "Poimandres", "Sakura"])
        XCTAssertEqual(BuiltInThemes.all.first { $0.name == "One Dark" }?.switchKnob.hex, "#FFFFFF")
    }
}
