//
//  ThemeMockupTextCache.swift
//  ThemePreview
//
//  The laid-out lines of a mockup's text, kept between redraws.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import AppKit
import ThemeModel

/// The laid-out lines of a mockup's text. A scene is redrawn on every keystroke in the theme being edited,
/// and almost all its text is the same each time; a line takes its colour from the context it is drawn in, so
/// a colour change needs no new line.
@MainActor
final class ThemeMockupTextCache {
    private struct Key: Hashable {
        let string: String
        let size: Double
        let weight: ThemeMockupWeight
        let monospaced: Bool
    }

    private var lines: [Key: (line: CTLine, width: Double)] = [:]
    private var kerns: [Double: Double] = [:]

    /// The line for `text` and its width, in the scene's points.
    func line(for text: ThemeMockupText) -> (line: CTLine, width: Double) {
        let key = Key(string: text.string, size: text.size, weight: text.weight, monospaced: text.monospaced)
        if let known = lines[key] { return known }
        if lines.count > 4_000 { lines.removeAll(keepingCapacity: true) }
        var attributes: [NSAttributedString.Key: Any] = [
            .font: Self.font(for: text),
            NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String): true,
        ]
        if text.monospaced { attributes[.kern] = kern(size: text.size) }
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text.string, attributes: attributes))
        let made = (line, CTLineGetTypographicBounds(line, nil, nil, nil))
        lines[key] = made
        return made
    }

    /// What to add after each monospaced character so it advances exactly 0.6 of the size, the grid the scene
    /// places code on, whatever the system's monospaced font advances by.
    private func kern(size: Double) -> Double {
        if let known = kerns[size] { return known }
        let font = NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
        let zero = CTLineCreateWithAttributedString(NSAttributedString(string: "0", attributes: [.font: font]))
        let kern = size * 0.6 - CTLineGetTypographicBounds(zero, nil, nil, nil)
        kerns[size] = kern
        return kern
    }

    private static func font(for text: ThemeMockupText) -> NSFont {
        let weight: NSFont.Weight
        switch text.weight {
        case .regular: weight = .regular
        case .medium: weight = .medium
        case .semibold: weight = .semibold
        }
        return text.monospaced ? .monospacedSystemFont(ofSize: text.size, weight: weight) : .systemFont(ofSize: text.size, weight: weight)
    }
}
