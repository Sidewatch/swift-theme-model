//
//  BuiltInThemesListingTests.swift
//  ThemeModelTests
//
//  The picker's list: one theme per name, a person's own first.
//
//  Created by David Sherlock on 12/12/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class BuiltInThemesListingTests: XCTestCase {
    func testAPersonsThemeReplacesTheBuiltInOfItsName() {
        var mine = BuiltInThemes.clay
        mine.background = "#000000"
        let listed = BuiltInThemes.listing(with: [mine])
        XCTAssertEqual(listed.filter { $0.name == "Clay" }.count, 1)
        XCTAssertEqual(listed.first { $0.name == "Clay" }?.background, "#000000")
        XCTAssertEqual(listed.count, BuiltInThemes.all.count)
    }

    func testTwoOfYourOwnWithOneNameShowOnce() {
        var first = BuiltInThemes.clay
        first.name = "Mine"
        var second = first
        second.background = "#FFFFFF"
        let listed = BuiltInThemes.listing(with: [first, second])
        XCTAssertEqual(listed.filter { $0.name == "Mine" }.map(\.background), [first.background])
        XCTAssertEqual(listed.count, BuiltInThemes.all.count + 1)
    }

    func testTheListIsSortedByName() {
        let names = BuiltInThemes.listing(with: []).map(\.name)
        XCTAssertEqual(names, names.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending })
    }
}
