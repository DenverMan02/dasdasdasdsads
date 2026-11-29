# Deluxe Battle Kit Core — v22 port status

**Port preview 0.1.0 — incomplete; not feature-complete**

The original v21.1 DBK Core source is preserved on `main`. This working branch contains an Essentials v22 foundation and several compatibility slices:

- `Settings.rb` — DBK graphics and presentation settings, including `MEGA_EVOLUTION_BUTTON_X` for the native Fight-menu Mega button.
- `[001] Deluxe Utilities/[000] PBEffects Hash.rb` — a v22-aware display registry for battlefield, side, position, and battler effects.
- `[001] Deluxe Utilities/[003] Deluxe Battle Rules.rb` — `alwaysCapture` and `noBag` aliases to native v22 rules, plus DBK's `neverCapture`, `tutorialCapture`, and three wild-Pokémon editing rules.
- `[001] Deluxe Utilities/[004] Wild Boss Attributes.rb` — boss HP multipliers, normalized HP accessors, immunity flags, and v22 battler hooks.
- `[001] Deluxe Utilities/[005] Wild Pokémon Editing.rb` — applies numbered editing rules through v22's native `:on_wild_pokemon_created` event, including DBK-style moves, ribbons, Pokérus, IV, and EV values.
- `[001] Deluxe Utilities/[006] Deluxe Battle Rules Extras.rb` — the remaining non-native battle-rule adapters for inverse/tower battles, raid-style capture, temporary player data, custom messages/audio, sprite entrances, and Mega restrictions.
- `[001] Deluxe Utilities/[007] Databox Styles.rb` — DBK's Basic and Long databox styles, using the bundled DBK artwork.
- `[001] Deluxe Utilities/[008] Animation Utilities.rb` — shared Essentials v22 cinematic helpers adapted to Battle::Visuals::Animation.
- `[001] Deluxe Utilities/[009] Shadow Pokemon.rb` — Shadow Pokémon overlays use mkxp-z's native `Sprite#pattern` renderer, with configurable scroll/opacity and hooks for battle, party and storage sprites. No per-pixel Ruby compositing or extra overlay sprites are used; EBUI outline copies opt out.
- `[001] Deluxe Utilities/[010] Mega Evolution.rb` — automatic wild Mega Evolution when the DBK rule is enabled, plus the custom Mega cinematic and v22-native Mega flow.
- `[001] Deluxe Utilities/[011] Primal Reversion.rb` — custom Primal cinematic fallback while retaining v22's native Primal form changes.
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

## Selected port scope and implementation status

The four agreed feature groups now have initial v22 source implementations:

1. **Animated overlay/pattern foundation:** [008] supplies only the shared cinematic helpers required by the Mega/Primal visuals. [009] uses mkxp-z's native `Sprite#pattern`, `pattern_type`, `pattern_opacity`, and `pattern_scroll_x/y` properties rather than recreating the renderer in Ruby.
2. **Shadow Pokémon animated overlay:** [009] hooks battle battlers, Pokémon sprites, Pokémon icons, and storage sprites that inherit PokemonSprite. It respects the custom-shadow-sprite setting and configured movement direction.
3. **Wild Mega Evolution:** [010] completes the wildMegaEvolution mode by automatically Mega Evolving an eligible wild battler during the attack phase. It still uses v22's native Mega form, ability and priority updates, and respects the existing Mega-disable rule.
4. **Custom Mega/Primal cinematics:** [010] and [011] adapt the DBK scenes to Battle::Visuals::Animation. User-authored common animations take precedence; the DBK cinematics are fallbacks, while Essentials v22 remains responsible for the actual form changes.

These implementations have passed a source-level compatibility review only. They are not yet confirmed in RPG Maker, and should be treated as development slices pending runtime testing. The previous battle-rule, boss, editing, and databox work remains in place; no parked DBK systems were pulled into this scope.

## Parked for now

No further porting work is planned for Midbattle Scripting, compiler/PBS integration, trainer-editor/debug tools, damage-calculation refactors, move-effect/AI rewrites, command-menu refactors, general miscellaneous utilities, additional battle-rule features, or further databox-style work. Separate DBK add-ons (SOS, Raid Battles, Z-Power, Dynamax, Tera, Wonder Launcher, etc.) remain out of scope.

**Do not copy the original v21.1 Core scripts wholesale into the v22 project.** The selected features must be adapted narrowly to native v22 APIs; unrelated legacy engine overrides stay parked.

## Battle-rule test encounters

Three ready-to-paste RPG Maker event scripts cover the added battle rules and selected rule collisions: [DBK v22 battle-rule test events](../../DBK_V22_RULE_TEST_EVENTS.md). These are event-command recipes rather than map data; this repository does not include the game's maps.

## Third-party compatibility notes

- Feral Tamer's optional conversion hook initializes `@convertscanned` in its own `pbStartBattleFirstMessage` override. When DBK custom intro text is enabled, the DBK wrapper now initializes that variable if `ftConvertCheck` is available, preventing the Feral Tamer `pbSendOut` hook from calling `include?` on nil.
- DBK databox HP/EXP overlay sprites are positioned immediately during initialization to avoid appearing at the top-left corner before the first frame update.
- The custom databox setters now call saved native v22 setter implementations whenever no DBK databox style is selected. This preserves Essentials/NPB's normal HP/EXP child-sprite positions and visibility; the native fallback must remain visually unchanged.


### Recent visual corrections

- `MEGA_EVOLUTION_BUTTON_X` controls the horizontal position of Essentials v22's native Mega button inside the Fight menu. The default is `360` to keep it clear of the EBUI Info/Ball shortcut area.
- Shadow overlays now use mkxp-z's native pattern renderer. The overlay is clipped to the host sprite by the engine and follows animated battler bitmaps; Ruby no longer scans sprite pixels or creates full-size sibling overlay bitmaps.
- Pokémon icon overlays now synchronize visibility and position immediately. EBUI's white-outline copies do not receive duplicate Shadow layers, preventing leftover overlay pixels when closing the Info UI.
- The changes above are source updates only and still need a fresh in-engine test, especially the Shadow renderer's actual frame rate and outline cleanup.


- The Shadow renderer relies on mkxp-z's native Sprite pattern overlay extensions, which Essentials v22's battle-animation mask support also uses. It is not a pure-RGSS software fallback.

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

The new battle-rule extras, Basic/Long databox styles, Shadow overlay, wild Mega behavior, and Mega/Primal cinematics have source implementations, but those newer slices have **not** been validated in the RPG Maker runtime. Raid capture, temporary player/Bag/party changes, music, inverse/tower battles, intro/win/lose text, slide styles, Mega restrictions, databox appearances, and all four selected visual/Mega groups still need targeted tests. Treat 0.1.0 as a development preview, not a finished DBK release.

### New visual/Mega test encounters

- **Shadow overlay:** create a Magikarp, call makeShadow, then start a wild battle with it. Check the scrolling pattern on the battle sprite, party icon and storage sprite.
- **Wild Mega:** enable wildMegaEvolution, add CHARIZARDITEX to the next generated wild Charizard with editWildPokemon, then start the encounter. It should Mega Evolve automatically before its first move.
- **Player Mega and Primal:** use the temporary-party test with Charizard holding its Mega Stone, Groudon holding the Red Orb, and Kyogre holding the Blue Orb. The player must also have an item flagged MegaRing in the Bag to register a manual Mega Evolution.

No RPG Maker battle was run as part of this source update.
