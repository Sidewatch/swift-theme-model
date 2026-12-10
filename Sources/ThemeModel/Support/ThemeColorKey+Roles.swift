//
//  ThemeColorKey+Roles.swift
//  ThemeModel
//
//  ThemeColorKey: which keys a theme must set, the terminal's sixteen, and what each one paints.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

extension ThemeColorKey {
    /// The sixteen terminal colours in the order programs number them, 0 to 15.
    public static let ansi: [ThemeColorKey] = [
        .ansiBlack, .ansiRed, .ansiGreen, .ansiYellow, .ansiBlue, .ansiMagenta, .ansiCyan, .ansiWhite,
        .ansiBrightBlack, .ansiBrightRed, .ansiBrightGreen, .ansiBrightYellow,
        .ansiBrightBlue, .ansiBrightMagenta, .ansiBrightCyan, .ansiBrightWhite,
    ]

    /// The keys every theme file sets; the rest are derived from these when a file leaves them out.
    public static let required: [ThemeColorKey] = allCases.filter(\.isRequired)

    /// False for a colour a theme may leave out, which is then derived from the ones it sets.
    public var isRequired: Bool {
        switch self {
        case .selectionText, .identifier, .indentGuide, .activeIndentGuide, .gitAdded, .gitModified, .gitDeleted,
            .buttonBackground, .buttonForeground, .secondaryButtonBackground, .secondaryButtonForeground, .paneDivider,
            .sidebarSelection, .sidebarSelectionText:
            return false
        default: return !Self.ansi.contains(self)
        }
    }

    /// True for a colour that says something by being left out: what it would paint keeps the colours it has,
    /// several of them, so no one colour written in its place leaves the theme looking as it did.
    public var isOptIn: Bool { self == .sidebarSelectionText }

    /// What the colour paints, in a few words.
    public var summary: String {
        switch self {
        case .background: return "the editor and terminal page, the active tab and the title bar"
        case .foreground: return "plain text and punctuation, terminal text; faint bands and soft lines derive from it"
        case .cursor: return "the caret, and its line in the minimap"
        case .selection: return "selected text, and the selected row of a list outside the sidebar"
        case .selectionText: return "text inside a selection"
        case .comment: return "comments; also muted labels and placeholders across the app"
        case .string: return "strings"
        case .keyword: return "keywords and built-in types; HTML and CSS tag names"
        case .type: return "types, classes and CONSTANT_NAMES; annotations; CSS units"
        case .number: return "numbers, true, false, null"
        case .function: return "function names; CSS selectors"
        case .variable: return "built-in names: this, self, console"
        case .property: return "members and object keys; $variables; CSS property names"
        case .identifier: return "plain names: locals and parameters"
        case .indentGuide: return "indent guides"
        case .activeIndentGuide: return "the guide of the caret's block"
        case .gutterBackground: return "behind the line numbers"
        case .gutterText: return "line numbers"
        case .gutterActiveText: return "the caret line's number"
        case .gitAdded: return "added: gutter bar, minimap mark, file name, a diff's added lines"
        case .gitModified: return "modified: gutter bar, minimap mark, file name"
        case .gitDeleted: return "deleted: gutter mark, minimap mark, file name, a diff's removed lines"
        case .accent: return "the active tab's mark, the selected row's bar, the unsaved dot, switches (the knob reads on it)"
        case .border: return "the edge of a bar or panel: under the tabs, above the terminal, around a field"
        case .paneDivider: return "the line between panes: sidebar and editor, two editors, editor and terminal"
        case .tabBarBackground: return "tab strips and the breadcrumb bar"
        case .tabText: return "inactive tab names and toolbar glyphs"
        case .tabActiveText: return "the active tab's name"
        case .sidebarBackground: return "the file tree and side panels"
        case .sidebarText: return "text in the file tree and side panels"
        case .sidebarSelection: return "the selected row of a sidebar list"
        case .sidebarSelectionText: return "text and symbols on that row; left out, the row keeps its own colours"
        case .statusBackground: return "the bar at the bottom"
        case .statusText: return "the status bar's text, and the breadcrumb path"
        case .buttonBackground: return "a surface's main button: Commit, Send, Run"
        case .buttonForeground: return "the words on the main button"
        case .secondaryButtonBackground: return "every other button"
        case .secondaryButtonForeground: return "the words on every other button"
        default: return "terminal colour \(Self.ansi.firstIndex(of: self) ?? 0), which programs ask for by number"
        }
    }
}
