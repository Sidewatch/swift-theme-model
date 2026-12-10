//
//  ThemeMockupCanvas+Chrome.swift
//  ThemeModel
//
//  ThemeMockupCanvas: the page, the title bar, the tabs, the breadcrumb and the status bar.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

extension ThemeMockupCanvas {
    private typealias Layout = ThemeMockupLayout

    mutating func drawPage() {
        fixed("page", "page background", CGRect(origin: .zero, size: Layout.size), hex: pageHex)
        fixed(
            "page", "window shadow", Layout.window.insetBy(dx: -1, dy: -1).offsetBy(dx: 0, dy: 2), hex: "#000000", radius: 3, opacity: 0.28)
    }

    mutating func drawTitleBar() {
        let bar = CGRect(x: Layout.window.minX, y: Layout.window.minY, width: Layout.window.width, height: Layout.titleHeight)
        // The window's own background shows through the title bar: the page's colour, and no line under it.
        fill(.background, "title bar", bar)
        for (index, hex) in ["#FF5F57", "#FEBC2E", "#28C840"].enumerated() {
            let frame = CGRect(x: bar.minX + 9 + Double(index) * 16, y: bar.midY - 5, width: 10, height: 10)
            fixed("window-buttons", "window button", frame, hex: hex, ellipse: true)
        }
        for x in [bar.maxX - 44, bar.maxX - 24] {
            fill(.tabText, "toolbar glyph", CGRect(x: x, y: bar.midY - 5, width: 13, height: 10), radius: 2, opacity: 0.75)
        }
    }

    mutating func drawTabs() {
        let strip = CGRect(x: Layout.main.minX, y: Layout.main.minY, width: Layout.main.width, height: Layout.tabHeight)
        let width = 132.0
        let activeIndex = 1
        fill(.tabBarBackground, "tab strip", strip)
        for (index, name) in ["biquad.ts", sample.fileName, "notes.md"].enumerated() {
            let tab = CGRect(x: strip.minX + Double(index) * width, y: strip.minY, width: width, height: strip.height)
            let active = index == activeIndex
            if active {
                fill(.background, "active tab", tab)
                fill(.accent, "active tab mark", CGRect(x: tab.minX, y: tab.minY, width: tab.width, height: 2))
            }
            let key: ThemeColorKey = active ? .tabActiveText : .tabText
            label(key, active ? "active tab name" : "tab name", name, x: tab.minX + 14, baseline: tab.midY + 4, size: 11.5)
            if index == 0 {
                dot(.accent, "unsaved dot", center: CGPoint(x: tab.maxX - 16, y: tab.midY), radius: 3.5)
            } else {
                label(.tabText, "tab close", "×", x: tab.maxX - 16, baseline: tab.midY + 4.5, size: 13, anchor: .middle)
            }
            // A soft line between tabs, short of the strip's edges; none on the active tab's own edge nor on the
            // edge of the tab before it, so the active tab stands as one surface.
            if !active, index != activeIndex - 1 {
                fill(
                    .foreground, "tab divider", CGRect(x: tab.maxX - 1, y: tab.minY + 4, width: 1, height: tab.height - 8),
                    opacity: hairlineOpacity)
            }
        }
        // One line under the whole strip, the active tab included.
        fill(.border, "tab strip edge", CGRect(x: strip.minX, y: strip.maxY - 1, width: strip.width, height: 1))
        label(.tabText, "new tab", "+", x: strip.minX + width * 3 + 16, baseline: strip.midY + 4.5, size: 14, anchor: .middle)
    }

    mutating func drawBreadcrumb() {
        let bar = CGRect(x: Layout.main.minX, y: Layout.main.minY + Layout.tabHeight, width: Layout.main.width, height: Layout.crumbHeight)
        fill(.tabBarBackground, "breadcrumb bar", bar)
        label(.statusText, "breadcrumb path", "src  ›  dsp  ›  \(sample.fileName)", x: bar.minX + 14, baseline: bar.midY + 4, size: 11)
        fill(.border, "breadcrumb edge", CGRect(x: bar.minX, y: bar.maxY - 1, width: bar.width, height: 1))
    }

    mutating func drawStatusBar() {
        let bar = Layout.status
        let baseline = bar.midY + 4
        // No line above the status bar: its own colour is its edge.
        fill(.statusBackground, "status bar", bar)
        label(.statusText, "status text", "main", x: bar.minX + 12, baseline: baseline, size: 10.5)
        label(.statusText, "status text", "3 changes", x: bar.minX + 50, baseline: baseline, size: 10.5)
        dot(.accent, "agent dot", center: CGPoint(x: bar.minX + 118, y: bar.midY), radius: 3)
        label(.accent, "agent status", "Agent working", x: bar.minX + 126, baseline: baseline, size: 10.5)
        let place = "Ln \(sample.caretLine + 1), Col \(caretColumns.upperBound + 1)     Spaces: 4     UTF-8     \(sample.name)"
        label(.statusText, "status text", place, x: bar.maxX - 12, baseline: baseline, size: 10.5, anchor: .end)
    }
}
