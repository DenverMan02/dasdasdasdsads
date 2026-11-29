# denverplugin

A standalone Pokémon Essentials v22 plugin for the custom **EVS** page, the
EV/EVP progression system, the expanded **Ability** Summary page, and move
customizations. It does not depend on Enhanced Pokémon UI.

## Installation

1. Copy this plugin folder to the game's root-level `Plugins/denverplugin/`
   folder.
2. Copy `DENVERPLUGIN/Graphics/UI/Summary/bg_stats.png` into the game's
   `Graphics/UI/Summary/bg_stats.png`.
3. Copy `DENVERPLUGIN/Graphics/UI/Summary/page_icons.png` into the game's
   `Graphics/UI/Summary/page_icons.png`.

The graphics are kept in the repository's shared `DENVERPLUGIN/Graphics`
staging folder because they use the global Pokémon Summary graphics directory.

## Plugin organization

`[000] Settings.rb` stays at the plugin root. The EV-related scripts are grouped
under `[001] EV Rework/` in load order: the EV/EVP progression system, the EVS
Summary page, and the Pokémon Debug editor. Move modifications are grouped
separately under `[002] Moves/`, and the expanded ability Summary page is in
`[003] Ability Page/`. Essentials loads plugin subfolders depth-first, so the
numbered folders keep their dependencies in order.

## Configuration

The page is enabled by game switch **65**, configured as
`Settings::DENVERPLUGIN_STATS_SWITCH` in `[000] Settings.rb`.

The stat-label, applied-EV, and available-EVP X positions, row spacing, and
selector highlight vertical offset/width are configurable in that same file.
The EVP column is displayed on the left and the applied EV column on the right.

## EV / EVP system

- Battle EV yields are awarded as stat-specific EVPs instead of applied EVs.
- Existing held-item EV-yield modifiers and Pokérus multipliers still modify the
  amount earned.
- Each stat has a shared cap of 252 across its applied EVs and unspent EVPs:
  `EV + EVP <= 252`.
- Applied EVs across all six stats have a separate total cap of 510.
- EVPs do not count toward the 510 applied-EV limit.
- Older saves initialize missing EVP values to zero when first accessed.

### EVS page controls

- Use enters/leaves EVP distribution mode instead of opening the native Summary interaction menu.
- Outside distribution mode, the Summary screen keeps its normal Up/Down behavior, and the shoulder buttons switch Pokémon.
- Entering distribution mode selects Attack by default; Up/Down moves between the six stats.
- Right converts one EVP into one applied EV; Left converts one applied EV back into one EVP.
- The next/right shoulder (QUICK_DOWN) converts up to 10 EVPs into applied EVs for the selected stat.
- The previous/left shoulder (QUICK_UP) converts up to 10 applied EVs back into EVPs for the selected stat.
- Shoulder adjustments transfer fewer than 10 when only that many can be transferred, while respecting the per-stat combined cap and 510 applied-EV limit.
- Use or Back leaves distribution mode. Back again exits the Summary screen.
- Changing Pokémon clears distribution mode and its selected stat.
- The seventh row shows only the total number of applied EVs (no maximum value).

The page displays applied EVs and unspent EVPs in separate columns. The current
HP/max HP display remains part of the native summary layout.

## Debug editor

Open **Debug → Pokémon → Level/stats... → EV / EVP editor...** from the party
or Pokémon storage Debug menu. Select a stat to set its applied EVs or available
EVPs independently, clear that stat, or clear all EVs and EVPs for the Pokémon.
The editor limits each stat to 252 combined EVs and EVPs and limits applied EVs
to 510 total. Changing applied EVs recalculates the Pokémon's stats.

## EV-reducing berries

Pomeg, Kelpsy, Qualot, Hondew, Grepa, and Tamato Berries remove up to 10 points
per berry from the matching stat. They remove EVPs first, then remove any
remaining reduction from applied EVs. They never reduce either value below
zero. A berry cannot be used when that stat has no EVPs or applied EVs remaining.
The native friendship increase is retained when a berry is successfully used.

Examples:
- 10 EVP + 10 EV, one berry -> 0 EVP + 10 EV.
- 5 EVP + 10 EV, one berry -> 0 EVP + 5 EV.
- 0 EVP + 2 EV, one berry -> 0 EVP + 0 EV (the unused reduction is discarded).
- 0 EVP + 0 EV -> the berry is refused and is not consumed.

## Ability Page

The `[003] Ability Page/[000] Summary Ability Page.rb` script adds a dedicated
**Ability** page to the native Essentials v22 Pokémon Summary. It appears after
Skills and before the EVS page.

The ability name remains in its original v22 Skills-page panel. Only the full
ability description is moved to the new page, where it is drawn with the
formatted-text renderer. Descriptions wrap to the available width, but this is
not a scrolling text window, so exceptionally long descriptions may extend
below the visible area.

No extra graphics are required. The page reuses the stock Skills background by
default; an optional `Graphics/UI/Summary/bg_ability.png` can be supplied for a
custom background. The page uses icon index 3 from the Summary page icon sheet.

### Original resource credits

This feature is an adaptation of **Bigger Ability Description Page** by
[Willøw (credited as WillowLee)](https://eeveeexpo.com/resources/1752/).
Additional credits from the original resource:

- **Skyflyer (La Base de Sky)**
- **Hedgie** — v22 helper

The integration here is adapted to coexist with denverplugin's EVS page and
preserves the native Essentials v22 location of the ability name.

## Moves

### Gen1ification

The `[002] Moves/[000] Gen1ification.rb` script gives moves using the
`AttackAndSkipNextTurn` function code the Generation I Hyper Beam exception:
if the move knocks out a target, the user does not need to recharge next turn.
This covers Hyper Beam, Roar of Time, and any other move whose PBS entry uses
that same function code.

If no target is knocked out, Essentials' normal recharge behavior is preserved.
The check is based on the target's HP after damage, so surviving through Sturdy,
Focus Sash, or Endure still requires the normal recharge turn.

## Current scope

EVPs are stored on each Pokémon and are copied when a Pokémon is cloned. Battle
EV yields and EV-reducing berry behavior are integrated. Native vitamins and
feathers continue to raise applied EVs, but their helper methods now respect the
shared 252-per-stat and 510-applied-EV limits.

The plugin source has not been runtime-tested in RPG Maker as part of these
repository updates; use the checklist in `TESTING.md` for local verification.
