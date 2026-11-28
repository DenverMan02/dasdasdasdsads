#===============================================================================
# Stores and organizes the IDs of PBEffects that DBK's Battle Info UI can show.
#
# [:counter] effects store a numeric value (e.g. stacks or turns remaining).
# [:boolean] effects store an active/inactive value.
# [:index] effects store the index of another battler.
#
# This list intentionally retains optional/add-on effect names. Consumers must
# check PBEffects.const_defined? before reading an effect ID, because not every
# listed effect exists in the base Essentials v22 engine.
#===============================================================================
$DELUXE_PBEFFECTS = {
  #-----------------------------------------------------------------------------
  # Effects that apply to the entire battlefield.
  #-----------------------------------------------------------------------------
  :field => {
    :boolean => [
      :HappyHour,
      :IonDeluge
    ],
    :counter => [
      :PayDay,
      :FairyLock,
      :Gravity,
      :MagicRoom,
      :WonderRoom,
      :TrickRoom,
      :MudSportField,
      :WaterSportField
    ]
  },
  #-----------------------------------------------------------------------------
  # Effects that apply to one side of the field.
  #-----------------------------------------------------------------------------
  :team => {
    :boolean => [
      :CraftyShield,
      :QuickGuard,
      :WideGuard,
      :MatBlock,
      :StealthRock,
      :Steelsurge,
      :StickyWeb
    ],
    :counter => [
      :Spikes,
      :ToxicSpikes,
      :Volcalith,
      :VineLash,
      :Wildfire,
      :Cannonade,
      :SeaOfFire,
      :Rainbow,
      :Swamp,
      :Tailwind,
      :AuroraVeil,
      :Reflect,
      :LightScreen,
      :Safeguard,
      :Mist,
      :LuckyChant,
      :CheerDefense1,
      :CheerDefense2,
      :CheerDefense3,
      :CheerOffense1,
      :CheerOffense2,
      :CheerOffense3
    ]
  },
  #-----------------------------------------------------------------------------
  # Effects that apply to a battler position.
  #-----------------------------------------------------------------------------
  :position => {
    :boolean => [
      :HealingWish,
      :LunarDance,
      :ZHealing
    ],
    :counter => [
      :FutureSightCounter,
      :Wish
    ]
  },
  #-----------------------------------------------------------------------------
  # Effects that apply to an individual battler.
  #-----------------------------------------------------------------------------
  :battler => {
    :index => [
      :LeechSeed,
      :Attract,
      :MeanLook,
      :JawLock,
      :Octolock,
      :SkyDrop,
      :SyrupBombUser
    ],
    :boolean => [
      :Endure,
      :AquaRing,
      :Ingrain,
      :Curse,
      :Nightmare,
      :SaltCure,
      :Flinch,
      :Torment,
      :Imprison,
      :Snatch,
      :Grudge,
      :DestinyBond,
      :GastroAcid,
      :ExtraType,
      :Electrify,
      :Powder,
      :TarShot,
      :MudSport,
      :WaterSport,
      :SmackDown,
      :Roost,
      :BurnUp,
      :DoubleShock,
      :Foresight,
      :MiracleEye,
      :Minimize,
      :Rage,
      :PowerTrick,
      :MagicCoat,
      :Protect,
      :SpikyShield,
      :BanefulBunker,
      :BurningBulwark,
      :KingsShield,
      :Obstruct,
      :SilkTrap,
      :NoRetreat,
      :TwoTurnAttack
    ],
    :counter => [
      :Substitute,
      :Toxic,
      :Splinters,
      :HealBlock,
      :Confusion,
      :Outrage,
      :Uproar,
      :ThroatChop,
      :Encore,
      :Disable,
      :Taunt,
      :Embargo,
      :Charge,
      :MagnetRise,
      :Telekinesis,
      :GlaiveRush,
      :Syrupy,
      :SyrupBomb,
      :LockOn,
      :LaserFocus,
      :FocusEnergy,
      :HelpingHand,
      :Quash,
      :Stockpile,
      :WeightChange,
      :Trapping,
      :HyperBeam,
      :Yawn,
      :PerishSong,
      :SlowStart
    ]
  }
}
