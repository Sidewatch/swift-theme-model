//
//  ThemeFileEntry.swift
//  ThemeModel
//
//  One `"key": "value"` pair at the top level of a theme file, and where it stands in the text.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// One `"key": "value"` pair at the top level of a theme file. Ranges are in UTF-16 units and cover what is
/// between the quotes.
public struct ThemeFileEntry: Equatable, Sendable {
    /// The key as written, without its quotes.
    public let key: String
    /// The value as written, without its quotes.
    public let value: String
    /// Where the key's characters stand.
    public let keyRange: NSRange
    /// Where the value's characters stand: what an editor selects to change it.
    public let valueRange: NSRange

    public init(key: String, value: String, keyRange: NSRange, valueRange: NSRange) {
        self.key = key
        self.value = value
        self.keyRange = keyRange
        self.valueRange = valueRange
    }
}
