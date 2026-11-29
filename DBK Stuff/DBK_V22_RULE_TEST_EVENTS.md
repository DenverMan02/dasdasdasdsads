# DBK v22 battle-rule test events

These are three deliberately overcomplicated test encounters for the extra battle rules in the v22 port. Each block is intended to be pasted into **one Script event command** in RPG Maker XP / Essentials. Put each on its own Action Button event on a temporary test map.

**Event-editor note:** the script blocks below deliberately use short, single-line statements. Avoid splitting a method name from its opening parenthesis or breaking a method call across lines when entering them in RPG Maker's Script command; its editor can preserve a visual line wrap as a real Ruby newline.

This repository contains the plugin files and exported Essentials scripts, but not the game's map data, so these are ready-to-paste event scripts rather than committed map-event objects.

> **Before testing:** make a save first, make sure you have at least one able Pokémon, and run the events one at a time. The temporary-data rules are meant to restore your real player, Bag, and party after the battle; saving first is still sensible while testing unvalidated code.

## Event 1 — The Rules Court**Purpose:** test tower mode, inverse type effectiveness, Mega restrictions, sprite entrance style, databox style, and conflicting native battle-outcome rules.

~~~ruby
c=NPCTrainer
o=c.new(
"Judge",
:BUGCATCHER)
o.party=[]
m=Pokemon
a=m.new(
:GEODUDE,25)
o.party<<a
a=m.new(
:RHYHORN,25)
o.party<<a

setBattleRule(
"towerbattle")
setBattleRule(
"inversebattle")
setBattleRule(
"nomegaevolution","all")
setBattleRule(
"cannotlose")
setBattleRule(
"canlose")
setBattleRule(
"setslidesprite",
"side_hideBase")
setBattleRule(
"databoxstyle",
:Basic)
i="The Rule Court "
i+="summons {1}!"
setBattleRule(
"battleintrotext",i)
b=TrainerBattle
b.start(
o)
~~~

**What to check**

- The battle starts with the tower-battle flag applied.
- An Electric move against Geodude or Rhyhorn should be treated as super-effective rather than immune. This is the inverse-type-chart check.
- Neither side should be able to Mega Evolve. Bring a Mega-capable Pokémon with its Mega Stone to test the player side.
- Pokémon sprites should enter from the side, with the bases hidden.
- DBK's Basic databox art should appear for this battle. Without an explicit databoxstyle rule, the regular v22/NPB GUI remains the default.
- The conflicting native rules are intentionally ordered cannotlose then canlose; the last one should leave continue_if_lose enabled. You can deliberately lose to check that outcome handling.

## Event 2 — The Mega Raid That Isn't

**Purpose:** test the wild-Mega flag, the opposing-side Mega restriction, raid-style capture, its interaction with native Poké Ball restrictions, Long databoxes, audio overrides, and low-HP music.

~~~ruby
boss = Pokemon.new(:CHARIZARD, 35)
boss.hp_level = 3
boss.calc_stats
boss.immunities = [:RAIDBOSS]

setBattleRule(
  "wildmegaevolution",
  "nomegaevolution", "opponent",   # Deliberately collides with the wild-Mega flag.
  "disablepokeballs",               # Raid capture should still offer its special ball picker.
  "raidstylecapture", {
    :capture_chance => 100,
    :flee_msg       => "{1} stomps away, deeply offended.",
    :capture_bgm    => "Battle low HP"
  },
  "setslidesprite", "bottom_hideBase",
  "databoxstyle", :Long,
  "battleintrotext", "A suspiciously enormous {1} blocks the way!",
  "battlebgm", pbStringToAudioFile(Settings::DEFAULT_WILD_BATTLE_BGM),
  "captureme", pbStringToAudioFile(Settings::DEFAULT_WILD_CAPTURE_ME),
  "lowhealthbgm", "Battle low HP",
  "tempbag", [:POKEBALL, 3]
)

WildBattle.start(boss)
~~~

**What to check**

- The wild battle starts without errors. The wild-Mega rule currently sets the battle-mode flag only; the actual wild Mega transformation still depends on the unported DBK Mega system. Do **not** treat the absence of a Mega transformation as a failure of this adapter yet.
- nomegaevolution is applied to the opponent side at the same time. This is an intentional rule collision for future Mega-system testing.
- The Long databox should appear on the single foe side. The player side falls back to Basic because Long is foe-side-only.
- When the boss faints, the raid capture prompt should appear. Choose **Catch**, select an ordinary Poké Ball, and the 100% test chance should make the capture succeed. The caught boss should be sent directly to the PC.
- disablepokeballs is deliberately active. The DBK raid ball picker passes the raidCapture flag to v22's Poké Ball availability check, which bypasses the normal disable_poke_balls check. This is specifically testing that exception.
- Let one of your Pokémon fall to 25% HP or lower to trigger the low-HP music. It checks the player's side, not the boss's HP.
- The temporary Bag should provide three Poké Balls for this encounter and should be replaced by your original Bag afterward.

**Important:** do not add noBag to this event. The current ball-picker availability check rejects the raid picker when disable_bag is active, before it reaches the raid-capture exception. That would test a different, potentially awkward interaction.

The Battle low HP track is included under DBK Stuff/Audio/BGM; make sure it is installed in the game's Audio/BGM folder. The battle and capture audio rules above use the project's own default audio settings so the test does not depend on guessed filenames.

## Event 3 — Temporary Identity Theft**Purpose:** test all three temporary player-data rules, trainer win/lose text, and the victory-music override.

~~~ruby
c=NPCTrainer
o=c.new(
"Agent",
:BUGCATCHER)
o.party=[]
m=Pokemon
p=m.new(
:RATTATA,12)
o.party<<p

af=RPG::AudioFile
bgm=af.new(
"Battle victory",
100,100)
tp=["TEMP TESTER",0]
tb=[]
tb<<:POTION
tb<<5
tb<<:POKEBALL
tb<<2
pt=[]
pt<<:PIKACHU
pt<<20
pt<<:EEVEE
pt<<18
i="{1} identity check!"
w="I won. Return disguise."
l="I lost. Try again."

setBattleRule(
"tempplayer",tp)
setBattleRule(
"tempbag",tb)
setBattleRule(
"tempparty",pt)
setBattleRule(
"battleintrotext",i)
setBattleRule(
"opponentwintext",w)
setBattleRule(
"opponentlosetext",l)
setBattleRule(
"victorybgm",bgm)
b=TrainerBattle
b.start(
o)
~~~

**What to check**

- During battle, the player name should be TEMPORARY TESTER; outfit 0 is used as a safe example. Change it to another valid outfit index in your project if you want a visibly different outfit.
- The battle party should be the temporary Pikachu and Eevee, not your real party.
- The Bag should contain only the temporary Potion and Poké Ball supplies.
- The custom intro and the appropriate opponent result text should appear. Run the event once and win, then run it again and lose, to exercise both result strings.
- The configured trainer-victory music should play when you win.
- After either result, check that your original name, outfit, party, and Bag have all been restored.

The v22 battle flow checks that the player has an able Pokémon **before** the temporary party is applied, so keep at least one healthy Pokémon in your real party when starting this event.

## Coverage checklist

| Added rule | Test event |
|---|---|
| towerbattle | 1 |
| inversebattle | 1 |
| wildmegaevolution | 2 |
| raidstylecapture | 2 |
| setslidesprite | 1 and 2 |
| databoxstyle | 1 and 2 |
| battleintrotext | 1, 2 and 3 |
| opponentwintext | 3 |
| opponentlosetext | 3 |
| tempplayer | 3 |
| tempbag | 2 and 3 |
| tempparty | 3 |
| battlebgm | 2 |
| victorybgm | 3 |
| captureme | 2 |
| lowhealthbgm | 2 |
| nomegaevolution | 1 and 2 |

These are test scenarios, not evidence that the newly restored rules have passed runtime testing. The two new compatibility files are still source-adapted first passes; record any crash, wrong message, unexpected rule precedence, or state that fails to restore, and fix that before treating the relevant rule as stable.
