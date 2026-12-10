//
//  ThemeMockupAnchor.swift
//  ThemeModel
//
//  Which end of a mockup's text stands at its x.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

/// Which part of a text stands at its anchor x: its start, its middle or its end.
public enum ThemeMockupAnchor: String, Sendable {
    case start, middle, end
}
