//
//  ThemeMockupSVG.swift
//  ThemeModel
//
//  A theme mockup written as an SVG, one layer group per theme key.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import CoreGraphics
import Foundation

/// A theme mockup as an SVG a design tool opens: one `<g>` per group, named for the theme key that paints
/// everything in it, so selecting a group and changing its colour recolours that key everywhere. Every
/// element carries its own fill (no stylesheet, which design tools drop).
public enum ThemeMockupSVG {
    static let sans = "Inter, 'SF Pro Text', -apple-system, 'Helvetica Neue', Arial, sans-serif"
    static let mono = "'JetBrains Mono', 'SF Mono', Menlo, monospace"

    /// `scene` as an SVG document titled `title`.
    public static func svg(_ scene: ThemeMockupScene, title: String) -> String {
        let width = number(scene.size.width)
        let height = number(scene.size.height)
        var lines = [
            "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"\(width)\" height=\"\(height)\" viewBox=\"0 0 \(width) \(height)\">",
            "<title>\(escape(title))</title>",
        ]
        var counts: [String: Int] = [:]
        for group in scene.groups {
            lines.append("<g id=\"\(escape(group))\">")
            for element in scene.elements where element.group == group {
                let name = element.part.replacingOccurrences(of: " ", with: "-")
                counts[name, default: 0] += 1
                lines.append("  " + tag(element, id: counts[name] == 1 ? name : "\(name)-\(counts[name] ?? 0)"))
            }
            lines.append("</g>")
        }
        return (lines + ["</svg>"]).joined(separator: "\n") + "\n"
    }

    private static func tag(_ element: ThemeMockupElement, id: String) -> String {
        let frame = element.frame
        let paint = "fill=\"\(element.hex)\"" + (element.opacity < 1 ? " opacity=\"\(number(element.opacity))\"" : "")
        let head = "id=\"\(escape(id))\""
        switch element.shape {
        case .rect(let radius):
            let box =
                "x=\"\(number(frame.minX))\" y=\"\(number(frame.minY))\" width=\"\(number(frame.width))\" height=\"\(number(frame.height))\""
            return "<rect \(head) \(box)\(radius > 0 ? " rx=\"\(number(radius))\"" : "") \(paint)/>"
        case .outline(let radius):
            let line = frame.insetBy(dx: 0.5, dy: 0.5)
            let box =
                "x=\"\(number(line.minX))\" y=\"\(number(line.minY))\" width=\"\(number(line.width))\" height=\"\(number(line.height))\""
            let stroke =
                "fill=\"none\" stroke=\"\(element.hex)\" stroke-width=\"1\""
                + (element.opacity < 1 ? " opacity=\"\(number(element.opacity))\"" : "")
            return "<rect \(head) \(box)\(radius > 0 ? " rx=\"\(number(max(0, radius - 0.5)))\"" : "") \(stroke)/>"
        case .ellipse:
            let centre =
                "cx=\"\(number(frame.midX))\" cy=\"\(number(frame.midY))\" rx=\"\(number(frame.width / 2))\" ry=\"\(number(frame.height / 2))\""
            return "<ellipse \(head) \(centre) \(paint)/>"
        case .polygon(let points):
            let list = points.map { "\(number($0.x)),\(number($0.y))" }.joined(separator: " ")
            return "<polygon \(head) points=\"\(list)\" \(paint)/>"
        case .text(let text):
            let weight = ["regular": "400", "medium": "500", "semibold": "600"][text.weight.rawValue] ?? "400"
            let font = "font-family=\"\(text.monospaced ? mono : sans)\" font-size=\"\(number(text.size))\" font-weight=\"\(weight)\""
            let anchor = text.anchor == .start ? "" : " text-anchor=\"\(text.anchor.rawValue)\""
            let place = "x=\"\(number(text.x))\" y=\"\(number(text.baseline))\""
            return "<text \(head) \(place) \(font)\(anchor) \(paint) xml:space=\"preserve\">\(escape(text.string))</text>"
        }
    }

    /// A number with at most two decimals and no trailing zeros.
    static func number(_ value: Double) -> String {
        let rounded = (value * 100).rounded() / 100
        return rounded == rounded.rounded() ? String(Int(rounded)) : String(rounded)
    }

    static func escape(_ text: String) -> String {
        text.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;").replacingOccurrences(of: "\"", with: "&quot;")
    }
}
