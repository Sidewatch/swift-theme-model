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
- **47 built-in palettes** — `BuiltInThemes.all`, 35 dark + 12 light (Sidewatch originals first: Beacon, Orchid, Sakura, Peony, Lilac). Every one sets every colour, the optional ones included: its own 16 terminal colours (a published theme's are its authors' own, the source named in its doc comment; an original's are designed from its syntax hues at 4.5:1 or more), its selection text, its identifier role, its indent guides, its git colours and its main button (a published theme's are the ones its own VS Code file gives, an original's the derived colours written out), its pane divider and its sidebar selection (the derived ones, so no theme looks different for having them). A test fails on any theme that leaves one to a fallback; the one colour a built-in leaves out is `sidebarSelectionText`, which is opt-in (below):
  - **Signature** — `windshieldDark`, `windshieldLight` (see below)
  - **Dark** — One Dark, Dracula, Tokyo Night, Catppuccin Mocha, Rosé Pine, Kanagawa Wave, Everforest Dark, Nord, Gruvbox Dark, Ayu Dark, Monokai, GitHub Dark, Neon, Foundry, Poimandres, Vitesse Dark, Houston, Aura, Flexoki Dark
  - **Light** — Catppuccin Latte, GitHub Light, Foundry Light, Vitesse Light, Tokyo Night Light
- **Indent guides** — `ThemePalette.indentGuide`, optional; `resolvedIndentGuide` is the palette's own or the background 9% of the way toward the text colour. The importer reads it as VS Code resolves it (`editorIndentGuide.background1`, then `editorIndentGuide.background`, then `editorWhitespace.foreground`, an alpha laid over the page) and leaves a theme that sets none to the derivation. `indentGuideOverlay` is the same colour as one to lay over a selection or a tinted row: the most transparent colour that gives the guide colour over the page. `activeIndentGuide`, optional, is the guide of the block the caret is in: `resolvedActiveIndentGuide` is the palette's own or the guide colour 30% of the way toward the text colour, the importer reads `editorIndentGuide.activeBackground1` then `editorIndentGuide.activeBackground`, and `activeIndentGuideOverlay` lays it as `indentGuideOverlay` does
- **Buttons** — `ThemePalette.buttonBackground` and `buttonForeground` for a surface's main button, `secondaryButtonBackground` and `secondaryButtonForeground` for every other one, all optional. `resolvedButtonBackground` is the palette's own when it stands 20 or more (CIEDE2000) off the page, else its accent; `resolvedSecondaryButtonBackground` its own when it stands 15 or more off, else an opaque fill a step from the page toward the text colour (22% dark, 16% light). A label is the palette's own (or, for a secondary button, its text colour) when it reads at 3:1 on the fill, else whichever of white and black-at-85%-over-the-button reads better. The importer reads `button.background`, `button.secondaryBackground` (an alpha laid over the page) and their foregrounds (an alpha laid over the button)
- **Git colours** — `ThemePalette.gitAdded`, `gitModified`, `gitDeleted`, optional, for git's marks on lines and names on files. `resolvedGitAdded` and `resolvedGitDeleted` are the palette's own or Sidewatch's green and red (`defaultGitAdded`, `defaultGitDeleted`); `resolvedGitModified` is the palette's own, else its accent unless the accent looks like the added or deleted colour (CIEDE2000 under 20), when VS Code's own modified blue for its appearance. The importer reads each from the theme's file-name colour (`gitDecoration.*ResourceForeground`, made to be read as text), else its change bar (`editorGutter.*Background`), an alpha laid over the page
- **Panes and sidebar lists** — `ThemePalette.paneDivider`, the line between two panes; `resolvedPaneDivider` is the palette's own or the system's separator for its appearance (`#FFFFFF1F` dark, `#0000001A` light: the line a split view draws by itself). It may carry an alpha, and a clear one hides the line. `sidebarSelection` is the selected row of a sidebar list (`resolvedSidebarSelection`: its own or `selection`). `sidebarSelectionText` is the text and symbols on that row and is OPT-IN (`ThemeColorKey.isOptIn`): left out, a selected row keeps every colour it had (a changed file its git colour), so `ThemeFile.missingKeys` never lists it and no derived value is written for it; `resolvedSidebarSelectionText` is only what to show for the key (`sidebarText`). `switchKnob` is a switch's knob over the accent: white, or a soft black where white would read under 2 to 1 (a lime, a pale pink). The importer reads all three as VS Code draws them: the row is the selected item of a FOCUSED list (`list.activeSelectionBackground` over the side bar, with `list.activeSelectionForeground` over it, or white where the theme names none, which is VS Code's own default in dark and light), and the two travel together (a theme that names no row colour gets neither, so its selected rows keep their git colours); the divider is the first of `sideBar.border`, `editorGroup.border` and `panel.border` the theme names, laid over the page, else left out for the system's separator.
- **Diff colours** — a diff wears the git colours: `ThemePalette.diffLineTint` (0.12) of `resolvedGitAdded` or `resolvedGitDeleted` lies over the page behind a changed line, `diffWordTint` (0.34) more over the words that changed, and `diffAddedText` / `diffRemovedText` are the line's text. A git colour is chosen for a thin bar, and some are too dim to read a whole line in: the text is the git colour as written where it reads over its own tint at 3 to 1, else the fewest sixty-fourths toward white or black that make it, so the hue stays the theme's. Measured over the 47 built-ins: 15 of the 94 colours move, in 10 themes
- **Windshield — a review-first signature theme** (dark + light). Every other theme is designed for *writing* code and spends its colour on the language. Windshield renders **syntax in greyscale** — an eight-tier silver ladder ~6.4 L\* apart, every tier ≥4.5:1 including comments — and spends its entire colour budget on **signal**: the diff tint, git status, and a fully-specified ANSI palette. Against greyscale code, a change is the only chroma on screen. Its accent sits at 247° indigo, the hue maximally distant (≈115°) from both the conventional diff green and diff red, so "modified" can never be mistaken for "added" or "deleted". The greyscale/colour split is enforced by tests, not just documented
- **Theme files read as you type** — `ThemeFile` reads a theme's JSON as text, key by key (`ThemeColorKey`, one case per colour): `recognises` tells a theme file from other JSON by what it holds, `palette(from:over:)` answers for a file that is half typed or not valid JSON at this keystroke, `valueRange(of:in:)` finds a key's colour in the text, `adding(_:hex:to:)` writes in a key the file leaves out, in the file's own style, and `missingKeys(in:)` with `addingMissing(from:to:)` write in every one it leaves out as a single edit, each with the colour it was derived as
- **A mockup of the window** — `ThemeMockup.scene(for:sample:)` draws an editor window in a palette's colours (file tree with git colours, tabs, code, selection, caret, indent guides, minimap, a terminal using all 16 ANSI colours, status bar, both buttons) over a list of every key, as plain values: rectangles, outlines, polygons and text, each tagged with the key that paints it. Eight code samples carry the roles a real highlighter gave them. `ThemeMockupSVG` writes the scene as an SVG with one layer group per key, for a design tool
- **`ThemePreview`** (a second module, AppKit) — `ThemeMockupView` shows a scene scaled to its width, outlines the part under the pointer together with everything else its key paints, and reports the key of a part clicked
- **Zero dependencies** — Foundation only (`ThemePreview` adds AppKit and is macOS-only)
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

### A theme file being edited

```swift
let text = editor.string                       // the buffer, saved or not, valid JSON or not
guard ThemeFile.recognises(text) else { return }

// Whatever the text does not say yet keeps the colour of `base`.
let palette = ThemeFile.palette(from: text, over: BuiltInThemes.carbon)

// Where a key's colour is in the text, to select it; nil when the file leaves the key out.
if let range = ThemeFile.valueRange(of: .keyword, in: text) { editor.setSelectedRange(range) }

// A key the file leaves out, written in after the last pair with the colour it was derived as.
if let edit = ThemeFile.adding(.gitAdded, hex: palette.resolvedHex(for: .gitAdded), to: text) {
    editor.insertText(edit.replacement, replacementRange: edit.range)
}

// Every key the file leaves out, in one edit: the theme looks as it did, and every colour is there to change.
ThemeFile.missingKeys(in: text)                // [.selectionText, .identifier, …], never an opt-in key
if let edit = ThemeFile.addingMissing(from: palette, to: text) {
    editor.insertText(edit.replacement, replacementRange: edit.range)
}

ThemeColorKey.keyword.summary                  // what the key paints, in words
```

### The mockup

The drawing's bars and lines are the ones Sidewatch's window draws, so a colour changed in it changes what it would
in the app: `border` is the line under the tab strip and the breadcrumb, above the terminal and beside the minimap;
the lines between tabs are the foreground at a tenth; the divider between the sidebar and the editor is
`paneDivider`; the tree's selected row is `sidebarSelection` with its name in `sidebarSelectionText`; the switch's
knob is `switchKnob`; and the message field is the page colour inside a `border` outline, as the app draws a field.

```swift
import ThemePreview

let scene = ThemeMockup.scene(for: palette, sample: ThemeMockupSamples.all[0])
scene.key(at: point)                           // the key that paints the part at a point
let svg = ThemeMockupSVG.svg(scene, title: palette.name)

let view = ThemeMockupView(frame: .zero)       // AppKit; scales the scene to its width
view.scene = scene
view.onHover = { element in /* the part under the pointer, or nil */ }
view.onPick = { key, place in /* a part painted by `key` was clicked, at `place` of the view */ }
```

A sample's `roles` are baked from a highlighter (this package has none): a host that has one checks them
against `ThemeMockupSample.encode(_:roles:)` and replaces any entry that differs.

## For agents

Read `CONTRIBUTING.md` first: the folder layout and the PR rules. `swift test` is the whole
check, and a new test must fail before the change it covers. `AGENTS.md` carries a
module map (`CLAUDE.md` imports it).

## License

MIT — see [LICENSE](LICENSE).

Thirty-nine of the built-in palettes follow colour schemes other people published. Each is credited, with its
upstream's licence and copyright notice, in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md); keep that file
with the palettes if you redistribute them.
