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

    /// A published theme's button is its authors', laid over its page, unless it stands under 20 from the page
    /// (Dracula's and Poimandres' greys), when it is the accent; its text is theirs, laid over the button,
    /// unless they set none or one that reads under 3:1 there, when it is derived.
    func testPublishedBuiltInsWearTheirAuthorsButton() throws {
        XCTAssertEqual(authorsButtons.count, 25)
        for (theme, background, foreground) in authorsButtons {
            let theirs = try XCTUnwrap(VSCodeThemeImporter.hex6(background, over: theme.background)?.uppercased())
            let standsOff = (ColorDifference.ciede2000(theirs, theme.background) ?? 0) >= 20
            let fill = standsOff ? theirs : theme.accent
            XCTAssertEqual(theme.buttonBackground, fill, theme.name)
            let text = foreground.flatMap { VSCodeThemeImporter.hex6($0, over: fill)?.uppercased() }
            if let text, (ContrastRatio.between(text, fill) ?? 0) >= 3 {
                XCTAssertEqual(theme.buttonForeground, text, theme.name)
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

    /// A theme's own main button gives way to its accent when it stands too close to the page to be seen, and
    /// its own label to a readable one when it reads under 3:1 on the button.
    func testAButtonThatDisappearsIntoThePageGivesWayToTheAccent() {
        var p = BuiltInThemes.dracula
        p.buttonBackground = "#44475A"; p.buttonForeground = "#F8F8F2"
        XCTAssertEqual(p.resolvedButtonBackground, p.accent, "Dracula's own grey, under 10 from its page")
        XCTAssertEqual(p.resolvedButtonForeground, ThemePalette.readableText(on: p.accent), "its white reads under 3:1 on purple")
        p.buttonBackground = "#FF79C6"
        XCTAssertEqual(p.resolvedButtonBackground, "#FF79C6", "a pink that stands off the page is kept")
    }

    /// Every other button: the palette's own, else an opaque fill a step off the page (22% toward the text on a
    /// dark theme, 16% on a light one) with the text colour where it reads at 3:1.
    func testSecondaryButtonsAreOptionalAndDerived() {
        var dark = BuiltInThemes.oneDark
        dark.secondaryButtonBackground = nil; dark.secondaryButtonForeground = nil
        XCTAssertEqual(
            dark.resolvedSecondaryButtonBackground, ThemePalette.blendHex(dark.background, toward: dark.foreground, fraction: 0.22))
        XCTAssertEqual(dark.resolvedSecondaryButtonForeground, dark.foreground)
        var light = BuiltInThemes.githubLight
        light.secondaryButtonBackground = nil; light.secondaryButtonForeground = nil
        XCTAssertEqual(
            light.resolvedSecondaryButtonBackground, ThemePalette.blendHex(light.background, toward: light.foreground, fraction: 0.16))
        var sidebarShade = dark
        sidebarShade.secondaryButtonBackground = "#30333D"
        XCTAssertEqual(
            sidebarShade.resolvedSecondaryButtonBackground, dark.resolvedSecondaryButtonBackground,
            "One Dark Pro's own, 2.8 off the page, gives way to the derived fill")
        var own = dark
        own.secondaryButtonBackground = "#A6ACCD"; own.secondaryButtonForeground = "#FFFFFF"
        XCTAssertEqual(own.resolvedSecondaryButtonBackground, "#A6ACCD")
        XCTAssertEqual(own.resolvedSecondaryButtonForeground, ThemePalette.readableText(on: "#A6ACCD"), "white on lavender reads under 3:1")
    }

    /// The importer reads the secondary button, its text laid over it.
    func testTheImporterReadsTheSecondaryButton() throws {
        let colors = [
            "editor.background": "#101010", "editor.foreground": "#F0F0F0",
            "button.secondaryBackground": "#3A3D41", "button.secondaryForeground": "#ffffff80",
        ]
        let data = try JSONSerialization.data(withJSONObject: ["name": "S", "type": "dark", "colors": colors])
        let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: data, fallbackName: "x"))
        XCTAssertEqual(p.secondaryButtonBackground, "#3A3D41")
        XCTAssertEqual(p.secondaryButtonForeground, "#9D9EA0", "half-white over the button")
    }

    /// The published themes whose own secondary button stands 15 or more off the page, as written in their files
    /// (nil: no text colour set). The others' shade a hair off the page and are derived.
    private var authorsSecondaryButtons: [(ThemePalette, String, String?)] {
        [
            (BuiltInThemes.catppuccin, "#585b70", "#cdd6f4"),
            (BuiltInThemes.catppuccinLatte, "#acb0be", "#4c4f69"),
            (BuiltInThemes.houston, "#545864", "#eef0f9"),
            (BuiltInThemes.poimandres, "#a6accd", "#ffffff"),
            (BuiltInThemes.tokyoNightLight, "#707280", nil),
        ]
    }

    /// A published theme's secondary button is its authors'; every other built-in writes out the derived one.
    func testBuiltInsWearTheirSecondaryButtons() throws {
        XCTAssertEqual(authorsSecondaryButtons.count, 5)
        let published = Set(authorsSecondaryButtons.map(\.0.name))
        for (theme, background, _) in authorsSecondaryButtons {
            XCTAssertEqual(
                theme.secondaryButtonBackground, try XCTUnwrap(VSCodeThemeImporter.hex6(background, over: theme.background)?.uppercased()),
                theme.name)
        }
        for theme in BuiltInThemes.all where !published.contains(theme.name) {
            var bare = theme
            bare.secondaryButtonBackground = nil; bare.secondaryButtonForeground = nil
            XCTAssertEqual(theme.secondaryButtonBackground, bare.resolvedSecondaryButtonBackground, theme.name)
        }
    }

    /// Every built-in writes out exactly what its palette resolves, so what is written is what is drawn, and
    /// every label reads: 3:1 or better on its button.
    func testEveryBuiltInWritesOutWhatItResolves() {
        for t in BuiltInThemes.all {
            XCTAssertEqual(
                [t.buttonBackground, t.buttonForeground, t.secondaryButtonBackground, t.secondaryButtonForeground],
                [
                    t.resolvedButtonBackground, t.resolvedButtonForeground, t.resolvedSecondaryButtonBackground,
                    t.resolvedSecondaryButtonForeground,
                ],
                t.name)
            XCTAssertGreaterThanOrEqual(
                ContrastRatio.between(t.resolvedSecondaryButtonForeground, t.resolvedSecondaryButtonBackground) ?? 0, 3, t.name)
        }
    }
}
