//
//  ThemeMockupCanvas.swift
//  ThemeModel
//
//  Collects a theme mockup's elements, each in the colour of the key that paints it.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

/// Collects a mockup's elements. Everything a theme key paints goes in through `fill`, `dot`, `polygon`, `label`
/// or `code`, which give it the palette's colour for that key and put it in the key's group; page furniture
/// goes in through `fixed` and `fixedLabel` with a colour of its own.
struct ThemeMockupCanvas {
    let palette: ThemePalette
    let sample: ThemeMockupSample
    private(set) var elements: [ThemeMockupElement] = []

    init(palette: ThemePalette, sample: ThemeMockupSample) {
        self.palette = palette
        self.sample = sample
    }

    /// The page's own colours, which no theme sets: the page, a card on it, its text and its quiet text.
    var pageHex: String { palette.isDark ? "#2B2B2E" : "#E4E4E8" }
    var cardHex: String { palette.isDark ? "#1F1F21" : "#F6F6F8" }
    var inkHex: String { palette.isDark ? "#E8E8EA" : "#1D1D1F" }
    var quietHex: String { palette.isDark ? "#98989F" : "#6E6E76" }

    /// The opacities the app lays the foreground at for its faint surfaces, by appearance.
    var bandOpacity: Double { palette.isDark ? 0.055 : 0.045 }
    var lensOpacity: Double { palette.isDark ? 0.20 : 0.14 }
    var hairlineOpacity: Double { palette.isDark ? 0.10 : 0.08 }
    var raisedOpacity: Double { palette.isDark ? 0.11 : 0.08 }

    mutating func fill(_ key: ThemeColorKey, _ part: String, _ frame: CGRect, radius: Double = 0, opacity: Double = 1) {
        add(key.rawValue, key, part, frame, .rect(cornerRadius: radius), key: key, opacity: opacity)
    }

    /// The edge of `frame` as a line inside it, for a field or a box drawn with a border.
    mutating func outline(_ key: ThemeColorKey, _ part: String, _ frame: CGRect, radius: Double = 0, opacity: Double = 1) {
        add(key.rawValue, key, part, frame, .outline(cornerRadius: radius), key: key, opacity: opacity)
    }

    mutating func dot(_ key: ThemeColorKey, _ part: String, center: CGPoint, radius: Double, opacity: Double = 1) {
        let frame = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        add(key.rawValue, key, part, frame, .ellipse, key: key, opacity: opacity)
    }

    mutating func polygon(_ key: ThemeColorKey, _ part: String, _ points: [CGPoint], opacity: Double = 1) {
        add(key.rawValue, key, part, Self.bounds(of: points), .polygon(points), key: key, opacity: opacity)
    }

    mutating func label(
        _ key: ThemeColorKey, _ part: String, _ string: String, x: Double, baseline: Double, size: Double,
        weight: ThemeMockupWeight = .regular, mono: Bool = false, anchor: ThemeMockupAnchor = .start, opacity: Double = 1
    ) {
        let text = ThemeMockupText(string: string, size: size, weight: weight, monospaced: mono, anchor: anchor, x: x, baseline: baseline)
        add(key.rawValue, key, part, Self.frame(of: text), .text(text), key: key, opacity: opacity)
    }

    /// A filled shape in a colour of its own; `key` is what a pointer over it means, when it stands for one.
    mutating func fixed(
        _ group: String, _ part: String, _ frame: CGRect, hex: String, radius: Double = 0, opacity: Double = 1,
        key: ThemeColorKey? = nil, ellipse: Bool = false
    ) {
        elements.append(
            ThemeMockupElement(
                group: group, key: key, part: part, frame: frame, shape: ellipse ? .ellipse : .rect(cornerRadius: radius),
                hex: hex, opacity: opacity))
    }

    mutating func fixedLabel(
        _ group: String, _ part: String, _ string: String, hex: String, x: Double, baseline: Double, size: Double,
        weight: ThemeMockupWeight = .regular, mono: Bool = false, anchor: ThemeMockupAnchor = .start, opacity: Double = 1,
        key: ThemeColorKey? = nil
    ) {
        let text = ThemeMockupText(string: string, size: size, weight: weight, monospaced: mono, anchor: anchor, x: x, baseline: baseline)
        elements.append(
            ThemeMockupElement(
                group: group, key: key, part: part, frame: Self.frame(of: text), shape: .text(text), hex: hex, opacity: opacity))
    }

    /// A line of monospaced runs from column 0 at `x`. Each stretch of words is placed by its own column, so a
    /// font whose advance is a little off 0.6 never drifts along the line; the columns in `selected` wear the
    /// selection's text colour. Returns each stretch as (column, length, key), for a minimap.
    @discardableResult
    mutating func code(
        _ tokens: [ThemeMockupToken], x: Double, baseline: Double, size: Double, part: String, selected: Range<Int>? = nil
    ) -> [(column: Int, length: Int, key: ThemeColorKey)] {
        var stretches: [(column: Int, length: Int, key: ThemeColorKey)] = []
        var column = 0
        for token in tokens {
            for piece in Self.pieces(of: token.text, from: column, cutAt: selected) {
                let chosen = selected?.contains(piece.column) ?? false
                label(
                    chosen ? .selectionText : token.key, part, piece.text, x: x + Double(piece.column) * ThemeMockupLayout.advance(size),
                    baseline: baseline, size: size, mono: true, opacity: chosen ? 1 : token.opacity)
                stretches.append((piece.column, piece.text.count, token.key))
            }
            column += token.text.count
        }
        return stretches
    }

    /// `text`, which starts at `column`, as stretches of words one space apart, cut where `cutAt` begins and ends.
    static func pieces(of text: String, from column: Int, cutAt: Range<Int>?) -> [(column: Int, text: String)] {
        var pieces: [(column: Int, text: String)] = []
        var current = ""
        var start = column
        let characters = Array(text)
        for (offset, character) in characters.enumerated() {
            let at = column + offset
            if let cutAt, at == cutAt.lowerBound || at == cutAt.upperBound, !current.isEmpty {
                pieces.append((start, current))
                current = ""
            }
            // A space ends a stretch unless one word follows it directly; a stretch never starts with one.
            if character == " " && (offset + 1 >= characters.count || characters[offset + 1] == " " || current.isEmpty) {
                if !current.isEmpty { pieces.append((start, current)) }
                current = ""
                continue
            }
            if current.isEmpty { start = at }
            current.append(character)
        }
        if !current.isEmpty { pieces.append((start, current)) }
        return pieces
    }

    private mutating func add(
        _ group: String, _ owner: ThemeColorKey?, _ part: String, _ frame: CGRect, _ shape: ThemeMockupShape, key: ThemeColorKey,
        opacity: Double
    ) {
        let colour = Self.colour(palette.resolvedHex(for: key))
        elements.append(
            ThemeMockupElement(
                group: group, key: owner, part: part, frame: frame, shape: shape, hex: colour.hex, opacity: opacity * colour.alpha))
    }

    /// A theme colour as `#RRGGBB` and an alpha: eight digits carry one, six are opaque.
    static func colour(_ hex: String) -> (hex: String, alpha: Double) {
        let digits = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        guard digits.count == 8, let alpha = UInt8(digits.suffix(2), radix: 16) else { return (hex.uppercased(), 1) }
        return ("#" + digits.prefix(6).uppercased(), Double(alpha) / 255)
    }

    /// Where a text stands, estimated: 0.6 of the size a monospaced character, a little less a proportional one.
    static func frame(of text: ThemeMockupText) -> CGRect {
        let width = Double(text.string.count) * text.size * (text.monospaced ? 0.6 : 0.54)
        let x: Double
        switch text.anchor {
        case .start: x = text.x
        case .middle: x = text.x - width / 2
        case .end: x = text.x - width
        }
        return CGRect(x: x, y: text.baseline - text.size * 0.85, width: width, height: text.size * 1.15)
    }

    private static func bounds(of points: [CGPoint]) -> CGRect {
        guard let first = points.first else { return .zero }
        return points.dropFirst().reduce(CGRect(origin: first, size: .zero)) { $0.union(CGRect(origin: $1, size: .zero)) }
    }
}
