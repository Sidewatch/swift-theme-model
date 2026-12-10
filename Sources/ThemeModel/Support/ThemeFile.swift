//
//  ThemeFile.swift
//  ThemeModel
//
//  A theme file as text: whether a text is one, its colours while it is being typed, and where each one stands.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// A theme file read as TEXT rather than decoded, for an editor that shows the theme while it is being typed:
/// a file with a comma missing or a colour half written still answers for everything else.
public enum ThemeFile {
    /// A theme file is a few kilobytes; a text past this many bytes is not read.
    public static let sizeLimit = 65_536
    /// How many of the required colour keys a text must set at its top level to be taken for a theme file.
    public static let recognisedAt = 16

    /// The `"key": "value"` pairs at the top level of `text`, in the order written, valid JSON or not.
    public static func entries(in text: String) -> [ThemeFileEntry] {
        var scanner = ThemeFileScanner(text)
        return scanner.entries()
    }

    /// True when `text` is a theme file by what it holds: an object whose top level sets most of the colours
    /// every theme must set. Its name and where it is kept say nothing.
    public static func recognises(_ text: String) -> Bool {
        guard text.utf8.count <= sizeLimit else { return false }
        let keys = Set(entries(in: text).map(\.key))
        return ThemeColorKey.required.count { keys.contains($0.rawValue) } >= recognisedAt
    }

    /// True for a colour as a theme writes one: `#` and six hex digits, or eight with an alpha.
    public static func isColor(_ value: String) -> Bool {
        guard value.hasPrefix("#") else { return false }
        let digits = value.dropFirst()
        return (digits.count == 6 || digits.count == 8) && digits.allSatisfy(\.isHexDigit)
    }

    /// The theme `text` describes, laid over `base`: each colour the text writes whole replaces the base's; a
    /// required colour it leaves out, and any value that is not a colour yet, keeps the base's; an optional
    /// colour it leaves out is derived again. So the answer is always a whole palette, however broken the text.
    public static func palette(from text: String, over base: ThemePalette) -> ThemePalette {
        var values: [String: String] = [:]
        for entry in entries(in: text) { values[entry.key] = entry.value }
        var palette = base
        if let name = values["name"] { palette.name = name }
        if let appearance = values["appearance"]?.lowercased(), appearance == "dark" || appearance == "light" {
            palette.appearance = appearance
        }
        for key in ThemeColorKey.allCases {
            if let value = values[key.rawValue] {
                if isColor(value) { palette.setHex(value, for: key) }
            } else if !key.isRequired {
                palette.setHex(nil, for: key)
            }
        }
        return palette
    }

    /// Where `key`'s value stands in `text`, between its quotes; nil when the text does not set it. The last
    /// one wins, as it does when the file is decoded.
    public static func valueRange(of key: ThemeColorKey, in text: String) -> NSRange? {
        entries(in: text).last { $0.key == key.rawValue }?.valueRange
    }

    /// The key whose pair holds `location` (its key, its value or anything between them); nil elsewhere.
    public static func key(at location: Int, in text: String) -> ThemeColorKey? {
        let entry = entries(in: text).first { $0.keyRange.location - 1 <= location && location <= NSMaxRange($0.valueRange) + 1 }
        return entry.flatMap { ThemeColorKey(rawValue: $0.key) }
    }

    /// The edit that adds `key` with `hex` after the last pair of `text`, written the way that pair is (its
    /// indent, its spacing round the colon); nil when the text has no pair to follow.
    public static func adding(_ key: ThemeColorKey, hex: String, to text: String) -> ThemeFileEdit? {
        guard let last = entries(in: text).last else { return nil }
        let source = text as NSString
        let lineStart = source.lineRange(for: NSRange(location: last.keyRange.location, length: 0)).location
        let indent = source.substring(with: NSRange(location: lineStart, length: last.keyRange.location - 1 - lineStart))
        let between = NSRange(location: NSMaxRange(last.keyRange) + 1, length: last.valueRange.location - 2 - NSMaxRange(last.keyRange))
        let lead = indent.allSatisfy { $0 == " " || $0 == "\t" } ? indent : ""
        let prefix = ",\n\(lead)\"\(key.rawValue)\"\(source.substring(with: between))\""
        let at = NSMaxRange(last.valueRange) + 1
        return ThemeFileEdit(
            range: NSRange(location: at, length: 0), replacement: prefix + hex + "\"",
            selection: NSRange(location: at + (prefix as NSString).length, length: (hex as NSString).length))
    }

    /// The colours `text` leaves out and writing in would not change: every key with no pair at its top level,
    /// in the order of the cases, but for the ones that say something by being left out
    /// (``ThemeColorKey/isOptIn``).
    public static func missingKeys(in text: String) -> [ThemeColorKey] {
        let present = Set(entries(in: text).map(\.key))
        return ThemeColorKey.allCases.filter { !$0.isOptIn && !present.contains($0.rawValue) }
    }

    /// The edit that completes a theme file: every colour `text` leaves out is added after its last pair, written
    /// the way that pair is, with the colour `palette` resolves it to. Read `palette` from the same text and the
    /// theme looks exactly as it did, each derived colour now written down. The selection is everything added.
    /// Nil when the text leaves nothing out or has no pair to follow.
    public static func addingMissing(from palette: ThemePalette, to text: String) -> ThemeFileEdit? {
        let additions = missingKeys(in: text).compactMap { adding($0, hex: palette.resolvedHex(for: $0), to: text) }
        guard let first = additions.first else { return nil }
        let replacement = additions.map(\.replacement).joined()
        // Each addition opens with the comma and line break that follow the pair before it.
        let lead = (",\n" as NSString).length
        return ThemeFileEdit(
            range: first.range, replacement: replacement,
            selection: NSRange(location: first.range.location + lead, length: (replacement as NSString).length - lead))
    }
}
