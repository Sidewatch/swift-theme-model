//
//  ThemeMockupToken.swift
//  ThemeModel
//
//  A run of a mockup's sample code and the theme key that colours it.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

/// A run of a mockup's sample code and the colour it wears.
public struct ThemeMockupToken: Equatable, Sendable {
    public let text: String
    public let key: ThemeColorKey
    /// 1, or less for text the highlighter mutes.
    public let opacity: Double

    public init(text: String, key: ThemeColorKey, opacity: Double = 1) {
        self.text = text
        self.key = key
        self.opacity = opacity
    }
}
