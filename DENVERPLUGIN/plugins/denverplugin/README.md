# denverplugin

A standalone Pokémon Essentials v22 plugin for the custom **STATS** page in the
Pokémon Summary screen.

The STATS page was extracted from Enhanced Pokémon UI (EPUI). It does not depend
on EPUI and can be installed or removed independently.

## Installation

1. Copy this plugin folder to the game's root-level `Plugins/denverplugin/`
   folder.
2. Copy `DENVERPLUGIN/Graphics/UI/Summary/bg_stats.png` into the game's
   `Graphics/UI/Summary/bg_stats.png`.
3. Copy `DENVERPLUGIN/Graphics/UI/Summary/page_icons.png` into the game's
   `Graphics/UI/Summary/page_icons.png`.

The graphics are kept in the repository's shared `DENVERPLUGIN/Graphics`
staging folder because they replace/use global Pokémon Summary graphics rather
than plugin-local runtime assets.

## Configuration

The page is enabled by game switch **65**, configured as
`Settings::DENVERPLUGIN_STATS_SWITCH` in `[000] Settings.rb`.

The stat-label, EV, and IV column positions and row spacing are configurable in
that same file.

## Current behavior

The plugin adds a purple **STATS** page immediately after the native **SKILLS**
page. The existing read-only table displays Attack, Defense, Special Attack,
Special Defense, Speed, and HP, with EV and IV values. Stat names retain their
nature-based raised/lowered coloring. The calculated stat-value column and
column headings are not displayed.

The custom `page_icons.png` sheet is 196×96 pixels, with seven 28×32 cells per
row and three rows: inactive tabs, active tabs in the five standard slots, and
active tabs in overflow slots to the left. The renderer scales each cell to
56×64 pixels and keeps the rightmost tab anchored in the fifth slot.

## Future direction

This extraction is only the architectural first step. The current EV/IV table
is intentionally preserved while the design of the interactive, EV-only editor
is planned. No EV modification controls are implemented yet.
