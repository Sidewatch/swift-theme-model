//
//  ColorDifferenceTests.swift
//  ThemeModelTests
//
//  CIEDE2000 against the published test data, and colours read into CIELAB.
//
//  Created by David Sherlock on 12/1/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class ColorDifferenceTests: XCTestCase {
    /// Pairs from Sharma, Wu and Dalal's CIEDE2000 test data ("The CIEDE2000 Color-Difference Formula:
    /// Implementation Notes, Supplementary Test Data, and Mathematical Observations", 2005), each with
    /// the difference published there: the hue wrap, a grey, a large lightness step and a near match.
    func testThePublishedTestPairs() {
        let pairs: [(ColorDifference.Lab, ColorDifference.Lab, Double)] = [
            ((50.0000, 2.6772, -79.7751), (50.0000, 0.0000, -82.7485), 2.0425),
            ((50.0000, 3.1571, -77.2803), (50.0000, 0.0000, -82.7485), 2.8615),
            ((50.0000, 0.0000, 0.0000), (50.0000, -1.0000, 2.0000), 2.3669),
            ((50.0000, 2.5000, 0.0000), (73.0000, 25.0000, -18.0000), 27.1492),
            ((60.2574, -34.0099, 36.2677), (60.4626, -34.1751, 39.4387), 1.2644),
        ]
        for (one, two, published) in pairs {
            XCTAssertEqual(ColorDifference.ciede2000(one, two), published, accuracy: 0.0001, "\(one) / \(two)")
            XCTAssertEqual(ColorDifference.ciede2000(two, one), published, accuracy: 0.0001, "symmetric")
        }
    }

    /// sRGB colours read into CIELAB (D65): white, black and the primaries' published values.
    func testHexColoursReadIntoLab() throws {
        func near(_ hex: String, _ want: ColorDifference.Lab, file: StaticString = #filePath, line: UInt = #line) throws {
            let got = try XCTUnwrap(ColorDifference.lab(hex), file: file, line: line)
            XCTAssertEqual(got.l, want.l, accuracy: 0.05, hex, file: file, line: line)
            XCTAssertEqual(got.a, want.a, accuracy: 0.05, hex, file: file, line: line)
            XCTAssertEqual(got.b, want.b, accuracy: 0.05, hex, file: file, line: line)
        }
        try near("#FFFFFF", (100, 0, 0))
        try near("#000000", (0, 0, 0))
        try near("#FF0000", (53.24, 80.09, 67.20))
        try near("#00FF00", (87.73, -86.18, 83.18))
        try near("#0000FF", (32.30, 79.19, -107.86))
        XCTAssertNil(ColorDifference.lab("green"))
        XCTAssertNil(ColorDifference.ciede2000("#000000", "nope"))
        XCTAssertEqual(ColorDifference.ciede2000("#3DB554", "#3DB554"), 0)
    }
}
