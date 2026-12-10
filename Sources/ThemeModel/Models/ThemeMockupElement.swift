//
//  ThemeMockupElement.swift
//  ThemeModel
//
//  One thing drawn in a theme mockup, and the theme key it stands for.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

/// One thing drawn in a theme mockup.
public struct ThemeMockupElement: Equatable, Sendable {
    /// The layer group it belongs to: a theme key's name for everything that key paints, or the name of a group
    /// of page furniture no theme sets.
    public let group: String
    /// The theme key a pointer over it means; nil for page furniture.
    public let key: ThemeColorKey?
    /// What it is, in a few words ("caret line", "active tab").
    public let part: String
    public let frame: CGRect
    public let shape: ThemeMockupShape
    /// Its colour, `#RRGGBB`.
    public let hex: String
    public let opacity: Double

    public init(
        group: String, key: ThemeColorKey?, part: String, frame: CGRect, shape: ThemeMockupShape, hex: String, opacity: Double
    ) {
        self.group = group
        self.key = key
        self.part = part
        self.frame = frame
        self.shape = shape
        self.hex = hex
        self.opacity = opacity
    }
}
