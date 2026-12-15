//
//  ThemeMockupCanvas+Editor.swift
//  ThemeModel
//
//  ThemeMockupCanvas: the editor: gutter, code, guides, the caret's line, git marks and the minimap.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

extension ThemeMockupCanvas {
    private typealias Layout = ThemeMockupLayout

    /// The lines git marks in the gutter and the minimap, from 0: two added, one modified, and the line a
    /// deletion sits above.
    private static let addedLines = [3, 4]
    private static let modifiedLine = 12
    private static let deletionAbove = 9

    /// The columns selected on the caret's line; empty, at the line's end, when the sample selects nothing.
    var caretColumns: Range<Int> {
        let lines = sample.textLines
        guard lines.indices.contains(sample.caretLine) else { return 0..<0 }
        let line = lines[sample.caretLine]
        guard !sample.selection.isEmpty, let found = line.range(of: sample.selection) else { return line.count..<line.count }
        let start = line.distance(from: line.startIndex, to: found.lowerBound)
        return start..<(start + sample.selection.count)
    }

    mutating func drawEditor() {
        let editor = Layout.editor
        let lines = sample.lines
        fill(.background, "editor page", editor)
        fill(.gutterBackground, "gutter", CGRect(x: editor.minX, y: editor.minY, width: Layout.gutterWidth, height: editor.height))
        // The hairline between the line numbers and the text, as the app draws it while the numbers show.
        fill(
            .foreground, "gutter edge",
            CGRect(x: editor.minX + Layout.gutterWidth - 0.5, y: editor.minY, width: 0.5, height: editor.height),
            opacity: hairlineOpacity)
        drawCaretLine()
        drawGuides()
        var stretches: [[(column: Int, length: Int, key: ThemeColorKey)]] = []
        for (index, tokens) in lines.enumerated() {
            let baseline = Layout.lineTop(index) + 12.5
            let active = index == sample.caretLine
            label(
                active ? .gutterActiveText : .gutterText, active ? "caret line number" : "line number", "\(index + 1)",
                x: editor.minX + Layout.gutterWidth - 12, baseline: baseline - 0.5, size: 10.5, mono: true, anchor: .end)
            let selected = active && !caretColumns.isEmpty ? caretColumns : nil
            stretches.append(code(tokens, x: Layout.codeX, baseline: baseline, size: Layout.codeSize, part: "code", selected: selected))
        }
        drawGitMarks(lineCount: lines.count)
        drawMinimap(stretches)
    }

    /// The band on the caret's line, the selection on it and the caret at the selection's end.
    private mutating func drawCaretLine() {
        let top = Layout.lineTop(sample.caretLine)
        let advance = Layout.advance(Layout.codeSize)
        let columns = caretColumns
        let band = CGRect(
            x: Layout.editor.minX + Layout.gutterWidth, y: top, width: Layout.editor.width - Layout.gutterWidth - Layout.minimapWidth,
            height: Layout.codePitch)
        fill(.foreground, "caret line", band, opacity: bandOpacity)
        if !columns.isEmpty {
            let chosen = CGRect(
                x: Layout.codeX + Double(columns.lowerBound) * advance, y: top, width: Double(columns.count) * advance,
                height: Layout.codePitch)
            fill(.selection, "selected text", chosen, radius: 2)
        }
        let caretX = Layout.codeX + Double(columns.upperBound) * advance - 1
        fill(.cursor, "caret", CGRect(x: caretX, y: top + 1, width: 2, height: Layout.codePitch - 2))
    }

    /// How many guides each line shows: one per four columns of its indent; a blank line carries the fewer of
    /// the lines above and below it.
    static func guideLevels(_ lines: [String]) -> [Int] {
        let own: [Int?] = lines.map { line in
            line.allSatisfy { $0 == " " } ? nil : line.prefix { $0 == " " }.count / 4
        }
        return own.indices.map { index in
            if let level = own[index] { return level }
            let above = own[..<index].last { $0 != nil } ?? 0
            let below = own[(index + 1)...].first { $0 != nil } ?? 0
            return min(above ?? 0, below ?? 0)
        }
    }

    /// A guide per level on every line, the one of the caret's block in the active colour for as far as the
    /// block runs.
    private mutating func drawGuides() {
        let levels = Self.guideLevels(sample.textLines)
        guard levels.indices.contains(sample.caretLine) else { return }
        let caretLevel = levels[sample.caretLine]
        var block = sample.caretLine...sample.caretLine
        while block.lowerBound > 0, levels[block.lowerBound - 1] >= caretLevel { block = (block.lowerBound - 1)...block.upperBound }
        while block.upperBound + 1 < levels.count, levels[block.upperBound + 1] >= caretLevel {
            block = block.lowerBound...(block.upperBound + 1)
        }
        for (index, level) in levels.enumerated() {
            for guide in 0..<level {
                let active = guide == caretLevel - 1 && block.contains(index)
                let frame = CGRect(
                    x: Layout.codeX + Double(guide * 4) * Layout.advance(Layout.codeSize), y: Layout.lineTop(index), width: 1,
                    height: Layout.codePitch)
                fill(active ? .activeIndentGuide : .indentGuide, active ? "active indent guide" : "indent guide", frame)
            }
        }
    }

    private mutating func drawGitMarks(lineCount: Int) {
        let x = Layout.editor.minX + Layout.gutterWidth - 5
        for line in Self.addedLines where line < lineCount {
            fill(.gitAdded, "added lines", CGRect(x: x, y: Layout.lineTop(line), width: 3, height: Layout.codePitch))
        }
        if Self.modifiedLine < lineCount {
            fill(.gitModified, "modified line", CGRect(x: x, y: Layout.lineTop(Self.modifiedLine), width: 3, height: Layout.codePitch))
        }
        if Self.deletionAbove < lineCount {
            let y = Layout.lineTop(Self.deletionAbove)
            polygon(.gitDeleted, "deleted lines", [CGPoint(x: x, y: y - 3.5), CGPoint(x: x + 5, y: y), CGPoint(x: x, y: y + 3.5)])
        }
    }

    /// The minimap: the sample's stretches as thin bars, twice over so it reads as a longer file, the lens
    /// over the part the editor shows, the caret's line and git's marks at its left edge.
    private mutating func drawMinimap(_ stretches: [[(column: Int, length: Int, key: ThemeColorKey)]]) {
        let map = Layout.minimap
        let pitch = 3.0
        func rowTop(_ row: Int) -> Double { map.minY + 5 + Double(row) * pitch }
        fill(.border, "minimap edge", CGRect(x: map.minX, y: map.minY, width: 1, height: map.height))
        fill(
            .foreground, "minimap lens", CGRect(x: map.minX, y: map.minY, width: map.width, height: rowTop(stretches.count) + 4 - map.minY),
            opacity: lensOpacity)
        for copy in 0..<2 {
            for (index, line) in stretches.enumerated() {
                for stretch in line {
                    let x = map.minX + 6 + Double(stretch.column) * 0.85
                    let width = min(Double(stretch.length) * 0.85, map.maxX - 3 - x)
                    guard width > 0 else { continue }
                    let top = rowTop(copy * (stretches.count + 2) + index)
                    fill(stretch.key, "minimap text", CGRect(x: x, y: top, width: width, height: 1.6), opacity: 0.8)
                }
            }
        }
        fill(.cursor, "minimap caret line", CGRect(x: map.minX, y: rowTop(sample.caretLine), width: map.width, height: 2))
        for line in Self.addedLines where line < stretches.count {
            fill(.gitAdded, "minimap added mark", CGRect(x: map.minX, y: rowTop(line), width: 2.5, height: pitch))
        }
        if Self.modifiedLine < stretches.count {
            fill(.gitModified, "minimap modified mark", CGRect(x: map.minX, y: rowTop(Self.modifiedLine), width: 2.5, height: pitch))
        }
        if Self.deletionAbove < stretches.count {
            fill(.gitDeleted, "minimap deleted mark", CGRect(x: map.minX, y: rowTop(Self.deletionAbove) - 1, width: 2.5, height: 2))
        }
    }
}
