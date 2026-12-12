//
//  ThemeModelTests.swift
//  ThemeModelTests
//
//  Tests for SwiftThemeModel — validated against real VS Code theme files.
//
//  Tests for the bundled theme fixtures: every dark and light theme decodes, every colour is
//  six-digit hex, and `isDark` matches the fixture list.
//
//  Created by David Sherlock on 7/9/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest
@testable import ThemeModel

/// Tests for the bundled theme fixtures: every dark and light theme decodes, every colour is
/// six-digit hex, and `isDark` matches the fixture list.
final class ThemeModelTests: XCTestCase {

    // Real theme fixtures (VS Code built-ins + community themes). `monokai-jsonc`
    // is a source theme WITH `//` comments (JSONC); the rest are strict JSON.
    private let darkThemes = ["abyss", "kimbie-dark", "monokai", "monokai-jsonc", "nightowl", "onedark"]
    private let lightThemes = ["quietlight", "solarized-light", "winterlight"]
    private var allThemes: [String] { darkThemes + lightThemes }

    private let hexRe = try! NSRegularExpression(pattern: "^#[0-9A-Fa-f]{6}$")

    private func load(_ name: String) throws -> Data {
        let url = try XCTUnwrap(
            Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "Fixtures"),
            "missing fixture \(name).json")
        return try Data(contentsOf: url)
    }
    private func isHex(_ s: String) -> Bool {
        hexRe.firstMatch(in: s, range: NSRange(s.startIndex..., in: s)) != nil
    }

    // MARK: - Every real theme imports

    /// `selectionText` is optional: a palette without it decodes (nil → the app uses the
    /// foreground), one with it keeps the value, and it round-trips through the encoder.
    func testSelectionTextIsOptionalAndRoundTrips() throws {
        let base: [String: Any] = [
            "name": "T", "appearance": "dark", "background": "#000000", "foreground": "#ffffff", "cursor": "#ffffff",
            "selection": "#333333", "comment": "#888888", "string": "#00ff00", "keyword": "#ff00ff", "type": "#00ffff",
            "number": "#ffff00", "function": "#0000ff", "variable": "#ffffff", "property": "#cccccc", "accent": "#ff8800",
            "sidebarBackground": "#111111", "sidebarText": "#eeeeee", "tabBarBackground": "#111111", "tabText": "#aaaaaa",
            "tabActiveText": "#ffffff", "border": "#222222", "gutterBackground": "#000000", "gutterText": "#666666",
            "gutterActiveText": "#ffffff", "statusBackground": "#111111", "statusText": "#aaaaaa",
        ]
        let without = try JSONDecoder().decode(ThemePalette.self, from: JSONSerialization.data(withJSONObject: base))
        XCTAssertNil(without.selectionText)
        var withKey = base; withKey["selectionText"] = "#101010"
        let decoded = try JSONDecoder().decode(ThemePalette.self, from: JSONSerialization.data(withJSONObject: withKey))
        XCTAssertEqual(decoded.selectionText, "#101010")
        let again = try JSONDecoder().decode(ThemePalette.self, from: JSONEncoder().encode(decoded))
        XCTAssertEqual(again.selectionText, "#101010")
    }

    /// `palette` as a theme written before the optional colours existed: no selection text, no
    /// identifier, no terminal colours (every built-in now sets them all).
    func withoutOptionalColours(_ palette: ThemePalette) -> ThemePalette {
        var p = palette
        p.selectionText = nil
        p.identifier = nil
        for path in [
            \ThemePalette.ansiBlack, \.ansiRed, \.ansiGreen, \.ansiYellow, \.ansiBlue, \.ansiMagenta, \.ansiCyan, \.ansiWhite,
            \.ansiBrightBlack, \.ansiBrightRed, \.ansiBrightGreen, \.ansiBrightYellow, \.ansiBrightBlue, \.ansiBrightMagenta,
            \.ansiBrightCyan, \.ansiBrightWhite,
        ] as [WritableKeyPath<ThemePalette, String?>] {
            p[keyPath: path] = nil
        }
        return p
    }

    /// `identifier` is optional and decodes without the key; ``resolvedIdentifier`` takes an explicit one
    /// first, then a `variable` that differs from the foreground, then the foreground tinted toward
    /// `property`.
    func testIdentifierResolvesExplicitThenVariableThenTint() throws {
        var p = withoutOptionalColours(BuiltInThemes.all.first { $0.name == "Sidewatch" }!)
        XCTAssertNil(p.identifier)
        p.foreground = "#D4D4D4"; p.variable = "#D4D4D4"; p.property = "#529CCA"
        XCTAssertEqual(p.resolvedIdentifier, "#A9C1D1")  // a third of the way to the property colour
        p.variable = "#9CDCFE"
        XCTAssertEqual(p.resolvedIdentifier, "#9CDCFE")
        p.identifier = "#123456"
        XCTAssertEqual(p.resolvedIdentifier, "#123456")
        let again = try JSONDecoder().decode(ThemePalette.self, from: JSONEncoder().encode(p))
        XCTAssertEqual(again.identifier, "#123456")
    }

    /// Every built-in paints plain names in something other than its plain text, so turning name colour on
    /// changes every theme, and none paints names in a role colour that means something else.
    func testEveryBuiltInResolvesADistinctIdentifierColour() {
        for p in BuiltInThemes.all {
            let id = p.resolvedIdentifier.uppercased()
            XCTAssertNotEqual(id, p.foreground.uppercased(), p.name)
            for (role, hex) in [("keyword", p.keyword), ("string", p.string), ("comment", p.comment), ("function", p.function)] {
                XCTAssertNotEqual(id, hex.uppercased(), "\(p.name): names would wear the \(role) colour")
            }
        }
    }

    func testAllRealThemesImport() throws {
        for name in allThemes {
            let palette = VSCodeThemeImporter.palette(from: try load(name), fallbackName: name)
            XCTAssertNotNil(palette, "\(name).json failed to import")
        }
    }

    /// The key robustness case: a JSONC theme (with `//` comments) must import —
    /// the old importer using bare JSONSerialization would return nil here.
    func testJSONCThemeWithCommentsImports() throws {
        // The source Monokai is JSONC (has `//` comments) and omits top-level `name`.
        // The old importer (bare JSONSerialization) would return nil here.
        let palette = try XCTUnwrap(VSCodeThemeImporter.palette(from: try load("monokai-jsonc"), fallbackName: "Fallback"))
        XCTAssertTrue(palette.isDark)  // has type: "dark"
        XCTAssertEqual(palette.name, "Fallback")  // no name in file → fallback used
        XCTAssertTrue(isHex(palette.background), "got \(palette.background)")
        XCTAssertEqual(palette.background.uppercased(), "#272822")  // real Monokai editor.background
    }

    /// The forms theme authors actually write (from the test-files corpus, fictional themes):
    /// comma-joined and array scopes, `#RRGGBBAA` (laid over the background), `#RGB` (expanded), and a light
    /// theme with no `type`, decided from its background.
    func testAuthorWrittenColourForms() throws {
        let night = try XCTUnwrap(VSCodeThemeImporter.palette(from: try load("harbour-night"), fallbackName: "x"))
        XCTAssertEqual(night.name, "Harbour Night")
        XCTAssertTrue(night.isDark)
        XCTAssertEqual(night.background.uppercased(), "#14181F")
        XCTAssertEqual(night.selection.uppercased(), "#26334A", "8-digit colour: #2B3A55 at CC over the #14181F page")
        XCTAssertEqual(night.ansiBrightWhite?.uppercased(), "#FFFFFF", "3-digit colour expanded")
        XCTAssertEqual(night.comment.uppercased(), "#5C6B80")
        XCTAssertEqual(night.keyword.uppercased(), "#C792EA", "a scope array")
        XCTAssertEqual(night.type.uppercased(), "#5FC9C4", "a comma-joined scope string")
        let paper = try XCTUnwrap(VSCodeThemeImporter.palette(from: try load("paper-lantern"), fallbackName: "x"))
        XCTAssertFalse(paper.isDark, "no `type`: light from the background's luminance")
        XCTAssertEqual(paper.keyword.uppercased(), "#9B2C6E")
        XCTAssertEqual(paper.function.uppercased(), "#1F5FA8")
    }

    /// The Omarchy ports carry a real 16-colour terminal palette, as Omarchy's own terminals do, not
    /// one colour sixteen times (Miasma's red is 685742, its bright white C2C2B0).
    func testOmarchyPortsHaveRealTerminalColours() {
        let ports = [
            BuiltInThemes.miasma, BuiltInThemes.matteBlack, BuiltInThemes.solitude, BuiltInThemes.lastHorizon,
        ]
        for p in ports {
            let ansi = [
                p.ansiBlack, p.ansiRed, p.ansiGreen, p.ansiYellow, p.ansiBlue, p.ansiMagenta, p.ansiCyan, p.ansiWhite,
                p.ansiBrightBlack, p.ansiBrightRed, p.ansiBrightGreen, p.ansiBrightYellow, p.ansiBrightBlue,
                p.ansiBrightMagenta, p.ansiBrightCyan, p.ansiBrightWhite,
            ].compactMap { $0?.uppercased() }
            XCTAssertEqual(ansi.count, 16, p.name)
            XCTAssertGreaterThanOrEqual(Set(ansi).count, 5, "\(p.name) has a one-colour terminal")
            XCTAssertEqual(ansi.first, p.background.uppercased(), "\(p.name): ANSI black is the page, as Omarchy maps it")
        }
        XCTAssertEqual(BuiltInThemes.miasma.ansiRed?.uppercased(), "#685742")
        XCTAssertEqual(BuiltInThemes.miasma.ansiBrightWhite?.uppercased(), "#C2C2B0")
    }

    func testAppearanceDetection() throws {
        for name in lightThemes {
            let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: try load(name), fallbackName: name))
            XCTAssertFalse(p.isDark, "\(name) should be light")
        }
        for name in darkThemes {
            let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: try load(name), fallbackName: name))
            XCTAssertTrue(p.isDark, "\(name) should be dark")
        }
    }

    /// Every color field of every imported theme is a valid `#RRGGBB` string.
    func testAllImportedColorsAreValidHex() throws {
        for name in allThemes {
            let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: try load(name), fallbackName: name))
            for (label, value) in [
                ("background", p.background), ("foreground", p.foreground), ("cursor", p.cursor),
                ("selection", p.selection), ("comment", p.comment), ("string", p.string),
                ("keyword", p.keyword), ("type", p.type), ("number", p.number),
                ("function", p.function), ("variable", p.variable), ("property", p.property),
                ("accent", p.accent), ("sidebarBackground", p.sidebarBackground),
                ("border", p.border), ("gutterText", p.gutterText), ("statusBackground", p.statusBackground),
            ] {
                XCTAssertTrue(isHex(value), "\(name).\(label) = \(value) is not #RRGGBB")
            }
        }
    }

    // MARK: - hex6 normalization

    func testHex6Normalization() {
        XCTAssertEqual(VSCodeThemeImporter.hex6("#abc"), "#aabbcc")  // #RGB shorthand
        XCTAssertEqual(VSCodeThemeImporter.hex6("#abcd"), "#aabbcc")  // #RGBA shorthand → drop alpha
        XCTAssertEqual(VSCodeThemeImporter.hex6("#123456"), "#123456")  // pass-through
        XCTAssertEqual(VSCodeThemeImporter.hex6("#12345678"), "#123456")  // #RRGGBBAA → trim alpha
        XCTAssertNil(VSCodeThemeImporter.hex6("red"))  // not hex
        XCTAssertNil(VSCodeThemeImporter.hex6(nil))
    }

    /// A colour with an alpha is imported as what it looks like over the editor background: a
    /// translucent white selection on a near-black page is a dark grey, and a comment written as the
    /// foreground at half strength is not the foreground.
    func testColoursWithAnAlphaAreLaidOverTheBackground() throws {
        XCTAssertEqual(VSCodeThemeImporter.hex6("#FFFFFF80", over: "#000000"), "#808080")
        XCTAssertEqual(VSCodeThemeImporter.hex6("#fff8", over: "#000000"), "#888888")
        XCTAssertEqual(VSCodeThemeImporter.hex6("#FF0000FF", over: "#000000"), "#FF0000", "a full alpha is the colour itself")
        XCTAssertEqual(VSCodeThemeImporter.hex6("#123456", over: "#000000"), "#123456")
        let json = """
            {"name": "Glass", "type": "dark",
             "colors": {"editor.background": "#101010", "editor.foreground": "#FFFFFF", "editor.selectionBackground": "#FFFFFF25",
                        "terminal.ansiRed": "#FF000080"},
             "tokenColors": [{"scope": "comment", "settings": {"foreground": "#FFFFFF80"}}]}
            """
        let theme = try XCTUnwrap(VSCodeThemeImporter.palette(from: Data(json.utf8), fallbackName: "x"))
        XCTAssertEqual(theme.selection, "#333333")
        XCTAssertEqual(theme.comment, "#888888")
        XCTAssertEqual(theme.ansiRed, "#880808")
        XCTAssertNotEqual(theme.comment, theme.foreground)
    }

    /// Regression: hex6 must reject strings whose payload isn't hex digits —
    /// it used to pass "#GGGGGG" / "#no-way" through as "colors".
    func testHex6RejectsNonHexDigits() {
        XCTAssertNil(VSCodeThemeImporter.hex6("#GGGGGG"))
        XCTAssertNil(VSCodeThemeImporter.hex6("#no-way"))
        XCTAssertNil(VSCodeThemeImporter.hex6("#zzz"))
        XCTAssertNil(VSCodeThemeImporter.hex6("#"))
        XCTAssertNil(VSCodeThemeImporter.hex6("#+2345"))  // Int(radix:) would accept a sign
        XCTAssertEqual(VSCodeThemeImporter.hex6("#AbCdEf"), "#AbCdEf")  // mixed case still valid
    }

    /// Regression: a non-hex "color" in the theme must engage the fallback chain,
    /// not leak the garbage string into the palette.
    func testImportFallsBackOnNonHexColor() throws {
        let json = ##"{"colors": {"editor.background": "#no-way"}}"##
        let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: Data(json.utf8), fallbackName: "t"))
        XCTAssertEqual(p.background, "#1E1E1E")  // fallback, not "#no-way"
    }

    // MARK: - Appearance from `type`

    /// Regression: VS Code's "hcLight" (high-contrast light) type was mapped to dark.
    func testHCLightTypeIsLight() throws {
        let json = ##"{"type": "hcLight", "colors": {"editor.background": "#FFFFFF"}}"##
        let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: Data(json.utf8), fallbackName: "t"))
        XCTAssertEqual(p.appearance, "light")
        XCTAssertFalse(p.isDark)
    }

    /// An unrecognized `type` string falls through to the background-luminance heuristic.
    func testUnknownTypeFallsBackToLuminance() throws {
        let json = ##"{"type": "surprise", "colors": {"editor.background": "#FFFFFF"}}"##
        let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: Data(json.utf8), fallbackName: "t"))
        XCTAssertFalse(p.isDark)
    }

    // MARK: - scope() needle priority

    /// Regression: a generic rule earlier in the file (constant.language matching
    /// the "constant" needle by prefix) used to beat a later exact
    /// "constant.numeric" rule; needle order must win over file order.
    func testScopeNeedlePriorityBeatsFileOrder() throws {
        let json = """
            {"tokenColors": [
                {"scope": "constant.language", "settings": {"foreground": "#FF0000"}},
                {"scope": "constant.numeric",  "settings": {"foreground": "#00FF00"}}
            ]}
            """
        let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: Data(json.utf8), fallbackName: "t"))
        XCTAssertEqual(p.number, "#00FF00")
    }

    /// Within one needle tier, the LAST matching rule wins (VS Code's later-rule-wins).
    func testScopeLaterRuleWinsWithinTier() throws {
        let json = """
            {"tokenColors": [
                {"scope": "comment", "settings": {"foreground": "#111111"}},
                {"scope": "comment", "settings": {"foreground": "#222222"}}
            ]}
            """
        let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: Data(json.utf8), fallbackName: "t"))
        XCTAssertEqual(p.comment, "#222222")
    }

    // MARK: - JSONC sanitizer

    func testSanitizeStripsCommentsAndTrailingCommas() {
        let jsonc = """
            {
                // line comment
                "type": "dark",   /* block comment */
                "colors": {
                    "editor.background": "#101010",
                },
            }
            """
        let clean = VSCodeThemeImporter.sanitizeJSONC(jsonc)
        let obj = try? JSONSerialization.jsonObject(with: Data(clean.utf8)) as? [String: Any]
        XCTAssertNotNil(obj)
        XCTAssertEqual(obj?["type"] as? String, "dark")
    }

    func testSanitizePreservesSlashesInsideStrings() {
        // A `//` inside a string value must NOT be treated as a comment.
        let jsonc = #"{"name": "http://not-a-comment", "x": 1}"#
        let clean = VSCodeThemeImporter.sanitizeJSONC(jsonc)
        let obj = try? JSONSerialization.jsonObject(with: Data(clean.utf8)) as? [String: Any]
        XCTAssertEqual(obj?["name"] as? String, "http://not-a-comment")
    }

    // MARK: - ANSI terminal colors

    /// A theme with no `terminal.*` keys — every built-in, and most real VS Code
    /// themes — must resolve to the curated set for its appearance, not to
    /// nothing (the terminal would render through a palette for the wrong
    /// background).
    func testANSIFallsBackToCuratedSetByAppearance() throws {
        let dark = try XCTUnwrap(
            VSCodeThemeImporter.palette(
                from: Data(##"{"type": "dark", "colors": {"editor.background": "#101010"}}"##.utf8),
                fallbackName: "d"))
        XCTAssertNil(dark.ansiRed, "no terminal.* key → the stored field stays nil")
        XCTAssertEqual(dark.resolvedANSI, .dark)

        let light = try XCTUnwrap(
            VSCodeThemeImporter.palette(
                from: Data(##"{"type": "light", "colors": {"editor.background": "#FFFFFF"}}"##.utf8),
                fallbackName: "l"))
        XCTAssertEqual(light.resolvedANSI, .light)

        // The two curated sets must actually differ, or the light fallback is pointless.
        XCTAssertNotEqual(ANSIColors.dark, ANSIColors.light)
        XCTAssertEqual(ANSIColors.curated(isDark: true), .dark)
        XCTAssertEqual(ANSIColors.curated(isDark: false), .light)
    }

    /// Built-in names are unique — the name is the picker's identity and the persisted
    /// selection, so two palettes sharing one would collide in both. Added with
    /// Meridian, which also must not reuse another built-in's accent + background pair.
    func testBuiltInNamesAndSignatureColorsAreUnique() {
        let names = BuiltInThemes.all.map(\.name)
        XCTAssertEqual(Set(names).count, names.count, "duplicate built-in names: \(names)")
        let signatures = BuiltInThemes.all.map { "\($0.background.uppercased())|\($0.accent.uppercased())" }
        XCTAssertEqual(Set(signatures).count, signatures.count, "two built-ins share a background + accent pair")
        XCTAssertTrue(names.contains("Meridian"))
    }

    /// Every built-in theme resolves to a full 16 valid hex colors — whether it
    /// declares its own set or falls back to the curated one for its appearance.
    func testBuiltInThemesResolveFullANSIPalette() {
        for theme in BuiltInThemes.all {
            let ansi = theme.resolvedANSI
            XCTAssertEqual(ansi.indexed.count, 16, "\(theme.name) must resolve 16 colors")
            for (i, hex) in ansi.indexed.enumerated() {
                XCTAssertTrue(isHex(hex), "\(theme.name) ANSI \(i) = \(hex) is not #RRGGBB")
            }
            // A theme that declares nothing must land exactly on the curated set
            // for its appearance; one that declares its own must not be
            // overwritten by it.
            if theme.ansiRed == nil {
                XCTAssertEqual(
                    ansi, ANSIColors.curated(isDark: theme.isDark),
                    "\(theme.name) declares no ANSI, so it must resolve to the curated set")
            } else {
                XCTAssertEqual(
                    ansi.red, theme.ansiRed,
                    "\(theme.name) declares ANSI, so its own values must win")
            }
        }
    }

    /// Every real fixture theme resolves 16 valid hex colors, whether it ships
    /// `terminal.*` keys or not.
    func testAllRealThemesResolveValidANSI() throws {
        for name in allThemes {
            let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: try load(name), fallbackName: name))
            let ansi = p.resolvedANSI
            XCTAssertEqual(ansi.indexed.count, 16)
            for (i, hex) in ansi.indexed.enumerated() {
                XCTAssertTrue(isHex(hex), "\(name) ANSI \(i) = \(hex) is not #RRGGBB")
            }
        }
    }

    /// A theme that DOES ship `terminal.ansi*` keys has them imported, with hex
    /// normalization applied and unspecified slots still filled from the curated set.
    func testANSIImportedFromTerminalKeys() throws {
        let json = ##"""
            {"type": "dark", "colors": {
                "editor.background": "#101010",
                "terminal.ansiRed": "#ABC",
                "terminal.ansiGreen": "#00FF0080",
                "terminal.ansiBrightWhite": "#FAFAFA"
            }}
            """##
        let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: Data(json.utf8), fallbackName: "t"))
        XCTAssertEqual(p.ansiRed, "#AABBCC")  // #RGB shorthand expanded
        XCTAssertEqual(p.ansiGreen, "#088808")  // #RRGGBBAA: half green over the #101010 page
        XCTAssertEqual(p.ansiBrightWhite, "#FAFAFA")

        let ansi = p.resolvedANSI
        XCTAssertEqual(ansi.red, "#AABBCC")
        XCTAssertEqual(ansi.brightWhite, "#FAFAFA")
        XCTAssertEqual(ansi.blue, ANSIColors.dark.blue, "unspecified slots keep the curated color")
        XCTAssertEqual(ansi.indexed[1], "#AABBCC", "ANSI index order: 1 is red")
        XCTAssertEqual(ansi.indexed[15], "#FAFAFA", "ANSI index order: 15 is bright white")
    }

    /// A non-hex `terminal.ansi*` value must be rejected into the fallback, not
    /// leaked into the palette (the hex6 contract, applied to ANSI too).
    func testANSIRejectsNonHex() throws {
        let json = ##"{"type": "dark", "colors": {"terminal.ansiRed": "red"}}"##
        let p = try XCTUnwrap(VSCodeThemeImporter.palette(from: Data(json.utf8), fallbackName: "t"))
        XCTAssertNil(p.ansiRed)
        XCTAssertEqual(p.resolvedANSI.red, ANSIColors.dark.red)
    }

    /// Decode-safety: palette JSON written before ANSI existed must still decode
    /// unchanged, and a nil ANSI field must not be encoded.
    func testPaletteJSONWithoutANSIStillDecodes() throws {
        let old = withoutOptionalColours(BuiltInThemes.monokai)
        let data = try JSONEncoder().encode(old)
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertNil(json["ansiRed"], "a nil ANSI field must not be encoded")

        let decoded = try JSONDecoder().decode(ThemePalette.self, from: data)
        XCTAssertEqual(decoded, old)
        XCTAssertNil(decoded.ansiRed)
        XCTAssertEqual(decoded.resolvedANSI, .dark)
    }

    /// A stored theme that DOES carry ANSI fields round-trips them.
    func testPaletteANSIRoundTrips() throws {
        var p = withoutOptionalColours(BuiltInThemes.githubLight)
        p.ansiRed = "#DC322F"
        let decoded = try JSONDecoder().decode(
            ThemePalette.self, from: try JSONEncoder().encode(p))
        XCTAssertEqual(decoded.ansiRed, "#DC322F")
        XCTAssertEqual(decoded.resolvedANSI.red, "#DC322F")
        XCTAssertEqual(decoded.resolvedANSI.blue, ANSIColors.light.blue)
    }

    // MARK: - Built-in themes

    func testBuiltInThemesAreValid() {
        XCTAssertEqual(BuiltInThemes.monokai.name, "Monokai")
        XCTAssertTrue(BuiltInThemes.monokai.isDark)
        XCTAssertTrue(isHex(BuiltInThemes.monokai.background))
        XCTAssertFalse(BuiltInThemes.githubLight.isDark)
    }

    // MARK: - Colour math helpers (WCAG 2.1 + an achromaticity proxy)

    private func rgb(_ hex: String) -> (r: Double, g: Double, b: Double) {
        let h = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        let v = Int(h, radix: 16) ?? 0
        return (Double((v >> 16) & 0xFF), Double((v >> 8) & 0xFF), Double(v & 0xFF))
    }

    /// WCAG relative luminance.
    private func luminance(_ hex: String) -> Double {
        let c = rgb(hex)
        func lin(_ v: Double) -> Double {
            let s = v / 255
            return s <= 0.03928 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b)
    }

    /// WCAG 2.1 contrast ratio (1…21).
    private func contrast(_ a: String, _ b: String) -> Double {
        let (x, y) = (luminance(a), luminance(b))
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }

    /// `max(R,G,B) - min(R,G,B)` — 0 for a true grey, large for a saturated
    /// colour. A cheap, exact stand-in for chroma that needs no Lab conversion.
    private func spread(_ hex: String) -> Double {
        let c = rgb(hex)
        return max(c.r, c.g, c.b) - min(c.r, c.g, c.b)
    }

    private func syntaxRoles(_ p: ThemePalette) -> [(String, String)] {
        [
            ("comment", p.comment), ("string", p.string), ("keyword", p.keyword),
            ("type", p.type), ("number", p.number), ("function", p.function),
            ("variable", p.variable), ("property", p.property),
            ("foreground", p.foreground),
        ]
    }

    // MARK: - Built-in inventory

    /// The nine colours that define how a palette reads at a glance.
    private func definingColors(_ p: ThemePalette) -> [String] {
        [p.background, p.foreground, p.comment, p.string, p.keyword, p.type, p.number, p.function, p.accent]
    }

    /// sRGB hex → CIE L*a*b* (D65), for a perceptual distance between two colours.
    private func lab(_ hex: String) -> (l: Double, a: Double, b: Double) {
        let c = rgb(hex)  // 0…255 — normalise before linearising, or Lab is off by ×255
        func lin(_ v: Double) -> Double {
            let s = v / 255
            return s <= 0.04045 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4)
        }
        let r = lin(c.r), g = lin(c.g), b = lin(c.b)
        let x = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047
        let y = (0.2126729 * r + 0.7151522 * g + 0.0721750 * b) / 1.0
        let z = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883
        func f(_ t: Double) -> Double { t > 0.008856 ? cbrt(t) : 7.787 * t + 16.0 / 116.0 }
        return (116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z)))
    }

    /// Mean CIE76 ΔE across the nine defining colours — the measure the inventory was
    /// pruned by (Macchiato, Rosé Pine Moon and Nebula scored 3.7, 5.8 and 11.7 against
    /// their neighbours and were cut; under ~12 is hard to tell apart in use).
    private func distance(_ a: ThemePalette, _ b: ThemePalette) -> Double {
        let pairs = zip(definingColors(a), definingColors(b))
        let total = pairs.reduce(0.0) { acc, pair in
            let x = lab(pair.0), y = lab(pair.1)
            return acc + sqrt(pow(x.l - y.l, 2) + pow(x.a - y.a, 2) + pow(x.b - y.b, 2))
        }
        return total / 9
    }

    /// Every pair of built-ins is measurably distinct: mean ΔE ≥ 12 over the nine defining
    /// colours. This is the "does not collide" rule as a number, so a new palette that is
    /// really an existing one with a different name fails here, not in someone's eye.
    func testBuiltInThemesAreMeasurablyDistinct() {
        let all = BuiltInThemes.all
        var closest: (a: String, b: String, d: Double) = ("", "", .infinity)
        for i in all.indices {
            for j in all.indices where j > i {
                let d = distance(all[i], all[j])
                if d < closest.d { closest = (all[i].name, all[j].name, d) }
                XCTAssertGreaterThanOrEqual(d, 12, "\(all[i].name) vs \(all[j].name) ΔE \(String(format: "%.1f", d)) — near-duplicates")
            }
        }
        // The new one specifically: further than the floor from everything, by a margin.
        if let m = all.first(where: { $0.name == "Meridian" }) {
            var nearest: (name: String, d: Double) = ("", .infinity)
            for other in all where other.name != "Meridian" {
                let d = distance(m, other)
                if d < nearest.d { nearest = (other.name, d) }
                XCTAssertGreaterThanOrEqual(d, 15, "Meridian vs \(other.name)")
            }
            print("Meridian's nearest built-in: \(nearest.name) ΔE \(String(format: "%.1f", nearest.d))")
        }
        print("closest built-in pair: \(closest.a) vs \(closest.b) ΔE \(String(format: "%.1f", closest.d))")
    }

    /// Every built-in paints code in more than one colour. Two Omarchy ports (Miasma, Matte Black)
    /// shipped with all eight syntax roles equal to the foreground —
    /// their ANSI sets are one colour and "syntax derived from the ANSI set" made every token
    /// the foreground — so a Swift file under them read as plain text and the app's
    /// colour-trusting paths (comment folds, the minimap fill) had nothing to go on. The rule:
    /// at least four distinct syntax colours, and the comment colour never the foreground.
    func testEveryBuiltInPaintsSyntaxInMoreThanOneColour() {
        for t in BuiltInThemes.all {
            let roles = [t.comment, t.string, t.keyword, t.type, t.number, t.function, t.variable, t.property].map { $0.uppercased() }
            XCTAssertGreaterThanOrEqual(Set(roles).count, 4, "\(t.name): \(Set(roles).count) distinct syntax colour(s)")
            XCTAssertNotEqual(t.comment.uppercased(), t.foreground.uppercased(), "\(t.name): comments are the foreground colour")
        }
    }

    /// Selected text reads on its selection, in the editor and on a selected row of the sidebar: 3:1 or more.
    /// A palette whose selection text is the selection's own colour shows a selection as a blank bar.
    func testSelectedTextReadsOnItsSelectionInEveryBuiltIn() {
        for t in BuiltInThemes.all {
            XCTAssertGreaterThanOrEqual(contrast(t.selectionText ?? t.foreground, t.selection), 3, "\(t.name): selected text")
            XCTAssertGreaterThanOrEqual(contrast(t.sidebarText, t.sidebarSelection ?? t.selection), 3, "\(t.name): a selected sidebar row")
        }
    }

    /// Every built-in's terminal has colours to tell apart: eight or more among its sixteen, never one colour
    /// sixteen times.
    func testEveryBuiltInHasATerminalPaletteOfMoreThanOneColour() {
        for t in BuiltInThemes.all {
            let colours = Set(t.resolvedANSI.indexed.map { $0.uppercased() })
            XCTAssertGreaterThanOrEqual(colours.count, 8, "\(t.name) has \(colours.count) terminal colour(s)")
        }
    }

    /// The four neutral Omarchy ports carry their source's syntax hues (not a ramp in one key), and
    /// every role reads on the page: 4.5:1 for code, 3:1 for comments.
    func testNeutralOmarchyPortsPaintSyntaxInTheirSourceHues() {
        let themes = [
            BuiltInThemes.matteBlack, BuiltInThemes.miasma, BuiltInThemes.solitude, BuiltInThemes.lastHorizon,
        ]
        for t in themes {
            let roles = [t.string, t.keyword, t.type, t.number, t.function, t.variable, t.property]
            // Hue families (30-degree bins) among the roles that carry a colour at all.
            var bins = Set<Int>()
            for hex in roles {
                let c = rgb(hex)
                let maxC = max(c.r, c.g, c.b), minC = min(c.r, c.g, c.b), delta = maxC - minC
                guard maxC > 0, delta / maxC > 0.15 else { continue }
                var hue: Double
                if maxC == c.r {
                    hue = (c.g - c.b) / delta
                } else if maxC == c.g {
                    hue = (c.b - c.r) / delta + 2
                } else {
                    hue = (c.r - c.g) / delta + 4
                }
                hue = (hue * 60).truncatingRemainder(dividingBy: 360)
                bins.insert(Int((hue < 0 ? hue + 360 : hue) / 30))
            }
            XCTAssertGreaterThanOrEqual(bins.count, 2, "\(t.name): syntax spans \(bins.count) hue family")
            for hex in roles {
                XCTAssertGreaterThanOrEqual(contrast(hex, t.background), 4.5, "\(t.name): \(hex) on \(t.background)")
            }
            XCTAssertGreaterThanOrEqual(contrast(t.comment, t.background), 3.0, "\(t.name): comment \(t.comment)")
        }
    }

    func testBuiltInThemeInventory() {
        // Pins the inventory; `testBuiltInThemesAreMeasurablyDistinct` proves the themes are
        // distinct (near-duplicates under ~12 mean CIE76 ΔE are hard to tell apart in use and are
        // not kept). Omarchy themes already covered here under their own names keep ours;
        // Ristretto is left out because the name belongs to a commercial Monokai Pro variant.
        XCTAssertEqual(BuiltInThemes.all.count, 57)
        let light = BuiltInThemes.all.filter { !$0.isDark }
        let dark = BuiltInThemes.all.filter { $0.isDark }
        XCTAssertEqual(dark.count, 42)  // Clay Dark in; eleven taken out for harsh or weak contrast, or as look-alikes
        // The point of the light additions: daylight work needs real options.
        XCTAssertEqual(light.count, 15)  // five taken out on the same grounds
        XCTAssertEqual(
            light.map(\.name).sorted(),
            [
                "Azure", "Burgundy", "Catppuccin Latte", "Foundry Light", "Frost", "GitHub Light", "Gruvbox Light", "Lilac", "Peony",
                "Porcelain",
                "Spearmint", "Tokyo Night Light", "VS Code Light+", "Vitesse Light", "Windshield Light",
            ])
    }

    /// The two modern additions are held to the Windshield contrast floors, since
    /// unlike the ports they are ours to design: no upstream to be faithful to, so
    /// there is no excuse for a tier that fails to clear 4.5:1.
    func testModernThemeContrastFloors() {
        let moderns = [BuiltInThemes.sidewatch, BuiltInThemes.porcelain]
        for t in moderns {
            for (role, hex) in syntaxRoles(t) {
                XCTAssertGreaterThanOrEqual(
                    contrast(hex, t.background), 4.5,
                    "\(t.name).\(role) falls below 4.5:1")
            }
            let gutter = contrast(t.gutterText, t.gutterBackground)
            XCTAssertGreaterThan(gutter, 3.0, "\(t.name) gutter text is illegible")
            XCTAssertLessThan(
                gutter, contrast(t.comment, t.background),
                "\(t.name) gutter must not out-shout the code")
            XCTAssertGreaterThan(
                contrast(t.cursor, t.selection), 4.5,
                "\(t.name) selection swallows the cursor")
            XCTAssertGreaterThan(
                contrast(t.foreground, t.selection), 4.5,
                "\(t.name) selected text is unreadable")
            for (i, hex) in t.resolvedANSI.indexed.enumerated() where i != 0 {
                XCTAssertGreaterThanOrEqual(
                    contrast(hex, t.background), 4.5,
                    "\(t.name) ANSI \(i) = \(hex) is illegible")
            }
        }
    }

    /// On a light background "bright" must mean *more contrast*, not more luminance —
    /// the same trap ``testWindshieldLightBrightsAreDarkerThanTheirNormals`` guards.
    func testModernLightBrightsAreDarkerThanTheirNormals() {
        for t in [BuiltInThemes.porcelain] {
            let a = t.resolvedANSI
            for (normal, bright, slot) in [
                (a.red, a.brightRed, "red"), (a.green, a.brightGreen, "green"),
                (a.yellow, a.brightYellow, "yellow"), (a.blue, a.brightBlue, "blue"),
                (a.magenta, a.brightMagenta, "magenta"), (a.cyan, a.brightCyan, "cyan"),
            ] {
                XCTAssertGreaterThan(
                    contrast(bright, t.background), contrast(normal, t.background),
                    "\(t.name) ANSI bright\(slot) must out-contrast \(slot)")
            }
        }
    }

    /// Themes are persisted and looked up BY NAME, so a duplicate name would
    /// make one theme unselectable.
    func testBuiltInThemeNamesAreUnique() {
        let names = BuiltInThemes.all.map(\.name)
        XCTAssertEqual(Set(names).count, names.count)
    }

    /// Every colour of every built-in — including all 16 resolved ANSI slots —
    /// is a valid `#RRGGBB` string.
    func testEveryBuiltInColorIsValidHex() {
        for t in BuiltInThemes.all {
            for (label, value) in syntaxRoles(t) + [
                ("background", t.background), ("cursor", t.cursor), ("selection", t.selection),
                ("accent", t.accent), ("sidebarBackground", t.sidebarBackground),
                ("sidebarText", t.sidebarText), ("tabBarBackground", t.tabBarBackground),
                ("tabText", t.tabText), ("tabActiveText", t.tabActiveText), ("border", t.border),
                ("gutterBackground", t.gutterBackground), ("gutterText", t.gutterText),
                ("gutterActiveText", t.gutterActiveText),
                ("statusBackground", t.statusBackground), ("statusText", t.statusText),
            ] {
                XCTAssertTrue(isHex(value), "\(t.name).\(label) = \(value) is not #RRGGBB")
            }
            for (i, hex) in t.resolvedANSI.indexed.enumerated() {
                XCTAssertTrue(isHex(hex), "\(t.name) ANSI \(i) = \(hex) is not #RRGGBB")
            }
        }
    }

    /// Nothing is left to a fallback: every built-in sets every colour the palette has, the optional
    /// ones included (selection text, the identifier role, the indent guides and all 16 terminal colours), but
    /// the one that says something by being left out: no built-in repaints a selected sidebar row's text. Its
    /// terminal is its own, never the curated set a theme without one gets. A published theme's
    /// terminal colours are its authors' own (each theme's doc comment names the source).
    func testEveryBuiltInSetsEveryColour() {
        for t in BuiltInThemes.all {
            let unset = Mirror(reflecting: t).children.compactMap { child -> String? in
                let value = Mirror(reflecting: child.value)
                return value.displayStyle == .optional && value.children.isEmpty ? child.label : nil
            }
            XCTAssertEqual(unset, ThemeColorKey.allCases.filter(\.isOptIn).map(\.rawValue), "\(t.name) leaves colours unset")
            XCTAssertNotEqual(t.resolvedANSI, ANSIColors.curated(isDark: t.isDark), "\(t.name) wears the fallback terminal colours")
        }
    }

    // MARK: - Indent guides

    /// A palette's guide colour is optional: one written before it existed decodes and derives it,
    /// one that sets it keeps it through the encoder.
    func testIndentGuideIsOptionalAndRoundTrips() throws {
        let base: [String: Any] = [
            "name": "T", "appearance": "dark", "background": "#000000", "foreground": "#ffffff", "cursor": "#ffffff",
            "selection": "#333333", "comment": "#888888", "string": "#00ff00", "keyword": "#ff00ff", "type": "#00ffff",
            "number": "#ffff00", "function": "#0000ff", "variable": "#ffffff", "property": "#cccccc", "accent": "#ff8800",
            "sidebarBackground": "#111111", "sidebarText": "#eeeeee", "tabBarBackground": "#111111", "tabText": "#aaaaaa",
            "tabActiveText": "#ffffff", "border": "#222222", "gutterBackground": "#000000", "gutterText": "#666666",
            "gutterActiveText": "#ffffff", "statusBackground": "#111111", "statusText": "#aaaaaa",
        ]
        let without = try JSONDecoder().decode(ThemePalette.self, from: JSONSerialization.data(withJSONObject: base))
        XCTAssertNil(without.indentGuide)
        XCTAssertEqual(without.resolvedIndentGuide, "#171717", "white, 9% of the way from black")
        var withKey = base; withKey["indentGuide"] = "#404040"
        let decoded = try JSONDecoder().decode(ThemePalette.self, from: JSONSerialization.data(withJSONObject: withKey))
        XCTAssertEqual(decoded.resolvedIndentGuide, "#404040", "its own colour wins")
        let again = try JSONDecoder().decode(ThemePalette.self, from: JSONEncoder().encode(decoded))
        XCTAssertEqual(again.indentGuide, "#404040")
    }

    /// The active guide: a theme's own wins, through the encoder; else it is derived from the guide
    /// colour toward the text, so it always stands out from the plain guides.
    func testTheActiveGuideIsTheThemesOwnOrDerivedFromTheGuide() throws {
        var palette = BuiltInThemes.oneDark
        palette.indentGuide = "#000000"; palette.foreground = "#ffffff"; palette.activeIndentGuide = nil
        XCTAssertEqual(palette.resolvedActiveIndentGuide, "#4D4D4D", "black 30% toward white")
        palette.activeIndentGuide = "#123456"
        XCTAssertEqual(palette.resolvedActiveIndentGuide, "#123456")
        let again = try JSONDecoder().decode(ThemePalette.self, from: JSONEncoder().encode(palette))
        XCTAssertEqual(again.activeIndentGuide, "#123456")
        for theme in BuiltInThemes.all {
            XCTAssertNotEqual(theme.resolvedActiveIndentGuide.uppercased(), theme.resolvedIndentGuide.uppercased(), theme.name)
        }
    }

    /// The importer reads the active guide's newer name first, then its older one, and nothing else.
    func testTheImporterReadsTheActiveGuide() throws {
        func active(_ extra: [String: String]) throws -> String? {
            var colors = ["editor.background": "#101010", "editor.foreground": "#F0F0F0"]
            colors.merge(extra) { _, new in new }
            let data = try JSONSerialization.data(withJSONObject: ["name": "G", "type": "dark", "colors": colors])
            return try XCTUnwrap(VSCodeThemeImporter.palette(from: data, fallbackName: "x")).activeIndentGuide
        }
        let newer = "editorIndentGuide.activeBackground1", older = "editorIndentGuide.activeBackground"
        XCTAssertEqual(try active([newer: "#aabbcc", older: "#111111"]), "#aabbcc")
        XCTAssertEqual(try active([older: "#111111"]), "#111111")
        XCTAssertNil(try active(["editorWhitespace.foreground": "#222222"]), "the whitespace colour is the plain guides'")
        let fixture = try Data(
            contentsOf: XCTUnwrap(Bundle.module.url(forResource: "onedark", withExtension: "json", subdirectory: "Fixtures")))
        XCTAssertEqual(
            try XCTUnwrap(VSCodeThemeImporter.palette(from: fixture, fallbackName: "x")).activeIndentGuide?.uppercased(), "#626772")
    }

    /// The importer reads the guide colour in VS Code's own order (the guide colour, its older name,
    /// then the whitespace colour VS Code falls back to), lays an alpha over the page, and leaves a
    /// theme that sets none of them to the palette's derivation.
    func testTheImporterReadsTheGuideColourAsVSCodeResolvesIt() throws {
        func guide(_ extra: [String: String]) throws -> String? {
            var colors = ["editor.background": "#101010", "editor.foreground": "#F0F0F0"]
            colors.merge(extra) { _, new in new }
            let data = try JSONSerialization.data(withJSONObject: ["name": "G", "type": "dark", "colors": colors])
            return try XCTUnwrap(VSCodeThemeImporter.palette(from: data, fallbackName: "x")).indentGuide
        }
        let newer = "editorIndentGuide.background1", older = "editorIndentGuide.background", whitespace = "editorWhitespace.foreground"
        XCTAssertEqual(try guide([newer: "#aabbcc", older: "#111111", whitespace: "#222222"]), "#aabbcc")
        XCTAssertEqual(try guide([older: "#111111", whitespace: "#222222"]), "#111111")
        XCTAssertEqual(try guide([whitespace: "#222222"]), "#222222")
        XCTAssertEqual(try guide([newer: "#ffffff80"]), "#888888", "half-white over #101010")
        XCTAssertEqual(try guide([newer: "nonsense", older: "#333333"]), "#333333")
        XCTAssertNil(try guide([:]), "nothing set: the palette derives one")
    }

    /// The colour each published theme's own VS Code file gives its guides, as written there (an
    /// alpha included). VS Code Dark+ and Light+ set none: theirs is VS Code's default.
    private var authorsGuides: [(ThemePalette, String)] {
        [
            (BuiltInThemes.monokai, "#464741"), (BuiltInThemes.oneDark, "#3b4048"), (BuiltInThemes.githubDark, "#e6edf31f"),
            (BuiltInThemes.githubLight, "#1f23281f"),
            (BuiltInThemes.dracula, "#FFFFFF1A"), (BuiltInThemes.nord, "#434c5eb3"),
            (BuiltInThemes.tokyoNight, "#232433"), (BuiltInThemes.tokyoNightLight, "#d0d4e3"), (BuiltInThemes.catppuccin, "#45475a"),
            (BuiltInThemes.catppuccinLatte, "#bcc0cc"), (BuiltInThemes.ayu, "#6c738033"), (BuiltInThemes.rosePine, "#6e6a8666"),
            (BuiltInThemes.everforestDark, "#9aa79d20"),
            (BuiltInThemes.vscodeDarkPlus, "#e3e4e229"), (BuiltInThemes.vscodeLightPlus, "#33333333"),
            (BuiltInThemes.poimandres, "#303340"), (BuiltInThemes.vitesseDark, "#ffffff15"), (BuiltInThemes.vitesseLight, "#00000015"),
            (BuiltInThemes.houston, "#343841"), (BuiltInThemes.aura, "#2d2d2d"), (BuiltInThemes.flexokiDark, "#343331"),
        ]
    }

    /// A published theme wears its authors' guide colour, laid over its own page.
    func testPublishedBuiltInsWearTheirAuthorsGuideColour() {
        XCTAssertEqual(authorsGuides.count, 21)
        for (theme, written) in authorsGuides {
            let laid = VSCodeThemeImporter.hex6(written, over: theme.background)?.uppercased()
            XCTAssertEqual(theme.indentGuide, laid, theme.name)
        }
    }

    /// Every other built-in writes out the colour a palette with none derives, so its guides are what
    /// they were before a palette could say.
    func testTheOtherBuiltInsWriteOutTheDerivedGuide() {
        let published = Set(authorsGuides.map(\.0.name))
        let others = BuiltInThemes.all.filter { !published.contains($0.name) && !FriendDesignedThemes.names.contains($0.name) }
        XCTAssertEqual(others.count, BuiltInThemes.all.count - 21 - FriendDesignedThemes.names.count)
        for theme in others {
            XCTAssertEqual(
                theme.indentGuide, ThemePalette.blendHex(theme.background, toward: theme.foreground, fraction: 0.09), "\(theme.name)")
        }
    }

    /// The colour each published theme's own VS Code file gives its active guide, as written there.
    private var authorsActiveGuides: [(ThemePalette, String)] {
        [
            (BuiltInThemes.monokai, "#767771"), (BuiltInThemes.oneDark, "#c8c8c859"), (BuiltInThemes.githubDark, "#e6edf33d"),
            (BuiltInThemes.dracula, "#FFFFFF45"),
            (BuiltInThemes.nord, "#4c566a"), (BuiltInThemes.tokyoNight, "#363b54"), (BuiltInThemes.catppuccin, "#585b70"),
            (BuiltInThemes.ayu, "#6c738080"), (BuiltInThemes.rosePine, "#6e6a86"),
            (BuiltInThemes.everforestDark, "#9aa79d50"),
            (BuiltInThemes.catppuccinLatte, "#acb0be"), (BuiltInThemes.githubLight, "#1f23283d"), (BuiltInThemes.vscodeDarkPlus, "#707070"),
            (BuiltInThemes.vscodeLightPlus, "#939393"), (BuiltInThemes.poimandres, "#e3e4e229"), (BuiltInThemes.vitesseDark, "#ffffff30"),
            (BuiltInThemes.vitesseLight, "#00000030"), (BuiltInThemes.tokyoNightLight, "#bdc1cf"), (BuiltInThemes.houston, "#858b98"),
            (BuiltInThemes.aura, "#6d6d6d"),
        ]
    }

    /// A published theme's active guide is its authors' colour, laid over its page.
    func testThePublishedBuiltInsWearTheirAuthorsActiveGuide() {
        XCTAssertEqual(authorsActiveGuides.count, 20)
        for (theme, written) in authorsActiveGuides {
            let laid = VSCodeThemeImporter.hex6(written, over: theme.background)?.uppercased()
            XCTAssertEqual(theme.activeIndentGuide, laid, theme.name)
        }
    }

    /// Every other built-in writes out the active guide a palette with none derives.
    func testTheOtherBuiltInsWriteOutTheDerivedActiveGuide() {
        let published = Set(authorsActiveGuides.map(\.0.name))
        let others = BuiltInThemes.all.filter { !published.contains($0.name) && !FriendDesignedThemes.names.contains($0.name) }
        XCTAssertEqual(others.count, BuiltInThemes.all.count - 20 - FriendDesignedThemes.names.count)
        for theme in others {
            XCTAssertEqual(
                theme.activeIndentGuide, ThemePalette.blendHex(theme.resolvedIndentGuide, toward: theme.foreground, fraction: 0.3),
                theme.name)
        }
    }

    /// The active guide marks the caret's block: on every built-in it stands further off the page than
    /// the plain guides do.
    func testEveryBuiltInsActiveGuideStandsOutFromItsGuides() {
        for theme in BuiltInThemes.all {
            XCTAssertGreaterThan(
                contrast(theme.resolvedActiveIndentGuide, theme.background), contrast(theme.resolvedIndentGuide, theme.background),
                theme.name)
        }
    }

    /// A guide is there to be seen and never to be read: on every built-in it stands off the page,
    /// and less than the theme's comments do.
    func testEveryBuiltInGuideIsVisibleAndQuieterThanItsComments() {
        for theme in BuiltInThemes.all {
            let guide = contrast(theme.resolvedIndentGuide, theme.background)
            XCTAssertGreaterThanOrEqual(guide, 1.1, "\(theme.name): the guide is lost in the page")
            XCTAssertLessThan(guide, contrast(theme.comment, theme.background), "\(theme.name): the guide is louder than a comment")
        }
    }

    /// The overlay is the guide colour for drawing over anything: laid over the page at its opacity it
    /// gives the guide colour back, and it is the most transparent colour that does.
    func testTheGuideOverlayGivesTheGuideColourOverThePage() throws {
        for theme in BuiltInThemes.all {
            let overlay = theme.indentGuideOverlay
            XCTAssertGreaterThan(overlay.opacity, 0, theme.name)
            XCTAssertLessThanOrEqual(overlay.opacity, 1, theme.name)
            let laid = try XCTUnwrap(ThemePalette.blendHex(theme.background, toward: overlay.hex, fraction: overlay.opacity))
            let got = rgb(laid), want = rgb(theme.resolvedIndentGuide)
            XCTAssertLessThanOrEqual(
                max(abs(got.r - want.r), abs(got.g - want.g), abs(got.b - want.b)) * 255, 1.0,
                "\(theme.name): \(laid) for \(theme.resolvedIndentGuide)")
        }
        XCTAssertEqual(ThemePalette.overlay(producing: "#808080", over: "#000000"), ThemeOverlay(hex: "#FFFFFF", opacity: 128.0 / 255))
        XCTAssertEqual(
            ThemePalette.overlay(producing: "#E6E6E6", over: "#FFFFFF"), ThemeOverlay(hex: "#000000", opacity: 25.0 / 255),
            "a darker line on a light page")
        let oneDark = try XCTUnwrap(ThemePalette.overlay(producing: "#3B4048", over: "#282C34"))
        XCTAssertEqual(oneDark.opacity, 20.0 / 203, accuracy: 0.0001, "what the blue channel needs, the furthest pushed")
        XCTAssertEqual(oneDark.hex, "#E9F7FF")
        XCTAssertEqual(ThemePalette.overlay(producing: "#123456", over: "#123456")?.opacity, 0, "the page's own colour is no line")
        XCTAssertNil(ThemePalette.overlay(producing: "red", over: "#000000"))
    }

    /// The terminal colours designed for Sidewatch's own themes (not copied from an upstream): every
    /// coloured slot, normal and bright, reads at 4.5:1 or more on the theme's background, and no two
    /// of the six normal hues are the same colour.
    func testDesignedTerminalColoursAreLegibleAndDistinct() {
        let designed = [
            "Blackout", "Carbon", "Synthwave", "Neon", "Foundry", "Frost", "Foundry Light", "Clay Dark",
        ]
        for name in designed {
            let t = try! XCTUnwrap(BuiltInThemes.all.first { $0.name == name })
            let a = t.resolvedANSI.indexed
            for i in [1, 2, 3, 4, 5, 6, 9, 10, 11, 12, 13, 14] {
                XCTAssertGreaterThanOrEqual(contrast(a[i], t.background), 4.5, "\(name) ANSI \(i) = \(a[i]) is illegible")
            }
            XCTAssertEqual(Set(a[1...6].map { $0.uppercased() }).count, 6, "\(name) repeats a colour among its six hues")
        }
    }

    // MARK: - Windshield — the signature theme's design invariants
    //
    // These encode the thesis: GREYSCALE SYNTAX, FULL-COLOUR SIGNAL. They exist
    // to fail loudly if someone later "improves" the theme by saturating the
    // code or muting the terminal — which would quietly delete the whole point.

    private var windshields: [ThemePalette] { [BuiltInThemes.windshieldDark, BuiltInThemes.windshieldLight] }

    /// Syntax must be greyscale: hue is removed as a channel so that the diff
    /// and git colours are the only chroma on screen.
    func testWindshieldSyntaxIsGreyscale() {
        for t in windshields {
            for (role, hex) in syntaxRoles(t) {
                XCTAssertLessThanOrEqual(
                    spread(hex), 12,
                    "\(t.name).\(role) = \(hex) is not greyscale — the theme's premise is that "
                        + "syntax carries no hue; colour belongs to the diff/git/terminal signal only")
            }
            for (role, hex) in [
                ("background", t.background), ("selection", t.selection),
                ("gutterText", t.gutterText), ("cursor", t.cursor),
            ] {
                XCTAssertLessThanOrEqual(spread(hex), 12, "\(t.name).\(role) must stay greyscale")
            }
        }
    }

    /// …and signal must NOT be greyscale. The accent is this app's git-*modified*
    /// colour, and ANSI red/green are how an agent says "error" / "passed".
    func testWindshieldSignalKeepsItsColour() {
        for t in windshields {
            XCTAssertGreaterThan(
                spread(t.accent), 60,
                "\(t.name).accent is the git-modified signal — it must stay saturated")
            let ansi = t.resolvedANSI
            for (slot, hex) in [
                ("red", ansi.red), ("green", ansi.green), ("blue", ansi.blue),
                ("magenta", ansi.magenta), ("cyan", ansi.cyan),
                ("brightRed", ansi.brightRed), ("brightGreen", ansi.brightGreen),
            ] {
                XCTAssertGreaterThan(
                    spread(hex), 60,
                    "\(t.name) ANSI \(slot) = \(hex) must stay saturated — the "
                        + "terminal's colour carries meaning the editor's doesn't")
            }
        }
    }

    /// The accent is the git-*modified* colour, while *added* and *deleted* are
    /// fixed green/red in the app. Its hue must stay far from both or the three
    /// git states become confusable.
    func testWindshieldAccentIsFarFromTheDiffHues() {
        func hue(_ hex: String) -> Double {
            let c = rgb(hex)
            let (r, g, b) = (c.r / 255, c.g / 255, c.b / 255)
            let mx = max(r, g, b), mn = min(r, g, b), d = mx - mn
            guard d > 0 else { return 0 }
            let h: Double
            if mx == r {
                h = ((g - b) / d).truncatingRemainder(dividingBy: 6)
            } else if mx == g {
                h = (b - r) / d + 2
            } else {
                h = (r - g) / d + 4
            }
            return (h * 60 + 360).truncatingRemainder(dividingBy: 360)
        }
        func dist(_ a: Double, _ b: Double) -> Double {
            let d = abs(a - b).truncatingRemainder(dividingBy: 360)
            return min(d, 360 - d)
        }
        let addGreen = hue("#3DB554"), deleteRed = hue("#F24F4A")
        for t in windshields {
            let a = hue(t.accent)
            XCTAssertGreaterThan(dist(a, addGreen), 90, "\(t.name) accent too near the add-green")
            XCTAssertGreaterThan(dist(a, deleteRed), 90, "\(t.name) accent too near the delete-red")
        }
    }

    /// Greyscale removes hue as a redundant cue, so luminance alone must carry
    /// legibility: every syntax tier — comments included — clears 4.5:1.
    func testWindshieldContrastFloors() {
        for t in windshields {
            for (role, hex) in syntaxRoles(t) {
                XCTAssertGreaterThanOrEqual(
                    contrast(hex, t.background), 4.5,
                    "\(t.name).\(role) falls below 4.5:1 — with no hue to lean on, it becomes unreadable")
            }
            // The gutter must recede below the comment tier but stay legible.
            let gutter = contrast(t.gutterText, t.gutterBackground)
            XCTAssertGreaterThan(gutter, 3.0, "\(t.name) gutter text is illegible")
            XCTAssertLessThan(
                gutter, contrast(t.comment, t.background),
                "\(t.name) gutter must not out-shout the code")
            // Selection must not swallow the caret.
            XCTAssertGreaterThan(
                contrast(t.cursor, t.selection), 4.5,
                "\(t.name) selection swallows the cursor")
            XCTAssertGreaterThan(
                contrast(t.foreground, t.selection), 4.5,
                "\(t.name) selected text is unreadable")
        }
    }

    /// Every ANSI slot legible on the theme's own background — including the
    /// light variant, where the usual "brights are lighter" convention fails.
    /// ANSI black is exempt: slot 0 is a background/block colour by convention.
    func testWindshieldANSIIsLegible() {
        for t in windshields {
            let ansi = t.resolvedANSI
            for (i, hex) in ansi.indexed.enumerated() where i != 0 {
                XCTAssertGreaterThanOrEqual(
                    contrast(hex, t.background), 4.5,
                    "\(t.name) ANSI \(i) = \(hex) is not legible on \(t.background)")
            }
        }
    }

    /// The terminal and the editor speak one vocabulary: a failing test's red is
    /// literally the same red as a deleted line, and a passing test's green the
    /// same green as an added one.
    func testWindshieldANSIMatchesTheAppsDiffConstants() {
        let ansi = BuiltInThemes.windshieldDark.resolvedANSI
        XCTAssertEqual(ansi.green.uppercased(), "#3DB554")  // GitStatusMap added
        XCTAssertEqual(ansi.red.uppercased(), "#F24F4A")  // GitStatusMap deleted
        XCTAssertEqual(
            ansi.magenta.uppercased(),
            BuiltInThemes.windshieldDark.accent.uppercased())
    }

    /// On a light background "bright" must mean *more contrast*, not more
    /// luminance — the conventional lightening walks brights into the page.
    func testWindshieldLightBrightsAreDarkerThanTheirNormals() {
        let t = BuiltInThemes.windshieldLight
        let a = t.resolvedANSI
        for (normal, bright, slot) in [
            (a.red, a.brightRed, "red"), (a.green, a.brightGreen, "green"),
            (a.yellow, a.brightYellow, "yellow"), (a.blue, a.brightBlue, "blue"),
            (a.magenta, a.brightMagenta, "magenta"), (a.cyan, a.brightCyan, "cyan"),
        ] {
            XCTAssertGreaterThan(
                contrast(bright, t.background), contrast(normal, t.background),
                "light ANSI bright\(slot) must out-contrast \(slot), not out-lighten it")
        }
        // Bright black stays the dimmest slot, so dimmed output still reads dim.
        XCTAssertLessThan(contrast(a.brightBlack, t.background), contrast(a.white, t.background))
    }
}
