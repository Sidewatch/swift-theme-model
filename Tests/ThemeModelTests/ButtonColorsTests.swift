//
//  ButtonColorsTests.swift
//  ThemeModelTests
//
//  The main button's colours: optional, derived to read, imported from a VS Code theme, set by every built-in.
//
//  Created by David Sherlock on 12/1/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class ButtonColorsTests: XCTestCase {
    /// WCAG contrast: black on white is 21, a colour on itself 1, and a mid grey on white just under 4.5.
    func testContrastRatio() throws {
        XCTAssertEqual(try XCTUnwrap(ContrastRatio.between("#000000", "#FFFFFF")), 21, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(ContrastRatio.between("#3DB554", "#3DB554")), 1, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(ContrastRatio.between("#777777", "#FFFFFF")), 4.48, accuracy: 0.01)
        XCTAssertNil(ContrastRatio.between("#000000", "white"))
    }

    /// The colours are optional: a palette written before them decodes, takes its accent for the button and
    /// whichever of white and near-black reads better on it; one that sets them keeps them through the encoder.
    func testButtonColoursAreOptionalAndDerived() throws {
        var p = BuiltInThemes.githubLight
        p.buttonBackground = nil; p.buttonForeground = nil
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(p)) as? [String: Any])
        json["buttonBackground"] = nil; json["buttonForeground"] = nil
        let old = try JSONDecoder().decode(ThemePalette.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(old.resolvedButtonBackground, old.accent)
        json["buttonBackground"] = "#123456"; json["buttonForeground"] = "#ABCDEF"
        let set = try JSONDecoder().decode(ThemePalette.self, from: JSONSerialization.data(withJSONObject: json))
        let again = try JSONDecoder().decode(ThemePalette.self, from: JSONEncoder().encode(set))
        XCTAssertEqual([again.resolvedButtonBackground, again.resolvedButtonForeground], ["#123456", "#ABCDEF"])
    }

    /// The derived text: white on a dark fill, black at 85% over a light one, whichever reads better.
    func testDerivedTextIsWhicheverReadsBetter() {
        XCTAssertEqual(ThemePalette.readableText(on: "#1F883D"), "#FFFFFF", "GitHub's green")
        XCTAssertEqual(ThemePalette.readableText(on: "#61AFEF"), "#0F1A24", "One Dark's light blue: black at 85% over it")
        XCTAssertEqual(ThemePalette.readableText(on: "#FFFFFF"), "#262626")
        XCTAssertEqual(ThemePalette.readableText(on: "nonsense"), "#FFFFFF")
    }

    /// The importer reads the button and its text; text with an alpha is laid over the button, not the page.
    func testTheImporterReadsTheButton() throws {
        func palette(_ extra: [String: String]) throws -> ThemePalette {
            var colors = ["editor.background": "#101010", "editor.foreground": "#F0F0F0"]
            colors.merge(extra) { _, new in new }
            let data = try JSONSerialization.data(withJSONObject: ["name": "B", "type": "dark", "colors": colors])
            return try XCTUnwrap(VSCodeThemeImporter.palette(from: data, fallbackName: "x"))
        }
        let both = try palette(["button.background": "#0E639C", "button.foreground": "#FFFFFF"])
        XCTAssertEqual([both.buttonBackground, both.buttonForeground], ["#0E639C", "#FFFFFF"])
        XCTAssertEqual(
            try palette(["button.background": "#000000", "button.foreground": "#ffffff80"]).buttonForeground, "#808080",
            "half-white over the black button, not over the page")
        XCTAssertEqual(try palette(["button.background": "#ffffff80"]).buttonBackground, "#888888", "half-white over #101010")
        let none = try palette([:])
        XCTAssertNil(none.buttonBackground); XCTAssertNil(none.buttonForeground)
    }

    /// Each published theme's own button colours, as written in its file (nil: the file sets no text colour).
    /// One Dark's is a grey and it keeps its blue; VS Code Dark+ and Light+ set none.
    private var authorsButtons: [(ThemePalette, String, String?)] {
        [
            (BuiltInThemes.aura, "#61ffca", "#15141b"),
            (BuiltInThemes.ayu, "#e6b450", "#0b0e14"),
            (BuiltInThemes.catppuccin, "#cba6f7", "#11111b"),
            (BuiltInThemes.catppuccinLatte, "#8839ef", "#dce0e8"),
            (BuiltInThemes.dracula, "#44475A", "#F8F8F2"),
            (BuiltInThemes.everforestDark, "#a7c080", "#2d353b"),
            (BuiltInThemes.everforestLight, "#93b259", "#fdf6e3"),
            (BuiltInThemes.flexokiDark, "#3AA99F", "#100F0F"),
            (BuiltInThemes.flexokiLight, "#24837B", "#FFFCF0"),
            (BuiltInThemes.githubDark, "#238636", "#ffffff"),
            (BuiltInThemes.githubLight, "#1f883d", "#ffffff"),
            (BuiltInThemes.houston, "#4bf3c8", "#17191e"),
            (BuiltInThemes.monokai, "#75715E", nil),
            (BuiltInThemes.nightOwl, "#7e57c2cc", "#ffffffcc"),
            (BuiltInThemes.nord, "#88c0d0ee", "#2e3440"),
            (BuiltInThemes.poimandres, "#303340", "#ffffff"),
            (BuiltInThemes.rosePine, "#ebbcba", "#191724"),
            (BuiltInThemes.rosePineDawn, "#d7827e", "#faf4ed"),
            (BuiltInThemes.solarizedDark, "#2AA19899", nil),
            (BuiltInThemes.solarizedLight, "#AC9D57", nil),
            (BuiltInThemes.tokyoNight, "#3d59a1dd", "#ffffff"),
            (BuiltInThemes.tokyoNightLight, "#2959aadd", "#ffffff"),
            (BuiltInThemes.vesper, "#FFC799", "#000"),
            (BuiltInThemes.vitesseDark, "#4d9375", "#121212"),
            (BuiltInThemes.vitesseLight, "#1c6b48", "#ffffff"),
        ]
    }

    /// A published theme's button is its authors', laid over its page; its text is theirs, laid over the
    /// button, unless they set none or one that reads under 3:1 there, when it is derived.
    func testPublishedBuiltInsWearTheirAuthorsButton() throws {
        XCTAssertEqual(authorsButtons.count, 25)
        for (theme, background, foreground) in authorsButtons {
            let fill = try XCTUnwrap(VSCodeThemeImporter.hex6(background, over: theme.background)?.uppercased())
            XCTAssertEqual(theme.buttonBackground, fill, theme.name)
            let theirs = foreground.flatMap { VSCodeThemeImporter.hex6($0, over: fill)?.uppercased() }
            if let theirs, (ContrastRatio.between(theirs, fill) ?? 0) >= 3 {
                XCTAssertEqual(theme.buttonForeground, theirs, theme.name)
            } else {
                XCTAssertEqual(theme.buttonForeground, ThemePalette.readableText(on: fill), theme.name)
            }
        }
    }

    /// Every other built-in writes out the accent with the derived text, but Redline, whose red accent would
    /// read as delete, and One Dark keeps its blue.
    func testTheOtherBuiltInsWriteOutTheDerivedButton() {
        let published = Set(authorsButtons.map(\.0.name))
        for theme in BuiltInThemes.all where !published.contains(theme.name) {
            if theme.name == "Redline" {
                XCTAssertEqual(theme.buttonBackground, "#F2E9EA")
                XCTAssertNotEqual(theme.buttonBackground, theme.accent, "not its red")
            } else {
                XCTAssertEqual(theme.buttonBackground, theme.accent, theme.name)
            }
            XCTAssertEqual(theme.buttonForeground, ThemePalette.readableText(on: theme.resolvedButtonBackground), theme.name)
        }
        XCTAssertEqual(BuiltInThemes.oneDark.buttonBackground, "#61AFEF", "One Dark keeps its blue")
    }

    /// On every built-in the button's label reads: 3:1 or better (most well above 4.5).
    func testEveryBuiltInButtonLabelReads() {
        for theme in BuiltInThemes.all {
            let ratio = ContrastRatio.between(theme.resolvedButtonForeground, theme.resolvedButtonBackground) ?? 0
            XCTAssertGreaterThanOrEqual(ratio, 3, "\(theme.name): \(theme.resolvedButtonForeground) on \(theme.resolvedButtonBackground)")
        }
    }
}
