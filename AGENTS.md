# Swift Theme Model

A tiny, dependency-free editor **theme model** + a robust **VS Code theme importer**. Import real-world `.json` color themes (including JSONC ones with comments) into a flat, `Codable` `ThemePalette`, or use the bundled built-in palettes. Pure Foundation, zero dependencies.

- Two modules: `ThemeModel` in `Sources/ThemeModel` (Foundation and CoreGraphics' geometry types, no views) and `ThemePreview` in `Sources/ThemePreview` (AppKit: the mockup as a view). Tests in `Tests/<Module>Tests`; `swift test` is the whole check.
- Swift 6 language mode, tools 6.2, macOS 14+, no dependencies unless the README says so.
- Part of the Sidewatch package family; every package follows the same layout and PR rules.

## Module map

- `Support/` — VSCodeTokenRules (scope → foreground, last rule wins), VSCodeUIColors (the colors map; `firstHex` reads the first key a theme sets), ThemePalette+Identifier (the colour of plain names, explicit or derived; `blendHex`), ThemePalette+IndentGuide (the guide colour and the active guide's, each explicit or derived, and each as an overlay), ThemePalette+GitColors (added, modified and deleted, explicit or derived; a derived modified never looks like added or deleted), ThemePalette+DiffColors (a diff's line and word tints as shares of the git colours, and the line's text: the git colour, moved toward white or black only as far as reading over its own tint at 3 to 1 takes), ColorDifference (CIEDE2000, checked against Sharma's published pairs), ThemePalette+Button (the main and secondary buttons' fills and text: a theme's own only where it stands off the page and its label reads, else derived), ContrastRatio (WCAG 2)
- `Core/` — the engine: BuiltInThemes, VSCodeThemeImporter
- `Enums/` — ThemeColorKey (the 51 colours a palette sets, each case's raw value its JSON key), ThemeMockupWeight, ThemeMockupAnchor
- Theme files, in `Support/`: ThemeColorKey+Roles (the 16 terminal keys in order, the 24 a theme must set, `summary`: what each key paints, in words), ThemePalette+ColorKeys (`hex(for:)`, `setHex(_:for:)`, `resolvedHex(for:)`: a palette read and written by key, a derived colour answered as the palette derives it), ThemeFile (a theme file read as TEXT, so a file that is not valid JSON at this keystroke still answers: `recognises` (16 of the 24 required keys at the top level, 64 KB at most), `entries`, `palette(from:over:)` (a whole colour replaces the base's, a half-typed one keeps it, an optional key left out is derived again), `valueRange(of:in:)` (the last duplicate wins, as a JSON decoder reads it), `key(at:in:)`, `adding(_:hex:to:)` (after the last pair, in the file's own indent and spacing), `missingKeys(in:)` and `addingMissing(from:to:)` (every key left out, in case order, as ONE edit whose selection is everything added)); `Internal/` ThemeFileScanner (the top-level string pairs, comments and nested values passed over)
- The mockup, `Mockup/`: ThemeMockup (`scene(for:sample:)`: a window drawn in a palette's colours, every key painting at least one part, with a list of every key below it; `groupOrder` is the paint order) and ThemeMockupCanvas+Chrome / +Editor / +Terminal / +Sidebar / +KeyList (one part of the window each); `Internal/` ThemeMockupLayout (all the geometry), ThemeMockupCanvas (the drawing calls; code placed by column at 0.6 em, a selection's columns in `selectionText`); `Support/` ThemeMockupScene+HitTest (`element(at:)`, the part on top; a thin part answers a point beside it), ThemeMockupSample+Lines (the role letters, `lines`, `encode`), ThemeMockupSamples (eight samples, their roles BAKED from a highlighter), ThemeMockupSVG (the scene as an SVG, one `<g>` per key)
- `ThemePreview` module — `Views/` ThemeMockupView (the scene in a scroll view, scaled to the width within `scaleRange`; `onHover`, `onPick` (the key and where in the view the click was), `contextMenu`, `image(scale:)`; laid out by frames, never constraints); `Internal/` ThemeMockupCanvasView (draws the elements, outlines the part under the pointer and every other part of its key), ThemeMockupTextCache (`CTLine`s kept by string and font, coloured at draw time; the system monospaced font kerned to 0.6 em so columns land where the scene placed them)
- `Models/` — value types — the shape of a thing, nothing else: ANSIColors, ThemePalette, ThemeOverlay (a colour and the opacity to lay it at), ThemeFileEntry, ThemeFileEdit, ThemeMockupScene, ThemeMockupElement, ThemeMockupShape, ThemeMockupText, ThemeMockupToken, ThemeMockupSample

## Rules

Read `CONTRIBUTING.md` for the folder layout and the pull-request rules.

@CONTRIBUTING.md

- **A new palette colour is optional, derived when absent, and written out by every built-in.** A palette saved
  before the colour existed must still decode (`indentGuide`, `selectionText` and `identifier` are the pattern), the
  importer leaves it nil unless the theme says, and `testEveryBuiltInSetsEveryColour` fails a built-in that leaves it
  to the derivation. A published theme's value comes from its authors' own file, named in its doc comment, and a test
  holds each one as written there.

- **A new palette colour also joins `ThemeColorKey`** (its case, its `summary`, its key path in `ThemePalette+ColorKeys`) **and paints a part of the mockup**: `testTheKeysAreExactlyTheColoursAPaletteWrites` fails a key the enum lacks, `testEveryKeyPaintsInTheWindowInItsOwnColourAndGroup` one the drawing does not use.

- **The mockup's bars and lines are the host window's, part by part** (`testBarsAndLinesWearWhatTheWindowGivesThem`): the title bar is the page's colour with no line under it; the tab strip and the breadcrumb bar are `tabBarBackground`, each with a `border` line under it (the strip's runs under the active tab too); a tab's divider is the foreground at the hairline opacity, short of the strip's edges, and there is none beside the active tab; the status bar has no line above it; the minimap has a `border` line on its near edge; and the divider between the sidebar and the editor is the system's separator (`systemSeparator`, group `system-lines`, no key: a split view draws it, whatever the theme). A drawing that gives `border` a line the window does not draw has a designer tuning a colour for nothing. Sidewatch's theme kit draws the same window in Python (`scripts/theme-kit/make_mockup.py`): change both.
- **A sample's roles are baked, not computed:** this package has no highlighter. They are what swift-code-kit's highlighter paints the sample's text (its `HighlightRoles` tool wrote them), one letter and a length per run. A host that has the highlighter checks them (Sidewatch's `--selftest-theme-preview` paints each sample and compares, printing the corrected entry through `ThemeMockupSample.encode`). Change a sample's text and its roles together.

- **A test never puts a window on screen.** `ThemeMockupViewTests` hosts the view in a window that is never ordered front and delivers a click to what the window's hit test finds.

- **Auditing? Read `AUDIT.md` first** — what the last full audit checked and fixed, and the known non-issues to skip; extend it, do not redo it.
