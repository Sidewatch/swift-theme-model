# Swift Theme Model

A tiny, dependency-free editor **theme model** + a robust **VS Code theme importer**. Import real-world `.json` color themes (including JSONC ones with comments) into a flat, `Codable` `ThemePalette`, or use the bundled built-in palettes. Pure Foundation, zero dependencies.

## Features

- **`ThemePalette`** — a flat, `Codable`, `Sendable` hex-based theme: editor surface + 8 syntax roles + chrome (sidebar, tabs, gutter, status bar), plus an `isDark` convenience
- **ANSI terminal colors** — the 16 `ansi*` slots are optional (a theme that predates them still decodes); `palette.resolvedANSI` always returns a complete `ANSIColors` set, filling anything the theme omits from a curated palette matching its appearance — so a light theme gets a *light-appropriate* terminal, not a lightened dark one
- **VS Code importer** — `VSCodeThemeImporter.palette(from:fallbackName:)` maps a theme's `colors` UI keys + `tokenColors` TextMate scopes (and the 16 `terminal.ansi*` keys, when present) onto a palette, with sensible fallbacks for missing keys
- **JSONC-tolerant** — strips `//` / `/* */` comments and trailing commas (string-aware), because many published themes are JSONC and `JSONSerialization` alone rejects them
- **Scope resolution that matches VS Code** — needles are tried specific → generic, exact scope beats prefix match, and the last matching rule wins within a tier
- **Smart appearance detection** — honors the theme's `type` (including the high-contrast variants; `hc-light` is light), and falls back to background luminance when `type` is absent (it often lives in the extension manifest, not the theme file)
- **Hex normalization** — expands `#RGB`/`#RGBA` shorthand, rejects non-hex values, and lays a colour written with an alpha (`#RRGGBBAA`) over the editor background, as the editor draws it: a `#FFFFFF25` selection on a near-black page is a dark grey, not white
- **62 built-in palettes** — `BuiltInThemes.all`, 45 dark + 17 light (Sidewatch originals first: Beacon, Orchid, Sakura, Peony, Lilac, Volt). Every one sets every colour, the optional ones included: its own 16 terminal colours (a published theme's are its authors' own, the source named in its doc comment; an original's are designed from its syntax hues at 4.5:1 or more), its selection text, its identifier role, its indent guides, its git colours and its main button (a published theme's are the ones its own VS Code file gives, an original's the derived colours written out). A test fails on any theme that leaves one to a fallback:
  - **Signature** — `windshieldDark`, `windshieldLight` (see below)
  - **Dark** — One Dark, Dracula, Tokyo Night, Catppuccin Mocha, Rosé Pine, Kanagawa Wave, Everforest Dark, Night Owl, Nord, Gruvbox Dark, Ayu Dark, Monokai, GitHub Dark, Solarized Dark, Neon, Foundry, Vesper, Poimandres, Vitesse Dark, Houston, Aura, Flexoki Dark
  - **Light** — Catppuccin Latte, Rosé Pine Dawn, GitHub Light, Everforest Light, Solarized Light, Foundry Light, Vitesse Light, Tokyo Night Light
- **Indent guides** — `ThemePalette.indentGuide`, optional; `resolvedIndentGuide` is the palette's own or the background 9% of the way toward the text colour. The importer reads it as VS Code resolves it (`editorIndentGuide.background1`, then `editorIndentGuide.background`, then `editorWhitespace.foreground`, an alpha laid over the page) and leaves a theme that sets none to the derivation. `indentGuideOverlay` is the same colour as one to lay over a selection or a tinted row: the most transparent colour that gives the guide colour over the page. `activeIndentGuide`, optional, is the guide of the block the caret is in: `resolvedActiveIndentGuide` is the palette's own or the guide colour 30% of the way toward the text colour, the importer reads `editorIndentGuide.activeBackground1` then `editorIndentGuide.activeBackground`, and `activeIndentGuideOverlay` lays it as `indentGuideOverlay` does
- **Buttons** — `ThemePalette.buttonBackground` and `buttonForeground` for a surface's main button, `secondaryButtonBackground` and `secondaryButtonForeground` for every other one, all optional. `resolvedButtonBackground` is the palette's own when it stands 20 or more (CIEDE2000) off the page, else its accent; `resolvedSecondaryButtonBackground` its own when it stands 15 or more off, else an opaque fill a step from the page toward the text colour (22% dark, 16% light). A label is the palette's own (or, for a secondary button, its text colour) when it reads at 3:1 on the fill, else whichever of white and black-at-85%-over-the-button reads better. The importer reads `button.background`, `button.secondaryBackground` (an alpha laid over the page) and their foregrounds (an alpha laid over the button)
- **Git colours** — `ThemePalette.gitAdded`, `gitModified`, `gitDeleted`, optional, for git's marks on lines and names on files. `resolvedGitAdded` and `resolvedGitDeleted` are the palette's own or Sidewatch's green and red (`defaultGitAdded`, `defaultGitDeleted`); `resolvedGitModified` is the palette's own, else its accent unless the accent looks like the added or deleted colour (CIEDE2000 under 20), when VS Code's own modified blue for its appearance. The importer reads each from the theme's file-name colour (`gitDecoration.*ResourceForeground`, made to be read as text), else its change bar (`editorGutter.*Background`), an alpha laid over the page
- **Windshield — a review-first signature theme** (dark + light). Every other theme is designed for *writing* code and spends its colour on the language. Windshield renders **syntax in greyscale** — an eight-tier silver ladder ~6.4 L\* apart, every tier ≥4.5:1 including comments — and spends its entire colour budget on **signal**: the diff tint, git status, and a fully-specified ANSI palette. Against greyscale code, a change is the only chroma on screen. Its accent sits at 247° indigo, the hue maximally distant (≈115°) from both the conventional diff green and diff red, so "modified" can never be mistaken for "added" or "deleted". The greyscale/colour split is enforced by tests, not just documented
- **Zero dependencies** — Foundation only
- **Cross-platform** — iOS, macOS, tvOS, watchOS, visionOS
- **Validated against real themes** — fixture tests import actual VS Code built-in and community theme files (JSONC and strict), plus unit tests of hex parsing, scope priority, and the JSONC sanitizer

## Requirements

- macOS 14+ (Foundation only; other Apple platforms at SwiftPM's default minimums)
- Swift 6.2+ (Swift 6 language mode)

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/Sidewatch/swift-theme-model.git", from: "0.1.0")
]
```

## Usage

```swift
import ThemeModel

// Import a VS Code theme file (JSON or JSONC — both work).
let data = try Data(contentsOf: themeURL)
if let palette = VSCodeThemeImporter.palette(from: data, fallbackName: "My Theme") {
    print(palette.name, palette.isDark ? "dark" : "light")
    print(palette.keyword, palette.string, palette.background)   // "#C586C0" ...
}

// Or use a built-in.
let dracula = BuiltInThemes.dracula

// Populate a theme picker.
for theme in BuiltInThemes.all {
    print(theme.name, theme.appearance)
}

// ThemePalette is Codable — round-trip it to disk.
let saved = try JSONEncoder().encode(dracula)
let restored = try JSONDecoder().decode(ThemePalette.self, from: saved)

// The 16 ANSI terminal colors, always complete: whatever the theme specifies,
// with every gap filled from the curated set for its appearance.
let ansi = palette.resolvedANSI
terminalView.installColors(ansi.indexed.map(MyColor.init))   // ANSI index order, 0…15
print(ansi.red, ansi.brightWhite)

// Themes may specify none (every built-in does) — you still get a readable set.
BuiltInThemes.solarizedLight.resolvedANSI == ANSIColors.light   // true
```

## For agents

Read `CONTRIBUTING.md` first: the folder layout and the PR rules. `swift test` is the whole
check, and a new test must fail before the change it covers. `AGENTS.md` carries a
module map (`CLAUDE.md` imports it).

## License

MIT — see [LICENSE](LICENSE).
