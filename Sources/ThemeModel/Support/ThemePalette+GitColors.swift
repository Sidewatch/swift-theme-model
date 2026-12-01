//
//  ThemePalette+GitColors.swift
//  ThemeModel
//
//  ThemePalette: the colours of git's added, modified and deleted lines and files, explicit or derived.
//
//  Created by David Sherlock on 12/1/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension ThemePalette {
    /// Added, when a palette sets none: the green Sidewatch has always drawn.
    public static let defaultGitAdded = "#3DB554"
    /// Deleted, when a palette sets none: the red Sidewatch has always drawn.
    public static let defaultGitDeleted = "#F24F4A"
    /// Modified on a dark palette whose accent will not do: VS Code's own default for a modified line in
    /// a dark theme.
    static let fallbackGitModifiedDark = "#1B81A8"
    /// Modified on a light palette whose accent will not do: VS Code's default for a light theme.
    static let fallbackGitModifiedLight = "#2090D3"
    /// How far apart (CIEDE2000) a derived modified colour must stand from the added and the deleted
    /// colours. Thin bars and tinted names are read at a glance, so it is ten times the difference a
    /// person can just see; One Dark's blue stands about 48 from both.
    static let minimumGitDifference = 20.0

    /// Added lines and files: the palette's ``gitAdded``, else ``defaultGitAdded``.
    public var resolvedGitAdded: String { gitAdded ?? Self.defaultGitAdded }

    /// Deleted lines and files: the palette's ``gitDeleted``, else ``defaultGitDeleted``.
    public var resolvedGitDeleted: String { gitDeleted ?? Self.defaultGitDeleted }

    /// Modified lines and files: the palette's ``gitModified``; else its ``accent``, unless the accent
    /// looks like the added or the deleted colour (a green or a red accent), when it is VS Code's own
    /// modified blue for the palette's appearance.
    public var resolvedGitModified: String { gitModified ?? derivedGitModified }

    /// The modified colour a palette with none derives: see ``resolvedGitModified``.
    var derivedGitModified: String {
        let apart = [resolvedGitAdded, resolvedGitDeleted].allSatisfy { other in
            (ColorDifference.ciede2000(accent, other) ?? 0) >= Self.minimumGitDifference
        }
        return apart ? accent : (isDark ? Self.fallbackGitModifiedDark : Self.fallbackGitModifiedLight)
    }
}
