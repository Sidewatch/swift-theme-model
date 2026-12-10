//
//  ThemeMockupText.swift
//  ThemeModel
//
//  A line of text in a theme mockup.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

/// A line of text in a theme mockup, placed by its baseline and an anchor x.
public struct ThemeMockupText: Equatable, Sendable {
    public let string: String
    /// The font size, in the scene's points.
    public let size: Double
    public let weight: ThemeMockupWeight
    /// True for code and terminal text, whose characters each advance 0.6 of the size.
    public let monospaced: Bool
    public let anchor: ThemeMockupAnchor
    /// The x the anchor stands at.
    public let x: Double
    /// The y of the baseline.
    public let baseline: Double

    public init(
        string: String, size: Double, weight: ThemeMockupWeight, monospaced: Bool, anchor: ThemeMockupAnchor, x: Double, baseline: Double
    ) {
        self.string = string
        self.size = size
        self.weight = weight
        self.monospaced = monospaced
        self.anchor = anchor
        self.x = x
        self.baseline = baseline
    }
}
