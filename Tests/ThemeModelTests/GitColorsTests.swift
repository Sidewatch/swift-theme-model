//
//  GitColorsTests.swift
//  ThemeModelTests
//
//  The colours of git's added, modified and deleted lines: optional, derived apart, imported from the
//  gutter colours a VS Code theme sets, and set by every built-in.
//
//  Created by David Sherlock on 12/1/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class GitColorsTests: XCTestCase {
    /// One Dark with none of its git colours set, wearing `accent`.
    private func bare(accent: String, appearance: String = "dark") -> ThemePalette {
        var p = BuiltInThemes.oneDark
        p.gitAdded = nil; p.gitModified = nil; p.gitDeleted = nil
        p.accent = accent; p.appearance = appearance
        return p
    }

    /// The colours are optional: a palette written before they existed decodes and derives them; one
    /// that sets them keeps them through the encoder.
    func testGitColoursAreOptionalAndRoundTrip() throws {
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(bare(accent: "#61AFEF"))) as? [String: Any])
        for key in ["gitAdded", "gitModified", "gitDeleted"] { json[key] = nil }
        let old = try JSONDecoder().decode(ThemePalette.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(old.gitAdded); XCTAssertNil(old.gitModified); XCTAssertNil(old.gitDeleted)
        XCTAssertEqual(old.resolvedGitAdded, "#3DB554")
        XCTAssertEqual(old.resolvedGitModified, "#61AFEF", "a blue accent stays the modified colour")
        XCTAssertEqual(old.resolvedGitDeleted, "#F24F4A")

        json["gitAdded"] = "#00AA00"; json["gitModified"] = "#0000AA"; json["gitDeleted"] = "#AA0000"
        let set = try JSONDecoder().decode(ThemePalette.self, from: JSONSerialization.data(withJSONObject: json))
        let again = try JSONDecoder().decode(ThemePalette.self, from: JSONEncoder().encode(set))
        XCTAssertEqual([again.resolvedGitAdded, again.resolvedGitModified, again.resolvedGitDeleted], ["#00AA00", "#0000AA", "#AA0000"])
    }

    /// A palette with no modified colour wears its accent, unless the accent looks like the added green
    /// or the deleted red: then VS Code's modified blue for its appearance.
    func testTheDerivedModifiedColourStaysApartFromAddedAndDeleted() {
        XCTAssertEqual(bare(accent: "#61AFEF").resolvedGitModified, "#61AFEF", "One Dark's blue")
        XCTAssertEqual(bare(accent: "#3DE86A").resolvedGitModified, "#1B81A8", "Neon's green reads as added")
        XCTAssertEqual(bare(accent: "#FF3B5C").resolvedGitModified, "#1B81A8", "a red accent reads as deleted")
        XCTAssertEqual(bare(accent: "#D97757").resolvedGitModified, "#1B81A8", "Clay's coral reads as deleted")
        XCTAssertEqual(bare(accent: "#FF3B5C", appearance: "light").resolvedGitModified, "#2090D3", "a light palette's blue")
        XCTAssertEqual(bare(accent: "#FE8019").resolvedGitModified, "#FE8019", "Gruvbox's orange stands far enough from the red")
        var own = bare(accent: "#3DE86A"); own.gitModified = "#E2C08D"
        XCTAssertEqual(own.resolvedGitModified, "#E2C08D", "a palette's own colour is never second-guessed")
        var custom = bare(accent: "#3DE86A"); custom.gitAdded = "#B0B0FF"
        XCTAssertEqual(custom.resolvedGitModified, "#3DE86A", "apart from the palette's own added colour, not the default")
    }

    /// The importer reads each colour from the theme's file-name colour, made to be read as text, else its
    /// change bar, an alpha laid over the page; a theme that sets neither leaves it to the palette.
    func testTheImporterReadsFileNameColoursThenChangeBars() throws {
        func palette(_ extra: [String: String]) throws -> ThemePalette {
            var colors = ["editor.background": "#101010", "editor.foreground": "#F0F0F0"]
            colors.merge(extra) { _, new in new }
            let data = try JSONSerialization.data(withJSONObject: ["name": "G", "type": "dark", "colors": colors])
            return try XCTUnwrap(VSCodeThemeImporter.palette(from: data, fallbackName: "x"))
        }
        let both = try palette([
            "gitDecoration.addedResourceForeground": "#81B88B", "editorGutter.addedBackground": "#587C0C",
            "gitDecoration.modifiedResourceForeground": "#E2C08D", "editorGutter.modifiedBackground": "#0C7D9D",
            "editorGutter.deletedBackground": "#94151B",
        ])
        XCTAssertEqual(both.gitAdded, "#81B88B", "the file-name colour first")
        XCTAssertEqual(both.gitModified, "#E2C08D")
        XCTAssertEqual(both.gitDeleted, "#94151B", "no file-name colour: the change bar")
        XCTAssertEqual(try palette(["editorGutter.modifiedBackground": "#ffffff80"]).gitModified, "#888888", "half-white over #101010")
        let none = try palette([:])
        XCTAssertNil(none.gitAdded); XCTAssertNil(none.gitModified); XCTAssertNil(none.gitDeleted)
        XCTAssertNil(try palette(["gitDecoration.addedResourceForeground": "green"]).gitAdded)
    }

    /// The colours each published theme's own VS Code file gives, as written there (an alpha included): its
    /// file-name colour, else its change bar. Monokai and VS Code Dark+ and Light+ set neither; One Dark
    /// keeps its blue over One Dark Pro's khaki-gold. Two are the authors' colour with the file-name alpha dropped
    /// or, for Tokyo Night's deleted, their diff red: a diff's whole lines wear these, and the file-name colour read
    /// under 3 to 1 as a line (Everforest Dark's three at a0, Tokyo Night's #914c54).
    private var authorsColours: [(ThemePalette, String, String, String)] {
        [
            (BuiltInThemes.aura, "#61ffca", "#ffca85", "#ff6767"),
            (BuiltInThemes.ayu, "#7fd962cc", "#73b8ffb3", "#f26d78b3"),
            (BuiltInThemes.catppuccin, "#a6e3a1", "#f9e2af", "#f38ba8"),
            (BuiltInThemes.catppuccinLatte, "#40a02b", "#df8e1d", "#d20f39"),
            (BuiltInThemes.dracula, "#50FA7B80", "#8BE9FD", "#FF5555"),
            (BuiltInThemes.everforestDark, "#a7c080", "#7fbbb3", "#e67e80"),
            (BuiltInThemes.flexokiDark, "#879A39", "#3AA99F", "#D14D41"),
            (BuiltInThemes.githubDark, "#3fb950", "#d29922", "#f85149"),
            (BuiltInThemes.githubLight, "#1a7f37", "#9a6700", "#cf222e"),
            (BuiltInThemes.houston, "#4bf3c8", "#ffd493", "#f4587e"),
            (BuiltInThemes.nord, "#a3be8c", "#ebcb8b", "#bf616a"),
            (BuiltInThemes.poimandres, "#5fb3a1", "#ADD7FF", "#d0679d"),
            (BuiltInThemes.rosePine, "#9ccfd8", "#ebbcba", "#908caa"),
            (BuiltInThemes.tokyoNight, "#449dab", "#6183bb", "#db4b4b"),
            (BuiltInThemes.tokyoNightLight, "#166775", "#2959aa", "#914c54"),
            (BuiltInThemes.vitesseDark, "#4d9375", "#6394bf", "#cb7676"),
            (BuiltInThemes.vitesseLight, "#1e754f", "#296aa3", "#ab5959"),
        ]
    }

    /// A published theme wears its authors' git colours, laid over its own page.
    func testPublishedBuiltInsWearTheirAuthorsGitColours() {
        XCTAssertEqual(authorsColours.count, 17)
        for (theme, added, modified, deleted) in authorsColours {
            let laid = [added, modified, deleted].map { VSCodeThemeImporter.hex6($0, over: theme.background)?.uppercased() }
            XCTAssertEqual([theme.gitAdded, theme.gitModified, theme.gitDeleted], laid, theme.name)
        }
    }

    /// Every other built-in writes out what a palette with none derives, so its colours are what the app
    /// draws for a saved palette without them; but Clay Dark, whose clay accent is too near the delete red to
    /// mark a modified file, and whose derived fallback is a blue its chrome deliberately leaves out: its
    /// modified files are amber, chosen for it.
    func testTheOtherBuiltInsWriteOutTheDerivedGitColours() {
        let published = Set(authorsColours.map(\.0.name))
        let chosen: Set<String> = FriendDesignedThemes.names.union(["Clay Dark"])
        let others = BuiltInThemes.all.filter { !published.contains($0.name) && !chosen.contains($0.name) }
        XCTAssertEqual(others.count, BuiltInThemes.all.count - 17 - chosen.count)
        XCTAssertEqual(
            [BuiltInThemes.clayDark.gitAdded, BuiltInThemes.clayDark.gitModified, BuiltInThemes.clayDark.gitDeleted],
            [BuiltInThemes.clayDark.resolvedGitAdded, "#D9A54A", BuiltInThemes.clayDark.resolvedGitDeleted])
        XCTAssertNotEqual(BuiltInThemes.clayDark.derivedGitModified, BuiltInThemes.clayDark.accent, "the clay is not the modified colour")
        for theme in others {
            var bare = theme
            bare.gitAdded = nil; bare.gitModified = nil; bare.gitDeleted = nil
            XCTAssertEqual(
                [theme.gitAdded, theme.gitModified, theme.gitDeleted],
                [bare.resolvedGitAdded, bare.resolvedGitModified, bare.resolvedGitDeleted], theme.name)
        }
        XCTAssertEqual(BuiltInThemes.oneDark.gitModified, "#61AFEF", "One Dark keeps its blue")
    }

    /// On every built-in the three colours stay apart: never one that reads as another at a glance.
    /// The closest pair is an author's own choice (Nord's added and modified, about 18.8).
    func testEveryBuiltInKeepsItsThreeGitColoursApart() {
        for theme in BuiltInThemes.all {
            let colours = [theme.resolvedGitAdded, theme.resolvedGitModified, theme.resolvedGitDeleted]
            for (i, j) in [(0, 1), (1, 2), (0, 2)] {
                let difference = ColorDifference.ciede2000(colours[i], colours[j]) ?? 0
                XCTAssertGreaterThanOrEqual(difference, 14, "\(theme.name): \(colours[i]) and \(colours[j])")
            }
        }
    }
}
