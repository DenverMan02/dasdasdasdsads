# Enhanced Pokémon UI — Essentials v22 Port Notes

## Source
- Original EPUI: 1.0.6, built for Essentials 21.1 and Modular UI Scenes 2.0.8
- Ported branch: `dbk-ebui-v22`
- Port metadata: 1.0.7 / Essentials 22.0
- The old Modular UI Scenes dependency has been removed. EPUI now extends the native v22 UI classes.

## Ported features

### Summary
- Shiny leaf/crown display on the native summary pages.
- Happiness meter on the Memo page, in the lower-left portrait panel.
- IV ratings on the Skills page, aligned to v22's five stat rows, with the HP number shifted left only on that page and its HP star placed beside it.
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
- Existing item, move, battle, capture, trade, Day Care, Hall of Fame, and party-time trackers have been retained where their v22 hooks are available.
- The v22 Day Care implementation is wrapped rather than replaced.
- Party-time timestamps include a process ID so a saved uptime value from a previous game process is not counted as a negative or enormous interval.

## First in-game test pass

1. **Boot/load:** confirm there are no plugin load errors.
2. **Party:** open the party screen with Pokémon in different Poké Balls. Check selected and unselected icons, including fallback for a ball without a custom selected image.
3. **Summary — Info:** check the shiny leaf/crown. Confirm the friendship meter is no longer shown on Info.
4. **Summary — Skills:** check that the HP number moves left only on this page and the HP star sits immediately to its right; check that the other five IV stars align with their stat values. With switch `Settings::ENHANCED_STATS_SWITCH` enabled, toggle Enhanced Stats with the ACTION key and toggle it back.
5. **Summary — Memo:** check that the friendship meter appears in the lower-left portrait panel, above the HP panel.
6. **Summary — Legacy:** from the Memo page, open the interaction menu and choose View Legacy. Navigate all three pages with Up/Down and close with Back.
7. **Storage:** select Pokémon with and without shiny leaves, varied IVs, abilities, and no ability. Check that the native name, markings, types, and held-item information remain visible.
8. **Tracking:** test one move learned and forgotten, one item use, one generated egg, a trade, and a battle result; then check the relevant Legacy Data counters.

## Layout caveats
- The v22 summary uses new page backgrounds and a different composition. EPUI's summary decorations have been positioned for the v22 layout, but their final coordinates and visual overlap need an in-game check.
- The storage ability line is placed below the native held-item line; confirm that it is not clipped by the side-pane viewport.
- This is a source-level compatibility pass. No RPG Maker runtime test has been performed as part of the port.
