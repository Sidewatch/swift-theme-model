//
//  ThirdPartyNoticesTests.swift
//  ThemeModelTests
//
//  Every built-in palette is either credited to its upstream or listed as this package's own.
//
//  Created by David Sherlock on 12/11/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class ThirdPartyNoticesTests: XCTestCase {
    /// `THIRD-PARTY-NOTICES.md`, at the package's root.
    private func notices() throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent("THIRD-PARTY-NOTICES.md"), encoding: .utf8)
    }

    /// The cells of each row of the tables under `heading`, the header and its rule left out.
    private func rows(under heading: String, in text: String) -> [[String]] {
        guard let start = text.range(of: "## \(heading)\n") else { return [] }
        let section = text[start.upperBound...].components(separatedBy: "\n## ")[0]
        return section.components(separatedBy: "\n").filter { $0.hasPrefix("| ") }.dropFirst().map { line in
            line.dropFirst(2).components(separatedBy: " | ").map { $0.trimmingCharacters(in: CharacterSet(charactersIn: " |")) }
        }
    }

    /// The palettes a table's rows name in their first cell.
    private func palettes(_ rows: [[String]]) -> [String] {
        rows.flatMap { $0[0].components(separatedBy: ", ") }
    }

    /// The palettes listed as designed for this package.
    private func originals(in text: String) -> [String] {
        guard let start = text.range(of: "## Designed for this package\n\n") else { return [] }
        let list = text[start.upperBound...].components(separatedBy: "\n\n")[0]
        return list.replacingOccurrences(of: "\n", with: " ").components(separatedBy: ", ").map {
            $0.trimmingCharacters(in: CharacterSet(charactersIn: " ."))
        }
    }

    /// A palette added to `BuiltInThemes` without a row or a place in the list fails here, and so does a row
    /// left behind for a palette that is gone.
    func testEveryBuiltInIsCreditedOrListedAsOursAndNeverBoth() throws {
        let text = try notices()
        let credited = Set(palettes(rows(under: "Schemes read from their own repositories", in: text)))
            .union(palettes(rows(under: "Schemes ported from Omarchy", in: text)))
        let ours = Set(originals(in: text))
        let builtIn = Set(BuiltInThemes.all.map(\.name))
        XCTAssertEqual(builtIn.subtracting(credited.union(ours)).sorted(), [], "in neither list")
        XCTAssertEqual(credited.union(ours).subtracting(builtIn).sorted(), [], "named, and not a built-in palette")
        XCTAssertEqual(credited.intersection(ours).sorted(), [], "credited and listed as ours")
        XCTAssertEqual(originals(in: text).count, ours.count, "a palette is listed as ours twice")
    }

    /// The counts the file opens with are the lists' own.
    func testTheCountsItOpensWithAreTheListsOwn() throws {
        let text = try notices()
        let credited = Set(palettes(rows(under: "Schemes read from their own repositories", in: text)))
            .union(palettes(rows(under: "Schemes ported from Omarchy", in: text)))
        XCTAssertTrue(text.contains("holds \(BuiltInThemes.all.count) palettes"), "the total")
        XCTAssertTrue(text.contains("\(originals(in: text).count) were designed for this package"), "our own")
        XCTAssertTrue(text.contains("the other \(credited.count) follow"), "the credited")
    }

    /// A row says where the scheme was read from, under what licence, and whose it is: no cell is left empty,
    /// and a licence is one this file gives the terms of.
    func testEveryRowNamesItsSourceItsLicenceAndItsNotice() throws {
        let text = try notices()
        let own = rows(under: "Schemes read from their own repositories", in: text)
        XCTAssertFalse(own.isEmpty)
        for row in own {
            XCTAssertEqual(row.count, 5, row[0])
            XCTAssertFalse(row.contains(""), row[0])
            XCTAssertTrue(["MIT", "MIT/X11"].contains(row[3]), "\(row[0]): \(row[3])")
        }
        let ported = rows(under: "Schemes ported from Omarchy", in: text)
        XCTAssertFalse(ported.isEmpty)
        for row in ported {
            XCTAssertEqual(row.count, 4, row[0])
            XCTAssertFalse(row.contains(""), row[0])
            XCTAssertTrue(row[2].contains("MIT") || row[2].contains("CC0 1.0"), "\(row[0]): \(row[2])")
        }
        XCTAssertTrue(text.contains("## The MIT License") && text.contains("## CC0 1.0"))
    }
}
