//
//  ThemeFileScanner.swift
//  ThemeModel
//
//  Walks a theme file's text for its top-level `"key": "value"` pairs, whether or not it is valid JSON yet.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// Reads the `"key": "value"` pairs at the top level of a JSON object by walking its characters, so a file
/// somebody is half way through typing still answers for every pair that is whole. A string with no closing
/// quote ends at its line's end; comments (`//`, `/* */`) are skipped; nested objects and arrays are passed over.
struct ThemeFileScanner {
    private let units: [UInt16]
    private var index = 0
    private var depth = 0

    private static let quote: UInt16 = 0x22
    private static let backslash: UInt16 = 0x5C
    private static let slash: UInt16 = 0x2F
    private static let star: UInt16 = 0x2A
    private static let colon: UInt16 = 0x3A

    init(_ text: String) { units = Array(text.utf16) }

    /// Every top-level pair whose value is a string, in the order written.
    mutating func entries() -> [ThemeFileEntry] {
        var found: [ThemeFileEntry] = []
        while index < units.count {
            let unit = units[index]
            if unit == Self.quote {
                if let entry = pair() { found.append(entry) }
            } else if unit == Self.slash, skipComment() {
                continue
            } else {
                if unit == 0x7B || unit == 0x5B { depth += 1 }  // { [
                if unit == 0x7D || unit == 0x5D { depth = max(0, depth - 1) }  // } ]
                index += 1
            }
        }
        return found
    }

    /// Reads the string at `index`; when it is a top-level key followed by a string value, both as an entry.
    private mutating func pair() -> ThemeFileEntry? {
        let keyRange = string()
        guard depth == 1 else { return nil }
        let afterKey = index
        skipSpace()
        guard index < units.count, units[index] == Self.colon else { index = afterKey; return nil }
        index += 1
        skipSpace()
        guard index < units.count, units[index] == Self.quote else { return nil }
        let valueRange = string()
        return ThemeFileEntry(key: text(keyRange), value: text(valueRange), keyRange: keyRange, valueRange: valueRange)
    }

    /// Consumes the string whose opening quote is at `index`; the range of what is between its quotes.
    private mutating func string() -> NSRange {
        index += 1
        let start = index
        while index < units.count {
            let unit = units[index]
            if unit == Self.backslash, index + 1 < units.count, !Self.isLineBreak(units[index + 1]) {
                index += 2
            } else if unit == Self.quote {
                index += 1
                return NSRange(location: start, length: index - 1 - start)
            } else if Self.isLineBreak(unit) {
                break
            } else {
                index += 1
            }
        }
        return NSRange(location: start, length: index - start)
    }

    private mutating func skipSpace() {
        while index < units.count, units[index] == 0x20 || units[index] == 0x09 || Self.isLineBreak(units[index]) { index += 1 }
    }

    /// Passes a `//` or `/* */` comment at `index`; false when the slash starts neither.
    private mutating func skipComment() -> Bool {
        guard index + 1 < units.count else { return false }
        if units[index + 1] == Self.slash {
            while index < units.count, !Self.isLineBreak(units[index]) { index += 1 }
            return true
        }
        guard units[index + 1] == Self.star else { return false }
        index += 2
        while index < units.count, !(units[index] == Self.star && index + 1 < units.count && units[index + 1] == Self.slash) { index += 1 }
        index = min(units.count, index + 2)
        return true
    }

    private func text(_ range: NSRange) -> String {
        String(decoding: units[range.location..<range.location + range.length], as: UTF16.self)
    }

    private static func isLineBreak(_ unit: UInt16) -> Bool { unit == 0x0A || unit == 0x0D }
}
