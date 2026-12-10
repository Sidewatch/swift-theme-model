//
//  ThemeMockupScene+HitTest.swift
//  ThemeModel
//
//  ThemeMockupScene: the element and the theme key at a point.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

extension ThemeMockupScene {
    /// The topmost element at `point`; a thin one (a guide, a caret) answers a point beside it, and an outline
    /// only a point near its line, so what it surrounds still answers inside it.
    public func element(at point: CGPoint) -> ThemeMockupElement? {
        elements.last { element in
            let frame = element.frame
            guard frame.insetBy(dx: min(0, frame.width - 4) / 2, dy: min(0, frame.height - 4) / 2).contains(point) else { return false }
            guard case .outline = element.shape else { return true }
            return !frame.insetBy(dx: 2, dy: 2).contains(point)
        }
    }

    /// The theme key painting the topmost element at `point`; nil over the page.
    public func key(at point: CGPoint) -> ThemeColorKey? { element(at: point)?.key }

    /// The groups in paint order, each once.
    public var groups: [String] {
        var seen: Set<String> = []
        return elements.map(\.group).filter { seen.insert($0).inserted }
    }
}
