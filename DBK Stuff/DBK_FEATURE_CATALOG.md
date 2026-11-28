# DBK + Enhanced Battle UI — Feature Catalogue

> **Purpose:** A complete inventory of the features present in this repository's DBK Core and Enhanced Battle UI folders, so that features can be reviewed before anything is removed or ported.
>
> **Scope:** This document describes the files currently stored under \`DBK Stuff/\` on \`main\`. It is an inventory, not a compatibility patch, test report, or recommendation to keep every feature.
>
> **Important:** The copies in this repository identify themselves as Pokémon Essentials **v21.1** plugins. This project is targeting Essentials **v22**, so the code still needs a forward-port and in-game testing.

---

## 0. At-a-glance inventory

| Component | Included version | Declared Essentials version | Relationship |
|---|---:|---:|---|
| Deluxe Battle Kit (DBK Core) | 1.3.1 | 21.1 | Core dependency |
| Enhanced Battle UI | 2.1.1 | 21.1 | Requires DBK Core 1.3.1 |

The folder contains **104 files**:

| File type | Count |
|---|---:|
| Ruby plugin scripts | 29 |
| Plugin metadata files | 2 |
| Graphics | 69 |
| Audio | 4 |
| **Total** | **104** |

The 29 Ruby files are split between 23 DBK Core scripts and 6 Enhanced Battle UI scripts. The two metadata files describe the two plugins.

### What is actually included

- DBK Core, including its Essentials patches, shared utilities, battle rules, Mega Evolution, Primal Reversion, Shadow Pokémon visuals, databox styles, and mid-battle scripting system.
- Enhanced Battle UI, including battler inspection, move inspection, party/battler selection, quick Poké Ball selection, command prompts, and sprite-outline utilities.
- The associated audio and graphics used by those systems.

### What is not included in this folder

The DBK compiler knows about several separate DBK add-ons, but their plugin scripts are **not** in this folder. In particular, this folder does not contain the separate DBK add-ons for SOS Battles, Raid Battles, Z-Power, Dynamax, Terastallization, Improved Item AI, Wonder Launcher, Animated Pokémon, or Animated Trainer Intros. DBK Core contains extension points and some shared compatibility logic for these systems; that does not mean the add-ons themselves are present.

---

# Part I — Deluxe Battle Kit Core

## 1. What DBK Core is

DBK is a battle-system framework and a collection of battle enhancements. It does considerably more than change the appearance of the battle screen.

Its major jobs are:

1. Refactor important Essentials battle code into extension points other plugins can use.
2. Provide a unified way for multiple battle mechanics to appear in the fight menu and execute during battle.
3. Add battle rules that can change how an individual battle behaves.
4. Supply shared support for boss-style Pokémon, boosted HP, immunities, and special capture sequences.
5. Implement DBK's own Mega Evolution and Primal Reversion behavior and animations.
6. Add Shadow Pokémon visual patterns and configurable battle databox styles.
7. Provide a large mid-battle scripting system for story encounters, boss encounters, scripted tutorials, and cinematic trainer speech.
8. Include compatibility adjustments to move effects, damage calculation, and AI so the new battle systems interact more consistently with normal battles.

DBK is therefore both a player-facing feature pack and a developer-facing foundation for other plugins.

## 2. Battle engine and addon architecture

### 2.1 Modular damage calculation

DBK breaks the damage calculation into separate stages instead of leaving the entire calculation as one large block. Its methods provide distinct places for damage modifiers from:

- Global abilities.
- The attacking Pokémon's ability.
- Held items.
- Other miscellaneous sources.
- Field effects and terrain.
- Badges.
- Weather.
- Critical hits and random damage variation.
- Same-Type Attack Bonus (STAB) and type effectiveness.
- Status conditions.
- Screens and similar defensive effects.

It also refactors the AI's estimated damage calculation into corresponding stages. The intention is that another plugin can add a damage modifier without having to replace the entire damage formula.

### 2.2 Unified special-action interface

DBK refactors the Fight menu and battle command flow so different battle mechanics can use a shared special-action interface.

The framework provides common hooks for:

- Checking whether a battler can use any special battle mechanic.
- Checking whether a particular mechanic is available.
- Registering, unregistering, toggling, and resetting a special action.
- Displaying special-action buttons and changing the selected action mode.
- Confirming or cancelling special actions from the Fight menu.
- Switching between normal/base moves and special/powered-up moves.
- Processing special actions at the correct point in the attack phase.
- Handling special actions during Pursuit.
- Letting the AI choose and register special actions.
- Adding extra UI behavior when the player presses action, shift, confirm, or cancel.

Mega Evolution is the core's built-in example. Other DBK add-ons can plug their mechanics into the same framework rather than each rewriting the Fight menu.

### 2.3 Compatibility placeholders

The file named **Plugin Placholders.rb** (the filename is misspelled that way in the repository) supplies default methods and return values for features that may be implemented by separate addons.

It includes compatibility methods relating to:

- Mega Evolution.
- Z-Moves and Z-Crystals.
- Ultra Burst.
- Dynamax.
- Terastallization and Tera forms.
- Battle Styles and other optional mechanics.
- Zodiac Powers.
- Celestial forms.
- Wonder Launcher battles and points.
- Raid shields and raid-related battler states.
- Rival-species targeting.
- Safari battle modes and databox styles.
- Substitute animation calls.

These placeholders prevent shared code from failing simply because a particular optional addon is not installed. **They are not a substitute for the actual add-on mechanics.** For example, the default Dynamax or Tera query methods return false until a compatible plugin supplies the real behavior.

## 3. Battle rules

DBK extends Essentials' battle-rule system. Rules can be set before a battle through event scripts and are applied during battle preparation.

### 3.1 Added battle-rule commands

| Rule | What it does |
|---|---|
| **alwaysCapture** | Forces capture calculations to succeed. |
| **neverCapture** | Forces capture calculations to fail. |
| **tutorialCapture** | Prevents a captured Pokémon from being recorded through the normal caught-Pokémon recording path. Useful for temporary/tutorial capture sequences. |
| **autoBattle** | Lets the AI handle the player's battle choices. |
| **towerBattle** | Sets the battle as non-internal. |
| **inverseBattle** | Reverses type effectiveness: immunities and resistances become advantageous to the attacker, while super effectiveness is reversed. |
| **noBag** | Disables use of the Bag during the battle and displays a message if the player tries. |
| **wildMegaEvolution** | Enables the special wild-battle mode used for wild Mega Evolution encounters. |
| **raidStyleCapture** | Enables the special capture sequence used when an eligible wild battler is defeated. Supports optional capture chance, flee message, and capture music settings. |
| **setSlideSprite** | Changes how battler/trainer sprites enter the battle scene. |
| **databoxStyle** | Selects a DBK databox style; can also supply titles for multiple wild battlers. |
| **battleIntroText** | Displays custom battle-introduction text and can insert opponent names. |
| **opponentWinText** | Replaces the opponent's win text. Can provide one string or per-opponent text. |
| **opponentLoseText** | Replaces the opponent's lose text. Can provide one string or per-opponent text. |
| **tempPlayer** | Temporarily changes the player's displayed name and/or outfit for the battle. |
| **tempBag** | Temporarily replaces the player's Bag for the battle. |
| **tempParty** | Temporarily replaces the player's party for the battle. |
| **battleBGM** | Selects the battle music. |
| **victoryBGM** | Selects the victory music. |
| **captureME** | Selects the capture music effect. |
| **lowHealthBGM** | Selects the low-HP battle music. |
| **editWildPokemon** | Applies a set of property changes to the next generated wild Pokémon. |
| **editWildPokemon2** | Applies a second queued set of property changes to a subsequent generated wild Pokémon. |
| **editWildPokemon3** | Applies a third queued set of property changes to a subsequent generated wild Pokémon. |
| **noMegaEvolution** | Disables Mega Evolution for the selected side or sides: all, player, or opponent. |

DBK also adds the **midbattleScript** rule, which attaches a script to the battle. It can be given a script hash directly or a symbol referring to a stored script/handler.

The rule parser continues to pass through ordinary Essentials rule parameters such as terrain, weather, environment, backdrop/battleback, base, outcome, and outcome variable.

### 3.2 Temporary player, Bag, and party changes

The temporary battle rules are useful for scripted encounters:

- The player's name and outfit can be changed for the battle, then restored.
- The Bag can be replaced by a temporary Bag or a list of item/quantity pairs, then restored.
- The party can be replaced by a custom party made from Pokémon objects or species/level pairs, then restored.
- The inverse-battle flag is enabled for the battle and cleared when the battle ends.

The original player data, Bag, and party are saved before the swap and restored through the battle-end event handler.

### 3.3 Custom wild Pokémon properties

The wild-Pokémon editing rules can set properties on the next created wild Pokémon. The code provides setters for:

- Moves.
- Ribbons.
- Pokérus state.
- IVs.
- EVs.
- Other properties exposed by the Pokémon object, including shiny/super-shiny values.

The three numbered edit rules allow several changes to be queued for successive wild Pokémon. This is an event-scripting convenience, not a persistent global species edit.

### 3.4 Special capture sequence: raid-style capture

DBK Core has a special raid-style capture framework even though the separate **[DBK] Raid Battles** add-on is not included here.

When enabled, an eligible defeated wild Pokémon can enter a capture choice instead of immediately ending the encounter:

- The player is prompted to catch it or decline.
- The player selects a Poké Ball.
- The system checks whether the PC has room.
- The capture can be guaranteed or use a configured chance.
- A failed or declined attempt can make the wild Pokémon flee.
- A configured capture BGM can play.
- If additional wild opponents remain, a captured Pokémon can be sent directly to storage.
- Battle-only state such as Mega/Primal/Ultra/Dynamax/Tera state, boosted HP, and custom immunities is cleared before the caught Pokémon is stored.
- The stored Pokémon is healed or left at low HP according to the relevant Essentials setting.

Enhanced Battle UI supplies a custom ball-selection interface for this sequence when installed; otherwise DBK falls back to the normal Bag selection screen.

This is **raid-style capture support**, not the complete Raid Battles add-on with its own raid rules, encounters, and presentation.

## 4. Boss and boosted-HP infrastructure

DBK extends Pokémon and battler data with two key concepts: boosted HP levels and custom immunities.

### 4.1 Boosted HP

A Pokémon can have an HP level above zero. DBK uses that value as a multiplier for the Pokémon's total HP.

It provides:

- Boosted maximum HP.
- Helpers to calculate the Pokémon's real/unboosted HP and total HP.
- Adjustments to damage and healing so normal move damage is translated correctly against boosted HP.
- Special handling for drain healing and scripted cases where normal HP scaling should be bypassed.

This allows a boss to have a much larger visible HP bar without requiring every normal move to be rewritten for a new health system.

### 4.2 Custom immunities

A Pokémon can carry a list of custom immunity flags. DBK checks these in several battle systems.

The supported immunity concepts include:

- **RAIDBOSS:** identifies an opposing single-battler boss.
- **ALLSTATUS** and individual status types: blocks primary status conditions.
- **CONFUSED** and **ATTRACT:** blocks confusion and infatuation.
- **STATDROPS:** blocks stat reductions.
- **TYPECHANGE:** blocks type-changing effects.
- **INDIRECT:** blocks indirect damage.
- **PPLOSS:** prevents PP loss.
- **ITEMREMOVAL:** prevents held-item removal.
- **ABILITYREMOVAL:** prevents ability removal or replacement.
- **ESCAPE:** prevents running away.
- **DISABLE:** prevents effects such as Taunt, Torment, Encore, Disable, and Heal Block through the relevant failure check.

Raid bosses and Pokémon protected by raid shields also receive boss-immunity behavior through DBK's shared checks.

## 5. Mega Evolution

DBK Core includes its own full Mega Evolution integration.

Features include:

- A unified special-action entry in the Fight menu.
- Checks for Mega-capable Pokémon, held Mega Stones/forms, Mega Ring availability, battle restrictions, and whether the battler has already used a special action.
- Wild Mega Evolution support when the wild Mega battle mode is active.
- A game statistic tracking wild Mega battles won.
- A Mega Evolution count statistic for player-owned Pokémon.
- Party-menu held-item icons for Mega Stones, with a generic Mega icon fallback.
- A Mega Evolution icon on battle databoxes.
- Before/after Mega Evolution mid-battle triggers.
- Handling for ability changes, Illusion, form updates, and turn-order recalculation.
- Support for temporary Mega-specific move changes where the Pokémon's data provides them.
- A configurable custom cinematic animation, with common-animation fallback when the project has the appropriate animation data.

The custom animation can include the trainer and Mega Ring, Mega Stone, particles, overlays, a bright orb/flash, a silhouette, the revealed Mega form, a pulse, a cry, and a skip/fade sequence. It can be disabled through the DBK setting or bypassed when battle animations are disabled.

**Data requirement:** DBK provides the battle mechanic and presentation. Species still need valid Mega form data, and the appropriate stones/items and related species data must exist in the project.

## 6. Primal Reversion

DBK Core also includes Primal Reversion.

Features include:

- A Primal Reversion battle method and form helpers.
- A game statistic tracking Primal Reversions by player-owned Pokémon.
- Before/after Primal Reversion mid-battle triggers.
- Form updates and ability reactivation.
- A custom cinematic animation with background/bases, overlay, particles, orb/flash, Primal icon, silhouette/reveal, pulse, cry, and skip/fade behavior.
- Common-animation fallback when the relevant common animation is present.
- A simpler form-reversion animation when the custom cinematic is disabled.

The custom artwork includes Groudon and Kyogre-specific Primal icons/orbs.

**Data requirement:** Pokémon species still need the appropriate Primal form callbacks and species/form data.

## 7. Shadow Pokémon visuals

DBK includes a visual pattern system for Shadow Pokémon.

It can:

- Apply an animated shadow pattern over Pokémon sprites.
- Apply the effect to front and back sprites.
- Apply the effect to Pokémon icons, including party/storage icon contexts.
- Update the pattern as battler sprites refresh or change.
- Keep the pattern visible through relevant battle actions such as Call.
- Allow other plugins to add their own sprite-pattern layer through shared extension methods.
- Configure the pattern's horizontal and vertical movement.
- Avoid overlaying an existing custom Shadow sprite if the setting is enabled.

The included DBK setting uses no horizontal motion and upward vertical motion. The setting that avoids overlaying existing Shadow sprites is enabled by default.

This is a display treatment and supporting battle/UI behavior; it does not itself provide a complete Shadow Pokémon story, purification system, or Shadow move system.

## 8. Custom battle databox styles

DBK replaces the hard-coded databox layout with a data-driven style system.

Each style can define:

- Ally/foe databox positions.
- Position offsets for double and triple battles.
- HP and EXP bar positions.
- Name alignment and position.
- Ownership, shiny, status, and special-mechanic icon positions.
- Whether the databox animates vertically or horizontally.
- The maximum number of battlers per side that the style supports.

### Included styles

| Style | Behavior |
|---|---|
| **Basic** | Standard DBK style. Supports side sizes up to three and supplies full ally/foe artwork and overlays. |
| **Long** | Alternate long foe-side databox art, with vertical movement. Limited to one battler per side. The code falls back to Basic if a required art file is missing or the battle has too many battlers for the style. |

The system also supports:

- Changing styles through battle rules.
- Refreshing databox styles during a battle.
- Giving wild battlers custom titles through the databox rule.
- Styling text and icons for Mega/Dynamax and other special actions.
- A placeholder method for other plugins to draw their own databox elements.
- Individual and all-at-once databox appear/disappear animations.

## 9. Animation and scene utilities

DBK provides reusable scene and animation methods for itself and other battle plugins.

### General battle animations

- Check whether a common animation exists.
- Run move animations with DBK's optional databox-hiding behavior.
- Hide one or more databoxes.
- Animate a wild Pokémon fleeing.
- Animate a battler reverting from a temporary form/state.
- Animate an item being used on a battler.
- Flash-refresh the battle scene.
- Pause battle-scene processing for a specified duration.
- Integrate flee animations with Safari and roaming Pokémon battle flows.

The setting **HIDE_DATABOXES_DURING_MOVES** is enabled by default.

### Reusable cinematic-animation building blocks

The animation utility file exposes helper methods to:

- Add Pokémon sprites.
- Darken and restore the battlefield.
- Set a backdrop and battle bases.
- Add trainer sprites with held items.
- Add Pokémon sprites with or without outlines.
- Reapply Spinda spot patterns.
- Add static sprites, outlined sprites, and title images.
- Add overlays and particle effects.
- Create particle fields from repeated images or sliced sprite sheets.
- Add a skip button and fade overlay.

These shared helpers are used by DBK's Mega and Primal animations and can also be reused by compatible add-ons.

## 10. Mid-battle scripting and cinematic trainer speech

This is one of the largest features in DBK Core. It is a scripting framework for events that happen **during** a battle, not merely before or after the encounter.

It can be used for boss phases, story battles, tutorial fights, timed encounters, changing battle arenas, reactive trainer dialogue, and branching battle events.

### 10.1 Trigger/event points

DBK can run scripts when battle events occur, including:

- Battle start and battle end.
- A battle round starting/ending and a battler's turn starting/ending.
- Trainer item use, before and after the item is applied.
- A battler being recalled, a replacement being selected, and a Pokémon being sent out.
- A battler attempting a move, using a move, failing a move, or missing.
- Move damage, effectiveness messages, critical hits, substitute damage, and HP changing.
- A move reaching zero PP.
- A status condition being inflicted or removed.
- A battler fainting.
- A battler's stat stages being raised or lowered.
- Weather or terrain ending.
- A field, side, or battler effect ending/counting down.
- A capture attempt and its result.

The trigger compiler can create side- and battler-specific variations, such as player, foe, ally, and numbered battler suffixes. It also supports random/repeat variations and turn/round repeat intervals.

The scripting system supports a shared numeric variable. Scripts can react when the value changes, reaches a particular value, rises, falls, passes an upper threshold, or falls under a lower threshold. Choice prompts can also produce choice-result triggers.

### 10.2 Built-in mid-battle commands

The script command registry contains the following built-in commands.

#### Flow control and variables

| Command | What it does |
|---|---|
| **setBattler** | Changes which battler is treated as the focus for subsequent commands. Supports self, ally, opposing battler, and explicit battler indices. |
| **wait** | Freezes the battle scene for a specified duration. |
| **pause** | Pauses further scene processing for a specified duration. |
| **ignoreUntil** | Skips subsequent commands until one of the specified triggers has occurred. |
| **ignoreAfter** | Stops subsequent commands once one of the specified triggers has occurred. |
| **toggleSwitch** | Toggles a game switch. |
| **setVariable** | Sets the script's numeric variable, or selects a value from a supplied list. |
| **addVariable** | Adds to the script variable. |
| **multVariable** | Multiplies the script variable. |

#### Text, choices, and cinematic speech

| Command | What it does |
|---|---|
| **text** | Displays regular battle text. |
| **speech** | Displays cinematic trainer/battler speech. |
| **setChoices** | Prepares choice options and optional right/wrong result tracking for the next text/speech prompt. |
| **setSpeaker** | Brings a speaker sprite/nameplate/window onto the screen. |
| **editSpeaker** | Changes or hides the current speaker sprite during speech. |
| **editWindow** | Changes or hides the speaker's text window/skin. |
| **endSpeech** | Ends the current cinematic speech sequence. |

Cinematic speech can slide trainer sprites on screen, display speaker names and message windows, change the speaker during a scene, hide normal databoxes, and add/remove black cinematic bars.

#### Sound and animations

| Command | What it does |
|---|---|
| **playSE** | Plays a sound effect. |
| **playCry** | Plays a battler's cry or the cry for a specified species. |
| **changeBGM** | Changes battle music, optionally with fade, volume, and pitch settings. |
| **endBGM** | Fades out and ends the current BGM. |
| **pauseAndPlayBGM** | Pauses the current BGM and plays another track. |
| **resumeBGM** | Resumes the previously paused battle BGM. |
| **playAnim** | Plays a move animation, common animation, or recall animation. |

#### Battle control and trainer actions

| Command | What it does |
|---|---|
| **useItem** | Forces a trainer/battler to use an item. Can choose from a supplied list; PP-restoring items can target an appropriate move. |
| **useMove** | Forces a battler to use a specified move or select a move from categories such as damaging, status, or healing moves. Supports target selection. |
| **switchOut** | Forces a trainer's battler to switch. Supports a chosen party member, random/replacement choice, or a specific species/index, with optional text. |
| **megaEvolve** | Forces a battler to Mega Evolve when eligible. |
| **disableMegas** | Enables or disables Mega Evolution for a trainer. |
| **disableBalls** | Enables or disables the player's Poké Ball use. |
| **disableItems** | Enables or disables trainer inventory item use. |
| **disableControl** | Enables or disables player control by handing control to the AI or back to the player. |
| **endBattle** | Forces the battle to end with a selected outcome. |
| **wildFlee** | Makes a wild Pokémon flee. |

#### Battler editing

| Command | What it does |
|---|---|
| **battlerName** | Changes the battler's displayed name. |
| **battlerHP** | Heals or damages a battler by a percentage of its HP, or sets it to a near-fainting state; supports optional message text. |
| **battlerHPCap** | Sets the battler's damage threshold so attacks cannot reduce its HP past the configured gate. |
| **battlerStatus** | Inflicts a specified/random status, confusion, or cures a battler. |
| **battlerType** | Changes the battler's type(s) or resets its typing. |
| **battlerForm** | Changes a battler's form, including cycling or random form selection. |
| **battlerSpecies** | Changes a battler's species during the battle. |
| **battlerEvolve** | Evolves a battler to a specified or selected evolution. |
| **battlerAbility** | Changes, randomizes, or resets a battler's ability. |
| **battlerItem** | Gives, changes, or removes a battler's held item. |
| **battlerMoves** | Replaces, resets, adds, or removes battler moves. |
| **battlerStats** | Raises, lowers, resets, or otherwise edits stat stages, including random/all-stat operations. |
| **battlerEffects** | Sets supported boolean, counter, and battler-index effects. |
| **battlerWish** | Creates a Wish effect on the battler's position. |

#### Battlefield editing

| Command | What it does |
|---|---|
| **teamEffects** | Changes effects on one side of the field, including hazards, cheers, screens, and side conditions. |
| **fieldEffects** | Changes effects affecting the entire battlefield, such as Gravity, Trick Room, or Magic Room. |
| **changeWeather** | Changes, clears, or randomizes weather. |
| **changeTerrain** | Changes, clears, or randomizes terrain. |
| **changeEnvironment** | Changes or randomizes the battle environment. |
| **changeBackdrop** | Changes the battle backdrop and bases, and attempts to set a matching environment. |
| **changeDataboxes** | Changes the databox style during battle when the encounter permits it. |

### 10.3 Script storage and examples

Scripts can be supplied directly through the battle rule, stored as named constants in the MidbattleScripts module, or registered as custom script handlers.

The included example scripts are:

- **DEMO_SPEECH:** demonstrates major trigger groups and mid-battle speech.
- **DEMO_MEGA_EVOLUTION:** trainer speech/event around Mega Evolution.
- **DEMO_PRIMAL_REVERSION:** trainer speech/event around Primal Reversion.
- **DEMO_CAPTURE_TUTORIAL:** example tutorial capture encounter, with suggested battle rules for auto-battle, guaranteed capture, temporary player/party, and related options.
- **DEMO_WILD_ROTOM:** a wild Rotom encounter that disables Poké Balls initially, changes form and battle state, responds to HP thresholds, and can affect the player's Pokémon.
- **DEMO_COLLAPSING_CAVE:** a timed/story encounter with messages, falling-rock damage/confusion, a warning, a forced loss, and boss-like behavior at low HP.
- **DEMO_BATTLE_QUIZMASTER:** a multi-turn quiz battle with choices, scoring, branching questions, and win/loss conditions based on score.

The included hard-coded handler examples also provide:

- **demo_wild_rotom:** a custom handler version of the changing-form Rotom encounter.
- **demo_collapsing_cave:** a custom handler version of the collapsing-cave encounter.
- **wild_mega_battle (global handler):** automatically Mega Evolves eligible wild Pokémon under its conditions, can revert them when a damage threshold is reached, and tracks player wins.
- **low_hp_music (global handler):** switches to low-HP BGM when the player's Pokémon are in critical condition and restores the prior battle music when the condition ends, the Pokémon faints, or a healthy battler is sent out.

Global handlers can run passively in any battle when their conditions are met; they do not require a per-battle midbattleScript rule.

## 11. Move, ability, item, and AI compatibility updates

DBK modifies several existing Essentials move and ability effects to keep them consistent with boosted HP, special forms, boss immunities, and power moves.

### 11.1 Player-facing battle behavior adjusted

The updated effects include:

- **Berry Juice, Oran Berry, Shell Bell, Strength Sap:** healing is adjusted so boosted HP does not produce incorrect scaled healing.
- **Choice Band, Choice Scarf, Gorilla Tactics:** their damage bonuses are not incorrectly applied to Z/Dynamax power moves.
- **Imposter:** respects boss immunities and certain Dynamax/Tera restrictions; stores data needed for the Transform target.
- **Forewarn:** checks base moves when temporary special moves exist.
- **Innards Out:** damage is not incorrectly scaled when the attacker has boosted HP.
- **Color Change and Mimicry:** respect type-change immunity.
- **Perish Body:** respects raid/boss immunity rules.
- **Fixed-damage moves:** damage is reduced against raid shields.
- **Endeavor, Super Fang, Nature's Madness, Pain Split, Crush Grip, Wring Out, Hard Press:** use real/unboosted HP where necessary.
- **Recoil moves:** recoil is handled correctly for boosted HP.
- **Mimic, Sketch, Me First:** cannot copy/use a Z/Dynamax power move as an ordinary move, and Mimic tracks the copied base move for later restoration.
- **Spite and Eerie Spell:** PP reduction also applies correctly to the stored base move where applicable.
- **Throat Chop:** respects boss immunity.
- **Transform:** respects boss immunity, Tera form restrictions, and Dynamax compatibility; adds visual preparation for the transformation.
- **Horn Drill, Guillotine, Sheer Cold, Fissure:** fail against boss-immune or Dynamaxed targets.
- **Curse, Steel Beam, Mind Blown, Self-Destruct, Explosion, Misty Explosion, Final Gambit, Memento, Healing Wish, Lunar Dance:** account for boss immunity and correct self-fainting behavior despite boosted HP.
- **Perish Song and Destiny Bond:** account for raid/boss immunity.
- **Substitute:** accounts for raid-boss and raid-shield restrictions and boosted-HP scaling.
- **Pluck, Bug Bite, Incinerate:** account for raid-boss restrictions.
- **Roar and Whirlwind:** account for Dynamax and boss immunity.
- **Dragon Tail and Circle Throw:** account for Dynamax and boss-immunity restrictions.
- **Fly, Dig, Dive, Bounce, Shadow Force, Phantom Force, Sky Drop:** adjust charge/semi-invulnerability behavior for raid bosses; Sky Drop also has Raid/Dynamax/shield restrictions.

### 11.2 AI compatibility updates

The AI update mirrors the new mechanics when estimating move value. It includes checks for:

- Power moves and Choice-item interactions.
- Destiny Bond and Grudge consequences/immunities.
- External flinching effects and flinch immunity.
- Real HP for Endeavor and Pain Split.
- Raid boss immunity for weight-based moves and other boss-sensitive moves.
- Mimic, Sketch, Spite, Eerie Spell, Encore, Throat Chop, and Transform restrictions.
- OHKO and self-sacrifice move restrictions against boss-immunity states.
- Perish Song, Destiny Bond, Substitute, Pluck, Bug Bite, and Incinerate restrictions in Raid states.
- Teleport behavior across different mechanics generations.
- Dragon Tail, Circle Throw, Fly, Dig, Dive, Bounce, Shadow Force, Phantom Force, and Sky Drop restrictions involving bosses and Dynamax.

These are battle-AI compatibility changes, not a separate player menu.

## 12. Other DBK utilities and developer tools

### 12.1 Pokémon and battler utilities

DBK adds shared helpers for:

- Checking whether a species has a special form (Mega, Gigantamax, Primal, Ultra, Eternamax, or Tera callbacks).
- Identifying Z/Dynamax moves as "power moves".
- Keeping shortened versions of long move names for the Fight menu.
- Detecting whether a player's side has a battler at low HP.
- Checking whether a trainer has any usable Pokémon left.
- Listing the battlers owned by a specific trainer.
- Showing more descriptive item-use messages.
- Tracking the base moveset and power-move index so temporary special moves can be restored.
- Tracking damage thresholds and boosted-HP scaling flags.
- Returning the Pokémon that a battler is visually displaying (important for Transform and Illusion).
- Checking active special-action states and whether a battler has an eligible action.
- Checking protection from moves.
- Changing forms and re-running form/ability/priority updates.
- Evolving a Pokémon in the middle of a battle.

### 12.2 Item-triggered form changes

The held-item form-change utility explicitly contains support for:

- Dialga — Adamant Crystal.
- Palkia — Lustrous Globe.
- Giratina — Griseous Orb/Core, with a Distortion World map exception.
- Arceus — Plates or type Z-Crystals when Multitype is active.
- Genesect — Drives.
- Silvally — Memories while RKS System is active.
- Zacian — Rusted Sword, including the Iron Head/Behemoth Blade move adjustment.
- Zamazenta — Rusted Shield, including the Iron Head/Behemoth Bash move adjustment.
- Ogerpon — masks and the corresponding Terastallized form.

### 12.3 Selecting a party for a trainer battle

A helper allows an event to start a trainer battle after the player selects a specific number of usable Pokémon. The selected Pokémon form the battle party; the remaining Pokémon are restored afterward.

### 12.4 Trainer editor and partner trainer support

DBK restructures the trainer Pokémon editor into an extensible property list. The included properties cover:

- Species and level.
- Nickname and form.
- Gender, shiny, super-shiny, and Shadow flags.
- Individual moves.
- Ability and ability index.
- Held item and nature.
- IVs and EVs.
- Happiness.
- Poké Ball.

This structure is intended to let other plugins add trainer Pokémon properties. DBK also fixes partner trainer setup so the partner's inventory from trainer data is carried into the battle, and assigns the correct Pokémon ownership data.

### 12.5 PBS compiler integration

DBK adds a compiler hook that checks per-plugin PBS data in plugin-specific PBS folders and can apply it to relevant base PBS files.

It supports data types including Pokémon species, moves, items, abilities, types, trainer types, species metrics, ribbons, and map metadata. It can append or merge supported list values such as tutor moves, egg moves, and flags.

Additional behavior:

- Can force a reapplication of changes while compiling by holding Shift.
- Can mark a plugin PBS file so automatic rewrites are skipped unless forced.
- Converts legacy trainer victory music and move base-damage property names to their newer PBS labels.
- Prints console messages identifying files modified by a plugin.

### 12.6 Debug battle-rule editor

DBK adds a debug menu for viewing, adding, editing, and removing active battle rules. It also includes a helper for applying toggle, boolean, string, symbol, and other supported rule values from debug/event menu handlers.

This is primarily a developer/testing convenience.

---

# Part II — Enhanced Battle UI

## 13. What Enhanced Battle UI adds

Enhanced Battle UI is a separate DBK add-on. It requires DBK Core 1.3.1 and builds a custom inspection/selection layer on top of DBK's battle scene and special-action hooks.

It is not a complete replacement battle engine. Its main purpose is to let the player inspect battlers and moves, navigate party/battler information, and access Poké Balls more directly during battle.

## 14. Command prompts and general interface

The add-on creates an overlay layer for its information panels, icon sprites, outlines, arrows, and Poké Ball icons.

It adds on-screen button prompts for opening the extra battle UI. These prompts can be configured to:

- Never appear.
- Always appear.
- Appear and then hide after two seconds.

The default is the two-second display mode.

The Fight menu has quick-access actions for:

- Opening the **Battle Info** selection/inspection UI.
- Opening the **Move Info** panel.

The UI hides or refreshes itself when the player confirms/cancels commands or moves between battle windows. Safari battles are excluded from the add-on's extra interface.

## 15. Battle Info selection and battler inspection

### 15.1 Battler selection overview

The Battle Info screen displays the active battlers on both sides.

It can show:

- Battler icons and names.
- Trainer/owner names where applicable.
- Gender markers.
- Active Pokémon on both teams.
- Party lineups for each participating trainer, indicating empty, fainted, and statused party members.
- Wonder Launcher points when a compatible Wonder Launcher battle plugin is installed.
- Selection highlighting and navigation between battlers/sides.

The player can move between battlers, inspect a battler, and jump from the information UI to the Move Info or Poké Ball UI when those actions are available.

### 15.2 Individual battler information

Selecting a battler opens a detailed information panel.

It can show:

- Pokémon name.
- Level (Raid boss level is hidden as ???).
- Owner/trainer.
- Gender.
- Current HP bar.
- Exact current/maximum HP for the player's own battlers.
- Status condition.
- Shiny indicator.
- Last move used.
- Current battle turn.
- Ability and held item for player-owned Pokémon.
- Wild Pokémon cosmetic indicators when supported by optional data: Shiny Leaf, unusually small/large size, and a mark.
- Stats and stat stages: Attack, Defense, Special Attack, Special Defense, Speed, Accuracy, Evasion, and critical-hit stage.
- Current typing, including relevant Illusion and pre-Tera handling.
- Tera type information when the Terastallization add-on is installed and the relevant Pokémon/state supports it.
- A scrollable list of active effects, their remaining turns/counters where available, and descriptions of what they do.

### 15.3 Active effects shown in the panel

The panel can display scripted damage gates, Raid shields, special battle forms, weather, terrain, and a broad catalogue of effects from the field, side, position, and battler.

The effect categories include:

- **Field effects:** Ion Deluge, Fairy Lock, Gravity, Magic Room, Wonder Room, Trick Room, Mud Sport, and Water Sport.
- **Team cheers:** Offense Cheer levels 1–3 and Defense Cheer levels 1–3.
- **Entry hazards:** Stealth Rock, Steelsurge, Sticky Web, Spikes, and Toxic Spikes.
- **End-of-round side damage:** Vine Lash, Wildfire, Cannonade, Volcalith, and Sea of Fire.
- **Side utility effects:** Rainbow, Swamp, and Tailwind.
- **Side defensive effects:** Crafty Shield, Quick Guard, Wide Guard, Mat Block, Aurora Veil, Reflect, Light Screen, Safeguard, Mist, and Lucky Chant.
- **Position effects:** Future Sight, Wish, Healing Wish, Lunar Dance, and Z-Healing.
- **Battler HP effects:** Endure, Substitute, Aqua Ring, Ingrain, Toxic, Leech Seed, Curse, Nightmare, Salt Cure, and Splinters.
- **Move/status restrictions:** Heal Block, Attract, Confusion, Outrage, Torment, Throat Chop, Encore, Disable, Taunt, Gastro Acid, and Embargo.
- **Type/attribute effects:** Charge, Electrify, Magnet Rise, Powder, Tar Shot, Smack Down, Foresight, and Miracle Eye.
- **Stat effects:** Rage, Helping Hand, Power Trick, Laser Focus, Stockpile, Minimize, Glaive Rush, Telekinesis, Lock-On, Syrupy, and Weight Change.
- **Trapping effects:** No Retreat, Jaw Lock, Mean Look, Octolock, and trapping moves.
- **Protection effects:** Magic Coat, Protect, Spiky Shield, Baneful Bunker, Burning Bulwark, King's Shield, Obstruct, and Silk Trap.
- **Delayed actions:** Two-turn charging, Sky Drop, Hyper Beam recharge, Yawn, Perish Song, and Slow Start.

The panel also checks for some cross-battler conditions such as Jaw Lock, Imprison, and Uproar.

Unknown wild species can have their typing hidden until encountered/owned. The relevant setting can be changed to always reveal move effectiveness for new species.

## 16. Move Info panel

The Move Info panel appears while selecting a move.

For the selected move, it can display:

- Move name and description.
- Type and category.
- Power.
- Accuracy.
- Priority.
- Additional-effect chance.
- Move flags as icon images.
- Type-effectiveness indicators against each living opposing battler.
- Green/red text for values that appear boosted or reduced.
- An explanatory note for certain calculated bonuses.

The move preview accounts for many dynamic mechanics, including:

- Type-changing and category-changing moves.
- Tera Blast and Terapagos' Tera-related move behavior.
- Shell Side Arm and Photon Geyser category handling.
- Z-Move conversion.
- Dynamax/Max Move conversion.
- STAB.
- Many base-power modifiers.
- Some ability- and item-based changes to type, power, accuracy, priority, and additional-effect chance.
- Terastallization power bonuses and some Z-Power effects.

Move flag icons include the following properties when the move data supplies the corresponding flags:

- Biting.
- Bomb.
- Contact.
- Dance.
- Dynamax Move.
- Electrocute User.
- High Critical Hit Rate.
- Cannot be Mirror Moved.
- Cannot be protected against.
- Powder.
- Pulse.
- Punching.
- Slicing.
- Sound.
- Thaws User.
- Tramples Minimize.
- Wind.
- Z-Move.

The UI can also infer/display certain protection and Mirror Move restrictions based on target/flag data.

**Important limitation:** this is an informative move preview, not a guarantee of exact final damage. Some move effects depend on the selected target, random conditions, switching, number of hits, or other runtime factors. The code only previews the modifiers it explicitly handles, and its bonus explanation is not an exhaustive list of every simultaneous modifier.

Type-effectiveness indicators can be hidden for species the player has not encountered or owned. The default setting keeps that information hidden for new species.

## 17. Quick Poké Ball selection UI

Enhanced Battle UI adds a dedicated Poké Ball selection strip/menu during eligible battles.

It can:

- Display the Poké Balls in the Bag's ball pocket.
- Show the selected Ball's name and description.
- Display nearby Ball icons and quantities.
- Scroll through the available Balls.
- Toggle an item description view.
- Return to the command menu without choosing a Ball.
- Register the selected Ball as the battle's capture action.

The normal quick Ball menu is limited by battle conditions. It is not available in Safari/Bug Contest battles, trainer battles, non-internal battles, battles without a Ball pocket, or situations where the active battler cannot use a Ball (for example, multiple opposing battlers or a teammate already having a registered action). The special raid-capture flow has its own availability path.

Selecting a Ball registers the item choice as the battler's battle action, and the add-on adjusts command-phase behavior accordingly.

## 18. Sprite outline utilities

Enhanced Battle UI includes a general-purpose sprite outline helper.

It creates eight offset sprite copies around an existing sprite to form an outline, then provides helpers to:

- Reposition an outlined sprite.
- Move an outlined sprite.
- Change outline visibility or opacity.
- Change outline color.
- Refresh the outline when the Pokémon/item sprite changes.

It supports Pokémon sprites, Pokémon icons, species icons, item icons, held-item icons, and general sprites. DBK and Enhanced Battle UI use it to make selected icons and other UI elements easier to see.

---

# Part III — Graphics and Audio Inventory

All of the following assets are present in the repository under DBK Stuff. The file names are listed so that visual/audio assets are not accidentally discarded when considering the related code.

## 19. Audio files

| File | Apparent/known role |
|---|---|
| Audio/BGM/Battle low HP.ogg | Low-HP battle music. DBK's default low-health track is named Battle low HP. |
| Audio/SE/Battle item.ogg | Battle item sound effect asset. |
| Audio/SE/DX Action Button.ogg | DBK special-action button sound asset. |
| Audio/SE/DX Action.ogg | DBK special-action sound asset. |

## 20. DBK Core graphics

### 20.1 Databox artwork

**Databoxes/Basic/**
- databox.png
- databox_foe.png
- overlay_exp.png
- overlay_hp.png
- overlay_hp_foe.png

**Databoxes/Long/**
- databox_foe.png
- overlay_hp_foe.png

**Databoxes shared**
- icon_own.png
- overlay_lv.png
- shiny.png

These assets support the Basic/Long battle databox styles and their HP/EXP, level, shiny, and ownership elements. The Long folder contains foe-side artwork; the code falls back to Basic if a needed style bitmap is unavailable.

### 20.2 Mega Evolution graphics

**Mega/**
- icon.png
- orb_1.png
- orb_2.png
- shine.png

### 20.3 Primal Reversion graphics

**Primal/**
- icon_GROUDON.png
- icon_KYOGRE.png
- orb_GROUDON.png
- orb_KYOGRE.png

### 20.4 Shared animation and cinematic graphics

- blackbar_bottom.png
- blackbar_top.png
- burst.png
- fade.png
- particle.png
- pulse.png
- shadow_pattern.png
- shine.png
- skip_button.png

These are shared effect elements for Shadow patterns, Mega/Primal animations, cinematic speech bars, fades, particles, flashes, pulses, and animation skipping.

## 21. Enhanced Battle UI graphics

### 21.1 Main UI panels and elements

- info_bg.png
- info_bg_data.png
- info_cursor.png
- info_effects.png
- info_extra.png
- info_gender.png
- info_hp.png
- info_level.png
- info_owner.png
- info_party.png
- info_slider.png
- info_slider_base.png
- info_stats.png
- menu_prompts.png
- move_bg.png
- move_effectiveness.png
- pokeball_bg.png
- pokeball_desc.png
- select_bg.png
- select_cursor.png

These support the battler selection screen, battler detail screen, scrolling effect list, move-information panel, quick Poké Ball menu, trainer/party indicators, and button prompts.

### 21.2 Move flag icons

**Move Flags/**
- Biting.png
- Bomb.png
- Contact.png
- Dance.png
- DynamaxMove.png
- ElectrocuteUser.png
- HighCriticalHitRate.png
- NoMirrorMove.png
- NoProtect.png
- Powder.png
- Pulse.png
- Punching.png
- Slicing.png
- Sound.png
- ThawsUser.png
- TramplesMinimize.png
- Wind.png
- ZMove.png

### 21.3 Standard Essentials UI graphics replaced/added by DBK

- Graphics/UI/Battle/cursor_command.png
- Graphics/UI/Battle/icon_hyper_mode.png
- Graphics/UI/Battle/icon_mega.png
- Graphics/UI/Party/icon_mega.png

These are placed in standard Essentials UI paths rather than either plugin's private graphics folder. They should be considered part of the DBK asset set when managing the port.

---

# Part IV — Dependencies, Limits, and Porting Notes

## 22. Declared dependencies and optional compatibility

### DBK Core metadata

- Requires **v21.1 Hotfixes 1.0.9**.
- Optional integrations listed in its metadata:
  - Generation 9 Pack 3.3.1.
  - Generation 8 Pack Scripts 1.0.
  - Bag Screen with integrated Party 2.5.
  - Customizable Battle UI 1.0.
  - Modular UI Scenes 2.0.9.
- Declared conflicts:
  - Essentials Deluxe 1.0.
  - Mid Battle Dialogue 1.0.
  - Elite Battle: DX 1.0.
  - SOS Battles 1.0.
  - Rejuv-style Bosses 1.0.

The conflict entry for SOS Battles is the exact standalone plugin name/version in DBK's metadata. Separately, DBK's compiler checks the version of the DBK-branded **[DBK] SOS Battles** add-on. These names should not be assumed to refer to the same package.

### Enhanced Battle UI metadata

- Requires Deluxe Battle Kit 1.3.1.
- Declares Essentials 21.1.
- Credits Lucidious89.

### Add-on version checks in DBK Core

When DBK is installed, its plugin-manager hook checks installed DBK add-ons against these minimum versions:

| Add-on checked by DBK | Version checked |
|---|---:|
| [DBK] Enhanced Battle UI | 2.1.1 |
| [DBK] SOS Battles | 1.1.2 |
| [DBK] Raid Battles | 2.0 |
| [DBK] Z-Power | 1.1.3 |
| [DBK] Dynamax | 1.1.5 |
| [DBK] Terastallization | 1.1.6 |
| [DBK] Improved Item AI | 1.0.3 |
| [DBK] Wonder Launcher | 1.0.6 |
| [DBK] Animated Pokémon System | 1.1.3 |
| [DBK] Animated Trainer Intros | 1.0.1 |
| [MUI] Improved Mementos | 1.0.4 |

This is a compatibility/version check, not evidence that those add-ons are present in this repository folder.

## 23. Important boundaries: what the included files do not provide by themselves

To avoid confusing shared infrastructure with features from other plugins:

- DBK Core supplies the special-action framework, but it does not itself include the separate Z-Power, Dynamax, or Terastallization add-ons.
- DBK Core supplies raid/boss attributes, shield-aware behavior, and raid-style capture hooks, but the separate Raid Battles add-on is not present here.
- The shared placeholder methods for Ultra Burst, Dynamax, Tera, Wonder Launcher, and other mechanics do not implement those full mechanics.
- The Enhanced Battle UI's Tera-specific information and Wonder Launcher point display depend on their companion add-ons/data.
- Shadow Pokémon pattern visuals are included, but a full Shadow Pokémon game system is not.
- Mega Evolution and Primal Reversion battle support are included, but species/forms/items still need the correct game data.
- The compiler integration expects compatible plugin PBS data to be located in the appropriate plugin PBS folders. No separate PBS content is listed in this DBK Stuff inventory.
- Graphics and audio being present does not automatically mean every optional mechanic is installed or enabled.

## 24. Porting implications for Essentials v22

These files identify themselves as **Essentials v21.1** plugins. The work should be treated as a forward-port, not a drop-in installation.

The highest-risk areas to audit against v22 are:

1. **Essentials method overrides and aliases.** DBK replaces/refactors core battle methods including damage calculation, command menus, battle phases, Pokémon effects, AI scoring, battle setup, capture, and databox behavior.
2. **Plugin load order and extension hooks.** Enhanced Battle UI depends on DBK classes and methods; companion mechanics may depend on DBK placeholders and the unified special-action framework.
3. **Battle data/PBS compilation.** The compiler hook edits base PBS text and assumes specific Essentials schema behavior.
4. **Mid-battle event timing.** The scripting engine inserts hooks into many battle phases and state changes. Small engine changes here can create subtle trigger order or repeated-trigger problems.
5. **Boosted-HP and raid logic.** These systems alter the meaning of damage, healing, fainting, capture, status, and move-effect checks.
6. **Battle UI rendering and input.** The Enhanced UI creates extra sprites and overlays and listens for configured input actions. UI scene changes in v22 may affect it.
7. **Graphics/audio paths.** DBK expects its private assets in Graphics/Plugins/Deluxe Battle Kit and Enhanced Battle UI assets in Graphics/Plugins/Enhanced Battle UI, with a few files in standard Graphics/UI locations.
8. **Optional integrations.** Calls to Generation 8/9, Mementos, Bag Screen, Wonder Launcher, Tera, Dynamax, and other companion APIs must be checked against the actual versions installed in the project.

## 25. Source file map

This table maps the code files to the feature groups described above.

### DBK Core — Essentials Patches

- Settings.rb — DBK graphics path and feature toggles.
- [000] Essentials Patches/[000] Compiler.rb — plugin PBS compilation and DBK add-on version checks.
- [000] Essentials Patches/[001] Trainer Editor Refactor.rb — trainer Pokémon editor extension and partner trainer inventory fix.
- [000] Essentials Patches/[002] Damage Calc Refactor.rb — modular player/AI damage formula.
- [000] Essentials Patches/[003] Command Menu Refactor.rb — unified special-action command/fight menu and battle-phase flow.
- [000] Essentials Patches/[004] Plugin Placholders.rb — extension placeholders and optional-mechanic compatibility methods.
- [000] Essentials Patches/[005] Updated Effects.rb — move/item/ability compatibility for bosses, powered moves, and boosted HP.
- [000] Essentials Patches/[006] Updated AI Effects.rb — AI compatibility with updated effects and restrictions.
- [000] Essentials Patches/[007] Debug.rb — debug menu for battle-rule management.

### DBK Core — Deluxe Utilities

- [001] Deluxe Utilities/[000] PBEffects Hash.rb — central classification of effects by field/team/position/battler and data type.
- [001] Deluxe Utilities/[001] Animation Utilities.rb — reusable battle and cinematic animation helpers.
- [001] Deluxe Utilities/[002] Misc Utilities.rb — battle, Pokémon, AI, form, party-selection, and mid-battle evolution helpers.
- [001] Deluxe Utilities/[003] Deluxe Battle Rules.rb — rule parsing, rule application, capture modes, temporary player state, and wild-Pokémon editing.
- [001] Deluxe Utilities/[004] Wild Boss Attributes.rb — boosted HP, boss immunities, and raid/boss checks.
- [001] Deluxe Utilities/[005] Mega Evolution.rb — Mega Evolution battle system and animation.
- [001] Deluxe Utilities/[006] Primal Reversion.rb — Primal Reversion battle system and animation.
- [001] Deluxe Utilities/[007] Shadow Pokemon.rb — Shadow Pokémon sprite/icon patterns.
- [001] Deluxe Utilities/[008] Databox Styles.rb — configurable battle databox styles and animations.

### DBK Core — Midbattle Scripting

- [002] Midbattle Scripting/[000] Midbattle Animations.rb — speaker sprites, speech windows, black bars, and cinematic UI animations.
- [002] Midbattle Scripting/[001] Midbattle Overwrites.rb — battle event hooks, trigger generation, and script execution.
- [002] Midbattle Scripting/[002] Midbattle Triggers.rb — command registry and built-in scripting commands.
- [002] Midbattle Scripting/[003] MidbattleScripts Module.rb — reusable example script constants.
- [002] Midbattle Scripting/[004] MidbattleHandlers Scripts.rb — hard-coded example scripts and global handlers.

### Enhanced Battle UI

- [000] Main.rb — UI initialization, prompts, and fight-menu integration.
- [001] Outline Utilities.rb — configurable eight-direction sprite outlines.
- [002] Selection Menu.rb — battler selection, party lineups, and navigation to other panels.
- [003] Battler Info UI.rb — detailed battler information and active-effect descriptions.
- [004] Move Info UI.rb — move description, stat preview, flags, and effectiveness panel.
- [005] Poke Ball UI.rb — quick Poké Ball selection menu.
- Each plugin has its own meta.txt file describing version and dependency information.

---

## 26. Inventory status

- [x] DBK Core scripts inventoried.
- [x] Enhanced Battle UI scripts inventoried.
- [x] Declared versions, dependencies, optional integrations, and conflicts recorded.
- [x] All 69 graphics files listed.
- [x] All 4 audio files listed.
- [x] Shared APIs distinguished from mechanics implemented by separate add-ons.
- [x] Essentials v21.1 → v22 porting risk areas identified.
- [ ] No features have been removed or modified as part of this inventory.
- [ ] No claim is made that the current v21.1 code works in Essentials v22.
- [ ] Actual RPG Maker/Essentials runtime testing remains to be done.

**Use this catalogue as the feature checklist before making any cuts.**
