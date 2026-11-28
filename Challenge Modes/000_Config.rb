#-------------------------------------------------------------------------------
# Monotype + Level Cap configuration
#-------------------------------------------------------------------------------
module ChallengeModes
  # Types available for the Monotype challenge. COSMIC is included for this
  # project because it is a custom type in its PBS data.
  MONOTYPE_TYPES = [
    :NORMAL, :FIRE, :WATER, :ELECTRIC, :GRASS, :ICE, :FIGHTING, :POISON,
    :GROUND, :FLYING, :PSYCHIC, :BUG, :ROCK, :GHOST, :DRAGON, :DARK,
    :STEEL, :FAIRY, :COSMIC
  ]

  DEFAULT_LEVEL_CAP = 15

  RULES = {
    :MONOTYPE_MODE => {
      :name  => _INTL("Monotype Challenge"),
      :desc  => _INTL("You can only use Pokémon that have your chosen type. Pokémon may be obtained if they can evolve into that type."),
      :order => 1
    },
    :LEVEL_CAP => {
      :name  => _INTL("Level Cap"),
      :desc  => _INTL("Use Level Caps EX to limit Pokémon levels. You choose the cap mode when the challenge begins."),
      :order => 2
    }
  }
end
