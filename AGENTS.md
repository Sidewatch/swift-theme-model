# Swift Theme Model

A tiny, dependency-free editor **theme model** + a robust **VS Code theme importer**. Import real-world `.json` color themes (including JSONC ones with comments) into a flat, `Codable` `ThemePalette`, or use the bundled built-in palettes. Pure Foundation, zero dependencies.

- Module `ThemeModel` in `Sources/ThemeModel`; tests in `Tests`; `swift test` is the whole check.
- Swift 6 language mode, tools 6.2, macOS 14+, no dependencies unless the README says so.
- Part of the Sidewatch package family; every package follows the same layout and PR rules.

## Module map

- `Support/` — VSCodeTokenRules (scope → foreground, last rule wins), VSCodeUIColors (the colors map; `firstHex` reads the first key a theme sets), ThemePalette+Identifier (the colour of plain names, explicit or derived; `blendHex`), ThemePalette+IndentGuide (the guide colour and the active guide's, each explicit or derived, and each as an overlay), ThemePalette+GitColors (added, modified and deleted, explicit or derived; a derived modified never looks like added or deleted), ColorDifference (CIEDE2000, checked against Sharma's published pairs), ThemePalette+Button (the main and secondary buttons' fills and text: a theme's own only where it stands off the page and its label reads, else derived), ContrastRatio (WCAG 2)
- `Core/` — the engine: BuiltInThemes, VSCodeThemeImporter
- `Models/` — value types — the shape of a thing, nothing else: ANSIColors, ThemePalette, ThemeOverlay (a colour and the opacity to lay it at)

## Rules

Read `CONTRIBUTING.md` for the folder layout and the pull-request rules.

@CONTRIBUTING.md

- **A new palette colour is optional, derived when absent, and written out by every built-in.** A palette saved
  before the colour existed must still decode (`indentGuide`, `selectionText` and `identifier` are the pattern), the
  importer leaves it nil unless the theme says, and `testEveryBuiltInSetsEveryColour` fails a built-in that leaves it
  to the derivation. A published theme's value comes from its authors' own file, named in its doc comment, and a test
  holds each one as written there.

- **Auditing? Read `AUDIT.md` first** — what the last full audit checked and fixed, and the known non-issues to skip; extend it, do not redo it.
