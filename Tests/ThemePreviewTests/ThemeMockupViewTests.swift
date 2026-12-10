//
//  ThemeMockupViewTests.swift
//  ThemePreviewTests
//
//  The mockup on screen: drawn in the palette's colours, fitted to the width, answering the pointer and a click.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import AppKit
import ThemeModel
import XCTest

@testable import ThemePreview

@MainActor
final class ThemeMockupViewTests: XCTestCase {
    /// A view in a window of `width`, showing Carbon with `change` applied.
    private func hosted(width: Double, _ change: (inout ThemePalette) -> Void = { _ in }) -> (ThemeMockupView, NSWindow) {
        var palette = BuiltInThemes.carbon
        change(&palette)
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: width, height: 600), styleMask: [.titled], backing: .buffered, defer: false)
        let view = ThemeMockupView(frame: CGRect(x: 0, y: 0, width: width, height: 600))
        window.contentView = view
        view.scene = ThemeMockup.scene(for: palette)
        return (view, window)
    }

    private func centre(_ part: String, _ key: ThemeColorKey, in view: ThemeMockupView) throws -> CGPoint {
        let frame = try XCTUnwrap(view.scene?.elements.first { $0.part == part && $0.key == key }).frame
        return CGPoint(x: frame.midX, y: frame.midY)
    }

    /// The red, green and blue of the drawn scene at a point of it.
    private func pixel(_ view: ThemeMockupView, at point: CGPoint) throws -> [Int] {
        let bitmap = try XCTUnwrap(view.image(scale: 2))
        let colour = try XCTUnwrap(bitmap.colorAt(x: Int(point.x * 2), y: Int(point.y * 2)))
        return [colour.redComponent, colour.greenComponent, colour.blueComponent].map { Int(($0 * 255).rounded()) }
    }

    func testEachKeysColourIsWhatIsDrawnWhereItPaints() throws {
        let (view, _) = hosted(width: 800) {
            $0.keyword = "#00FF00"
            $0.sidebarBackground = "#FF0000"
            $0.statusBackground = "#0000FF"
        }
        XCTAssertEqual(try pixel(view, at: try centre("swatch", .keyword, in: view)), [0, 255, 0])
        let sidebar = try XCTUnwrap(view.scene?.elements.first { $0.part == "sidebar" }).frame
        XCTAssertEqual(try pixel(view, at: CGPoint(x: sidebar.midX, y: sidebar.maxY - 20)), [255, 0, 0])
        let status = try XCTUnwrap(view.scene?.elements.first { $0.part == "status bar" }).frame
        XCTAssertEqual(try pixel(view, at: CGPoint(x: status.midX + 40, y: status.midY)), [0, 0, 255])
        // Text is drawn in its key's colour: the keyword `const` puts green ink on the page.
        let word = try XCTUnwrap(view.scene?.elements.first { $0.group == "keyword" && $0.part == "code" }).frame
        let bitmap = try XCTUnwrap(view.image(scale: 2))
        var green = 0
        for x in Int(word.minX * 2)..<Int(word.maxX * 2) {
            for y in Int(word.minY * 2)..<Int(word.maxY * 2) {
                if let colour = bitmap.colorAt(x: x, y: y), colour.greenComponent > 0.6, colour.redComponent < 0.3 { green += 1 }
            }
        }
        XCTAssertGreaterThan(green, 20, "no keyword ink where the keyword stands")
    }

    func testTheSceneFitsTheWidthWithinItsRange() throws {
        let sceneWidth = ThemeMockup.scene(for: BuiltInThemes.carbon).size.width
        XCTAssertEqual(hosted(width: 600).0.scale, 600 / sceneWidth, accuracy: 0.03)
        XCTAssertEqual(hosted(width: 300).0.scale, ThemeMockupView.scaleRange.lowerBound)
        let (wide, _) = hosted(width: 2_000)
        XCTAssertEqual(wide.scale, ThemeMockupView.scaleRange.upperBound)
        // Past the range the scene is centred: its left edge stands in from the window's.
        XCTAssertEqual(wide.windowPoint(forScenePoint: .zero).x, (2_000 - sceneWidth * 1.5) / 2, accuracy: 12)
    }

    func testAClickReportsTheKeyUnderItAtAnyWidth() throws {
        for width in [520.0, 800, 2_000] {
            let (view, window) = hosted(width: width)
            var picked: [ThemeColorKey] = []
            var places: [CGPoint] = []
            var clicked: [CGPoint] = []
            view.onPick = { key, place in
                picked.append(key)
                places.append(place)
            }
            for (part, key) in [("main button", ThemeColorKey.buttonBackground), ("swatch", .ansiCyan), ("selected row bar", .accent)] {
                var at = try centre(part, key, in: view)
                if part == "main button" { at.y -= 8 }  // above its title
                view.reveal(scenePoint: at)
                let point = view.windowPoint(forScenePoint: at)
                clicked.append(view.convert(point, from: nil))
                let event = try XCTUnwrap(
                    NSEvent.mouseEvent(
                        with: .leftMouseUp, location: point, modifierFlags: [], timestamp: 0, windowNumber: window.windowNumber,
                        context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
                // The window is never shown, so the click goes to whatever the window's own hit-test finds there.
                try XCTUnwrap(window.contentView?.hitTest(point), "\(part) at width \(width)").mouseUp(with: event)
            }
            XCTAssertEqual(picked, [.buttonBackground, .ansiCyan, .accent], "at width \(width)")
            // Where the click was is reported in the VIEW's coordinates, whatever the drawing is scrolled to: the
            // key list's swatch is far down the drawing and well inside the view.
            XCTAssertEqual(places, clicked, "at width \(width)")
            XCTAssertTrue(places.allSatisfy { view.bounds.contains($0) }, "\(places) at width \(width)")
        }
    }

    func testThePointerReportsWhatItIsOverOncePerChange() throws {
        let (view, _) = hosted(width: 800)
        let canvas = view.canvas
        var reported: [String?] = []
        view.onHover = { reported.append($0?.part) }
        let caret = canvas.viewPoint(try centre("caret", .cursor, in: view))
        canvas.hover(at: caret)
        canvas.hover(at: CGPoint(x: caret.x + 0.2, y: caret.y))
        XCTAssertEqual(view.hoveredElement?.key, .cursor)
        canvas.hover(at: CGPoint(x: 2, y: 2))
        XCTAssertNil(view.hoveredElement)
        XCTAssertEqual(reported, ["caret", nil])
        // A new scene forgets the hover: its element may be gone.
        canvas.hover(at: caret)
        view.scene = ThemeMockup.scene(for: BuiltInThemes.oneDark)
        XCTAssertNil(view.hoveredElement)
    }
}
