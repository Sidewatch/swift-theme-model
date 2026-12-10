//
//  ThemeMockupView.swift
//  ThemePreview
//
//  A theme mockup on screen: scaled to the view's width, scrolled, answering the pointer.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import AppKit
import ThemeModel

/// Shows a ``ThemeMockupScene``: drawn to the view's width (within ``scaleRange``, centred past its upper
/// end), scrolled when it is taller than the view. The element under the pointer is reported and outlined
/// with everything else its key paints; a click reports the key. Sizes are frames set on resize, never
/// constraints, so the view's own size never depends on what it shows.
public final class ThemeMockupView: NSView {
    /// How far the scene is scaled to fit the width before it scrolls sideways (below) or is centred (above).
    public static let scaleRange = 0.6...1.5

    /// The scene on show. Setting an equal scene redraws nothing.
    public var scene: ThemeMockupScene? {
        get { canvas.scene }
        set {
            canvas.scene = newValue
            if let hex = newValue?.pageHex { scroll.backgroundColor = Self.colour(hex) }
            layoutCanvas()
        }
    }
    /// Called when the element under the pointer changes; nil over the page or outside.
    public var onHover: ((ThemeMockupElement?) -> Void)? {
        get { canvas.onHover }
        set { canvas.onHover = newValue }
    }
    /// Called with the key of the element clicked and where the click was, in this view's coordinates: where a
    /// host shows something beside the part (a colour picker).
    public var onPick: ((ThemeColorKey, CGPoint) -> Void)? {
        didSet {
            guard let onPick else { return canvas.onPick = nil }
            canvas.onPick = { [weak self] key, inWindow in onPick(key, self?.convert(inWindow, from: nil) ?? inWindow) }
        }
    }
    /// The menu a right-click on the drawing opens.
    public var contextMenu: NSMenu? {
        get { canvas.menu }
        set { canvas.menu = newValue }
    }
    /// The element under the pointer.
    public var hoveredElement: ThemeMockupElement? { canvas.hovered }
    /// The scale the scene is drawn at.
    public var scale: Double { canvas.scale }

    private let scroll = NSScrollView()
    let canvas = ThemeMockupCanvasView()

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        scroll.frame = bounds
        scroll.autoresizingMask = [.width, .height]
        scroll.hasVerticalScroller = true
        scroll.hasHorizontalScroller = true
        scroll.autohidesScrollers = true
        scroll.borderType = .noBorder
        scroll.drawsBackground = true
        scroll.documentView = canvas
        addSubview(scroll)
        setAccessibilityElement(true)
        setAccessibilityRole(.image)
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public override var acceptsFirstResponder: Bool { true }

    public override func resizeSubviews(withOldSize oldSize: NSSize) {
        super.resizeSubviews(withOldSize: oldSize)
        layoutCanvas()
    }

    /// Where a point of the scene is in the window: what a test clicks.
    public func windowPoint(forScenePoint point: CGPoint) -> CGPoint { canvas.convert(canvas.viewPoint(point), to: nil) }

    /// Scrolls so a point of the scene is in view.
    public func reveal(scenePoint point: CGPoint) {
        let at = canvas.viewPoint(point)
        canvas.scrollToVisible(CGRect(x: at.x - 20, y: at.y - 20, width: 40, height: 40))
    }

    /// The whole scene as the view draws it, at `scale` pixels a point: for a test, or a picture to keep.
    public func image(scale: Double = 2) -> NSBitmapImageRep? {
        guard let scene = canvas.scene else { return nil }
        let renderer = ThemeMockupCanvasView(frame: CGRect(origin: .zero, size: scene.size))
        renderer.scene = scene
        guard
            let bitmap = NSBitmapImageRep(
                bitmapDataPlanes: nil, pixelsWide: Int(scene.size.width * scale), pixelsHigh: Int(scene.size.height * scale),
                bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0,
                bitsPerPixel: 0)
        else { return nil }
        bitmap.size = scene.size
        renderer.cacheDisplay(in: renderer.bounds, to: bitmap)
        return bitmap
    }

    /// Fits the drawing to the width the scroll view shows.
    private func layoutCanvas() {
        guard let scene = canvas.scene, scene.size.width > 0 else { return }
        let width = scroll.contentSize.width
        let scale = min(max(width / scene.size.width, Self.scaleRange.lowerBound), Self.scaleRange.upperBound)
        let drawn = CGSize(width: scene.size.width * scale, height: scene.size.height * scale)
        canvas.scale = scale
        canvas.inset = max(0, (width - drawn.width) / 2).rounded()
        canvas.setFrameSize(CGSize(width: max(width, drawn.width), height: drawn.height))
    }

    private static func colour(_ hex: String) -> NSColor {
        let value = UInt32(hex.dropFirst(), radix: 16) ?? 0
        return NSColor(
            srgbRed: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255, blue: Double(value & 0xFF) / 255,
            alpha: 1)
    }
}
