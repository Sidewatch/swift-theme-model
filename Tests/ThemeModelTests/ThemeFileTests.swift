//
//  ThemeFileTests.swift
//  ThemeModelTests
//
//  A theme file read as text: recognised by what it holds, read while broken, and edited in place.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class ThemeFileTests: XCTestCase {
    /// `palette` as the app writes a theme file.
    private func text(of palette: ThemePalette, compact: Bool = false) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = compact ? [.sortedKeys] : [.prettyPrinted, .sortedKeys]
        return String(decoding: try encoder.encode(palette), as: UTF8.self)
    }

    func testEveryBuiltInIsRecognisedAndReadBackWhole() throws {
        for palette in BuiltInThemes.all {
            let file = try text(of: palette)
            XCTAssertTrue(ThemeFile.recognises(file), palette.name)
            XCTAssertEqual(ThemeFile.palette(from: file, over: BuiltInThemes.carbon), palette, palette.name)
        }
    }

    func testOtherJSONIsNotAThemeFile() throws {
        XCTAssertFalse(ThemeFile.recognises(#"{"name": "filter-bank", "version": "1.0.0", "scripts": {"test": "vitest"}}"#))
        // A VS Code theme keeps its colours one level down, under other names.
        XCTAssertFalse(ThemeFile.recognises(##"{"name": "Dusk", "type": "dark", "colors": {"editor.background": "#000000"}}"##))
        // A few of the names are not a theme.
        XCTAssertFalse(
            ThemeFile.recognises(##"{"background": "#000000", "foreground": "#FFFFFF", "accent": "#FF0000", "border": "#222222"}"##))
        // The keys one level down are another object's.
        let nested = "{\"theme\": \(try text(of: BuiltInThemes.oneDark))}"
        XCTAssertFalse(ThemeFile.recognises(nested))
        let padded = try text(of: BuiltInThemes.oneDark) + String(repeating: " ", count: ThemeFile.sizeLimit)
        XCTAssertFalse(ThemeFile.recognises(padded))
    }

    func testAFileBeingTypedStillAnswersForEverythingWhole() throws {
        var file = try text(of: BuiltInThemes.oneDark)
        let keyword = BuiltInThemes.oneDark.keyword
        // Half typed, and its comma gone.
        file = file.replacingOccurrences(of: "\"keyword\" : \"\(keyword)\",", with: "\"keyword\" : \"#C6\"")
        // No closing quote.
        file = file.replacingOccurrences(of: "\"string\" : \"\(BuiltInThemes.oneDark.string)\"", with: "\"string\" : \"#00FF")
        file = file.replacingOccurrences(of: "\"accent\" : \"\(BuiltInThemes.oneDark.accent)\"", with: "\"accent\" : \"#123456\"")
        XCTAssertThrowsError(try JSONDecoder().decode(ThemePalette.self, from: Data(file.utf8)))
        XCTAssertTrue(ThemeFile.recognises(file))
        let read = ThemeFile.palette(from: file, over: BuiltInThemes.carbon)
        XCTAssertEqual(read.accent, "#123456")
        XCTAssertEqual(read.keyword, BuiltInThemes.carbon.keyword, "a colour half typed keeps the last whole one")
        XCTAssertEqual(read.string, BuiltInThemes.carbon.string, "an unclosed string ends at its line and is not a colour")
        XCTAssertEqual(read.statusText, BuiltInThemes.oneDark.statusText, "what follows the breaks is still read")
        XCTAssertEqual(read.name, "One Dark")
    }

    func testAnOptionalColourLeftOutIsDerivedAgainAndARequiredOneKeepsTheBase() throws {
        var bare = BuiltInThemes.oneDark
        bare.indentGuide = nil
        bare.ansiRed = nil
        var file = try text(of: bare)
        file = file.replacingOccurrences(of: "  \"border\" : \"\(bare.border)\",\n", with: "")
        XCTAssertFalse(file.contains("\"border\""))
        let read = ThemeFile.palette(from: file, over: BuiltInThemes.carbon)
        XCTAssertNil(read.indentGuide)
        XCTAssertNil(read.ansiRed)
        XCTAssertNotNil(BuiltInThemes.carbon.indentGuide)
        XCTAssertEqual(read.border, BuiltInThemes.carbon.border)
    }

    func testAppearanceIsOneOfTwoWordsAndAColourIsSixOrEightDigits() {
        let base = BuiltInThemes.carbon
        XCTAssertEqual(ThemeFile.palette(from: #"{"appearance": "Light"}"#, over: base).appearance, "light")
        XCTAssertEqual(ThemeFile.palette(from: #"{"appearance": "sepia"}"#, over: base).appearance, base.appearance)
        XCTAssertTrue(ThemeFile.isColor("#a1B2c3"))
        XCTAssertTrue(ThemeFile.isColor("#A1B2C380"))
        for wrong in ["#FFF", "A1B2C3", "#A1B2CG", "#A1B2C3F", ""] { XCTAssertFalse(ThemeFile.isColor(wrong), wrong) }
    }

    func testEntriesAreTheTopLevelStringPairsOnly() {
        let file = """
            {
              // the name
              "name": "A \\"quoted\\" theme", /* "cursor": "#000000" */
              "colors": { "background": "#111111", "list": ["foreground", "#222222"] },
              "background": "#333333",
              "size": 12,
              "foreground" : "#444444"
            }
            """
        let entries = ThemeFile.entries(in: file)
        XCTAssertEqual(entries.map(\.key), ["name", "background", "foreground"])
        XCTAssertEqual(entries[0].value, #"A \"quoted\" theme"#)
        XCTAssertEqual(entries[1].value, "#333333")
        for entry in entries {
            XCTAssertEqual((file as NSString).substring(with: entry.valueRange), entry.value)
            XCTAssertEqual((file as NSString).substring(with: entry.keyRange), entry.key)
        }
    }

    func testAKeysRangeIsItsColourAndTheLastOneWins() throws {
        let file = try text(of: BuiltInThemes.oneDark)
        let range = try XCTUnwrap(ThemeFile.valueRange(of: .keyword, in: file))
        XCTAssertEqual((file as NSString).substring(with: range), BuiltInThemes.oneDark.keyword)
        XCTAssertEqual(ThemeFile.key(at: range.location + 2, in: file), .keyword)
        XCTAssertEqual(ThemeFile.key(at: range.location - 6, in: file), .keyword, "the key's own name is part of its pair")
        XCTAssertNil(ThemeFile.key(at: 0, in: file))
        XCTAssertNil(ThemeFile.valueRange(of: .keyword, in: #"{"name": "x"}"#))
        let twice = ##"{"keyword": "#111111", "keyword": "#222222"}"##
        XCTAssertEqual((twice as NSString).substring(with: try XCTUnwrap(ThemeFile.valueRange(of: .keyword, in: twice))), "#222222")
    }

    func testAddingAKeyFollowsTheFilesOwnStyle() throws {
        var bare = BuiltInThemes.oneDark
        bare.indentGuide = nil
        for compact in [false, true] {
            let file = try text(of: bare, compact: compact)
            let edit = try XCTUnwrap(ThemeFile.adding(.indentGuide, hex: "#ABCDEF", to: file))
            let edited = (file as NSString).replacingCharacters(in: edit.range, with: edit.replacement)
            XCTAssertEqual(try JSONDecoder().decode(ThemePalette.self, from: Data(edited.utf8)).indentGuide, "#ABCDEF")
            XCTAssertEqual((edited as NSString).substring(with: edit.selection), "#ABCDEF")
            XCTAssertTrue(
                edited.contains(compact ? ",\n\"indentGuide\":\"#ABCDEF\"" : ",\n  \"indentGuide\" : \"#ABCDEF\""),
                edited.suffix(80).description)
        }
        XCTAssertNil(ThemeFile.adding(.indentGuide, hex: "#ABCDEF", to: "{}"))
    }

    func testAddingTheMissingColoursCompletesTheFileAndChangesNoColour() throws {
        // A theme with only what a theme must set: every other colour is derived.
        var bare = BuiltInThemes.oneDark
        let optional = ThemeColorKey.allCases.filter { !$0.isRequired }
        for key in optional { bare.setHex(nil, for: key) }
        for compact in [false, true] {
            let file = try text(of: bare, compact: compact)
            // Every one of them is missing but the one that says something by being left out.
            let missing = optional.filter { !$0.isOptIn }
            XCTAssertEqual(optional.filter(\.isOptIn), [.sidebarSelectionText])
            XCTAssertEqual(ThemeFile.missingKeys(in: file), missing)
            let before = ThemeFile.palette(from: file, over: BuiltInThemes.carbon)
            let edit = try XCTUnwrap(ThemeFile.addingMissing(from: before, to: file))
            let edited = (file as NSString).replacingCharacters(in: edit.range, with: edit.replacement)
            XCTAssertEqual(ThemeFile.missingKeys(in: edited), [], "every colour is in the file now")
            // Still a theme file a decoder reads, each colour written as it was derived: nothing changes on screen.
            let after = try JSONDecoder().decode(ThemePalette.self, from: Data(edited.utf8))
            for key in ThemeColorKey.allCases where !key.isOptIn {
                XCTAssertEqual(after.hex(for: key), before.resolvedHex(for: key), key.rawValue)
            }
            XCTAssertNil(after.sidebarSelectionText, "a selected row goes on keeping its own colours")
            // Once each, in the order of the keys, in the file's own style, and selected.
            let written = ThemeFile.entries(in: edited).map(\.key)
            XCTAssertEqual(Array(written.suffix(missing.count)), missing.map(\.rawValue))
            XCTAssertEqual(written.count, Set(written).count)
            XCTAssertTrue(
                edited.contains(compact ? ",\n\"selectionText\":\"" : ",\n  \"selectionText\" : \""), edited.suffix(120).description)
            let selected = (edited as NSString).substring(with: edit.selection)
            XCTAssertTrue(selected.hasPrefix(compact ? "\"selectionText\"" : "  \"selectionText\""), selected.prefix(40).description)
            XCTAssertTrue(selected.hasSuffix("\""))
            XCTAssertNil(ThemeFile.addingMissing(from: after, to: edited), "nothing left to add")
        }
        // A colour every theme must set, left out: written with the colour the palette on show has for it.
        let whole = try text(of: BuiltInThemes.oneDark)
        let cut = whole.split(separator: "\n").filter { !$0.contains("\"string\"") }.joined(separator: "\n")
        XCTAssertEqual(ThemeFile.missingKeys(in: cut), [.string])
        let shown = ThemeFile.palette(from: cut, over: BuiltInThemes.carbon)
        let edit = try XCTUnwrap(ThemeFile.addingMissing(from: shown, to: cut))
        let edited = (cut as NSString).replacingCharacters(in: edit.range, with: edit.replacement)
        XCTAssertEqual(try JSONDecoder().decode(ThemePalette.self, from: Data(edited.utf8)).string, BuiltInThemes.carbon.string)
        XCTAssertNil(ThemeFile.addingMissing(from: BuiltInThemes.oneDark, to: "{}"), "no pair to follow")
    }
}
