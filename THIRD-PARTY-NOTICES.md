# Third-party colour schemes

`BuiltInThemes` holds 57 palettes: 29 were designed for this package, and the other 28 follow colour schemes
other people published. This file credits each of those from its upstream's own licence file, read on
11 December 2026. A licence is never written here from memory: a row is added with the repository open.

Every palette here is an adaptation, not a copy of a file. The colours are mapped onto this package's roles
and some are adjusted so text reads on its page. The doc comment of each palette in
`Sources/ThemeModel/Core/BuiltInThemes.swift` names the file and commit each value came from and says what
was changed.

`ThirdPartyNoticesTests` fails when a built-in palette is named in neither list below.

## Schemes read from their own repositories

| Palette | Scheme | Read from | Licence | Copyright notice |
|---|---|---|---|---|
| Monokai | Monokai, created by Wimer Hazenberg in 2006 | microsoft/vscode, `extensions/theme-monokai` (its registered origin: Colorsublime/Colorsublime-Themes) | MIT | Copyright (c) 2015 - present Microsoft Corporation; Copyright (c) 2015 Colorsublime.com |
| One Dark | One Dark, Atom's default dark theme | atom/one-dark-syntax; terminal colours and indent guides from Binaryify/OneDark-Pro | MIT | Copyright (c) 2016 GitHub Inc.; Copyright (c) 2013-2022 Binaryify |
| GitHub Dark, GitHub Light | GitHub's themes | primer/github-vscode-theme over primer/primitives | MIT | Copyright (c) 2020 Primer; Copyright (c) 2018 GitHub Inc. |
| Dracula | Dracula | dracula/visual-studio-code | MIT | Copyright (c) 2016 Dracula Theme |
| Nord | Nord | nordtheme/visual-studio-code | MIT | Copyright (c) 2016-present Sven Greb <development@svengreb.de> (https://www.svengreb.de) |
| Tokyo Night, Tokyo Night Light | Tokyo Night | tokyo-night/tokyo-night-vscode-theme | MIT | Copyright (c) 2018-present Enkia |
| Catppuccin Mocha, Catppuccin Latte | Catppuccin | catppuccin/palette and catppuccin/vscode | MIT | Copyright (c) 2021 Catppuccin |
| Gruvbox Dark, Gruvbox Light | Gruvbox, by Pavel Pertsev (morhetz) | morhetz/gruvbox | MIT/X11 | The repository has no licence file. Its README says "MIT/X11", and its `package.json` names the author and "MIT" |
| Ayu Dark | Ayu | ayu-theme/vscode-ayu 1.0.3 | MIT | Copyright (c) 2016 Ike Kurghinyan |
| Rosé Pine | Rosé Pine | rose-pine/palette and rose-pine/vscode | MIT | Copyright (c) mvllow; Copyright (c) 2021 Rosé Pine |
| Kanagawa Wave | Kanagawa | rebelot/kanagawa.nvim | MIT | Copyright (c) 2021 Tommaso Laurenzi |
| Everforest Dark | Everforest | sainnhe/everforest and sainnhe/everforest-vscode | MIT | Copyright (c) 2019 sainnhe; Copyright (c) 2020 sainnhe |
| VS Code Dark+, VS Code Light+ | Visual Studio Code's default themes | microsoft/vscode, `extensions/theme-defaults` | MIT | Copyright (c) 2015 - present Microsoft Corporation |
| Poimandres | Poimandres | drcmda/poimandres-theme | MIT | Copyright (c) 2023 drcmda |
| Vitesse Dark, Vitesse Light | Vitesse | antfu/vscode-theme-vitesse | MIT | Copyright (c) 2020 Primer; Copyright (c) 2021 Anthony Fu |
| Houston | Houston | withastro/houston-vscode | MIT | Copyright (c) 2022 The Astro Technology Company |
| Aura | Aura | daltonmenezes/aura-theme | MIT | Copyright (c) 2021 - * Dalton Menezes |
| Flexoki Dark | Flexoki, by Steph Ango: https://stephango.com/flexoki | kepano/flexoki | MIT | Copyright (c) 2023 Steph Ango |

**Monokai.** Wimer Hazenberg (monokai.com) created Monokai and publishes no licence for the 2006 scheme. The
values here are those of Visual Studio Code's built-in Monokai theme, which Microsoft distributes under the MIT
licence. Monokai Pro, his current product, is separate and proprietary, and nothing here is taken from it.

## Schemes ported from Omarchy

The palettes in this table are ported from themes Omarchy ships or shipped (omacom/omarchy, MIT, Copyright (c) David
Heinemeier Hansson), each from its `colors.toml`. Omarchy's release notes say who made each theme. Where a theme
has a repository of its own, that repository's licence is given too.

| Palette | Made by, as Omarchy's release notes credit it | The theme's own repository | Syntax roles from |
|---|---|---|---|
| Miasma | @OldJobobo, v3.4.0, on the Miasma palette by xero | xero/miasma.nvim, CC0 1.0 (OldJobobo/omarchy-miasma-theme has no licence file) | xero/miasma.nvim |
| Matte Black | @tahayvr, v1.4.0 | tahayvr/matteblack.nvim, MIT, Copyright (c) 2025 Taha Nejad | tahayvr/matteblack.nvim |
| Solitude | @HANCORE-linux, v4.0.0 | HANCORE-linux/omarchy-solitude-theme, MIT, Copyright (c) 2026 HANCORE | ashen.nvim (codeberg.org/ficd/ashen.nvim), MIT, Copyright © 2025 Daniel Fichtinger, GitHub contributors |
| Last Horizon | @HANCORE-linux, v4.0.0 | HANCORE-linux/omarchy-lasthorizon-theme, MIT, Copyright (c) 2025 HANCORE | none taken |

## Designed for this package

Azure, Beacon, Blackout, Burgundy, Carbon, Carrot, Clay, Clay Dark, Forest, Foundry, Foundry Light, Frost, Gelato,
Gojiberry, Hazed, Lilac, Meridian, Navy, Neon, Orchid, Peony, Porcelain, Sakura, Sidewatch, Slate, Spearmint, Synthwave,
Windshield Dark, Windshield Light.

These are original palettes under this package's own licence. Three start from a company's colours: Clay is built
around the clay of Anthropic's mark, Clay Dark follows the dark appearance of Anthropic's Claude desktop app, its
colours, its code blocks' syntax colours among them, sampled from the app on 11 and 12 December 2026, and Sidewatch starts
from the text colours Notion publishes. Azure, Burgundy, Carrot, Forest, Gelato, Gojiberry, Hazed, Navy, Slate and
Spearmint were designed for Sidewatch by a friend of the project, who gave them to it under this licence;
only a few of their colours were moved, the least way that reads.

## Names

The names of other people's schemes and products are used only to say which scheme a palette follows or which
product's colours it starts from. Claude and Anthropic are trademarks of Anthropic, PBC; Notion is a trademark
of Notion Labs, Inc.; GitHub is a trademark of GitHub, Inc.; Visual Studio Code is a trademark of Microsoft
Corporation; Monokai is the name of Wimer Hazenberg's scheme. This package is not affiliated with, sponsored by
or endorsed by any of them, or by any scheme's authors.

## Test fixtures

`Tests/ThemeModelTests/Fixtures/` holds colour theme files the importer's tests read. They are not palettes of this
package and are compiled into nothing: each is its authors' file as published, kept so the importer is tested on
what authors really write.

- `abyss.json`, `kimbie-dark.json`, `monokai.json`, `monokai-jsonc.json`, `quietlight.json`, `solarized-light.json`:
  themes Visual Studio Code ships (github.com/microsoft/vscode, `extensions/theme-*`). MIT. Copyright (c) 2015 -
  present Microsoft Corporation. VS Code's own manifests credit Colorsublime-Themes
  (github.com/Colorsublime/Colorsublime-Themes) for Kimbie Dark, Solarized and Monokai.
- `nightowl.json`: Night Owl (github.com/sdras/night-owl-vscode-theme). MIT. Copyright (c) 2018 Sarah Drasner.
- `onedark.json`: Atom One Dark Theme (github.com/akamud/vscode-theme-onedark). MIT. Copyright (c) 2015 Mahmoud Ali.
- `winterlight.json`: Winter is Coming (github.com/johnpapa/vscode-winteriscoming). MIT. Copyright (c) 2015-2017
  JohnPapa.net, LLC.
- `harbour-night.json` and `paper-lantern.json` were written for these tests and are this package's own.

## The MIT License

Each MIT scheme and fixture above is used under these terms, with the copyright notice its row or line gives.

> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
> documentation files (the "Software"), to deal in the Software without restriction, including without
> limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the
> Software, and to permit persons to whom the Software is furnished to do so, subject to the following
> conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or substantial portions
> of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED
> TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
> THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF
> CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
> DEALINGS IN THE SOFTWARE.

## CC0 1.0

Miasma's palette (xero/miasma.nvim) is dedicated to the public domain under CC0 1.0 Universal:
https://creativecommons.org/publicdomain/zero/1.0/. It is credited here by choice.
