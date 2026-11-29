# DBK / Enhanced Battle UI — Essentials v22 port notes

## Scope

Branch: `dbk-ebui-v22`

Target: Essentials v22.

This is an Enhanced Battle UI compatibility port, not a full port of the v21.1 Deluxe Battle Kit engine. All six EBUI scripts and the original UI graphics/audio assets are retained. The old DBK Core Ruby scripts and its v21.1 plugin metadata have been removed from this branch to prevent legacy patches from loading over native v22 systems.

The original v21.1 Core and the original catalogue remain on `main`.

## Agreed remaining port scope

The active DBK v22 port is intentionally limited to these four connected feature groups:

1. **Shared animated-overlay / animation utilities** — port only the sprite-pattern/overlay extension layer and the reusable animation helpers required by the Shadow, Mega, and Primal features. Do not bring over unrelated scene, Safari, flee, low-HP music, or general utility rewrites just because they shared the original source file.
2. **Shadow Pokémon overlay** — animated shadow-pattern overlays on Pokémon sprites and icons, including battle battlers, party/storage contexts, refresh behavior, configurable movement, and extension hooks. The implementation uses mkxp-z's native `Sprite#pattern` renderer so the overlay follows the host sprite's alpha mask and animated bitmap without Ruby pixel compositing. Preserve the option not to overlay Pokémon that already have dedicated Shadow artwork.
3. **Wild Mega Evolution** — finish the existing `wildMegaEvolution` battle-rule path so eligible wild Pokémon can use the native v22 Mega Evolution flow. Reuse native v22 form and Mega Evolution machinery; do not re-port DBK's broad old command-menu/special-action refactor.
4. **Mega Evolution and Primal Reversion cinematics** — port DBK's custom animation sequences and only their required shared visual helpers, with native v22 animation classes, common-animation fallback, normal-animation fallback, and skip behavior.

The current branch's already-ported EBUI, battle-rule adapters, boss attributes, wild-Pokémon editing, and Basic/Long databox preview are retained as they are. They are not being expanded or reworked as part of this reduced scope unless one of the four selected feature groups requires a narrowly targeted compatibility change.

### Parked / not part of the current effort

Everything else from the original DBK Core is parked for now: Midbattle Scripting, compiler/PBS integration, trainer-editor/debug tools, damage-calculation refactor, move-effect and AI rewrites, command-menu framework, general miscellaneous utilities, additional battle-rule work, raid-system expansion, and further databox-style work. Separate DBK add-ons remain outside the project.

Do not delete existing ported work just because it is parked. The goal is to stop spending time porting DBK broadly, finish these selected visual/Mega features, and return attention to the project's own systems.

## Compatibility work completed

- Moved the EBUI extensions from the obsolete `Battle::Scene` namespace to Essentials v22's `Battle::Visuals` class. The sprite initializer (`pbInitSprites`) and its input/frame/fight hooks now alias methods on the correct v22 class.
- Moved the custom prompt animations under `Battle::Visuals::Animation` and the prompt sprite under `Battle::Visuals`.
- Replaced the old `pbCommandMenuEx` implementation with a v22-style command loop based on `set_index_and_commands`. EBUI's Battle Info shortcut and quick Poké Ball action are handled in that loop so a selected ball exits through v22's normal `:bag` / item-action path.
- Removed the old command-window API calls (`setTexts`, `setIndexAndMode`) that do not match v22.
- Ported Move Info's base-power preview from the old `pbBaseDamage` / `pbModifyDamage` calls to v22's `pbBasePower` and `pbBasePowerMultiplier` hooks. The preview remains informational, not an exact damage simulator.
- Adapted the quick-ball pocket helper to v22's hash-based `PokemonBag#pockets` storage and pocket IDs.
- Respect v22's `disable_bag` battle rule so the quick-ball shortcut cannot bypass item restrictions.
- Used native v22 battler ownership/party helpers and native `PBEffects::ExtraType` / `PBEffects::GemConsumed`; no old DBK PBEffects hash is loaded.
- Audited every direct `PBEffects::...` reference in EBUI against v22. Every direct reference exists in v22. The legacy optional IDs `SplintersType` and `SyrupyUser` now use guarded dynamic lookups; Dynamax is also checked dynamically.
- Added fail-soft guards for optional boss HP, raid shield, Dynamax, Tera, Ultra Burst, Wonder Launcher, Mementos, and other cosmetic integrations.
- Guarded optional sprite-pattern helpers so missing add-ons do not break ordinary icons or outlines.
- Confirmed the six EBUI scripts retain their complete UI implementation and the original 69 image assets and 4 audio assets remain in the branch.

## Follow-up fixes from in-engine testing

- Made the Battle Info effect list self-contained: it now uses the DBK registry when present, otherwise it falls back to an EBUI-owned list of displayable PBEffects. Missing/unsupported effect IDs and nil effect values are skipped safely.
- Moved EBUI's panel, icons, arrows, Poké Ball icons, outlines, and command prompts to z=20,300 so they render above v22's native battle menu/data-box/battler layers (which use z-values around 10,000 and above).

## Further battle UI corrections

- Fixed opponent-side battler icons being hidden by the selection panel: their outline-positioning path now uses the same v22 foreground z-layer as player-side icons.
- Corrected Helping Hand for Essentials v22, where it is an integer counter initialized to 0 rather than a boolean. Zero no longer displays as active, and active Helping Hand stacks show their count instead of a generic "--".
- Restored the original "Used:" label for consistency with EBUI's original UI, while retaining the v22 last-move lookup and regular-move fallback. This field is per selected Pokémon; it does not mean the most recent move used globally by any battler.

## Deliberately not ported from DBK Core

These systems are not needed for the base EBUI and have not been ported into this branch: DBK's broad damage-calculation refactor, move-effect and AI rewrites, command-menu refactor, debug/trainer-editor/compiler patches, Deluxe Battle Rules, Wild Boss attributes, custom Mega/Primal systems, Shadow pattern engine, Databox Styles, and Midbattle Scripting.

This does not imply those features are unavailable in Essentials v22 or through separate compatible addons. It means this EBUI branch does not install v21.1 implementations of them.

## Optional integrations and current limits

Raid/boss, Dynamax, Terastallization, Z-Power/Ultra, Wonder Launcher, and Mementos integrations remain optional. The UI only displays their extra rows or visuals when the corresponding methods, settings, or graphics exist. The base UI must not require these plugins.

The old Shadow/Dynamax/Tera pattern integration APIs are not supplied by Essentials' Ruby scripts themselves. EBUI calls specialized pattern helpers only when a compatible provider exposes them. mkxp-z does provide a native `Sprite#pattern` renderer (also used by Essentials v22 battle-animation mask graphics); the DBK Shadow implementation uses that native facility. Without a compatible provider, normal EBUI icons and outlines still display, but optional Dynamax/Tera overlays are absent.

Move Info's base v22 preview is wired to the selected native move. Addon-specific Z/Dynamax/Tera conversions still depend on those addons exposing their expected conversion and current-action state; the native v22 default Fight Menu only exposes its own special-action state. This needs a dedicated follow-up if those mechanic addons are part of the target project.

## Verification status

- Source comparison was made against the upstream Essentials v22 battle, battler, move, bag, and PBEffects scripts.
- The branch tree and GitHub commits were verified. All six EBUI scripts and metadata are present; the DBK Core folder contains only its explanatory README.
- Static source audit found no remaining calls to the old v21.1 command-window methods, old `pbFightMenu_*` hooks, or old `pbBaseDamage` / `pbModifyDamage` preview calls.
- A local Ruby syntax check could not be run from this environment because the container could not resolve GitHub to clone the branch.
- This is not yet an in-engine test. The branch still needs to be installed into a clean Essentials v22 project and tested through battle startup, command selection, Fight menu shortcuts, quick Poké Ball selection, disabled-bag rules, battler info, and Move Info.


# DBK Core v22 port — initial audit

## Original source inventory

The preserved v21.1 DBK Core on `main` contains 23 Ruby files:

- Settings: 1 file.
- Essentials patches: 8 files (compiler, trainer editor, damage calculation, command menu, placeholders, move effects, AI move effects, debug tools).
- Deluxe Utilities: 9 files (PBEffects display registry, animation helpers, miscellaneous helpers, battle rules, wild-boss attributes, Mega Evolution, Primal Reversion, Shadow Pokémon patterns, databox styles).
- Midbattle Scripting: 5 files (animations, engine overwrites, triggers, script definitions, handler scripts).

The original plugin metadata declares DBK 1.3.1 for Essentials 21.1 and requires `v21.1 Hotfixes 1.0.9`. That dependency must be audited and replaced with native v22 behavior or a small v22-specific compatibility layer; it must not be carried over as a metadata-only version change.

## Native Essentials v22 behavior confirmed during audit

- **Battle UI namespace:** v22 uses `Battle::Visuals`, `Battle::Visuals::Animation`, `Battle::Visuals::PokemonDataBox`, `Battle::Visuals::BattlerSprite`, and `Battle::Visuals::FightMenu`. DBK's `Battle::Scene` declarations and nested scene classes require migration. The EBUI port already established the correct namespace and foreground layering.
- **Command phase:** v22 already has `pbFightMenu_PossibleSpecialActions`, `pbFightMenu_ApplySpecialAction`, and `pbAttackPhaseMegaEvolution`. The old DBK command-menu rewrite must not be copied wholesale. Add DBK's extension hooks around the native command phase instead.
- **Damage calculation:** v22 already exposes a modular `pbCalcDamageMultipliers` pipeline, including hooks for global abilities, abilities, held items, gym badges, lingering effects, status conditions, move effects, STAB, and type effectiveness. The old DBK method names and full formula override are not a direct fit. Preserve only missing DBK extension stages and route them through the v22 pipeline.
- **Mega Evolution and Primal Reversion:** v22 already implements Pokémon form helpers (`hasMegaForm?`, `mega?`, `makeMega`, `makeUnmega`, `hasPrimalForm?`, `primal?`, `makePrimal`, `makeUnprimal`) and battler queries. Do not duplicate the underlying form mechanics. Audit DBK's exclusive statistics, action hooks, triggers, and custom animations separately.
- **Battle data boxes and sprites:** v22 uses `Battle::Visuals::PokemonDataBox` and `Battle::Visuals::BattlerSprite`; DBK's old `Battle::Scene::*` subclasses and patches need targeted v22 rewrites.
- **Move effects and AI:** Essentials v22 has its own move-effect classes and AI handlers. DBK's large replacement scripts must be compared class-by-class and method-by-method. Port only missing behavior or intentional DBK changes; do not redefine v22 implementations blindly.

## Porting strategy

The objective is to preserve DBK's useful features while treating Essentials v22 as the engine, not to make v22 impersonate v21.1.

1. **Foundation and registration:** v22 settings, compatible plugin metadata, effect/display registry, optional-addon placeholders, compiler/PBS compatibility, and trainer-editor integration.
2. **Battle rules and boss support:** battle-rule parsing/application, temporary player/Bag/party data, capture extensions, boosted HP, and custom boss immunities.
3. **Battle engine extensions:** native damage-pipeline adapters, move-effect differences, AI differences, and special-action registration without replacing the v22 command system.
4. **Presentation and mechanics extras:** DBK databox styles, shadow patterns, and only DBK-exclusive Mega/Primal presentation and triggers.
5. **Midbattle scripting:** port after the underlying battle, animation, message, and trigger APIs are stable; this system has broad hooks into battle turn processing and scene presentation.

Each stage needs static API review and in-game testing before the next stage is treated as stable. Optional DBK add-ons (SOS, raid, Z-Power, Dynamax, Tera, Wonder Launcher, etc.) are outside the supplied Core source and will remain optional integrations rather than being invented as part of this port.

## Current DBK Core port status

- Initial source inventory: complete.
- Initial comparison against v22 battle, command-phase, attack-phase, battler, move-calculation, visuals, and Mega/Primal APIs: in progress.
- No loadable DBK Core scripts or v22 metadata have been added yet. The original files remain untouched on `main`.
- The working EBUI implementation remains intact and must continue to work with DBK Core absent.


## File-level triage from the initial source comparison

| Original DBK Core file/group | v22 finding | Port decision |
|---|---|---|
| `Settings.rb` | Graphics path and presentation settings are mostly plugin-local. | Port with v22 names/defaults; keep settings separate from engine overrides. |
| `PBEffects Hash.rb` | v22 retains the `PBEffects` module but changed its effect set. `HelpingHand` is a numeric counter; `Syrupy` is now `SyrupBomb`; several old optional/add-on IDs are absent. | Rebuild the display registry using v22-supported IDs and classify values correctly. Only expose optional effects when their provider exists. |
| `Compiler.rb` | Patches the PBS compiler and plugin registration path, and also adds a DBK plugin check. | Compare its hooks with the v22 compiler and PluginManager; port the smallest possible compiler extension. |
| `Trainer Editor Refactor.rb` / `Debug.rb` | Developer-tool/editor code, not required by battle runtime. | Defer until runtime Core works; adapt against v22 editor APIs instead of bundling old editor patches. |
| `Damage Calc Refactor.rb` | v22 already has a modular damage multiplier pipeline with distinct extension methods. | Do not port the old full damage formula. Add only missing DBK stages through v22's pipeline, after comparing behavior. |
| `Command Menu Refactor.rb` | v22 already has native special-action hooks in the command phase and Fight menu. | Do not replace the v22 command menu. Build a small extension layer around the native hooks if DBK/add-ons need more special actions. |
| `Plugin Placholders.rb` | Some form/mechanic helpers are now native v22 behavior; optional addon methods still need safe defaults. | Rebuild as a v22 compatibility/extension module. Avoid stubbing methods already implemented by Essentials. |
| `Updated Effects.rb` / `Updated AI Effects.rb` | Many move-effect class names in the old patch already appear in v22's native move-effect scripts. | Diff class bodies and AI handler registrations individually; port only missing behavior or proven DBK-specific changes. |
| `Animation Utilities.rb` | Uses `Battle::Scene` and `Battle::Scene::Animation`. | Migrate to `Battle::Visuals` / `Battle::Visuals::Animation` and validate each sprite/animation API. |
| `Misc Utilities.rb` | Extends battler, AI, evolution, low-HP music, and form behavior. | Audit each method against v22; retain only helpers or behavior not already native. |
| `Deluxe Battle Rules.rb` | Adds battle rules and patches capture/storage, battle initialization, audio, and intro animation behavior. | Port as a distinct stage after the rule parser and v22 capture lifecycle are mapped. |
| `Wild Boss Attributes.rb` | Adds boosted HP and boss immunities by wrapping many battler methods. | Port as a focused module; verify every wrapped method's v22 signature and avoid changing default battler behavior. |
| `Mega Evolution.rb` / `Primal Reversion.rb` | The base form changes and battle-phase support already exist in v22. | Keep only DBK-exclusive stats, midbattle triggers, UI extras, or custom cinematic presentation that still adds value. |
| `Shadow Pokemon.rb` / `Databox Styles.rb` | Both depend on old sprite/databox class paths. | Migrate against v22's `Battle::Visuals::BattlerSprite` and `PokemonDataBox`; keep cosmetic layers isolated. |
| Midbattle Scripting (5 files) | Large number of hooks into turn processing, moves, statuses, battle messages, animations, and scene state. | Port last, once the lower-level v22 rule, battler, and visuals APIs are stable. |

### Confirmed PBEffects registry differences

The original DBK registry includes names not present in the exported v22 `PBEffects` module: `Steelsurge`, `Volcalith`, `VineLash`, `Wildfire`, `Cannonade`, `CheerDefense1/2/3`, `CheerOffense1/2/3`, `ZHealing`, `Splinters`, and the older `Syrupy` name. These must not be referenced as direct v22 constants unless an optional provider explicitly supplies them. v22 has `SyrupBomb` / `SyrupBombUser` instead, and `GlaiveRush` is available natively.

The v22 export also contains newer effect IDs absent from the old display registry. The v22 registry should deliberately classify the effects DBK actually displays rather than blindly copying the old list or automatically displaying every internal engine state.

## Updated progress

- Initial Core file inventory: complete.
- Native v22 API comparison for scene/visuals, command phase, attack phase, damage calculation, battlers, Pokémon forms, move-effect classes, and PBEffects: complete at a first-pass level.
- File-level keep/adapt/defer/omit triage: complete.
- Implementation of loadable DBK Core v22 scripts: in progress. The branch contains preview slices for settings/effect registry, capture and Bag rules, Wild Boss Attributes, and wild-Pokémon editing. These are not a complete Core port.


## First v22 foundation slice added

The following files now exist on `dbk-ebui-v22`:

- `[DBK_000] Deluxe Battle Kit/Settings.rb`: DBK graphics/presentation settings ported to the v22 plugin folder.
- `[DBK_000] Deluxe Battle Kit/[001] Deluxe Utilities/[000] PBEffects Hash.rb`: the effect-display registry, with Helping Hand and Quash classified as numeric counters and v22 Syrup Bomb IDs included.
- `[DBK_000] Deluxe Battle Kit/meta.txt`: development preview metadata, version 0.1.0, targeting Essentials 22, with the old v21.1 Hotfixes dependency intentionally removed.

This is a plugin foundation, not a functional DBK Core release. No battle rules, boss mechanics, damage/AI patches, custom databoxes, shadow patterns, or midbattle scripts have been ported yet. The preview metadata must not be treated as proof of complete compatibility.

The PBEffects registry stores optional/add-on effect names as symbols. Runtime consumers must continue checking `PBEffects.const_defined?(effect)` before resolving IDs, because several legacy/add-on effects are not part of base v22. The v22-native `SyrupBomb` / `SyrupBombUser` IDs are included alongside the legacy `Syrupy` name for compatible add-ons.


## First battle-rule adapter added

Added `[001] Deluxe Utilities/[003] Deluxe Battle Rules.rb` as a narrow v22 adapter:

- `alwaysCapture` is registered as an alias of native v22 `certainCapture`.
- `noBag` is registered as an alias of native v22 `disableBag`.
- `neverCapture` adds a DBK rule flag and returns zero from the native capture calculation while active.
- `tutorialCapture` adds a DBK rule flag and skips the native caught-Pokémon recording/storage routine while active.
- The existing v22 `Game_Temp#add_battle_rule` and battle-preparation flow remain intact. `setBattleRule` is wrapped only when one of the three DBK wild-edit rules appears, extending the native list of value-taking rules.

Still not ported from the old battle-rule file: raid-style capture, temporary player/Bag/party changes, custom presentation/audio rules, custom intro/win/lose text, and special-action restrictions. Wild-Pokémon editing has since been added as a separate v22 adapter.

The adapter is source-mapped to Essentials v22's `Game_Temp::BATTLE_RULES` table and `Battle::CatchAndStoreMixin` methods. User testing confirmed that `neverCapture` blocks a Master Ball and `noBag` disables Bag. `alwaysCapture` and `tutorialCapture` still need conclusive runtime tests.


## Wild Boss Attributes v22 adapter added

Added `[001] Deluxe Utilities/[004] Wild Boss Attributes.rb` using the v22 APIs verified in the export:

- `Pokemon#calcHP` is aliased and its native v22 result is multiplied by `hp_level` (minimum multiplier 1); Shedinja's 1 HP remains 1.
- `Pokemon#real_hp` and `#real_totalhp` expose normalized HP values for boss-facing UI.
- `Pokemon#immunities` defaults to an empty array when no flags are set.
- `Battle::Battler#pbReduceHP`, `#pbRecoverHP`, and `#pbRecoverHPFromDrain` scale damage/healing against boosted HP. The final Perish Song tick is not scaled. Optional Dynamax scaling is guarded.
- Boss identity and immunities are exposed through `isRaidBoss?` and `hasBossImmunity?`, including optional raid-shield checks.
- Immunity hooks were adapted to v22's existing method signatures for PP loss, major/secondary status, stat drops, type changes, indirect damage, flinching, item/ability removal, Destiny Bond/Grudge interactions, move disabling, and escape prevention.
- `Battle#raidBattle?` is provided as a convenience query.

This intentionally does not port DBK's full raid-style capture flow or custom boss databoxes. Boss flags are inert unless assigned to a Pokémon. User testing confirmed normal wild battles still work, a 10× HP multiplier takes effect, `:SLEEP` blocks Spore, and both `:ESCAPE` and `:RAIDBOSS` prevent running. The remaining immunity categories, HP rounding/fainting/Perish Song, and installed Dynamax/raid addons still need testing.

### API verification

The methods aliased by this adapter were checked against the exported v22 scripts: `Pokemon#calcHP`; `Battle::Battler#pbReduceHP`, `#pbRecoverHP`, `#pbRecoverHPFromDrain`, `#pbReducePP`, status/confusion/attract/flinch/stat/type/indirect-damage helpers, `#pbEffectsOnMakingHit`, `#unlosableItem?`, and `#unstoppableAbility?`; `Battle#pbCanRun?`; and `Battle::Move#pbMoveFailedAromaVeil?`. The optional `dynamax?`, `dynamax_boost`, `tera?`, `hasRaidShield?`, and `raidCaptureMode` integrations are guarded.


## Wild Pokémon Editing v22 adapter added

Added `[001] Deluxe Utilities/[005] Wild Pokémon Editing.rb` and extended the battle-rule table with:

- `editWildPokemon` — apply a property Hash to the next generated wild Pokémon.
- `editWildPokemon2` — apply a property Hash to the second generated wild Pokémon.
- `editWildPokemon3` — apply a property Hash to the third generated wild Pokémon.

The rules run through Essentials v22's existing `:on_wild_pokemon_created` event from `pbGenerateWildPokemon`; the generator itself is not replaced. Numbered rules create empty placeholders for earlier positions when necessary, matching the original DBK sequence semantics. After assigning the requested properties, the Pokémon's stats are recalculated so changes such as `hp_level`, IVs, and EVs take effect.

DBK-compatible property setters were added for `moves`, `ribbons`, `pokerus`, `iv`, and `ev`. The v22-native `Pokemon#clone` was intentionally left untouched.

Suggested event-script test:

```ruby
setBattleRule("editwildpokemon", {
  :hp_level => 10,
  :immunities => [:SLEEP, :ESCAPE, :RAIDBOSS]
})
WildBattle.start(:RATTATA, 10)
```

Expected result: the wild Rattata has 10× calculated HP, blocks sleep, and prevents escape. This new adapter has been source-mapped but still needs in-game validation. A separate double-wild test should verify that `editWildPokemon` applies to the first foe and `editWildPokemon2` applies to the second.


## Remaining Deluxe Battle Rules v22 adapter added

Added `[001] Deluxe Utilities/[006] Deluxe Battle Rules Extras.rb`.

The adapter registers and maps the DBK rules that do not have direct Essentials v22 equivalents:

- `towerBattle` — sets v22's `Battle#internalBattle` to false.
- `inverseBattle` — reverses type effectiveness categories while the battle rule is active.
- `wildMegaEvolution` — sets the DBK wild-battle mode flag. The [010] Mega Evolution adapter now consumes this flag to automatically Mega Evolve eligible wild battlers; runtime verification is still pending.
- `raidStyleCapture` — catch/decline prompt, optional capture chance/flee text/capture BGM, storage cleanup for boss HP and immunity data, and raid capture mode behavior.
- `setSlideSprite` — ports the DBK still/side/top/bottom entrance styles to `Battle::Visuals::Animation::Intro`.
- `databoxStyle` — supplies the style rule consumed by the separate databox style renderer.
- `battleIntroText`, `opponentWinText`, `opponentLoseText` — per-battle intro and trainer dialogue customization.
- `tempPlayer`, `tempBag`, `tempParty` — temporary player identity, Bag and party changes, restored after battle.
- `battleBGM`, `victoryBGM`, `captureME` — reuse Essentials v22's `nextBattleBGM`, `nextBattleVictoryBGM`, and `nextBattleCaptureME` fields and restore their previous values at battle end.
- `lowHealthBGM` — adds the DBK low-HP music pause/resume behavior using v22's visuals frame update.
- `noMegaEvolution` — disables the selected trainer side(s) by marking the corresponding native v22 Mega Evolution slots unavailable.

The parser extends the existing native `setBattleRule` argument handling only for DBK's additional value-taking rules and the already-ported wild-Pokémon editing rules. The adapter deliberately does **not** re-register `autoBattle`, `alwaysCapture`, or `noBag`: v22 already supplies `autobattle`, `certaincapture`, and `disablebag`, and the earlier Core adapter only keeps the legacy DBK spellings as aliases.

`midbattleScript` is intentionally not registered. It belongs to the separate five-file Midbattle Scripting subsystem, which has been deferred rather than partially exposed.

### Remaining rule caveats

- `wildMegaEvolution` now selects the wild Mega battle mode and is handled by the new [010] Mega Evolution v22 adapter. Automatic wild Mega behavior is source-implemented; runtime verification remains outstanding.
- `raidStyleCapture` and all new rule adapters have only been source-mapped; they need in-game testing.
- The temporary player data, music and custom text hooks have not been runtime-tested.
- Optional raid/add-on integrations may need additional guards when those add-ons are ported.

## DBK Basic/Long databox styles v22 adapter added

Added `[001] Deluxe Utilities/[007] Databox Styles.rb`.

The style registry and Basic/Long layout values were ported from the original DBK databox file, with the renderer moved from `Battle::Scene::PokemonDataBox` to v22's `Battle::Visuals::PokemonDataBox`.

- Basic style supports single, double and triple battles.
- Long style is limited to a single opposing battler; player-side or unsupported layouts fall back to Basic because the bundled Long artwork only supplies the foe-side graphics.
- HP/EXP bars, names, gender, level, ownership, shiny, status and optional special-mechanic icons are positioned from style data.
- The `pbRefreshStyle` helper changes style during battle.
- Long style uses vertical databox entrance/exit animation; other styles retain the native horizontal animation.
- The original DBK databox graphics are already included in the active branch under `DBK Stuff/Graphics/Plugins/Deluxe Battle Kit/Databoxes/`.

The renderer is intentionally opt-in. With no `databoxStyle` rule, it delegates to native v22 drawing so NPB's Battle UI/custom databox appearance remains the default. The Basic/Long artwork is a placeholder foundation for any custom GUI styles added later.

Example:

```ruby
setBattleRule("databoxStyle", :Basic)
WildBattle.start(:RATTATA, 10)
```

The databox style code is source-mapped but has not been tested in the RPG Maker runtime. Verify that native/default GUI remains unchanged without the rule, then test Basic in single/double/triple battles, Long against a single foe, style refresh, and unsupported Long side-size fallback.


## Battle-rule test events

## Feral Tamer Conversion compatibility

The optional Feral Tamer conversion adapter initializes `Battle#@convertscanned` inside its override of `pbStartBattleFirstMessage`, then reads it in its `pbSendOut` hook. DBK's custom battle-intro override bypassed that method when custom intro text was active, leaving the instance variable nil and causing `ftConvertCheck` to crash on `include?`. The DBK intro adapter now initializes `@convertscanned` when Feral Tamer's `ftConvertCheck` method is present, while leaving Essentials v22's native `pbStartBattleSendOut` / `pbSendOut` sequence intact.

The DBK databox-style initializer positions custom HP/EXP overlay sprites immediately after creating them. A separate regression was found in the no-style path: the plugin had overridden native x/y/z/opacity/visible/color setters and used `super`, which skipped Essentials' own child-sprite positioning logic. The plugin now aliases the original v22 setter methods and calls those aliases whenever no DBK style is selected. This preserves the normal Essentials/NPB databox UI instead of leaving its HP/EXP elements at (0, 0). The fix still needs the next in-engine retest.


Added three ready-to-paste RPG Maker event scripts in `DBK_V22_RULE_TEST_EVENTS.md`: a tower/inverse/Mega-restriction trainer fight, a wild raid-capture test with deliberate Mega and Poké Ball rule collisions, and a temporary identity/party/Bag restoration test. The scripts cover every rule key added in `[006]`, with explicit caveats for the still-incomplete wild-Mega implementation and unvalidated runtime behavior. They are event-command recipes because this repository does not contain the game's map data.


## Selected visual/Mega scope implementation added

The four remaining in-scope feature groups now have initial v22 source implementations in the active branch:

- [001] Deluxe Utilities/[008] Animation Utilities.rb supplies the small set of picture/sprite helpers needed by the transformation scenes. It extends Battle::Visuals::Animation, uses Battle::Visuals.pbBattlerPosition, and does not import the unrelated v21.1 scene rewrites.
- [001] Deluxe Utilities/[009] Shadow Pokemon.rb applies a cached pattern bitmap through mkxp-z's native Sprite pattern API. It hooks PokemonSprite, PokemonIconSprite, and Battle::Visuals::BattlerSprite; the optional PokemonBoxIcon hook is guarded. Native pattern scrolling preserves each battler's original animated bitmap and sprite-sheet frames. Other visual plugins can chain through set_plugin_pattern, set_plugin_icon_pattern, and update_plugin_pattern.
- [001] Deluxe Utilities/[010] Mega Evolution.rb enables automatic Mega Evolution for eligible wild battlers only when wildMegaEvolution selects DBK's :mega mode. It retains native v22 form changes, ability callbacks and priority recalculation, and respects noMegaEvolution.
- [001] Deluxe Utilities/[011] Primal Reversion.rb adds the DBK custom Primal cinematic as a fallback. The native v22 form-change and refresh flow remains authoritative.

The custom Mega/Primal scenes defer to a matching Essentials common animation when one is defined; otherwise, they use the DBK scene when the corresponding setting is enabled and full battle animations are active. DBK-specific Midbattle triggers, statistics, command-menu changes, and unrelated sprite/databox features were intentionally not copied.

### Runtime validation still required

These commits were checked against the exported v22 class paths and method signatures, but no RPG Maker runtime was available for an in-engine test. The following cases remain necessary:

1. Load the plugin in a clean Essentials v22 project and confirm no script-load or alias errors.
2. Test a Shadow Pokémon through wild battle, party, and storage; check overlay alignment, animated Pokémon frames, scrolling direction, custom shadow sprites, and disposal when sprites change.
3. Test the wildMegaEvolution event with an eligible wild Pokémon carrying its Mega Stone. Verify it transforms before its first move, does not repeat, and is blocked by noMegaEvolution.
4. Test player Mega Evolution with a MegaRing item present, then test Groudon and Kyogre Primal Reversion. Verify common-animation precedence, DBK cinematic fallback, skip input, sprite refresh, ability changes, and scene-disabled behavior.
5. Verify the normal native v22 visuals and ordinary wild battles remain unchanged without the corresponding DBK rules/settings.

These are source implementations, not a declaration of runtime compatibility. Keep the plugin at development-preview status until the tests pass.


### Reusable sprite-pattern API details

The v22 pattern layer exposes the legacy DBK Sprite properties `pattern`, `pattern_type`, `pattern_opacity`, `pattern_scroll_x`, and `pattern_scroll_y`. Patterns are rendered by a sibling Sprite, clipped against the host sprite's alpha channel, and synchronized to its transform and source rectangle. A supplied Bitmap remains owned by its caller; DBK disposes only the output layer and its own Shadow texture. Third-party visuals can integrate through `set_plugin_pattern`, `set_plugin_icon_pattern`, and `update_plugin_pattern`, with the optional override argument allowing an intentional Shadow-pattern override. The alpha-mask and scrolling renderer have not yet been performance-tested in RPG Maker.


## Follow-up visual/UI corrections

A further in-engine report identified a misplaced Mega button and three Shadow overlay issues. The active branch now contains these source-level corrections:

- Added `Settings::MEGA_EVOLUTION_BUTTON_X` to position the native v22 Fight-menu Mega button horizontally; the default is `360` rather than the original x=2 that overlapped the EBUI shortcut area.
- Replaced the custom Ruby pixel-compositing renderer with mkxp-z's native `Sprite#pattern` API. The pattern is clipped by the engine to the host bitmap, and mkxp-z documents that native overlays work with animated bitmaps. The battler's original animation frames remain intact, without generating or swapping full-size masked frames.
- Shadow scrolling now updates only the native pattern's `pattern_scroll_x/y` properties at the configured interval. It does not rebuild bitmaps or create sibling overlay sprites.
- EBUI white-outline copies opt out of Shadow pattern application, avoiding duplicate layers and preventing outline artifacts when the Info menu closes. The native pattern belongs to the icon itself, so it cannot be left stranded at the screen origin when the icon is hidden.

These changes are source updates and have not yet been retested by the user in RPG Maker. Verify the native pattern on a full-size animated battler, party icon, and storage sprite, then compare frame rate with one and several Shadow Pokémon on screen. The implementation requires mkxp-z's native pattern overlay extensions, which Essentials v22's own battle-animation mask feature also uses. The Mega X setting may be adjusted in `Settings.rb` if a different horizontal position is preferred.
