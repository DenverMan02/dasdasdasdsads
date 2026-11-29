#===============================================================================
# Deluxe Battle Kit settings.
# Essentials v22 port preview.
#===============================================================================
module Settings
  #-----------------------------------------------------------------------------
  # Stores the path name for the graphics utilized by this plugin.
  #-----------------------------------------------------------------------------
  DELUXE_GRAPHICS_PATH = "Graphics/Plugins/Deluxe Battle Kit/"

  #-----------------------------------------------------------------------------
  # Shortens long move names in the fight menu so they can fit the default UI.
  #-----------------------------------------------------------------------------
  SHORTEN_MOVES = true

  #-----------------------------------------------------------------------------
  # When true, Pokémon databoxes are hidden during move animations.
  #-----------------------------------------------------------------------------
  HIDE_DATABOXES_DURING_MOVES = true

  #-----------------------------------------------------------------------------
  # Plays alternate battle music when the player's Pokémon is at low HP.
  #-----------------------------------------------------------------------------
  PLAY_LOW_HP_MUSIC = true

  #-----------------------------------------------------------------------------
  # Toggles the custom Mega Evolution and Primal Reversion animations.
  # These only affect the DBK presentation layer; Essentials v22 supplies the
  # underlying form-change mechanics.
  #-----------------------------------------------------------------------------
  SHOW_MEGA_ANIM = true
  SHOW_PRIMAL_ANIM = true

  #-----------------------------------------------------------------------------
  # Horizontal position of the Mega Evolution button in the move-selection UI.
  # This is relative to the Fight menu; the default Essentials position is 2.
  # Increase to move it right, decrease to move it left.
  #-----------------------------------------------------------------------------
  MEGA_EVOLUTION_BUTTON_X = 360

  #-----------------------------------------------------------------------------
  # Sets how the overlay pattern on Shadow Pokémon animates.
  # The first entry is X-axis movement; the second is Y-axis movement.
  #-----------------------------------------------------------------------------
  # X-Axis    Y-Axis
  # :none     :none
  # :left     :up
  # :right    :down
  # :erratic  :erratic
  #-----------------------------------------------------------------------------
  SHADOW_PATTERN_MOVEMENT = [:none, :up]

  #-----------------------------------------------------------------------------
  # When true, existing custom Shadow Pokémon sprites are not given the DBK
  # shadow overlay pattern.
  #-----------------------------------------------------------------------------
  DONT_OVERLAY_EXISTING_SHADOW_SPRITES = true
end
