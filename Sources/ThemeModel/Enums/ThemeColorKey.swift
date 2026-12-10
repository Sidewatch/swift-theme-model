//
//  ThemeColorKey.swift
//  ThemeModel
//
//  One colour a theme sets, named as its key in a theme file.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

/// One colour a theme sets. The raw value is the key a theme file writes it under.
public enum ThemeColorKey: String, CaseIterable, Sendable {
    case background, foreground, cursor, selection, selectionText
    case comment, string, keyword, type, number, function, variable, property, identifier
    case indentGuide, activeIndentGuide
    case gutterBackground, gutterText, gutterActiveText
    case gitAdded, gitModified, gitDeleted
    case accent, border, paneDivider, tabBarBackground, tabText, tabActiveText
    case sidebarBackground, sidebarText, sidebarSelection, sidebarSelectionText
    case statusBackground, statusText
    case buttonBackground, buttonForeground, secondaryButtonBackground, secondaryButtonForeground
    case ansiBlack, ansiRed, ansiGreen, ansiYellow, ansiBlue, ansiMagenta, ansiCyan, ansiWhite
    case ansiBrightBlack, ansiBrightRed, ansiBrightGreen, ansiBrightYellow
    case ansiBrightBlue, ansiBrightMagenta, ansiBrightCyan, ansiBrightWhite
}
