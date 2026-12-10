//
//  ThemeMockupSample+Lines.swift
//  ThemeModel
//
//  ThemeMockupSample: its lines as coloured runs, read from and written to the role letters.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

extension ThemeMockupSample {
    /// The most lines a sample has, and the most columns a line has: what the mockup's editor shows whole.
    public static let lineLimit = 22
    public static let columnLimit = 61

    /// The letter each role is written as in ``roles``, with the key that colours it. A highlighter's role
    /// names come first; `attribute` wears the type colour, `muted` the foreground at 0.55.
    public static let roleLetters: [(role: String, letter: Character, key: ThemeColorKey, opacity: Double)] = [
        ("plain", "-", .foreground, 1), ("comment", "c", .comment, 1), ("string", "s", .string, 1), ("keyword", "k", .keyword, 1),
        ("type", "t", .type, 1), ("number", "n", .number, 1), ("function", "f", .function, 1), ("variable", "v", .variable, 1),
        ("property", "p", .property, 1), ("identifier", "i", .identifier, 1), ("attribute", "a", .type, 1),
        ("muted", "m", .foreground, 0.55), ("added", "+", .gitAdded, 1), ("removed", "x", .gitDeleted, 1),
        ("other", "o", .foreground, 1),
    ]

    /// The text's lines.
    public var textLines: [String] { text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init) }

    /// The sample as coloured runs, a line at a time. A line whose letters do not cover it exactly comes back
    /// as one plain run, so a mistyped entry shows as uncoloured text rather than shifted colours.
    public var lines: [[ThemeMockupToken]] {
        zip(textLines, roles + Array(repeating: "", count: max(0, textLines.count - roles.count))).map { line, encoded in
            Self.tokens(of: line, roles: encoded) ?? (line.isEmpty ? [] : [ThemeMockupToken(text: line, key: .foreground)])
        }
    }

    /// `line` cut into the runs `roles` names; nil when they do not add up to the line.
    static func tokens(of line: String, roles: String) -> [ThemeMockupToken]? {
        var tokens: [ThemeMockupToken] = []
        var rest = Substring(line)
        var letters = Substring(roles)
        while let letter = letters.first {
            letters = letters.dropFirst()
            let digits = letters.prefix(while: \.isNumber)
            letters = letters.dropFirst(digits.count)
            guard let count = Int(digits), count > 0, count <= rest.count, let role = roleLetters.first(where: { $0.letter == letter })
            else { return nil }
            tokens.append(ThemeMockupToken(text: String(rest.prefix(count)), key: role.key, opacity: role.opacity))
            rest = rest.dropFirst(count)
        }
        return rest.isEmpty ? tokens : nil
    }

    /// The entry of ``roles`` for `line`, given the name of the role each of its characters is painted in:
    /// what a host that has a highlighter writes when it checks or renews a sample. A space takes the role of
    /// the text before it (after it, at the line's start), since a space shows no colour. Nil when the roles do
    /// not match the line, or name one that has no letter.
    public static func encode(_ line: String, roles: [String]) -> String? {
        guard roles.count == line.count else { return nil }
        var effective: [String?] = []
        var last: String?
        for (character, role) in zip(line, roles) {
            if character != " " { last = role }
            effective.append(last)
        }
        let first = effective.first { $0 != nil } ?? nil
        var encoded = ""
        var index = 0
        while index < effective.count {
            let role = effective[index] ?? first
            var end = index
            while end < effective.count, (effective[end] ?? first) == role { end += 1 }
            guard let letter = roleLetters.first(where: { $0.role == role })?.letter else { return nil }
            encoded += "\(letter)\(end - index)"
            index = end
        }
        return encoded
    }
}
