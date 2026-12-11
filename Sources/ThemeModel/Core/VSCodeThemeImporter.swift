//
//  VSCodeThemeImporter.swift
//  ThemeModel
//
//  Maps a VS Code color theme onto a `ThemePalette`. Tolerant of JSONC (comments
//  and trailing commas) since many real-world theme files are JSONC.
//
//  Created by David Sherlock on 7/9/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// Imports a VS Code color theme (its `colors` UI keys + `tokenColors` TextMate
/// scopes) into a ``ThemePalette``.
///
/// Best-effort: missing keys fall back sensibly, `#RGB`/`#RGBA` is expanded and
/// `#RRGGBBAA` trimmed to `#RRGGBB`. Input may be **JSONC** (comments, trailing commas).
/// Missing `terminal.ansi*` keys stay `nil` (see ``ThemePalette/resolvedANSI``).
public enum VSCodeThemeImporter {

    /// Parses a VS Code theme from raw file `data`.
    /// - Parameter fallbackName: used when the theme JSON has no `name`.
    /// - Returns: a ``ThemePalette``, or `nil` if the data isn't a JSON object.
    public static func palette(from data: Data, fallbackName: String) -> ThemePalette? {
        let sanitized = Data(sanitizeJSONC(String(decoding: data, as: UTF8.self)).utf8)
        guard let json = try? JSONSerialization.jsonObject(with: sanitized) as? [String: Any] else { return nil }
        let colors = json["colors"] as? [String: Any] ?? [:]
        // The editor background first: every colour written with an alpha is that colour laid over it.
        let bg = hex6(colors["editor.background"] as? String) ?? "#1E1E1E"
        let ui = VSCodeUIColors(colors, background: bg)
        let tokens = VSCodeTokenRules(tokenColors: json["tokenColors"] as? [[String: Any]] ?? [], background: bg)
        let fg = ui.hex("editor.foreground", "#D4D4D4")
        let keyword = tokens.color(for: ["keyword", "storage"], fallback: "#C586C0")
        let sidebarBg = ui.hex("sideBar.background", bg)
        let listRow = listSelection(ui, sidebar: sidebarBg)
        return ThemePalette(
            name: (json["name"] as? String) ?? fallbackName,
            appearance: appearance(declared: json["type"] as? String, background: bg),
            background: bg,
            foreground: fg,
            cursor: ui.hex("editorCursor.foreground", fg),
            selection: ui.hex("editor.selectionBackground", "#264F78"),
            comment: tokens.color(for: ["comment"], fallback: "#6A9955"),
            string: tokens.color(for: ["string"], fallback: "#CE9178"),
            keyword: keyword,
            type: tokens.color(for: ["entity.name.type", "support.type", "storage.type", "entity.name.class"], fallback: "#4EC9B0"),
            number: tokens.color(for: ["constant.numeric", "constant"], fallback: "#B5CEA8"),
            function: tokens.color(for: ["entity.name.function", "support.function"], fallback: "#DCDCAA"),
            variable: tokens.color(for: ["variable"], fallback: fg),
            property: tokens.color(
                for: ["variable.other.property", "support.variable", "meta.object-literal.key"],
                fallback: tokens.color(for: ["variable"], fallback: fg)),
            accent: keyword,
            sidebarBackground: sidebarBg,
            sidebarText: ui.hex("sideBar.foreground", fg),
            tabBarBackground: ui.hex("editorGroupHeader.tabsBackground", bg),
            tabText: ui.hex("tab.inactiveForeground", fg),
            tabActiveText: ui.hex("tab.activeForeground", fg),
            border: ui.hex("editorGroup.border", ui.hex("panel.border", bg)),
            gutterBackground: bg,
            gutterText: ui.hex("editorLineNumber.foreground", "#858585"),
            gutterActiveText: ui.hex("editorLineNumber.activeForeground", fg),
            statusBackground: ui.hex("statusBar.background", bg),
            statusText: ui.hex("statusBar.foreground", fg),
            ansiBlack: ui.ansi("Black"), ansiRed: ui.ansi("Red"),
            ansiGreen: ui.ansi("Green"), ansiYellow: ui.ansi("Yellow"),
            ansiBlue: ui.ansi("Blue"), ansiMagenta: ui.ansi("Magenta"),
            ansiCyan: ui.ansi("Cyan"), ansiWhite: ui.ansi("White"),
            ansiBrightBlack: ui.ansi("BrightBlack"), ansiBrightRed: ui.ansi("BrightRed"),
            ansiBrightGreen: ui.ansi("BrightGreen"), ansiBrightYellow: ui.ansi("BrightYellow"),
            ansiBrightBlue: ui.ansi("BrightBlue"), ansiBrightMagenta: ui.ansi("BrightMagenta"),
            ansiBrightCyan: ui.ansi("BrightCyan"), ansiBrightWhite: ui.ansi("BrightWhite"),
            // VS Code's own order: the guide colour, its older name, then the whitespace colour it
            // defaults to. A theme that sets none leaves it to the palette.
            indentGuide: ui.firstHex("editorIndentGuide.background1", "editorIndentGuide.background", "editorWhitespace.foreground"),
            // The active guide, newer name first; VS Code's next fallback is a whitespace colour that
            // would match the plain guides, so a theme that sets neither leaves it to the palette.
            activeIndentGuide: ui.firstHex("editorIndentGuide.activeBackground1", "editorIndentGuide.activeBackground"),
            // Git's colours mark lines AND name files (a tab, a tree row), so the theme's file-name colours
            // come first: they are made to be read as text, where many change bars are faint washes. A
            // theme that names no file in one of them gives its change bar; one that sets neither leaves
            // that colour to the palette.
            gitAdded: ui.firstHex("gitDecoration.addedResourceForeground", "editorGutter.addedBackground"),
            gitModified: ui.firstHex("gitDecoration.modifiedResourceForeground", "editorGutter.modifiedBackground"),
            gitDeleted: ui.firstHex("gitDecoration.deletedResourceForeground", "editorGutter.deletedBackground"),
            // The primary button. Its text, when it has an alpha, is laid over the button, not the page.
            buttonBackground: ui.firstHex("button.background"),
            buttonForeground: ui.hex("button.foreground", over: ui.firstHex("button.background") ?? bg),
            secondaryButtonBackground: ui.firstHex("button.secondaryBackground"),
            secondaryButtonForeground: ui.hex("button.secondaryForeground", over: ui.firstHex("button.secondaryBackground") ?? bg),
            // The lines VS Code draws between its panes, the sidebar's edge toward the editor first. A theme
            // that names none leaves the line to the palette.
            paneDivider: ui.firstHex("sideBar.border", "editorGroup.border", "panel.border"),
            sidebarSelection: listRow?.fill,
            sidebarSelectionText: listRow?.text)
    }

    /// VS Code's own default for `list.activeSelectionForeground`, in its dark and its light themes alike.
    static let listSelectionTextDefault = "#FFFFFF"

    /// A selected row of the sidebar as VS Code draws one in a list that has the keyboard: its fill
    /// (`list.activeSelectionBackground`, an alpha laid over the sidebar) and the text on it
    /// (`list.activeSelectionForeground`, an alpha laid over that fill; white where the theme names the fill
    /// and no text, since that is what VS Code then draws). The two travel together: a theme that names no
    /// fill gives neither, a text colour chosen for a row this palette does not paint being no use on another.
    static func listSelection(_ ui: VSCodeUIColors, sidebar: String) -> (fill: String, text: String)? {
        guard let fill = ui.hex("list.activeSelectionBackground", over: sidebar) else { return nil }
        return (fill, ui.hex("list.activeSelectionForeground", over: fill) ?? listSelectionTextDefault)
    }

    /// "light" or "dark". Many theme JSONs omit `type` (it lives in the extension manifest), so
    /// the background's luminance decides; hcLight is LIGHT; anything unrecognised also falls
    /// back to luminance.
    static func appearance(declared type: String?, background: String) -> String {
        switch type?.lowercased() {
        case "light", "hclight", "hc-light": return "light"
        case "dark", "hc", "hcdark", "hc-dark", "hc-black": return "dark"
        default: return isLight(background) ? "light" : "dark"
        }
    }

    /// Whether a `#RRGGBB` color reads as "light" (perceived luminance), used to
    /// infer a theme's appearance when its `type` field is absent.
    static func isLight(_ hex: String) -> Bool {
        let h = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        guard h.count == 6, let v = Int(h, radix: 16) else { return false }
        let r = Double((v >> 16) & 0xFF), g = Double((v >> 8) & 0xFF), b = Double(v & 0xFF)
        return (0.299 * r + 0.587 * g + 0.114 * b) > 140
    }

    /// Normalizes a hex color string to `#RRGGBB`, expanding `#RGB`/`#RGBA` shorthand. Returns `nil` if
    /// not a hex color.
    ///
    /// A colour written with an alpha (`#RRGGBBAA`, `#RGBA`) is what shows through it: given a
    /// `background` it is laid over that colour, as the editor draws it, so a selection written
    /// `#FFFFFF25` over a near-black page is a dark grey and not white. With no background the alpha
    /// is dropped.
    static func hex6(_ s: String?, over background: String? = nil) -> String? {
        guard let opaque = opaqueHex6(s) else { return nil }
        guard let s, let background, let alpha = alpha(of: s), alpha < 1,
            let blended = ThemePalette.blendHex(background, toward: opaque, fraction: alpha)
        else { return opaque }
        return blended
    }

    /// The alpha a hex colour carries (0…1), or nil when it carries none.
    static func alpha(of s: String) -> Double? {
        let digits = s.dropFirst()
        switch digits.count {
        case 4: return digits.last.flatMap { Int(String($0), radix: 16) }.map { Double($0 * 17) / 255 }
        case 8: return Int(digits.suffix(2), radix: 16).map { Double($0) / 255 }
        default: return nil
        }
    }

    /// `#RRGGBB` for a hex colour, any alpha dropped.
    private static func opaqueHex6(_ s: String?) -> String? {
        guard var s = s, s.hasPrefix("#"),
            !s.dropFirst().isEmpty,
            s.dropFirst().allSatisfy({ $0.isASCII && $0.isHexDigit })
        else { return nil }
        if s.count == 4 || s.count == 5 {  // expand #RGB / #RGBA shorthand
            s = "#" + s.dropFirst().map { "\($0)\($0)" }.joined()
        }
        if s.count >= 7 { s = String(s.prefix(7)) }  // #RRGGBB, drop any alpha
        return s.count == 7 ? s : nil
    }

    /// Strips `//` and `/* */` comments and trailing commas (JSONC → JSON),
    /// respecting string literals so real-world theme files parse.
    static func sanitizeJSONC(_ s: String) -> String {
        let a = Array(s)
        var out: [Character] = []; out.reserveCapacity(a.count)
        var i = 0, inStr = false, esc = false
        while i < a.count {
            let c = a[i]
            if inStr {
                out.append(c)
                if esc { esc = false } else if c == "\\" { esc = true } else if c == "\"" { inStr = false }
                i += 1; continue
            }
            if c == "\"" { inStr = true; out.append(c); i += 1; continue }
            if c == "/", i + 1 < a.count, a[i + 1] == "/" {  // line comment
                while i < a.count, a[i] != "\n" { i += 1 }
                continue
            }
            if c == "/", i + 1 < a.count, a[i + 1] == "*" {  // block comment
                i += 2
                while i + 1 < a.count, !(a[i] == "*" && a[i + 1] == "/") { i += 1 }
                i = min(i + 2, a.count)
                continue
            }
            out.append(c); i += 1
        }
        // second pass: drop trailing commas (a `,` before `}` or `]`)
        var res: [Character] = []; res.reserveCapacity(out.count)
        i = 0; inStr = false; esc = false
        while i < out.count {
            let c = out[i]
            if inStr {
                res.append(c)
                if esc { esc = false } else if c == "\\" { esc = true } else if c == "\"" { inStr = false }
                i += 1; continue
            }
            if c == "\"" { inStr = true; res.append(c); i += 1; continue }
            if c == "," {
                var j = i + 1
                while j < out.count, out[j] == " " || out[j] == "\n" || out[j] == "\t" || out[j] == "\r" { j += 1 }
                if j < out.count, out[j] == "}" || out[j] == "]" { i += 1; continue }
            }
            res.append(c); i += 1
        }
        return String(res)
    }
}
