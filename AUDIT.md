# Audit log

Last full audit: **17 Sep 2026** — every source file covered by the MECHANICAL checks below (build warnings, tests,
dead-code and risk-pattern scans, docs drift); line-by-line logic review was targeted at the areas changed since
5 Sep 2026, not the whole tree. Nothing needs re-scanning unless it changed after that date. Add a dated line under *History* when you audit again, and keep the
*Known non-issues* list current so the next pass skips them.

## What a full audit checks

1. `swift build` warnings (none allowed except those listed under known non-issues) and `swift test` green.
2. Dead code: every `func`/type/property declared once and referenced nowhere in the app or the family
   (`grep -w` across `*.swift` AND non-Swift files — selectors and MCP names live in strings). Protocol
   requirements, `override`s, `@objc` actions and public API are NOT dead because Sidewatch does not call them.
3. Risky patterns: `Timer` without `invalidate`, `addObserver(forName:)` without `removeObserver`, `as!`, `try!`
   outside literal regexes, `fatalError` outside `init?(coder:)`, `print(` outside harnesses, TODO/FIXME left behind.
4. Docs drift: every name in CLAUDE.md's module map exists; AGENTS.md mirrors CLAUDE.md; README Usage matches the API.

## Result on 17 Sep 2026

- Build: clean. Tests: green.
- Nothing to fix in this package.

## Logic review — 18 Sep 2026 (every source and test file, line by line)

Nothing to fix. Checked: `VSCodeThemeImporter` (the `type` table incl. `hcLight`, the luminance
fallback, `hex6`'s shorthand and alpha handling and its rejection of `#+2345`, `sanitizeJSONC`'s
string-aware comment and trailing-comma passes, the needle-then-last-rule scope lookup), a
BOM-prefixed theme file (measured: `JSONSerialization` accepts the U+FEFF the importer's `String`
round trip preserves), `ThemePalette`'s decode-safety for palettes written before the ANSI fields
existed, `resolvedANSI`'s per-slot fill. `BuiltInThemes` is data, audited by pattern rather than by
eye: all 1,584 hex literals are exactly `#RRGGBB`, 36 dark + 12 light = 48, and the invariant tests
(unique names and signatures, pairwise ΔE ≥ 12, contrast floors, the Windshield greyscale thesis)
are the instrument for it.

## Known non-issues (do not "fix" these again)

- `VSCodeTokenRules` splits a `scope` string on commas only; a descendant selector (`meta.function
  entity.name.function`) is one scope that matches nothing, which is the intended approximation.

## History

- 17 Sep 2026 — full audit (app + all 20 libraries), Claude with David.
- 18 Sep 2026 — logic review (every source and test file, line by line), Claude with David.
- 19 Sep 2026 — + Orchid, Sakura (pastel darks), Peony, Lilac (pastel lights), Volt (2026 dark): 53 palettes, 39 + 14. Every pair still ≥ 12.7 ΔE; inventory test updated.
- 13 Nov 2026 — + eight published themes of the 2020s, each read from its authors' own VS Code file with `VSCodeThemeImporter` (sources and licences in each doc comment, all MIT): Vesper, Poimandres, Vitesse Dark, Houston, Aura, Flexoki Dark (dark), Vitesse Light, Tokyo Night Light (light). 63 palettes, 46 + 17; every pair still ≥ 12 ΔE (closest: Solarized Dark vs Solarized Light, 12.9). Tokyo Night Storm and Rosé Pine Moon were left out as too near their siblings. Found on the way and fixed: the importer DROPPED the alpha of `#RRGGBBAA` colours, so a translucent selection or comment imported as its opaque colour (Vesper's selection solid white, Houston's comments its foreground); such a colour is laid over the editor background now (`hex6(_:over:)`, `testColoursWithAnAlphaAreLaidOverTheBackground`; the two tests that pinned the old behaviour are updated). Known, left: a theme file that declares `"type": "dark"` over a light page (Tokyo Night Light's does) imports as dark.
- 13 Nov 2026 — Claude Code (the dark palette) removed; Claude stays. 62 palettes, 45 + 17.
- 10 Dec 2026 — + theme files read by key (`ThemeColorKey`, `ThemeFile`), the window mockup (`ThemeMockup`, eight samples with baked roles, `ThemeMockupSVG`) and a second module, `ThemePreview` (`ThemeMockupView`). 95 tests, `swift format lint --strict` silent. Eighteen mutants, each killed by a named test: the scanner reading nested pairs; a left-out optional keeping the base; a half-typed colour accepted; recognised at 2 keys; an added key's selection misplaced; the first duplicate winning; every element in the foreground colour; two key paths swapped; a derived key resolving to the foreground; the bottom element answering the pointer; the group order dropping a key; a selection keeping its token colour; a space keeping its own role; an unescaped ampersand in the SVG; the view ignoring its centring inset; the scale unclamped; text drawn in the last fill; hover reported on every move. Drawn and looked at: Carbon with TypeScript, One Dark with CSS (hover outlines on), a light palette with Python. The samples' roles were checked against swift-code-kit's highlighter in Sidewatch's bundle (`--selftest-theme-preview`): all eight as baked.
- 10 Dec 2026 (late) — `ThemeMockupView.onPick` reports where in the view the click was, beside the key, so a host can show something at the part (Sidewatch's colour picker opened across the window). Mutant killed: the place reported in the drawing's own coordinates (6 failures in `testAClickReportsTheKeyUnderItAtAnyWidth`).
- 11 Dec 2026 — + `ThemeFile.missingKeys(in:)` and `addingMissing(from:to:)`: every colour a theme file leaves out written in as one edit, each as the palette derives it, in the file's own style. One test over a pretty-printed and a compact file with only the 24 required keys (27 written, in case order, once each; the decoded file's every colour equal to what was derived; a second call nil) and over a file missing a required key. Four mutants, each killed: a derived colour written as black; only the first key written; a key already there counted missing; the selection starting at the comma.
- 11 Dec 2026 — + `ThemePalette+DiffColors`: a diff's tints as shares of the git colours and its lines' text (`diffAddedText`, `diffRemovedText`). Measured first over the 62 built-ins (22 set git colours other than the default green and red): as written, the text of a line over its own tint reads under 3 to 1 for 25 of the 124 colours, as low as 1.7 (Everforest Light's green) and 2.2 (Night Owl's red), because a git colour is chosen for a gutter bar. With the 3 to 1 floor those 25 move, in 17 themes (10 of them light themes whose git green is the default one: 2.1 to 2.4 as written, which is how the fixed green read there before), by 1 to 17 sixty-fourths, hue kept to 3 degrees; a 4.5 floor would have moved 58 colours in 40 themes, the default red in most dark ones among them, and was not chosen. Four tests; seven mutants, each killed: the default green whatever the theme sets; removed reading the added colour; no floor; every colour moved; moved toward the page; moved all the way at once; contrast measured against the bare page. 100 tests, lint silent. The `summary` of `gitAdded` and `gitDeleted` names a diff's lines. Not done: the mockup draws no diff, so the pane shows these two keys only as gutter bars, minimap marks and file names.
- 11 Dec 2026 (later) — four published palettes' git colours changed, David's call ("do it yeah"), because a diff's whole lines wear them now. Each was its authors' FILE-NAME colour (`gitDecoration.*ResourceForeground`), muted on purpose, and read under 3 to 1 as a line; each is now the same authors' colour at full strength, read again from their files (tokyo-night-vscode-theme 7c0f11e, everforest-vscode b17f8af, the Night Owl fixture). Everforest Dark: `#a7c080a0` / `#7fbbb3a0` / `#e67e80a0` with the alpha dropped (as lines 2.97, 2.80, 2.38 → 4.88, 4.58, 3.81). Everforest Light: `#8da101a0` / `#3a94c5a0` / `#f85552a0` with the alpha dropped (1.70, 1.84, 1.89 → 2.43, 2.76, 2.66: its own green and red are low-contrast on its cream, so the floor still moves the text, by 7 and 5 sixty-fourths where it was 17 and 14). Night Owl's deleted: `#EF535090` → `#EF5350`, its gutter and error red (2.21 → 4.75). Tokyo Night's deleted: its file-name maroon `#914c54` → `#db4b4b`, its `diffEditor.removedTextBackground` and `editorError.foreground` (2.50 → 3.71; its ANSI red `#f7768e` would read 5.38 and is not what its authors mark a removal with). **Nord is left as it is:** its deleted colour is already nord11, the palette's only red (2.73 as a line, moved 4 sixty-fourths to `#C36B73`). `testPublishedBuiltInsWearTheirAuthorsGitColours` pins the new values and says why; the dim-colour test builds its two dim colours itself, so no later palette change empties it. The floor now moves 21 of 124 colours, in 14 themes. Closest git pair on any built-in: Nord's added and modified, 18.8 (was Everforest Dark's, 14.7). 100 tests, lint silent.
