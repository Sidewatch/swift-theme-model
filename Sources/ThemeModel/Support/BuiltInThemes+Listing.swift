//
//  BuiltInThemes+Listing.swift
//  ThemeModel
//
//  The themes a picker lists: the built-ins and a person's own, one per name.
//
//  Created by David Sherlock on 12/12/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension BuiltInThemes {
    /// The built-ins and `custom` as one list, sorted by name, one theme per name: a person's theme replaces a
    /// built-in of the same name, and of two of their own with one name the first is kept. Two themes with one name
    /// are one choice to a picker that marks the theme by its name, so both would show as chosen.
    public static func listing(with custom: [ThemePalette]) -> [ThemePalette] {
        var seen = Set<String>()
        let own = custom.filter { seen.insert($0.name).inserted }
        return (own + all.filter { !seen.contains($0.name) })
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
