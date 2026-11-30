//
//  ThemeOverlay.swift
//  ThemeModel
//
//  A colour and the opacity to lay it at.
//
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// A colour to lay over whatever is already painted, and how opaque to lay it: a line that should
/// read the same over a plain page, a selection and a tinted row.
public struct ThemeOverlay: Equatable, Sendable {
    /// The colour, `#RRGGBB`.
    public let hex: String
    /// How opaque to lay it, 0 to 1.
    public let opacity: Double

    /// `hex` laid at `opacity`.
    public init(hex: String, opacity: Double) {
        self.hex = hex
        self.opacity = opacity
    }
}
