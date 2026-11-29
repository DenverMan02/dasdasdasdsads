# Enhanced Pokémon UI — Essentials v22 Port Notes

## Source
- Original EPUI: 1.0.6, built for Essentials 21.1 and Modular UI Scenes 2.0.8
- Ported branch: `dbk-ebui-v22`
- Port metadata: 1.0.7 / Essentials 22.0
- The old Modular UI Scenes dependency has been removed. EPUI now extends the native v22 UI classes.

## Ported features

### Summary
- Shiny leaf/crown display on the native summary pages.
- Happiness meter and IV ratings have configurable page assignments and overlay coordinates in `[000] Settings.rb`.
- The Skills-page HP number has a configurable horizontal and vertical offset; its default horizontal offset is `-26` to leave room for the HP star.
- Enhanced Stats toggle on the Skills page, still gated by `Settings::ENHANCED_STATS_SWITCH`.
- Legacy Data option on the Trainer Memo page (including Egg Memo), with its three original data pages.
- Native v22 summary navigation, move selection, and interaction handling are retained.

### Party
- Per-Poké Ball icons are added to the native `UI::PartyVisualsPanel` ChangelingSprite.
- Missing custom artwork falls back to the native selected/unselected icon.

### Storage
- Native v22 side-pane information remains in place.
- EPUI adds the shiny leaf/crown, IV ratings, and ability text.

### Legacy tracking
- Existing item, move, battle, capture, trade, Day Care, Hall of Fame, and party-time trackers have been retained where their v22 hooks are available. Move counts only increase when a move is learned, not forgotten; effectiveness-message wrappers preserve the native target count.
- The v22 Day Care implementation is wrapped rather than replaced.
- Party-time timestamps include a process ID so a saved uptime value from a previous game process is not counted as a negative or enormous interval.

## First in-game test pass

1. **Boot/load:** confirm there are no plugin load errors.
2. **Party:** open the party screen with Pokémon in different Poké Balls. Check selected and unselected icons, including fallback for a ball without a custom selected image.
3. **Summary — Info:** check the shiny leaf/crown. Confirm the friendship meter is no longer shown on Info by default.
4. **Summary — Skills:** check the configured IV-star positions, and that the HP number moves left only on its configured page. With switch `Settings::ENHANCED_STATS_SWITCH` enabled, toggle Enhanced Stats with the ACTION key and toggle it back.
5. **Summary — Memo:** check that the friendship meter appears at its configured coordinates.
6. **Summary — Legacy:** from the Memo page, open the interaction menu and choose View Legacy. Navigate all three pages with Up/Down and close with Back.
7. **Storage:** select Pokémon with and without shiny leaves, varied IVs, abilities, and no ability. Check that the native name, markings, types, and held-item information remain visible.
8. **Tracking:** teach a move and verify `Moves learned` increases; forget a move and verify it does not. Also test one item use, one generated egg, a trade, and a battle result; then check the relevant Legacy Data counters.

## Summary layout configuration
- `EPUI_SUMMARY_HAPPINESS_PAGE` and `EPUI_SUMMARY_HAPPINESS_POSITION` control the friendship meter.
- `EPUI_SUMMARY_IV_PAGE` and `EPUI_SUMMARY_IV_POSITIONS` control all six IV stars independently by stat ID.
- `EPUI_SUMMARY_HP_NUMBER_PAGE`, `EPUI_SUMMARY_HP_NUMBER_HORIZONTAL_OFFSET`, and `EPUI_SUMMARY_HP_NUMBER_VERTICAL_OFFSET` control the HP-number adjustment. The offset is applied only when summary IV ratings are enabled and the selected page draws the native HP row.
- The friendship meter and IV stars support `:info`, `:skills`, `:moves`, `:ribbons`, `:memo`, and `:egg_memo`. Set a page to `nil` to disable that element. The HP number offset should use a standard page that draws the HP row, typically `:skills`.

## Layout caveats
- The v22 summary uses new page backgrounds and a different composition. EPUI's summary decorations have been positioned for the v22 layout, but their final coordinates and visual overlap need an in-game check.
- The storage ability line is placed below the native held-item line; confirm that it is not clipped by the side-pane viewport.
- This is a source-level compatibility pass. No RPG Maker runtime test has been performed as part of the port.
