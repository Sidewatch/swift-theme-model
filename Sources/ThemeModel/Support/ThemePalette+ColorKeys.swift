//
//  ThemePalette+ColorKeys.swift
//  ThemeModel
//
//  ThemePalette: a colour read and written by its key.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

extension ThemePalette {
    /// The colour the palette itself sets for `key`: nil for one it leaves to be derived.
    public func hex(for key: ThemeColorKey) -> String? {
        if let path = Self.requiredPath(key) { return self[keyPath: path] }
        return Self.optionalPath(key).flatMap { self[keyPath: $0] }
    }

    /// Sets `key`. A required colour ignores nil; an optional one goes back to being derived.
    public mutating func setHex(_ hex: String?, for key: ThemeColorKey) {
        if let path = Self.requiredPath(key) {
            if let hex { self[keyPath: path] = hex }
        } else if let path = Self.optionalPath(key) {
            self[keyPath: path] = hex
        }
    }

    /// The colour `key` paints in: the palette's own, or the one derived from the rest when it sets none.
    public func resolvedHex(for key: ThemeColorKey) -> String {
        if let own = hex(for: key) { return own }
        switch key {
        case .selectionText: return foreground
        case .identifier: return resolvedIdentifier
        case .indentGuide: return resolvedIndentGuide
        case .activeIndentGuide: return resolvedActiveIndentGuide
        case .gitAdded: return resolvedGitAdded
        case .gitModified: return resolvedGitModified
        case .gitDeleted: return resolvedGitDeleted
        case .buttonBackground: return resolvedButtonBackground
        case .buttonForeground: return resolvedButtonForeground
        case .secondaryButtonBackground: return resolvedSecondaryButtonBackground
        case .secondaryButtonForeground: return resolvedSecondaryButtonForeground
        case .paneDivider: return resolvedPaneDivider
        case .sidebarSelection: return resolvedSidebarSelection
        case .sidebarSelectionText: return resolvedSidebarSelectionText
        default:
            let index = ThemeColorKey.ansi.firstIndex(of: key) ?? 0
            return ANSIColors.curated(isDark: isDark).indexed[index]
        }
    }

    private static func requiredPath(_ key: ThemeColorKey) -> WritableKeyPath<ThemePalette, String>? {
        switch key {
        case .background: return \.background
        case .foreground: return \.foreground
        case .cursor: return \.cursor
        case .selection: return \.selection
        case .comment: return \.comment
        case .string: return \.string
        case .keyword: return \.keyword
        case .type: return \.type
        case .number: return \.number
        case .function: return \.function
        case .variable: return \.variable
        case .property: return \.property
        case .accent: return \.accent
        case .sidebarBackground: return \.sidebarBackground
        case .sidebarText: return \.sidebarText
        case .tabBarBackground: return \.tabBarBackground
        case .tabText: return \.tabText
        case .tabActiveText: return \.tabActiveText
        case .border: return \.border
        case .gutterBackground: return \.gutterBackground
        case .gutterText: return \.gutterText
        case .gutterActiveText: return \.gutterActiveText
        case .statusBackground: return \.statusBackground
        case .statusText: return \.statusText
        default: return nil
        }
    }

    private static func optionalPath(_ key: ThemeColorKey) -> WritableKeyPath<ThemePalette, String?>? {
        switch key {
        case .selectionText: return \.selectionText
        case .identifier: return \.identifier
        case .indentGuide: return \.indentGuide
        case .activeIndentGuide: return \.activeIndentGuide
        case .gitAdded: return \.gitAdded
        case .gitModified: return \.gitModified
        case .gitDeleted: return \.gitDeleted
        case .buttonBackground: return \.buttonBackground
        case .buttonForeground: return \.buttonForeground
        case .secondaryButtonBackground: return \.secondaryButtonBackground
        case .secondaryButtonForeground: return \.secondaryButtonForeground
        case .paneDivider: return \.paneDivider
        case .sidebarSelection: return \.sidebarSelection
        case .sidebarSelectionText: return \.sidebarSelectionText
        case .ansiBlack: return \.ansiBlack
        case .ansiRed: return \.ansiRed
        case .ansiGreen: return \.ansiGreen
        case .ansiYellow: return \.ansiYellow
        case .ansiBlue: return \.ansiBlue
        case .ansiMagenta: return \.ansiMagenta
        case .ansiCyan: return \.ansiCyan
        case .ansiWhite: return \.ansiWhite
        case .ansiBrightBlack: return \.ansiBrightBlack
        case .ansiBrightRed: return \.ansiBrightRed
        case .ansiBrightGreen: return \.ansiBrightGreen
        case .ansiBrightYellow: return \.ansiBrightYellow
        case .ansiBrightBlue: return \.ansiBrightBlue
        case .ansiBrightMagenta: return \.ansiBrightMagenta
        case .ansiBrightCyan: return \.ansiBrightCyan
        case .ansiBrightWhite: return \.ansiBrightWhite
        default: return nil
        }
    }
}
