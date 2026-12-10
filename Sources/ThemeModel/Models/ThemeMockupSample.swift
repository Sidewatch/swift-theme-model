//
//  ThemeMockupSample.swift
//  ThemeModel
//
//  A short piece of code a theme mockup shows, with the role of every character.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

/// A short piece of code a theme mockup shows in its editor, with the role a highlighter gives every character.
public struct ThemeMockupSample: Equatable, Sendable {
    /// The language's name, as a picker shows it.
    public let name: String
    /// The file the mockup's tab and tree name.
    public let fileName: String
    /// The line the caret stands on, from 0.
    public let caretLine: Int
    /// The text selected on that line; empty for a bare caret at its end.
    public let selection: String
    /// The code: ASCII, at most ``lineLimit`` lines of ``columnLimit`` columns.
    public let text: String
    /// One entry per line of `text`: its runs as a letter and a length each (``ThemeMockupSample/lines``).
    public let roles: [String]

    public init(name: String, fileName: String, caretLine: Int, selection: String, text: String, roles: [String]) {
        self.name = name
        self.fileName = fileName
        self.caretLine = caretLine
        self.selection = selection
        self.text = text
        self.roles = roles
    }
}
