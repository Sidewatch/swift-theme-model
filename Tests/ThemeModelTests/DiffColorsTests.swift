//
//  DiffColorsTests.swift
//  ThemeModelTests
//
//  The colours of a diff's lines: the palette's git colours, readable as a whole line of text in every
//  built-in.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class DiffColorsTests: XCTestCase {
    /// The page behind a diff line of `colour`: the palette's background under the line's tint.
    private func tint(_ colour: String, in palette: ThemePalette) throws -> String {
        try XCTUnwrap(ThemePalette.blendHex(palette.background, toward: colour, fraction: ThemePalette.diffLineTint))
    }

    /// A colour's hue in degrees, 0 to 360.
    private func hue(_ hex: String) throws -> Double {
        let c = try XCTUnwrap(ThemePalette.channels(hex)).map { $0 / 255 }
        let high = c.max()!, low = c.min()!
        guard high > low else { return 0 }
        let span = high - low
        let sixth =
            high == c[0]
            ? ((c[1] - c[2]) / span).truncatingRemainder(dividingBy: 6) : high == c[1] ? (c[2] - c[0]) / span + 2 : (c[0] - c[1]) / span + 4
        return (sixth * 60 + 360).truncatingRemainder(dividingBy: 360)
    }

    private func named(_ name: String) throws -> ThemePalette {
        try XCTUnwrap(BuiltInThemes.all.first { $0.name == name }, name)
    }

    func testADiffWearsThePalettesOwnGitColours() throws {
        var palette = BuiltInThemes.oneDark
        XCTAssertEqual(palette.diffAddedText, palette.resolvedGitAdded)
        XCTAssertEqual(palette.diffRemovedText, palette.resolvedGitDeleted)
        palette.gitAdded = "#2FC7C7"; palette.gitDeleted = "#D96BE0"
        XCTAssertEqual(palette.diffAddedText, "#2FC7C7", "a teal that reads is the diff's added text as written")
        XCTAssertEqual(palette.diffRemovedText, "#D96BE0")
        palette.gitAdded = nil; palette.gitDeleted = nil
        XCTAssertEqual(palette.diffAddedText, ThemePalette.defaultGitAdded, "with none set: the green and red a palette derives")
        XCTAssertEqual(palette.diffRemovedText, ThemePalette.defaultGitDeleted)
    }

    func testDiffTextReadsOverItsTintInEveryBuiltIn() throws {
        var moved = 0
        for palette in BuiltInThemes.all {
            for (text, git) in [(palette.diffAddedText, palette.resolvedGitAdded), (palette.diffRemovedText, palette.resolvedGitDeleted)] {
                let behind = try tint(git, in: palette)
                let contrast = try XCTUnwrap(ContrastRatio.between(text, behind))
                XCTAssertGreaterThanOrEqual(contrast, ThemePalette.minimumDiffTextContrast, "\(palette.name) \(git) as \(text)")
                let asWritten = try XCTUnwrap(ContrastRatio.between(git, behind))
                if asWritten >= ThemePalette.minimumDiffTextContrast {
                    XCTAssertEqual(text, git, "\(palette.name): a colour that reads is left as the theme wrote it")
                } else {
                    moved += 1
                    XCTAssertLessThan(abs(try hue(text) - hue(git)), 3, "\(palette.name): \(git) as \(text) keeps its hue")
                }
            }
        }
        XCTAssertGreaterThan(moved, 0, "some built-in's git colour is too dim for a line of text, or this proves nothing")
    }

    func testADimColourMovesTheFewestStepsAwayFromThePage() throws {
        // A light page, a pale green (a theme's file-name green at 63% over its cream): darker, and no darker
        // than it must be.
        var light = try named("Everforest Light")
        light.gitAdded = "#B7C155"
        let green = light.resolvedGitAdded
        let text = light.diffAddedText
        XCTAssertNotEqual(text, green)
        let behind = try tint(green, in: light)
        for (from, to) in zip(try XCTUnwrap(ThemePalette.channels(green)), try XCTUnwrap(ThemePalette.channels(text))) {
            XCTAssertLessThanOrEqual(to, from, "toward black on a light page")
        }
        let steps = try XCTUnwrap((1...64).first { ThemePalette.blendHex(green, toward: "#000000", fraction: Double($0) / 64) == text })
        let oneLess = try XCTUnwrap(ThemePalette.blendHex(green, toward: "#000000", fraction: Double(steps - 1) / 64))
        XCTAssertLessThan(
            try XCTUnwrap(ContrastRatio.between(oneLess, behind)), ThemePalette.minimumDiffTextContrast, "one step fewer does not read")

        // A dark page, a dim red (a file-name red at 56% over a near-black page): lighter.
        var dark = try named("Night Owl")
        dark.gitDeleted = "#87383E"
        let red = dark.resolvedGitDeleted
        XCTAssertNotEqual(dark.diffRemovedText, red)
        for (from, to) in zip(try XCTUnwrap(ThemePalette.channels(red)), try XCTUnwrap(ThemePalette.channels(dark.diffRemovedText))) {
            XCTAssertGreaterThanOrEqual(to, from, "toward white on a dark page")
        }
    }

    func testAColourThatIsNotOneIsLeftAlone() {
        var palette = BuiltInThemes.oneDark
        palette.gitAdded = "#3DB"
        XCTAssertEqual(palette.diffAddedText, "#3DB")
        palette.gitDeleted = "tomato"
        XCTAssertEqual(palette.diffRemovedText, "tomato")
        // The page's own colour: the first grey that reads at 3 to 1 over black, 23 sixty-fourths toward white.
        XCTAssertEqual(ThemePalette.diffText("#000000", on: "#000000"), "#5C5C5C")
    }
}
