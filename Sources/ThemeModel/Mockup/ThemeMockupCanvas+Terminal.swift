//
//  ThemeMockupCanvas+Terminal.swift
//  ThemeModel
//
//  ThemeMockupCanvas: the terminal: its tab strip, a session using all sixteen colours, and a row of them.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

extension ThemeMockupCanvas {
    private typealias Layout = ThemeMockupLayout

    mutating func drawTerminal() {
        let pane = Layout.terminal
        let strip = CGRect(x: pane.minX, y: pane.minY, width: pane.width, height: Layout.terminalStripHeight)
        let tab = CGRect(x: strip.minX + 74, y: strip.minY + 1, width: 62, height: strip.height - 1)
        fill(.background, "terminal page", pane)
        fill(.tabBarBackground, "terminal tab strip", strip)
        fill(.border, "terminal edge", CGRect(x: pane.minX, y: pane.minY, width: pane.width, height: 1))
        label(.tabText, "panel name", "Terminal", x: strip.minX + 12, baseline: strip.midY + 4, size: 11)
        fill(.background, "active terminal tab", tab)
        fill(.accent, "active terminal tab mark", CGRect(x: tab.minX, y: tab.minY, width: tab.width, height: 2))
        label(.tabActiveText, "active terminal tab name", "zsh", x: tab.midX, baseline: strip.midY + 4, size: 11, anchor: .middle)
        label(.tabText, "new terminal", "+", x: tab.maxX + 16, baseline: strip.midY + 4.5, size: 14, anchor: .middle)
        for (index, line) in TerminalRun.session.enumerated() { drawTerminalLine(line, index) }
        drawTerminalColours()
    }

    private mutating func drawTerminalLine(_ runs: [TerminalRun], _ index: Int) {
        let advance = Layout.advance(Layout.terminalSize)
        let baseline = Layout.terminal.minY + Layout.terminalStripHeight + 18 + Double(index) * Layout.terminalPitch
        var column = 0
        for run in runs {
            let x = Layout.terminal.minX + 12 + Double(column) * advance
            let box = CGRect(x: x, y: baseline - 11, width: Double(run.text.count) * advance, height: Layout.terminalPitch - 1)
            var key = run.key
            if run.style == .chip {
                fill(run.key, "terminal label", box, radius: 2)
                key = .ansiBlack
            } else if run.style == .selected {
                fill(.selection, "terminal selection", box)
                key = .selectionText
            }
            code([ThemeMockupToken(text: run.text, key: key)], x: x, baseline: baseline, size: Layout.terminalSize, part: "terminal text")
            column += run.text.count
        }
    }

    /// The sixteen colours as a row of blocks, 0 to 7 then the bright eight.
    private mutating func drawTerminalColours() {
        let top = Layout.terminal.maxY - 24
        let left = Layout.terminal.minX + 12
        for (index, key) in ThemeColorKey.ansi.enumerated() {
            let x = left + Double(index) * 25 + (index >= 8 ? 10 : 0)
            fill(key, "terminal colour \(index)", CGRect(x: x, y: top, width: 21, height: 11), radius: 2)
        }
        label(.ansiBrightBlack, "terminal text", "0 to 7, then bright", x: left + 16 * 25 + 22, baseline: top + 9, size: 10.5, mono: true)
    }
}

/// A stretch of the mockup's terminal session in one colour: plain text, a filled label with dark text on it,
/// or text inside a selection.
private struct TerminalRun {
    enum Style { case plain, chip, selected }

    let text: String
    let key: ThemeColorKey
    var style = Style.plain

    init(_ text: String, _ key: ThemeColorKey, _ style: Style = .plain) {
        self.text = text
        self.key = key
        self.style = style
    }

    /// A test run and a git status that between them use every one of the sixteen colours.
    static let session: [[TerminalRun]] = [
        [.init("~/code/filter-bank", .ansiBlue), .init(" % ", .ansiBrightBlack), .init("npm test", .foreground)],
        [.init(" PASS ", .ansiGreen, .chip), .init(" test/biquad.test.ts ", .foreground), .init("(12 tests, 0.31 s)", .ansiBrightBlack)],
        [.init(" FAIL ", .ansiRed, .chip), .init(" test/filter-bank.test.ts", .foreground)],
        [.init("   ● addBand › refuses a ninth band   ", .ansiBrightRed), .init("src/filter-bank.ts:17:9", .ansiBrightCyan)],
        [
            .init(" WARN ", .ansiYellow, .chip), .init(" legacy-eq.ts is deprecated, see ", .foreground),
            .init("docs/migrating.md", .ansiBrightBlue),
        ],
        [
            .init("Tests: ", .ansiBrightWhite), .init("1 failed", .ansiRed), .init(", ", .foreground), .init("12 passed", .ansiGreen),
            .init(", ", .foreground), .init("13 total", .ansiWhite), .init("   Time: 1.42 s", .ansiBrightBlack),
        ],
        [.init("~/code/filter-bank", .ansiBlue), .init(" % ", .ansiBrightBlack), .init("git status -sb", .foreground)],
        [
            .init("## ", .foreground), .init("main", .ansiBrightGreen), .init("...", .foreground), .init("origin/main", .ansiMagenta),
            .init(" [ahead ", .foreground), .init("1", .ansiBrightMagenta), .init("]", .foreground),
        ],
        [.init(" M ", .ansiRed), .init("src/dsp/biquad.ts", .foreground, .selected)],
        [.init("?? ", .ansiBrightYellow), .init("notes/ideas.md", .ansiCyan)],
    ]
}
