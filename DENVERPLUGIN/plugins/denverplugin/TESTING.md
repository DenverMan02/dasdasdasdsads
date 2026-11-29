# denverplugin — Test Checklist

Test these in a disposable save first. The repository contains source changes only;
the game must be run locally to verify RPG Maker behavior.

## Load and save compatibility

- [ ] Game boots with no plugin load errors.
- [ ] An older save loads; all existing Pokémon report zero EVPs initially.
- [ ] A Pokémon with EVPs is saved and reloaded; its EVP values persist.
- [ ] Cloning a Pokémon copies its EVP values without sharing the original hash.
- [ ] Shadow Pokémon purification does not exceed the shared per-stat cap.

## Battle rewards

- [ ] Defeat a Pokémon with a known one-stat EV yield; the recipient gains that many EVPs and no applied EVs.
- [ ] Defeat a Pokémon with multiple-stat yields; the matching EVP values increase.
- [ ] Exp. Share / Exp. All recipients receive the same EVP yield they would previously have received as EVs.
- [ ] Pokérus doubles the EVP yield.
- [ ] Held-item EV-yield modifiers still modify EVP gains.
- [ ] With 250 EV + 1 EVP in a stat, a further yield cannot exceed 252 combined.
- [ ] EVPs in different stats can each reach 252; the 510 applied-EV cap does not restrict EVP earning.

## EVS page controls

- [ ] Stat rows appear in this order: HP, Attack, Defense, Special Attack, Special Defense, Speed.
- [ ] With distribution mode off, Up/Down retain their normal Summary-screen behavior.
- [ ] With distribution mode off, Use enters EVP distribution mode instead of opening the native interaction menu.
- [ ] Entering distribution mode highlights Attack by default.
- [ ] In distribution mode, Up/Down moves the highlight between the six stat rows.
- [ ] Right converts one EVP into one applied EV.
- [ ] Left converts one applied EV back into one EVP.
- [ ] The next/right shoulder (QUICK_DOWN) converts up to 10 EVPs into applied EVs for the selected stat.
- [ ] The previous/left shoulder (QUICK_UP) converts up to 10 applied EVs back into EVPs for the selected stat.
- [ ] Shoulder adjustments transfer fewer than 10 when that is all that can be transferred, and never exceed the 252-per-stat combined cap or 510 applied-EV total cap.
- [ ] Conversion never changes the combined EV + EVP amount for that stat.
- [ ] Use or Back leaves distribution mode and removes the highlight; Back again exits the summary normally.
- [ ] With distribution mode off, PageUp/PageDown (or mapped QUICK_UP/QUICK_DOWN shoulder buttons) changes the selected Pokémon.
- [ ] Changing Pokémon clears distribution mode and the selected row.
- [ ] The seventh row displays only the applied EV total, with no second maximum number.
## Hidden Power type

- [ ] A Pokémon with no stored Hidden Power type receives a random registered
  standard type on first access; repeated reads return the same type.
- [ ] Random assignment excludes pseudo-types, Normal, and Shadow.
- [ ] A Pokémon with an already stored pseudo-type (e.g. `:SHADOW`) keeps it
  when its Hidden Power type is read.
- [ ] `set_hidden_power_type(:FIRE)` stores Fire and returns `true`; explicit
  pseudo-type assignments are also accepted.
- [ ] Attempting to set an unknown type returns `false` and leaves the current
  type unchanged.
- [ ] The EVS page displays the **Hidden Power** label followed by the matching
  type icon for the selected Pokémon.
- [ ] The Hidden Power icon is positioned after the label without overlapping
  it or the Total EVs row above.
- [ ] The Hidden Power row sits slightly below the Total EVs row, leaving room
  for the full-height type icon.
- [ ] Changing IVs or randomizing IVs does not change the stored Hidden Power
  type or the type used by the Hidden Power move.
- [ ] Older saves without a stored Hidden Power type receive one on first use,
  and the assigned type persists after saving and reloading.
- [ ] The existing Hidden Power base-power calculation is unchanged for the
  configured mechanics generation.

## Debug editor

- [ ] The EV / EVP editor appears under Debug → Pokémon → Level/stats... in the party and Pokémon storage menus.
- [ ] Each stat displays its current applied EV and available EVP values.
- [ ] Setting applied EVs cannot make EV + EVP exceed 252 for that stat.
- [ ] Setting applied EVs cannot make total applied EVs exceed 510.
- [ ] The allowed applied-EV maximum accounts for both the stat's current EVP and applied EVs in all other stats.
- [ ] Setting EVPs cannot make EV + EVP exceed 252 for that stat; EVP values are not restricted by the global 510 applied-EV limit.
- [ ] Clearing one stat sets both its EV and EVP values to zero.
- [ ] Clearing all resets all six EV and EVP values to zero.
- [ ] Applied-EV changes recalculate stats; EVP-only changes leave calculated stats unchanged.
- [ ] The edited values persist after saving and reloading.

## EV-reducing berries

- [ ] 10 EVP + 10 EV, one berry -> 0 EVP + 10 EV.
- [ ] 5 EVP + 10 EV, one berry -> 0 EVP + 5 EV.
- [ ] 0 EVP + 2 EV, one berry -> 0 EVP + 0 EV (no negative values).
- [ ] 0 EVP + 0 EV -> berry is unusable, not consumed, and does not merely raise happiness.
- [ ] 15 EVP + 10 EV, two berries -> 0 EVP + 5 EV.
- [ ] When happiness is below 255, a successfully used berry still raises happiness.
- [ ] When only EVPs are removed, applied stats do not change; when EVs are removed, stats recalculate.

## Other EV items

- [ ] Vitamins and feathers cannot push EV + EVP above 252 for one stat.
- [ ] Vitamins and feathers cannot push applied EV totals above 510.
- [ ] Fresh Start Mochi behavior is reviewed: it resets applied EVs, while EVPs remain available.

## EVS layout configuration

- [ ] The selector highlight Y offset follows the selected stat row.
- [ ] The selector highlight has transparent 2x2 pixel cutouts in all four corners, matching the stat blocks.
- [ ] Changing `DENVERPLUGIN_STATS_SELECTOR_Y_OFFSET` moves the highlight vertically.
- [ ] Changing `DENVERPLUGIN_STATS_SELECTOR_WIDTH` changes its width.
- [ ] Changing `DENVERPLUGIN_STATS_HIDDEN_POWER_Y_OFFSET` moves the Hidden Power
  row vertically.
- [ ] Changing `DENVERPLUGIN_STATS_HIDDEN_POWER_ICON_X` moves the type icon
  horizontally without moving its label.
- [ ] Changing `DENVERPLUGIN_STATS_HIDDEN_POWER_ICON_Y_OFFSET` moves the type
  icon vertically without moving its label.
- [ ] EVP values appear in the left numeric column and applied EV values in the right numeric column.
- [ ] The summary tab is labeled **EVS**.

## Innate abilities

- [ ] The game loads with the Innate Abilities script enabled and no script errors.
- [ ] The PBS compiler accepts an `Innates = ABILITY1,ABILITY2` field in a species section.
- [ ] A species with no `Innates` field has no Innates.
- [ ] A species with several Innates receives all of them, in PBS order.
- [ ] A form with no `Innates` field inherits its base species' Innates.
- [ ] A form with its own `Innates` field uses that list instead of the inherited list.
- [ ] The example Eevee PBS line in the README is treated only as an example and does not change Eevee unless explicitly added to the project's PBS.
- [ ] Innates do not alter `Pokemon#ability`, `ability_id`, or the normal ability selection index.
- [ ] Changing the normal ability through an item, move, Trace, Skill Swap, or other replacement mechanic does not remove or replace any Innate.
- [ ] Suppressing or replacing the normal ability leaves the species-defined Innate list unchanged.
- [ ] A Pokémon with a normal ability and two Innates can activate all three layers during battle.
- [ ] Each Innate registered in an AbilityEffects handler table runs when its event occurs.
- [ ] Multiple Innates registered for the same event are processed in their PBS order.
- [ ] An Innate ability is not executed twice when it is also the Pokémon's current normal ability.
- [ ] Ally-based handlers (status immunity, accuracy, and damage support) run the Innates belonging to the correct ally.
- [ ] Innates are included in global active-ability checks such as Aura and Ruin effects.
- [ ] Global effects do not apply their own penalty to a Pokémon that owns the corresponding Innate (e.g. its own Ruin ability).
- [ ] An Innate with an ability-use-once or once-per-switch effect is tracked separately from the normal ability and from other Innates.
- [ ] Innate Neutralizing Gas is recognized as the battler's own source of Neutralizing Gas; opposing Neutralizing Gas suppresses other Innates as expected.
- [ ] Gastro Acid suppresses Innates under the same rules as ordinary abilities.
- [ ] Mold Breaker, Teravolt, and Turboblaze bypass target Innates wherever they bypass ordinary target abilities.
- [ ] Ability Shield and other existing protections against ability bypass continue to work as they do for the normal ability system.
- [ ] Innate form-changing abilities (e.g. Schooling, Zen Mode, Ice Face, Shields Down, Power Construct, Tera Shift, Gulp Missile, Battle Bond) trigger if defined as Innates.
- [ ] Innate Disguise prevents its first-hit damage as expected, and Innate Ice Face absorbs physical hits under the native Mold Breaker rules.
- [ ] Innate Protean/Libero changes type only once per switch-in; replacing the normal ability does not clear that Innate's usage flag.
- [ ] Innate Battle Bond triggers only once per battle and does not mark the normal ability's separate ID as used.
- [ ] Innate Illusion is recognized when a Pokémon is sent out and when its switch message is prepared.
- [ ] Innate Commander and Stance Change are recognized if assigned in species data.
- [ ] Replacing the normal ability does not incorrectly reset Innate-associated Cud Chew, Slow Start, or Truant state.
- [ ] Saving and reloading Pokémon does not need per-Pokémon Innate migration; Innates continue to come from species data.

## Abilities Summary view

- [ ] The game loads with the Abilities Summary script enabled and no script errors.
- [ ] No separate Ability page, title, or icon is added; the normal Skills page title/icon remain unchanged.
- [ ] Pressing Use on Skills opens only a right-side command list; no prompt or speech-box text appears on the left.
- [ ] The list contains every Innate from the Pokémon's species/form, each labeled **(Innate)**.
- [ ] The list also contains the Pokémon's currently assigned normal ability, labeled **(Ability)**.
- [ ] The list does not show all possible species/form abilities from `Pokemon#getAbilityList`.
- [ ] If an Innate is also the current normal ability, the Summary shows both **(Innate)** and **(Ability)** entries.
- [ ] When the same ability ID is present in both layers, its battle handler is not run twice for the same Pokémon.
- [ ] A Pokémon with no Innates still sees its current normal ability and Cancel.
- [ ] A Pokémon with no normal ability but one or more Innates can still browse its Innates.
- [ ] Selecting **Cancel** closes the ability list without changing the page, Pokémon, or either ability layer.
- [ ] Pressing Back from the ability list also closes it without changing the page, Pokémon, or either ability layer.
- [ ] Choosing an Innate displays the heading **Innate**, its name, and full description.
- [ ] Choosing the normal ability displays the heading **Ability**, its name, and full description.
- [ ] Previewing any entry does not change `pokemon.ability`, `ability_id`, or `ability_index`.
- [ ] Pressing Use while viewing a description restores the normal Skills page.
- [ ] Navigating left or right to another Summary page also restores the normal Skills page.
- [ ] Changing Pokémon clears the ability preview.
- [ ] The ability heading and name are 2 pixels higher than their previous position; the description remains at its original Y position.
- [ ] The preview background uses `bg_ability` when present and falls back to `bg_skills` when absent.
- [ ] Enhanced Pokémon UI IV stars appear on the normal Skills page, disappear during the ability preview, and return afterward.
- [ ] A Pokémon with neither a normal ability nor Innates safely returns without opening a broken preview or causing an error.

## Natures

Nature generation and stat modifiers are applied to all Pokémon that do not have an explicit nature assigned.

- [ ] The game boots with the Natures scripts enabled and no script errors.
- [ ] Existing Essentials natures default to Common unless assigned another bracket.
- [ ] A stat override changes an existing nature's `stat_changes` values.
- [ ] A custom nature registers with its name, percentage modifiers, and rarity.
- [ ] `+5`, `+20`, and negative percentage modifiers calculate correctly in Pokémon stats.
- [ ] The Summary Stats page displays no numeric percentage labels.
- [ ] The existing raised/lowered colors are unchanged at exactly +10% and -10%.
- [ ] Smaller modifiers use subtler colors; larger modifiers become progressively deeper and bolder.
- [ ] A Mint or other `nature_for_stats` effect displays the color intensity of the currently calculated nature.
- [ ] Shadow Pokémon whose nature is hidden do not show nature-based stat colors.
- [ ] With populated brackets and default weights, a large sample of Pokémon with no explicitly assigned nature approaches Common 75%, Uncommon 20%, and Rare 5%; Common's configured weight cannot be below 75%.
- [ ] A bracket with no assigned natures falls back to Common rather than producing a missing nature.
- [ ] Synchronize still forces the lead Pokémon's nature and takes priority over rarity weighting.
- [ ] Explicit nature assignments from trainer data and other plugins are preserved.
- [ ] Wild Pokémon, eggs, gifts, and trainer-owned Pokémon with no explicit nature all use the rarity roll.
- [ ] An HP nature modifier affects maximum HP by the same percentage without bypassing the native HP formula.
- [ ] Current HP changes by the maximum-HP difference so stat recalculation does not unexpectedly faint or fully heal the Pokémon.
- [ ] Shedinja's maximum HP remains 1 regardless of its nature.
- [ ] HP nature modifiers compose with DBK Wild Boss Attributes without recursive `calcHP` calls; boss HP scaling and the nature multiplier both apply.

## Moves — Gen1ification

- [ ] Using Hyper Beam against a target it knocks out does not apply the recharge effect; the user can select a move on its next turn.
- [ ] Using Roar of Time against a target it knocks out also skips the recharge turn.
- [ ] A move using `AttackAndSkipNextTurn` that hits but does not knock out its target still applies the normal recharge effect.
- [ ] A target that survives due to Sturdy, Focus Sash, or Endure still causes the normal recharge effect.
- [ ] Missing, being blocked by Protect, or hitting an immune target does not accidentally count as a KO; native behavior is otherwise unchanged.
- [ ] The KO exception works for any move using `AttackAndSkipNextTurn`, not just specific move IDs.
- [ ] No other move function codes have their behavior changed.
