//
//  UnusedTextTests.swift
//  ThemeModelTests
//
//  A name nothing uses: faded, and still readable.
//
//  Created by David Sherlock on 12/15/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class UnusedTextTests: XCTestCase {
    func testItReadsAndLooksFadedInEveryBuiltIn() throws {
        for palette in BuiltInThemes.all {
            let faded = palette.unusedText
            let overPage = try XCTUnwrap(ContrastRatio.between(faded, palette.background))
            let text = try XCTUnwrap(ContrastRatio.between(palette.foreground, palette.background))
            XCTAssertGreaterThanOrEqual(overPage, min(3, text / 1.5), "\(palette.name): \(faded) can be read")
            let fromText = try XCTUnwrap(ContrastRatio.between(faded, palette.foreground))
            XCTAssertGreaterThanOrEqual(fromText, 1.45, "\(palette.name): \(faded) is not the text's \(palette.foreground)")
        }
    }

    func testItIsHalfwayIntoThePageWhereThatReads() {
        var palette = BuiltInThemes.all[0]
        palette.foreground = "#FFFFFF"
        palette.background = "#000000"
        XCTAssertEqual(palette.unusedText, "#808080")
    }

    func testDimTextIsFadedLess() throws {
        var palette = BuiltInThemes.all[0]
        palette.background = "#000000"
        for text in ["#808080", "#606060"] {
            palette.foreground = text
            let own = try XCTUnwrap(ContrastRatio.between(text, palette.background))
            let least = min(3, own / 1.5)
            let faded = try XCTUnwrap(ContrastRatio.between(palette.unusedText, palette.background))
            XCTAssertGreaterThanOrEqual(faded, least, text)
            XCTAssertLessThan(faded, least + 0.2, "\(text): no less faded than it has to be")
        }
        palette.foreground = "#FFF"
        XCTAssertEqual(palette.unusedText, "#FFF", "a colour that is not six digits is left alone")
    }
}
