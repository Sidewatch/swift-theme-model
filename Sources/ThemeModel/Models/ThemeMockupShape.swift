//
//  ThemeMockupShape.swift
//  ThemeModel
//
//  What a theme mockup's element draws.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

/// What an element of a theme mockup draws inside its frame.
public enum ThemeMockupShape: Equatable, Sendable {
    /// The frame, filled, its corners rounded by the radius.
    case rect(cornerRadius: Double)
    /// The frame's edge: a line one unit wide, drawn inside the frame, its corners rounded by the radius.
    case outline(cornerRadius: Double)
    /// The ellipse the frame holds, filled.
    case ellipse
    /// The closed shape through these points, filled.
    case polygon([CGPoint])
    /// A line of text; the frame is an estimate of where it stands.
    case text(ThemeMockupText)
}
