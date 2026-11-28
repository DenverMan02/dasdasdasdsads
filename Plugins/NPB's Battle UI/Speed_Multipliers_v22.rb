#===============================================================================
# Speed Multipliers
# Pokémon Essentials v22
#-------------------------------------------------------------------------------
# Applies additional movement-speed multipliers to the player while walking,
# running, surfing, diving, or cycling.
#
# Essentials v22 uses move_speed as a discrete/logarithmic setting and converts
# it into @move_time (seconds per tile). Multiplying move_speed directly, as in
# older Essentials versions, does not produce the intended speed multiplier.
# This plugin therefore lets Essentials calculate its normal @move_time first,
# then divides that time by the selected multiplier.
#===============================================================================

module SpeedMultipliers
  WALK    = 1.2
  RUN     = 1.2
  SURF    = 1.5
  DIVE    = 1.5
  BICYCLE = 1.2
end

class Game_Player
  # Preserve the current Essentials/other-plugin implementation of the setter.
  # This guard also prevents alias chains from growing if the plugin is reloaded.
  unless method_defined?(:speed_multipliers_v22_original_move_speed=)
    alias_method :speed_multipliers_v22_original_move_speed=, :move_speed=
  end

  def move_speed=(value)
    # Let Essentials set the normal discrete speed and calculate @move_time.
    self.speed_multipliers_v22_original_move_speed = value

    # Choose the multiplier for the player's current movement mode. Check
    # vehicle states first because surfing/diving/cycling also use move_speed
    # values that could otherwise be mistaken for normal running.
    multiplier = if $PokemonGlobal&.bicycle
                   SpeedMultipliers::BICYCLE
                 elsif $PokemonGlobal&.diving
                   SpeedMultipliers::DIVE
                 elsif $PokemonGlobal&.surfing
                   SpeedMultipliers::SURF
                 elsif value >= 4
                   SpeedMultipliers::RUN
                 else
                   SpeedMultipliers::WALK
                 end

    # In Essentials v22, @move_time is the time (in seconds) needed to move one
    # tile. Dividing it makes movement multiplier-times faster without changing
    # @move_speed itself (which Essentials uses for movement-state logic).
    @move_time /= multiplier
  end
end
