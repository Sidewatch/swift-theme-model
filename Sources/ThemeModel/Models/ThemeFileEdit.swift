//
//  ThemeFileEdit.swift
//  ThemeModel
//
//  A change to a theme file's text: a range, what replaces it, and the selection afterwards.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// A change to a theme file's text, in UTF-16 units.
public struct ThemeFileEdit: Equatable, Sendable {
    /// The range to replace; empty for an insertion.
    public let range: NSRange
    /// What goes in its place.
    public let replacement: String
    /// What to select once it is in: the new colour's characters.
    public let selection: NSRange

    public init(range: NSRange, replacement: String, selection: NSRange) {
        self.range = range
        self.replacement = replacement
        self.selection = selection
    }
}
