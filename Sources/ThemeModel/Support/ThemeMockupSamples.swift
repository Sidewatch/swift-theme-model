//
//  ThemeMockupSamples.swift
//  ThemeModel
//
//  The pieces of code a theme mockup can show, each with the role a highlighter gives every character.
//
//  Created by David Sherlock on 12/10/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

/// The pieces of code a theme mockup can show in its editor: a few lines each of languages whose colours
/// differ most. The roles are what swift-code-kit's highlighter paints that text, written down so the mockup
/// needs no highlighter; a host that has one checks them against it (`ThemeMockupSample.encode`).
public enum ThemeMockupSamples {
    /// Every sample, the first the one a mockup shows unless told otherwise.
    public static let all: [ThemeMockupSample] = [typeScript, python, php, swift, css, html, json, markdown]

    static let typeScript = ThemeMockupSample(
        name: "TypeScript", fileName: "filter-bank.ts", caretLine: 17, selection: "cutoff / this.sampleRate",
        text: #"""
            // Filter bank: one biquad per band, summed.
            import { Biquad, FilterMode } from "./dsp/biquad";

            const MAX_BANDS = 8;
            const DEFAULT_Q = 0.5;

            export class FilterBank {
                private bands: Biquad[] = [];

                constructor(readonly sampleRate: number) {}

                /** Adds a band; returns its index, or -1. */
                addBand(mode: FilterMode, cutoff: number): number {
                    if (this.bands.length >= MAX_BANDS) {
                        console.warn(`no more than ${MAX_BANDS} bands`);
                        return -1;
                    }
                    const w = cutoff / this.sampleRate;
                    this.bands.push(new Biquad(mode, w, DEFAULT_Q));
                    return this.bands.length - 1;
                }
            }
            """#,
        roles: [
            "c44",
            "k7-2t6-2t11-2k5s14-1",
            "",
            "k6t10-2n1-1",
            "k6t10-2n3-1",
            "",
            "k13t11-1",
            "k12p5-2t6-8",
            "",
            "k15-1k9v10-2k6-4",
            "",
            "c49",
            "f11-1v4-2t10-2v6-2k6-3k7-1",
            "k11-1v4-1p5-1p7-3t9-3",
            "v19-1f4-1s14-2t9-2s6-2",
            "k19-1n1-1",
            "-9",
            "k14i2-2i7-2v4-1p10-1",
            "v12-1p5-1f4-1k4t6-1i4-2i1-2t9-3",
            "k15v4-1p5-1p7-2n1-1",
            "-5",
            "-1",
        ])

    static let python = ThemeMockupSample(
        name: "Python", fileName: "meter.py", caretLine: 15, selection: "abs(value)",
        text: #"""
            """Rolling statistics over a stream of samples."""
            from dataclasses import dataclass, field
            from typing import Iterable

            WINDOW = 256

            @dataclass
            class Meter:
                name: str
                peak: float = 0.0
                history: list[float] = field(default_factory=list)

                def feed(self, samples: Iterable[float]) -> float:
                    """Returns the RMS of the latest window."""
                    for value in samples:
                        self.peak = max(self.peak, abs(value))
                        self.history.append(value * value)
                    window = self.history[-WINDOW:]
                    mean = sum(window) / max(len(window), 1)
                    return mean ** 0.5

            print(f"{Meter('left').feed([0.5, -0.25]):.3f}")
            """#,
        roles: [
            "s50",
            "k5i12k7i9-2i5",
            "k5i7k7t8",
            "",
            "n7-2n3",
            "",
            "a10",
            "k6t5-1",
            "i8-2t3",
            "i8-2t6-2n3",
            "i11-2i4-1t5-4f5-1i15-1i4-1",
            "",
            "k8f4-1v4-2i7-2t8-1t5-6t5-1",
            "s51",
            "k12i6k3i7-1",
            "v16-1p5-2f3-1v4-1p4-2f3-1i5-2",
            "v16-1p7-1f6-1i6-2i5-1",
            "i15-2v4-1p7-2n6-2",
            "i13-2f3-1i6-4f3-1f3-1i6-3n1-1",
            "k15i5-3n3",
            "",
            "f5-1s2-1f5-1s6-2f4-2n3-3n4-7s1-1",
        ])

    static let php = ThemeMockupSample(
        name: "PHP", fileName: "Cart.php", caretLine: 18, selection: "$this->lines[$sku]",
        text: #"""
            <?php
            declare(strict_types=1);

            namespace Shop\Cart;

            use Shop\Catalog\Product;

            /** A basket of products and how many of each. */
            final class Cart
            {
                private const MAX_LINES = 50;

                /** @var array<string, int> */
                private array $lines = [];

                public function add(Product $item, int $count = 1): void
                {
                    $sku = $item->sku();
                    $have = $this->lines[$sku] ?? 0;
                    $this->lines[$sku] = min($have + $count, 99);
                }
            }
            """#,
        roles: [
            "k5",
            "k7-14n1-2",
            "",
            "k10m5t4-1",
            "",
            "k4m13t7-1",
            "",
            "c49",
            "k12t4",
            "-1",
            "k18n10-2n2-1",
            "",
            "c34",
            "k12t6p7-5",
            "",
            "k20f3-1t8p5-2t4p7-2n1-3t4",
            "-5",
            "p13-2p5-2f3-3",
            "p14-3v4-2p5-1p4-5n1-1",
            "-9v4-2p5-1p4-4f3-1p6-2p6-2n2-2",
            "-5",
            "-1",
        ])

    static let swift = ThemeMockupSample(
        name: "Swift", fileName: "Logger.swift", caretLine: 15, selection: "(0...100).contains(value)",
        text: #"""
            /// A reading from one sensor, in its own unit.
            struct Reading: Codable, Equatable {
                let sensor: String
                var value: Double
            }

            enum ReadingError: Error {
                case outOfRange(Double)
            }

            @MainActor
            final class Logger {
                private(set) var readings: [Reading] = []

                func record(_ value: Double, sensor: String) throws {
                    guard (0...100).contains(value) else {
                        throw ReadingError.outOfRange(value)
                    }
                    readings.append(.init(sensor: sensor, value: value))
                    print("\(sensor): \(value) of \(readings.count)")
                }
            }
            """#,
        roles: [
            "c47",
            "k7t7-2t7-2t10-1",
            "k8v6-2t6",
            "k8v5-2t6",
            "-1",
            "",
            "k5t12-2t6-1",
            "k9i10-1t6-1",
            "-1",
            "",
            "a10",
            "k12t7-1",
            "k21v8-3t7-6",
            "",
            "k9f6-1v7-2t6-2v6-2t6-2k7-1",
            "k14-1n1-3n3-2f8-1i5-2k5-1",
            "k18t12-1f10-1i5-1",
            "-9",
            "i16-1f6-2f4-1v6-2i6-2v5-2i5-2",
            "f13-1s1-2i6-1s2-2i5-2s3-2i8-1v5-1s1-1",
            "-5",
            "-1",
        ])

    static let css = ThemeMockupSample(
        name: "CSS", fileName: "cards.css", caretLine: 14, selection: "var(--card-radius)",
        text: #"""
            /* Cards: the grid of presets on the home page. */
            :root {
                --card-radius: 10px;
                --card-shadow: 0 2px 8px rgb(0 0 0 / 0.25);
            }

            .card-grid {
                display: grid;
                grid-template-columns: repeat(3, minmax(0, 1fr));
                gap: 1.25rem;
            }

            .card,
            #featured > .card:hover {
                border-radius: var(--card-radius);
                background: #1f2430 url("noise.png");
                transition: transform 150ms ease-out;
            }

            @media (max-width: 600px) {
                .card-grid { grid-template-columns: 1fr; }
            }
            """#,
        roles: [
            "c50",
            "-1p5-1",
            "p17-2n2t2-1",
            "p17-2n3t3n1t3f3-1n6-2n4-2",
            "-1",
            "",
            "-1f10-1",
            "p11-7",
            "p25-2f6-1n1-2f6-1n1-2n1t2-3",
            "p7-2n4t3-1",
            "-1",
            "",
            "-1f4-1",
            "-1f9-3f4-1p6-1",
            "p17-2f3-1p13-2",
            "p14-2n8f3-1s11-2",
            "p14-12n3t3-9",
            "-1",
            "",
            "k7-1p9-2n3t2-3",
            "-5f10-2p21-2n1t2-3",
            "-1",
        ])

    static let html = ThemeMockupSample(
        name: "HTML", fileName: "index.html", caretLine: 12, selection: "class=\"card-grid\"",
        text: #"""
            <!doctype html>
            <html lang="en">
            <head>
                <meta charset="utf-8">
                <title>Preset packs</title>
                <link rel="stylesheet" href="cards.css">
                <style>
                    body { margin: 0; font: 16px/1.5 system-ui; }
                </style>
            </head>
            <body>
                <!-- The list is filled in by packs.js. -->
                <main id="packs" class="card-grid" hidden>
                    <a class="card" href="/dusk">Dusk &amp; Dawn</a>
                </main>
                <script type="module">
                    import { load } from "./packs.js";
                    const grid = document.querySelector("#packs");
                    load(grid).then(() => grid.hidden = false);
                </script>
            </body>
            </html>
            """#,
        roles: [
            "n15",
            "-1k5p4-1s4-1",
            "-1k4-1",
            "-5k5p7-1s7-1",
            "-5k5-15k5-1",
            "-5k5p3-1s13p4-1s11-1",
            "-5k5-1",
            "k13-2p6-2n1-2p4-2n2t2-1n4-12",
            "-6k5-1",
            "-2k4-1",
            "-1k4-1",
            "c47",
            "-5k5p2-1s8p5-1s12p6-1",
            "-9k2p5-1s7p4-1s7-18k1-1",
            "-6k4-1",
            "-5k7p4-1s8-1",
            "k15-2i5-2k5s12-1",
            "k14i5-2v8-1f13-1s8-2",
            "f12-1i4-2f4-7i4-1p7-2n5-2",
            "-6k6-1",
            "-2k4-1",
            "-2k4-1",
        ])

    static let json = ThemeMockupSample(
        name: "JSON", fileName: "manifest.json", caretLine: 7, selection: "\"vitest run --coverage\"",
        text: #"""
            {
                "name": "filter-bank",
                "version": "2.4.1",
                "private": true,
                "type": "module",
                "scripts": {
                    "build": "tsc --project tsconfig.json",
                    "test": "vitest run --coverage"
                },
                "dependencies": {
                    "standardized-audio-context": "^25.3.0"
                },
                "devDependencies": {
                    "typescript": "^5.6.0",
                    "vitest": "^2.1.0"
                },
                "engines": { "node": ">=20" },
                "sampleRates": [44100, 48000, 96000],
                "license": null
            }
            """#,
        roles: [
            "-1",
            "p10-2s13-1",
            "p13-2s7-1",
            "p13-2n4-1",
            "p10-2s8-1",
            "p13-3",
            "p15-2s29-1",
            "p14-2s23",
            "-6",
            "p18-3",
            "p36-2s9",
            "-6",
            "p21-3",
            "p20-2s8-1",
            "p16-2s8",
            "-6",
            "p13-4p6-2s7-2",
            "p17-3n5-2n5-2n5-2",
            "p13-2n4",
            "-1",
        ])

    static let markdown = ThemeMockupSample(
        name: "Markdown", fileName: "GUIDE.md", caretLine: 14, selection: "`addBand(mode, cutoff)`",
        text: #"""
            # Filter Bank

            A small **parallel filter bank** for the Web Audio API.
            Each band is a *biquad*: see [the notes](docs/design.md).

            ## Install

            ```
            npm install filter-bank
            ```

            ## Usage

            1. Create a bank at your context's sample rate.
            2. Add up to `8` bands with `addBand(mode, cutoff)`.
            3. Connect it between a source and the destination.

            > Cutoffs are in hertz, not normalised.

            | Mode     | Slope     |
            | -------- | --------- |
            | lowpass  | 12 dB/oct |
            """#,
        roles: [
            "k13",
            "",
            "-8f25-22",
            "-15t8-7t9-2s14-2",
            "",
            "k10",
            "",
            "s3",
            "-23",
            "s3",
            "",
            "k8",
            "",
            "k3-44",
            "k3-10s4-11s23-1",
            "k3-48",
            "",
            "c2-37",
            "",
            "-24",
            "-24",
            "-24",
        ])
}
