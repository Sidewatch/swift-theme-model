//
//  ThemeMockupCanvasView.swift
//  ThemePreview
//
//  Draws a theme mockup's scene at a scale, and says what is under the pointer.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import AppKit
import ThemeModel

/// The drawing itself: a scene's elements at `scale`, moved right by `inset` when the view is wider than the
/// scene. The element under the pointer is outlined, with a fainter outline on everything else the same key
/// paints, so one glance shows every place a colour goes.
final class ThemeMockupCanvasView: NSView {
    var scene: ThemeMockupScene? {
        didSet {
            guard scene != oldValue else { return }
            hovered = nil
            needsDisplay = true
        }
    }
    var scale = 1.0 { didSet { if scale != oldValue { needsDisplay = true } } }
    var inset = 0.0 { didSet { if inset != oldValue { needsDisplay = true } } }
    var onHover: ((ThemeMockupElement?) -> Void)?
    /// Called with the key of the element clicked and where the click was, in the window's coordinates.
    var onPick: ((ThemeColorKey, CGPoint) -> Void)?

    private(set) var hovered: ThemeMockupElement? {
        didSet {
            guard hovered != oldValue else { return }
            needsDisplay = true
            onHover?(hovered)
        }
    }
    private let text = ThemeMockupTextCache()
    private var colours: [String: CGColor] = [:]

    nonisolated override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    nonisolated override var isOpaque: Bool { true }

    /// A point of the view as a point of the scene, and back.
    func scenePoint(_ point: CGPoint) -> CGPoint { CGPoint(x: (point.x - inset) / scale, y: point.y / scale) }
    func viewPoint(_ point: CGPoint) -> CGPoint { CGPoint(x: point.x * scale + inset, y: point.y * scale) }

    // MARK: - Drawing

    override func draw(_ dirtyRect: NSRect) {
        guard let scene, let context = NSGraphicsContext.current?.cgContext else { return }
        context.setFillColor(colour(scene.pageHex, opacity: 1))
        context.fill(dirtyRect)
        context.saveGState()
        context.translateBy(x: inset, y: 0)
        context.scaleBy(x: scale, y: scale)
        let visible = CGRect(
            origin: scenePoint(dirtyRect.origin), size: CGSize(width: dirtyRect.width / scale, height: dirtyRect.height / scale))
        for element in scene.elements where element.frame.insetBy(dx: -48, dy: -6).intersects(visible) { draw(element, in: context) }
        drawHover(in: context, scene: scene)
        context.restoreGState()
    }

    private func draw(_ element: ThemeMockupElement, in context: CGContext) {
        context.setFillColor(colour(element.hex, opacity: element.opacity))
        switch element.shape {
        case .rect(let radius):
            if radius > 0 {
                context.addPath(CGPath(roundedRect: element.frame, cornerWidth: radius, cornerHeight: radius, transform: nil))
                context.fillPath()
            } else {
                context.fill(element.frame)
            }
        case .outline(let radius):
            let line = element.frame.insetBy(dx: 0.5, dy: 0.5)
            let corner = max(0, radius - 0.5)
            context.setStrokeColor(colour(element.hex, opacity: element.opacity))
            context.setLineWidth(1)
            context.addPath(CGPath(roundedRect: line, cornerWidth: corner, cornerHeight: corner, transform: nil))
            context.strokePath()
        case .ellipse:
            context.fillEllipse(in: element.frame)
        case .polygon(let points):
            guard let first = points.first else { return }
            context.move(to: first)
            points.dropFirst().forEach { context.addLine(to: $0) }
            context.closePath()
            context.fillPath()
        case .text(let run):
            let made = text.line(for: run)
            let x = run.anchor == .start ? run.x : run.x - made.width * (run.anchor == .middle ? 0.5 : 1)
            context.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
            context.textPosition = CGPoint(x: x, y: run.baseline)
            CTLineDraw(made.line, context)
        }
    }

    /// An outline round the element under the pointer, and a fainter one round everything else its key paints
    /// that is big enough to outline.
    private func drawHover(in context: CGContext, scene: ThemeMockupScene) {
        guard let hovered, let key = hovered.key else { return }
        let ink = colour(Self.isDark(scene.pageHex) ? "#FFFFFF" : "#000000", opacity: 1)
        context.setLineWidth(1 / scale)
        for element in scene.elements where element.key == key && (element == hovered || element.frame.height >= 6) {
            context.setStrokeColor(ink.copy(alpha: element == hovered ? 0.95 : 0.38) ?? ink)
            context.addPath(CGPath(roundedRect: element.frame.insetBy(dx: -2, dy: -2), cornerWidth: 2.5, cornerHeight: 2.5, transform: nil))
            context.strokePath()
        }
    }

    private func colour(_ hex: String, opacity: Double) -> CGColor {
        let base: CGColor
        if let known = colours[hex] {
            base = known
        } else {
            let value = UInt32(hex.dropFirst(), radix: 16) ?? 0
            base = CGColor(
                srgbRed: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255, blue: Double(value & 0xFF) / 255,
                alpha: 1)
            colours[hex] = base
        }
        return opacity >= 1 ? base : base.copy(alpha: opacity) ?? base
    }

    private static func isDark(_ hex: String) -> Bool {
        let value = UInt32(hex.dropFirst(), radix: 16) ?? 0
        return (value >> 16) & 0xFF + (value >> 8) & 0xFF + value & 0xFF < 384
    }

    // MARK: - Pointer

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(
            NSTrackingArea(rect: .zero, options: [.mouseMoved, .mouseEnteredAndExited, .activeInActiveApp, .inVisibleRect], owner: self))
    }

    override func mouseMoved(with event: NSEvent) { hover(at: convert(event.locationInWindow, from: nil)) }
    override func mouseExited(with event: NSEvent) { hovered = nil }

    override func mouseUp(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        hover(at: point)
        guard bounds.contains(point), let key = hovered?.key else { return }
        onPick?(key, event.locationInWindow)
    }

    /// Makes the element at `point` of the view the hovered one.
    func hover(at point: CGPoint) {
        let element = scene?.element(at: scenePoint(point))
        hovered = element?.key == nil ? nil : element
    }
}
