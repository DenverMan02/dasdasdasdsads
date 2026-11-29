# denverplugin

A standalone Pokémon Essentials v22 plugin for the custom **EVS** page, the
EV/EVP progression system, the expanded **Abilities** Summary page, move
customizations, and a configurable nature system. It does not depend on
Enhanced Pokémon UI.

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
Summary page, the Pokémon Debug editor, and independent Hidden Power type
storage. Move modifications are grouped under `[002] Moves/`, the expanded Summary
abilities and species-defined Innates are in `[003] Abilities/`, and nature
customization is in `[004] Natures/`. The Innates script loads after the
Summary ability view. Essentials loads plugin subfolders depth-first, so the
numbered folders and scripts keep their dependencies in order.

## Configuration

The page is enabled by game switch **65**, configured as
`Settings::DENVERPLUGIN_STATS_SWITCH` in `[000] Settings.rb`.

The stat-label, applied-EV, and available-EVP X positions, row spacing, and
selector highlight vertical offset/width are configurable in that same file.
The Hidden Power row's vertical offset and type-icon X/Y positions are
configurable there as well. The icon's Y offset is independent of the label, so
you can nudge the icon without moving the text. The EVP column is displayed on
the left and the applied EV column on the right.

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

## Hidden Power type

Hidden Power's type is stored on each Pokémon and no longer follows its IVs. A
Pokémon without a stored type receives a random standard Hidden Power type on
first access. The random pool excludes pseudo-types, Normal, and Shadow,
matching the native Hidden Power type pool. Existing stored types are preserved
even when they are pseudo-types, so an intentional Shadow Hidden Power is not
automatically replaced.

The EVS Summary page displays the **Hidden Power** label followed by the
matching type icon. Other scripts and items can change the type with:

```ruby
pkmn.set_hidden_power_type(:FIRE)
```

The method returns `true` when a registered type is assigned and `false` for
an unknown type. Pseudo-types are valid explicit assignments. The
`hidden_power_type=` setter is also available; setting it to `nil` clears the
assignment, and the next read rolls a new standard type. Hidden Power's
existing base-power behavior, including the pre-Generation VI IV-based power
calculation, is unchanged.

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

## Abilities and Innates

The `[003] Abilities/` folder contains the Summary view and the species-defined
Innate Abilities system.

### Normal ability and Innate layers

The existing Essentials ability system remains the **normal Ability** layer.
Each Pokémon still has its usual current ability, selected from its species'
`Abilities` and `HiddenAbilities` PBS fields. Existing ability-changing
mechanics continue to change only this normal ability.

The new `Innates` PBS field defines permanent abilities belonging to a
species. Every listed Innate is active simultaneously with the normal ability.
Innates are not a selection pool, are not stored in the mutable ability slot,
and cannot be replaced or removed by effects that change the normal ability.
They can still be ignored by Mold Breaker and other mechanics that bypass
abilities.

Example only (these are **not** intended to be Eevee's actual Innates):

```ini
[EEVEE]
Abilities = RUNAWAY,ADAPTABILITY
HiddenAbilities = ANTICIPATION
Innates = LEVITATE,NORMALIZE
```

In that example, a Pokémon with Run Away has Run Away, Levitate, and Normalize
active. If its normal ability changes to Adaptability or Anticipation, both
Innates remain active. Replacing or suppressing the normal ability does not
rewrite the species' Innates. If the same ability ID is present in both layers,
the Summary shows both sources separately, while battle handlers avoid firing
that identical ability effect twice for the same Pokémon.

Innates are read from the Pokémon's species data and are not copied into or
saved as a mutable per-Pokémon ability list. A form with no `Innates` field
inherits its base species' Innates; a form with its own field uses that list.

The plugin exposes:
- `pkmn.innate_ability_ids` — registered Innate ability IDs.
- `pkmn.innate_abilities` — the corresponding `GameData::Ability` objects.
- `pkmn.hasInnateAbility?(:LEVITATE)` — checks the species-defined Innate list.
- Battlers expose the same `innate_ability_ids` and `innate_abilities`, plus
  `hasActiveInnateAbility?`.

Battle integration extends Essentials' active-ability checks and shared
ability-handler dispatch so Innates can participate in normal ability events.
The normal ability is processed first, followed by Innates in PBS order.
Direct species mechanics such as Battle Bond, Gulp Missile, Ice Face, Disguise,
and Protean/Libero also recognize Innates. Once-per-switch and once-per-battle
flags are tracked by ability ID, and replacing the normal ability does not
clear a still-present Innate's usage flag. Existing ability assignment APIs
still address only the normal ability slot.

### Summary view

Press **Use** on the native **Skills** page to open a right-side list of the
Pokémon's current ability loadout: every Innate, followed by its currently
assigned normal Ability. Entries are labeled `(Innate)` or `(Ability)`.
The menu includes an explicit **Cancel** option; pressing Back also closes it.
This list does not use `Pokemon#getAbilityList`, which reports all abilities
a species/form could potentially have rather than the Pokémon's current
loadout.

Selecting an entry displays its full description. The heading says **Innate**
or **Ability** to distinguish the two layers. This is a read-only preview and
does not change either layer. Press **Use** while viewing a description, or
navigate to another Summary page, to restore the normal Skills page. Changing
Pokémon also clears the preview.

The preview uses the `bg_ability` Summary background when that graphic exists,
falling back to `bg_skills`. The Skills page's normal title and page icon are
kept; no extra Summary tab is added. Enhanced Pokémon UI IV-rating stars are
hidden only during the ability preview and return on the normal Skills page.
The ability heading and name are drawn 2 pixels higher than before; the
description remains at its original position.

### Original resource inspiration

This feature builds on the description layout of **Bigger Ability Description
Page** by [Willøw](https://eeveeexpo.com/resources/1752/). The original resource
also credits WillowLee, Skyflyer (La Base de Sky), and Hedgie (v22 helper).

## Natures

The `[004] Natures/` folder provides custom nature data, percentage-based stat
changes, rarity brackets, and magnitude-sensitive stat coloring.

### Changing existing natures

Edit `DENVERPLUGIN_NATURE_STAT_OVERRIDES` in `[004] Natures/[000] Settings.rb`
to replace the stat changes for an existing nature. Values are integer
percentage-point offsets from the native 100% stat multiplier. For example:

```ruby
:ADAMANT => [[:ATTACK, 20], [:SPECIAL_ATTACK, -5]]
```

This means 120% Attack and 95% Special Attack. Natures without an override
retain their Essentials stat changes. The native v22 stat formula already
supports arbitrary integer modifiers, so the plugin does not replace it.

### Custom natures

Add definitions to `DEFINITIONS` in `[004] Natures/[002] Custom Natures.rb`.
Each definition supports `:id`, `:name`, `:stat_changes`, and `:rarity`:

```ruby
{
  :id           => :FOCUSED,
  :name         => "Focused",
  :stat_changes => [[:SPECIAL_ATTACK, 20], [:SPEED, -5]],
  :rarity       => :RARE
}
```

Stat changes use integer percentage points. HP is supported by applying its
modifier after the native HP calculation and other HP extensions have run.
This preserves the native HP formula, Shedinja's 1 HP rule, and compatibility
with DBK's Wild Boss HP multiplier. Each stat may appear only once per nature.

### Rarity brackets and nature assignment

`DENVERPLUGIN_NATURE_RARITY_BRACKETS` defines the rarity brackets and their
percentage weights. The defaults are **Common 75%**, **Uncommon 20%**, and
**Rare 5%**. The weights must total 100, and Common cannot be configured below
75%. The system rolls a bracket first, then chooses uniformly among the natures
assigned to that bracket.

Existing natures are Common by default. Assign an existing nature to another
bracket with `DENVERPLUGIN_NATURE_RARITY_OVERRIDES`; custom natures specify
`:rarity` in their definitions. A bracket with no registered natures falls back
to Common, so unused rarity weight is never wasted.

Rarity weighting applies to every Pokémon whose nature has not already been
explicitly assigned. This includes wild Pokémon, eggs, gifts, trainer Pokémon,
and Pokémon generated by other systems. Explicit assignments such as
Synchronize, trainer PBS natures, and other plugin overrides take priority.

### Summary display

The native raised/lowered stat colors represent exactly +10% and -10%. Smaller
modifiers use subtler versions of those colors, while larger modifiers become
progressively deeper and bolder. No numeric percentage labels are displayed.
The colors use `nature_for_stats`, so effects such as Mints are represented by
the nature currently used for stat calculation.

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
shared 252-per-stat and 510-applied-EV limits. The Natures system supports
custom natures, configurable stat percentages, and rarity-weighted default
nature assignment for all Pokémon. Hidden Power types are stored independently
of IVs and displayed on the EVS page. Species-defined Innates are available as
a permanent ability layer alongside each Pokémon's normal mutable ability.

The plugin source has not been runtime-tested in RPG Maker as part of these
repository updates; use the checklist in `TESTING.md` for local verification.
