# Deluxe Battle Kit Core — v22 port status

**Port preview 0.1.0 — incomplete; not feature-complete**

The original v21.1 DBK Core source is preserved on `main`. This working branch contains an Essentials v22 foundation and several compatibility slices:

- `Settings.rb` — DBK graphics and presentation settings.
- `[001] Deluxe Utilities/[000] PBEffects Hash.rb` — a v22-aware display registry for battlefield, side, position, and battler effects.
- `[001] Deluxe Utilities/[003] Deluxe Battle Rules.rb` — `alwaysCapture` and `noBag` aliases to native v22 rules, plus DBK's `neverCapture`, `tutorialCapture`, and three wild-Pokémon editing rules.
- `[001] Deluxe Utilities/[004] Wild Boss Attributes.rb` — boss HP multipliers, normalized HP accessors, immunity flags, and v22 battler hooks.
- `[001] Deluxe Utilities/[005] Wild Pokémon Editing.rb` — applies numbered editing rules through v22's native `:on_wild_pokemon_created` event, including DBK-style moves, ribbons, Pokérus, IV, and EV values.
- `[001] Deluxe Utilities/[006] Deluxe Battle Rules Extras.rb` — the remaining non-native battle-rule adapters for inverse/tower battles, raid-style capture, temporary player data, custom messages/audio, sprite entrances, and Mega restrictions.
- `[001] Deluxe Utilities/[007] Databox Styles.rb` — DBK's Basic and Long databox styles, using the bundled DBK artwork.
- `meta.txt` — preview metadata targeting Essentials v22, without the obsolete v21.1 Hotfixes dependency.

Essentials v22's own battle rules are deliberately reused rather than duplicated. In particular, `autobattle`, `certaincapture`, `disablebag`, `disablepokeballs`, `forcecatchintoparty`, `noexp`, `nomoney`, battle sizes, weather, terrain, and the other native rules remain engine-owned.

## Databox appearance

The DBK databox renderer is opt-in. Without a `databoxStyle` battle rule, the normal Essentials v22 databox remains active, allowing NPB's Battle UI/custom GUI to keep its normal appearance. The original DBK Basic/Long artwork is included as a placeholder; the style data is structured so additional custom styles can be registered later.

Example:

```ruby
setBattleRule("databoxStyle", :Basic)
WildBattle.start(:RATTATA, 10)
```

The Long style is designed for a single foe-side battler; unsupported side sizes fall back to Basic.

## Agreed remaining port scope

The remaining active DBK work is deliberately limited to:

1. The **animated sprite-overlay/pattern extension system** and only the shared animation helpers required by the selected visual features.
2. The **Shadow Pokémon animated overlay**, including battle sprites, Pokémon sprites/icons, storage/party refreshes, movement settings, and plugin extension hooks.
3. **Wild Mega Evolution**, completing the existing battle-rule flag through Essentials v22's native Mega Evolution flow.
4. **DBK's custom Mega Evolution and Primal Reversion animations**, adapted to v22's `Battle::Visuals::Animation` system.

The existing partial v22 foundation and previously ported feature slices remain in place; this scope decision does not delete them. Only these four feature groups receive further DBK porting work for now.

## Parked for now

No further porting work is planned for Midbattle Scripting, compiler/PBS integration, trainer-editor/debug tools, damage-calculation refactors, move-effect/AI rewrites, command-menu refactors, general miscellaneous utilities, additional battle-rule features, or further databox-style work. Separate DBK add-ons (SOS, Raid Battles, Z-Power, Dynamax, Tera, Wonder Launcher, etc.) remain out of scope.

**Do not copy the original v21.1 Core scripts wholesale into the v22 project.** The selected features must be adapted narrowly to native v22 APIs; unrelated legacy engine overrides stay parked.

## Battle-rule test encounters

Three ready-to-paste RPG Maker event scripts cover the added battle rules and selected rule collisions: [DBK v22 battle-rule test events](../../DBK_V22_RULE_TEST_EVENTS.md). These are event-command recipes rather than map data; this repository does not include the game's maps.

## Third-party compatibility notes

- Feral Tamer's optional conversion hook initializes `@convertscanned` in its own `pbStartBattleFirstMessage` override. When DBK custom intro text is enabled, the DBK wrapper now initializes that variable if `ftConvertCheck` is available, preventing the Feral Tamer `pbSendOut` hook from calling `include?` on nil.
- DBK databox HP/EXP overlay sprites are positioned immediately during initialization to avoid appearing at the top-left corner before the first frame update.
- The custom databox setters now call saved native v22 setter implementations whenever no DBK databox style is selected. This preserves Essentials/NPB's normal HP/EXP child-sprite positions and visibility; the native fallback must remain visually unchanged.

## Runtime testing

User-reported tests on the current branch:

- A regular wild battle starts and completes.
- `neverCapture` blocks even a Master Ball.
- `noBag` disables the Bag command.
- A 10× boss HP multiplier takes effect.
- The `:SLEEP` immunity blocks Spore.
- Both `:ESCAPE` and `:RAIDBOSS` prevent running.
- `editWildPokemon`, `editWildPokemon2`, and `editWildPokemon3` work, including numbered multi-wild edits.
- `alwaysCapture` still needs a conclusive test against a difficult-to-catch Pokémon with an ordinary Poké Ball.
- `tutorialCapture` still needs confirmation that the caught Pokémon is neither stored nor registered as owned.

The new battle-rule extras and Basic/Long databox styles have been source-mapped and committed, but have **not** been validated in the RPG Maker runtime. Raid capture, temporary player/Bag/party changes, music, inverse/tower battles, intro/win/lose text, slide styles, Mega restrictions, and databox appearances all need targeted tests. Treat 0.1.0 as a development preview, not a finished DBK release.
