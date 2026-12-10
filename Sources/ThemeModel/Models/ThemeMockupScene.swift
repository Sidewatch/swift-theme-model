//
//  ThemeMockupScene.swift
//  ThemeModel
//
//  A theme drawn as the window it paints: every element, in paint order.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

/// A theme drawn as the window it paints: a page, the window on it and the list of keys beneath, as elements in
/// paint order (``ThemeMockup/scene(for:sample:)``).
public struct ThemeMockupScene: Equatable, Sendable {
    public let size: CGSize
    /// The colour of the page the window stands on, `#RRGGBB`: what surrounds the scene should wear.
    public let pageHex: String
    /// Everything drawn, first to last; all the elements of one group stand together.
    public let elements: [ThemeMockupElement]

    public init(size: CGSize, pageHex: String, elements: [ThemeMockupElement]) {
        self.size = size
        self.pageHex = pageHex
        self.elements = elements
    }
}
