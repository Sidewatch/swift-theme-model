//
//  ThemeColorKeyTests.swift
//  ThemeModelTests
//
//  The list of colour keys against the palette's own: none missing, each read, written and resolved by name.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class ThemeColorKeyTests: XCTestCase {
    /// A palette with a different colour under every key: `#0000NN`, NN the key's place in the list.
    private func numbered() -> ThemePalette {
        var palette = BuiltInThemes.carbon
        for (index, key) in ThemeColorKey.allCases.enumerated() { palette.setHex(String(format: "#0000%02X", index), for: key) }
        return palette
    }

    func testTheKeysAreExactlyTheColoursAPaletteWrites() throws {
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: JSONEncoder().encode(numbered())) as? [String: String])
        XCTAssertEqual(Set(object.keys).subtracting(["name", "appearance"]), Set(ThemeColorKey.allCases.map(\.rawValue)))
        for (index, key) in ThemeColorKey.allCases.enumerated() {
            XCTAssertEqual(object[key.rawValue], String(format: "#0000%02X", index), key.rawValue)
            XCTAssertEqual(numbered().hex(for: key), String(format: "#0000%02X", index), key.rawValue)
        }
    }

    func testRequiredKeysAreTheOnesTheDecoderInsistsOn() throws {
        XCTAssertEqual(ThemeColorKey.required.count, 24)
        XCTAssertEqual(ThemeColorKey.ansi.count, 16)
        let data = try JSONEncoder().encode(numbered())
        for key in ThemeColorKey.allCases {
            var object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: String])
            object[key.rawValue] = nil
            let decoded = try? JSONDecoder().decode(ThemePalette.self, from: JSONSerialization.data(withJSONObject: object))
            XCTAssertEqual(decoded == nil, key.isRequired, key.rawValue)
        }
    }

    func testAKeyLeftOutResolvesAsThePalettesOwnDerivationDoes() {
        var bare = numbered()
        for key in ThemeColorKey.allCases where !key.isRequired { bare.setHex(nil, for: key) }
        bare.setHex(nil, for: .background)
        XCTAssertEqual(bare.background, numbered().background, "a required colour is never unset")
        XCTAssertEqual(bare.resolvedHex(for: .identifier), bare.resolvedIdentifier)
        XCTAssertEqual(bare.resolvedHex(for: .indentGuide), bare.resolvedIndentGuide)
        XCTAssertEqual(bare.resolvedHex(for: .activeIndentGuide), bare.resolvedActiveIndentGuide)
        XCTAssertEqual(bare.resolvedHex(for: .gitModified), bare.resolvedGitModified)
        XCTAssertEqual(bare.resolvedHex(for: .buttonForeground), bare.resolvedButtonForeground)
        XCTAssertEqual(bare.resolvedHex(for: .secondaryButtonBackground), bare.resolvedSecondaryButtonBackground)
        XCTAssertEqual(bare.resolvedHex(for: .selectionText), bare.foreground)
        XCTAssertEqual(ThemeColorKey.ansi.map(bare.resolvedHex(for:)), bare.resolvedANSI.indexed)
        for key in ThemeColorKey.allCases { XCTAssertFalse(key.summary.isEmpty) }
    }
}
