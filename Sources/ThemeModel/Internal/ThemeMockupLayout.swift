//
//  ThemeMockupLayout.swift
//  ThemeModel
//
//  Where everything in a theme mockup stands.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

/// Where everything in a theme mockup stands, in the scene's points. The window is drawn at a size a split
/// pane shows legibly; the code area holds a sample of ``ThemeMockupSample/lineLimit`` lines.
enum ThemeMockupLayout {
    static let margin = 16.0
    static let window = CGRect(x: margin, y: margin, width: 728, height: 700)
    static let titleHeight = 26.0
    static let sidebarWidth = 160.0
    static let tabHeight = 30.0
    static let crumbHeight = 24.0
    static let statusHeight = 22.0
    static let terminalHeight = 210.0
    static let terminalStripHeight = 24.0
    static let gutterWidth = 46.0
    static let minimapWidth = 60.0

    static let codeSize = 12.0
    static let codePitch = 17.0
    static let terminalSize = 11.5
    static let terminalPitch = 15.0

    /// The part of the window right of the sidebar.
    static let main = CGRect(
        x: window.minX + sidebarWidth, y: window.minY + titleHeight, width: window.width - sidebarWidth,
        height: window.height - titleHeight - statusHeight)
    static let sidebar = CGRect(x: window.minX, y: main.minY, width: sidebarWidth, height: main.height)
    static let editor = CGRect(
        x: main.minX, y: main.minY + tabHeight + crumbHeight, width: main.width,
        height: main.height - tabHeight - crumbHeight - terminalHeight)
    static let terminal = CGRect(x: main.minX, y: editor.maxY, width: main.width, height: terminalHeight)
    static let status = CGRect(x: window.minX, y: window.maxY - statusHeight, width: window.width, height: statusHeight)
    static let minimap = CGRect(x: editor.maxX - minimapWidth, y: editor.minY, width: minimapWidth, height: editor.height)

    /// The x of a code line's first column, and the top of line `index`.
    static let codeX = editor.minX + gutterWidth + 10
    static func lineTop(_ index: Int) -> Double { editor.minY + 8 + Double(index) * codePitch }

    static let keyCard = CGRect(x: margin, y: window.maxY + margin, width: window.width, height: 430)
    static let size = CGSize(width: window.maxX + margin, height: keyCard.maxY + margin)

    /// A character's advance in monospaced text of `size`.
    static func advance(_ size: Double) -> Double { size * 0.6 }
}
