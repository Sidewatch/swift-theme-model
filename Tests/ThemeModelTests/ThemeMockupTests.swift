//
//  ThemeMockupTests.swift
//  ThemeModelTests
//
//  The mockup: every key painted in the window, in its own colour and group; the samples; the SVG.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import ThemeModel

final class ThemeMockupTests: XCTestCase {
    /// One Dark with a different colour under every key, so an element's colour names the key that painted it.
    private func numbered() -> ThemePalette {
        var palette = BuiltInThemes.oneDark
        for (index, key) in ThemeColorKey.allCases.enumerated() { palette.setHex(String(format: "#00%02X00", index + 1), for: key) }
        return palette
    }

    func testEveryKeyPaintsInTheWindowInItsOwnColourAndGroup() {
        // A sample shows the syntax colours its language has, and guides only where it indents; the first one, and
        // the samples after it between them, show all.
        let syntax: Set<ThemeColorKey> = [
            .comment, .string, .keyword, .type, .number, .function, .variable, .property, .identifier, .indentGuide, .activeIndentGuide,
        ]
        var shown: Set<ThemeColorKey> = []
        for (place, sample) in ThemeMockupSamples.all.enumerated() {
            let scene = ThemeMockup.scene(for: numbered(), sample: sample)
            for (index, key) in ThemeColorKey.allCases.enumerated() {
                let own = scene.elements.filter { $0.group == key.rawValue }
                XCTAssertEqual(own.filter { $0.part == "swatch" }.count, 1, "\(key) in \(sample.name)")
                let painted = !own.filter { $0.part != "swatch" }.isEmpty
                if painted, place > 0 { shown.insert(key) }
                XCTAssertTrue(painted || (place > 0 && syntax.contains(key)), "\(key) paints nothing in the window showing \(sample.name)")
                XCTAssertTrue(own.allSatisfy { $0.hex == String(format: "#00%02X00", index + 1) && $0.key == key }, "\(key)")
            }
            let bounds = CGRect(origin: .zero, size: scene.size)
            XCTAssertTrue(scene.elements.allSatisfy { bounds.insetBy(dx: -1, dy: -1).contains($0.frame) }, sample.name)
        }
        XCTAssertTrue(syntax.isSubset(of: shown), "the samples after the first leave out \(syntax.subtracting(shown))")
    }

    /// The window's bars and lines are the app's: what `border` paints and what it does not, the soft line between
    /// tabs, and the line between panes, a key of its own.
    func testBarsAndLinesWearWhatTheWindowGivesThem() throws {
        let scene = ThemeMockup.scene(for: numbered())
        func parts(_ name: String) -> [ThemeMockupElement] { scene.elements.filter { $0.part == name } }
        XCTAssertEqual(parts("title bar").map(\.key), [.background], "the window's own background shows through the title bar")
        XCTAssertEqual(parts("breadcrumb bar").map(\.key), [.tabBarBackground])
        XCTAssertEqual(parts("status bar").map(\.key), [.statusBackground])
        for gone in ["title bar edge", "status bar edge", "sidebar edge"] {
            XCTAssertTrue(parts(gone).isEmpty, "the window draws no \(gone)")
        }

        // Everything the border colour paints in the window, and nothing else.
        let border = scene.elements.filter { $0.group == ThemeColorKey.border.rawValue && $0.part != "swatch" }
        XCTAssertEqual(
            Set(border.map(\.part)),
            ["tab strip edge", "breadcrumb edge", "section divider", "terminal edge", "minimap edge", "message field edge"])
        let strip = try XCTUnwrap(parts("tab strip").first).frame
        let edge = try XCTUnwrap(parts("tab strip edge").first)
        XCTAssertEqual(parts("tab strip edge").count, 1)
        XCTAssertEqual(edge.frame, CGRect(x: strip.minX, y: strip.maxY - 1, width: strip.width, height: 1), "under the active tab too")

        // Between tabs: the foreground at a whisper, short of the strip's edges, and none beside the active tab.
        let active = try XCTUnwrap(parts("active tab").first).frame
        let dividers = parts("tab divider")
        XCTAssertEqual(dividers.map(\.key), [.foreground])
        XCTAssertEqual(dividers.first?.opacity, 0.10)
        let divider = try XCTUnwrap(dividers.first).frame
        XCTAssertGreaterThan(divider.minX, active.maxX, "not on the active tab's edge, nor on the edge of the tab before it")
        XCTAssertEqual(divider.minY, strip.minY + 4)
        XCTAssertEqual(divider.maxY, strip.maxY - 4)

        // Between the sidebar and the editor: the pane divider, down the sidebar's inner edge.
        let pane = try XCTUnwrap(parts("pane divider").first)
        let side = ThemeMockupLayout.sidebar
        XCTAssertEqual(parts("pane divider").count, 1)
        XCTAssertEqual(pane.key, .paneDivider)
        XCTAssertEqual(pane.group, ThemeColorKey.paneDivider.rawValue)
        XCTAssertEqual(pane.frame, CGRect(x: side.maxX - 1, y: side.minY, width: 1, height: side.height))
        XCTAssertEqual(pane.hex, numbered().paneDivider)
        XCTAssertEqual(scene.key(at: CGPoint(x: pane.frame.midX, y: side.maxY - 3)), .paneDivider, "a pointer on it finds its key")

        // A theme that names none gets the system's separator for its appearance; one with an alpha keeps it.
        func paneLine(_ change: (inout ThemePalette) -> Void) throws -> ThemeMockupElement {
            var palette = numbered()
            change(&palette)
            return try XCTUnwrap(ThemeMockup.scene(for: palette).elements.first { $0.part == "pane divider" })
        }
        let dark = try paneLine { $0.paneDivider = nil }
        XCTAssertEqual(dark.hex, "#FFFFFF")
        XCTAssertEqual(dark.opacity, 31.0 / 255, accuracy: 0.0001)
        let light = try paneLine {
            $0.paneDivider = nil; $0.appearance = "light"
        }
        XCTAssertEqual(light.hex, "#000000")
        XCTAssertEqual(light.opacity, 26.0 / 255, accuracy: 0.0001)
        let hidden = try paneLine { $0.paneDivider = "#12345600" }
        XCTAssertEqual([hidden.hex, "\(hidden.opacity)"], ["#123456", "0.0"], "a theme may hide the line")
        var lightPalette = numbered()
        lightPalette.appearance = "light"
        XCTAssertEqual(ThemeMockup.scene(for: lightPalette).elements.first { $0.part == "tab divider" }?.opacity, 0.08)
    }

    /// The sidebar's selected row is its own two colours, the switch's knob is whatever reads on the accent, and
    /// the message field is the page colour inside a border, as the app draws each.
    func testTheSidebarsSelectedRowKnobAndMessageFieldAreTheApps() throws {
        let palette = numbered()
        let scene = ThemeMockup.scene(for: palette)
        func parts(_ name: String, in scene: ThemeMockupScene) -> [ThemeMockupElement] { scene.elements.filter { $0.part == name } }

        // The selected row: its fill and everything written on it.
        let row = try XCTUnwrap(parts("selected row", in: scene).first)
        XCTAssertEqual(row.key, .sidebarSelection)
        XCTAssertEqual(row.hex, palette.sidebarSelection)
        let name = try XCTUnwrap(parts("selected file name", in: scene).first)
        XCTAssertEqual(parts("selected file name", in: scene).count, 1)
        XCTAssertEqual(name.key, .sidebarSelectionText)
        XCTAssertEqual(name.hex, palette.sidebarSelectionText)
        XCTAssertTrue(row.frame.contains(CGPoint(x: name.frame.minX + 1, y: name.frame.midY)), "the name stands on the row")
        XCTAssertEqual(parts("selected file icon", in: scene).map(\.key), [.sidebarSelectionText])
        let plainNames = scene.elements.filter { ["file name", "changed file name", "file icon"].contains($0.part) }
        XCTAssertFalse(plainNames.contains { row.frame.intersects($0.frame) }, "nothing on the row keeps a plain row's colour")
        XCTAssertFalse(
            scene.elements.contains { $0.key == .selection && row.frame.intersects($0.frame) }, "the text selection is not on it")

        // A theme that names neither: the row is the selection colour and its name the sidebar's text.
        var bare = palette
        bare.sidebarSelection = nil
        bare.sidebarSelectionText = nil
        let bareScene = ThemeMockup.scene(for: bare)
        XCTAssertEqual(parts("selected row", in: bareScene).first?.hex, palette.selection)
        XCTAssertEqual(parts("selected file name", in: bareScene).first?.hex, palette.sidebarText)

        // The switch's knob: a soft black where white is lost on the accent, white on any other (a mid blue
        // among them), and a pointer on it means the accent.
        func knob(accent: String) throws -> ThemeMockupElement {
            var changed = palette
            changed.accent = accent
            return try XCTUnwrap(ThemeMockup.scene(for: changed).elements.first { $0.part == "switch knob" })
        }
        let onLight = try knob(accent: "#CCFF00")
        XCTAssertEqual([onLight.hex, "\(onLight.opacity)"], ["#000000", "0.85"])
        let onDeep = try knob(accent: "#3B9EFF")
        XCTAssertEqual([onDeep.hex, "\(onDeep.opacity)"], ["#FFFFFF", "1.0"])
        let onMid = try knob(accent: "#61AFEF")
        XCTAssertEqual([onMid.hex, "\(onMid.opacity)"], ["#FFFFFF", "1.0"])
        XCTAssertEqual(onLight.key, .accent)

        // The message field: the page colour and nothing washed over it, inside a border line.
        let field = parts("message field", in: scene)
        XCTAssertEqual(field.map(\.key), [.background])
        XCTAssertEqual(field.first?.opacity, 1)
        let edge = try XCTUnwrap(parts("message field edge", in: scene).first)
        XCTAssertEqual(edge.key, .border)
        XCTAssertEqual(edge.shape, .outline(cornerRadius: 4))
        XCTAssertEqual(edge.frame, field.first?.frame)
        XCTAssertEqual(scene.key(at: CGPoint(x: edge.frame.maxX - 12, y: edge.frame.maxY - 8)), .background, "inside the line is the field")
        XCTAssertEqual(scene.key(at: CGPoint(x: edge.frame.minX + 0.5, y: edge.frame.maxY - 8)), .border, "on the line is the border")
        // In the SVG the line is a stroke round nothing, half a unit inside the field's frame.
        let svg = ThemeMockupSVG.svg(scene, title: "t")
        let drawn = try XCTUnwrap(svg.split(separator: "\n").first { $0.contains("fill=\"none\"") })
        XCTAssertTrue(drawn.contains("stroke=\"\(edge.hex)\" stroke-width=\"1\""), String(drawn))
        XCTAssertTrue(drawn.contains("x=\"\(ThemeMockupSVG.number(edge.frame.minX + 0.5))\""), String(drawn))
        XCTAssertTrue(drawn.contains("width=\"\(ThemeMockupSVG.number(edge.frame.width - 1))\""), String(drawn))
        XCTAssertEqual(svg.components(separatedBy: "fill=\"none\"").count, 2, "and it is the only outline")
    }

    func testGroupsStandTogetherInTheStatedOrder() {
        let scene = ThemeMockup.scene(for: BuiltInThemes.carbon)
        XCTAssertEqual(scene.groups, ThemeMockup.groupOrder)
        XCTAssertEqual(Set(ThemeMockup.groupOrder).count, ThemeMockup.groupOrder.count)
        // Fills come before what is laid over them: the page under everything, the caret over the code.
        XCTAssertEqual(scene.elements.first?.part, "page background")
        let caret = scene.elements.firstIndex { $0.part == "caret" } ?? 0
        XCTAssertGreaterThan(caret, scene.elements.lastIndex { $0.part == "code" } ?? .max)
    }

    func testThePointerFindsTheKeyOnTop() throws {
        let scene = ThemeMockup.scene(for: BuiltInThemes.carbon)
        func centre(_ part: String) throws -> CGPoint {
            let frame = try XCTUnwrap(scene.elements.first { $0.part == part }).frame
            return CGPoint(x: frame.midX, y: frame.midY)
        }
        XCTAssertEqual(scene.key(at: try centre("caret")), .cursor)
        XCTAssertEqual(scene.key(at: try centre("main button")), .buttonForeground, "the title is over the button")
        XCTAssertEqual(scene.key(at: try centre("gutter").applying(.init(translationX: -14, y: 150))), .gutterBackground)
        XCTAssertEqual(scene.key(at: try centre("selected row bar")), .accent)
        XCTAssertNil(scene.key(at: CGPoint(x: 3, y: 3)), "the page is nobody's")
        let editor = ThemeMockupLayout.editor
        XCTAssertEqual(scene.key(at: CGPoint(x: editor.maxX - ThemeMockupLayout.minimapWidth - 6, y: editor.maxY - 4)), .background)
        let row = try XCTUnwrap(scene.elements.first { $0.part == "key name" && $0.key == .tabText })
        XCTAssertEqual(scene.key(at: CGPoint(x: row.frame.midX, y: row.frame.midY)), .tabText, "a key's name in the list stands for it")
    }

    func testAKeyLeftOutIsDimmedInTheListAndAnAlphaBecomesOpacity() throws {
        var palette = BuiltInThemes.carbon
        palette.indentGuide = nil
        palette.selection = "#11223380"
        let scene = ThemeMockup.scene(for: palette)
        func name(_ key: ThemeColorKey) throws -> ThemeMockupElement {
            try XCTUnwrap(scene.elements.first { $0.part == "key name" && $0.key == key })
        }
        XCTAssertEqual(try name(.indentGuide).opacity, 0.5)
        XCTAssertEqual(try name(.activeIndentGuide).opacity, 1)
        let selected = try XCTUnwrap(scene.elements.first { $0.part == "selected text" })
        XCTAssertEqual(selected.hex, "#112233")
        XCTAssertEqual(selected.opacity, 128.0 / 255, accuracy: 0.001)
        XCTAssertEqual(scene.pageHex, "#2B2B2E")
        palette.appearance = "light"
        XCTAssertNotEqual(ThemeMockup.scene(for: palette).pageHex, scene.pageHex)
    }

    func testEverySampleFitsTheEditorAndItsRolesCoverItExactly() throws {
        XCTAssertEqual(Set(ThemeMockupSamples.all.map(\.name)).count, ThemeMockupSamples.all.count)
        for sample in ThemeMockupSamples.all {
            let lines = sample.textLines
            XCTAssertTrue(sample.text.allSatisfy { $0.isASCII && $0 != "\t" }, sample.name)
            XCTAssertLessThanOrEqual(lines.count, ThemeMockupSample.lineLimit, sample.name)
            XCTAssertEqual(sample.roles.count, lines.count, sample.name)
            for (line, roles) in zip(lines, sample.roles) {
                XCTAssertLessThanOrEqual(line.count, ThemeMockupSample.columnLimit, "\(sample.name): \(line)")
                let tokens = try XCTUnwrap(ThemeMockupSample.tokens(of: line, roles: roles), "\(sample.name): \(line)")
                XCTAssertEqual(tokens.map(\.text).joined(), line)
            }
            XCTAssertTrue(lines[sample.caretLine].contains(sample.selection), sample.name)
            XCTAssertFalse(sample.selection.isEmpty, sample.name)
        }
    }

    func testRolesAreWrittenAndReadTheSameWay() throws {
        let line = "    const x = 12;"
        let roles =
            Array(repeating: "plain", count: 4) + Array(repeating: "keyword", count: 5) + [
                "plain", "identifier", "plain", "plain", "plain",
            ]
            + ["number", "number", "plain"]
        let encoded = try XCTUnwrap(ThemeMockupSample.encode(line, roles: roles))
        XCTAssertEqual(encoded, "k10i2-2n2-1", "a space takes the role of the text before it, or after it at the line's start")
        XCTAssertEqual(
            ThemeMockupSample.tokens(of: line, roles: encoded)?.map(\.key), [.keyword, .identifier, .foreground, .number, .foreground])
        XCTAssertNil(ThemeMockupSample.tokens(of: line, roles: "k10i2"), "runs that stop short")
        XCTAssertNil(ThemeMockupSample.tokens(of: line, roles: "k10i2-2n2-9"), "runs that run over")
        XCTAssertNil(ThemeMockupSample.tokens(of: line, roles: "q17"), "a letter that is no role")
        XCTAssertNil(ThemeMockupSample.encode(line, roles: ["plain"]))
        XCTAssertNil(ThemeMockupSample.encode("x", roles: ["nonsense"]))
        XCTAssertEqual(ThemeMockupSample.tokens(of: "<?", roles: "m2")?.first?.opacity, 0.55)
        let broken = ThemeMockupSample(name: "x", fileName: "x", caretLine: 0, selection: "", text: "let a", roles: ["k9"])
        XCTAssertEqual(broken.lines, [[ThemeMockupToken(text: "let a", key: .foreground)]], "a wrong entry shows plain, never shifted")
    }

    func testCodeIsPlacedByColumnAndASelectionWearsItsOwnTextColour() {
        var canvas = ThemeMockupCanvas(palette: BuiltInThemes.carbon, sample: ThemeMockupSamples.all[0])
        canvas.code(
            [ThemeMockupToken(text: "let  total = a + b", key: .keyword)], x: 100, baseline: 50, size: 10, part: "code", selected: 5..<10)
        let placed = canvas.elements.map { element -> String in
            guard case .text(let text) = element.shape else { return "" }
            return "\(element.group) \(Int(text.x)) \(text.string)"
        }
        XCTAssertEqual(placed, ["keyword 100 let", "selectionText 130 total", "keyword 166 = a + b"])
        XCTAssertEqual(ThemeMockupCanvas.guideLevels(["a {", "    b {", "", "        c", "    }", "", "}"]), [0, 1, 1, 2, 1, 0, 0])
    }

    func testTheSVGHasOneGroupPerKeyHoldingEverythingItPaints() throws {
        let palette = numbered()
        let scene = ThemeMockup.scene(for: palette, sample: try XCTUnwrap(ThemeMockupSamples.all.first { $0.name == "HTML" }))
        let svg = ThemeMockupSVG.svg(scene, title: "A & B")
        let document = try XMLDocument(xmlString: svg)
        let root = try XCTUnwrap(document.rootElement())
        XCTAssertEqual(root.attribute(forName: "viewBox")?.stringValue, "0 0 \(Int(scene.size.width)) \(Int(scene.size.height))")
        XCTAssertEqual(root.elements(forName: "title").first?.stringValue, "A & B")
        let groups = root.elements(forName: "g")
        XCTAssertEqual(groups.compactMap { $0.attribute(forName: "id")?.stringValue }, ThemeMockup.groupOrder)
        var ids: Set<String> = []
        for (index, key) in ThemeColorKey.allCases.enumerated() {
            let group = try XCTUnwrap(groups.first { $0.attribute(forName: "id")?.stringValue == key.rawValue })
            let children = (group.children ?? []).compactMap { $0 as? XMLElement }
            XCTAssertEqual(children.count, scene.elements.filter { $0.group == key.rawValue }.count, key.rawValue)
            // A filled shape carries its colour as its fill, an outline as its stroke.
            let paints = children.map { child -> String? in
                let fill = child.attribute(forName: "fill")?.stringValue
                return fill == "none" ? child.attribute(forName: "stroke")?.stringValue : fill
            }
            XCTAssertTrue(paints.allSatisfy { $0 == String(format: "#00%02X00", index + 1) }, key.rawValue)
        }
        for element in try document.nodes(forXPath: "//*[@id]").compactMap({ $0 as? XMLElement }) {
            XCTAssertTrue(ids.insert(element.attribute(forName: "id")?.stringValue ?? "").inserted)
        }
        XCTAssertTrue(svg.contains("&amp;amp;"), "the sample's own &amp; is text, written escaped")
        XCTAssertFalse(svg.contains("class="), "no stylesheet: a design tool drops it")
        XCTAssertEqual(ThemeMockupSVG.number(12.5), "12.5")
        XCTAssertEqual(ThemeMockupSVG.number(7), "7")
        XCTAssertEqual(ThemeMockupSVG.number(0.3333), "0.33")
    }
}
