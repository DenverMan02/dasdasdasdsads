#===============================================================================
# Animated Shadow Pokémon pattern overlays - Essentials v22 / mkxp-z.
#
# Uses mkxp-z's native Sprite pattern overlay instead of manufacturing
# alpha-masked sibling bitmaps. The native renderer clips the pattern to the
# host bitmap and supports animated bitmaps, so full-size battler sprites keep
# their original animation without Ruby per-pixel compositing.
#===============================================================================

#-------------------------------------------------------------------------------
# Returns whether the DBK overlay can be used for this Shadow Pokémon.
#-------------------------------------------------------------------------------
def pbCanUseShadowPattern?(pokemon)
  return false if !pokemon || !pokemon.respond_to?(:shadowPokemon?) || !pokemon.shadowPokemon?
  path = Settings::DELUXE_GRAPHICS_PATH + "shadow_pattern"
  return false if !pbResolveBitmap(path)
  if Settings::DONT_OVERLAY_EXISTING_SHADOW_SPRITES
    forms = [""]
    genders = [""]
    forms.unshift(sprintf("_%d", pokemon.form)) if pokemon.form > 0
    genders.unshift("_female") if pokemon.gender == 1
    forms.each do |form_suffix|
      genders.each do |gender_suffix|
        filename = sprintf(
          "Graphics/Pokemon/Front/%s%s%s_shadow",
          pokemon.species, form_suffix, gender_suffix
        )
        return false if pbResolveBitmap(filename)
      end
    end
  end
  return true
end

#===============================================================================
# Sprite pattern extension hooks.
# The actual pattern, scrolling, opacity and blending properties are provided
# by mkxp-z. DBK only manages which pattern is applied and how it moves.
#===============================================================================
class Sprite
  attr_accessor :pattern_type

  # Disables DBK Shadow overlays on helper sprites (e.g. EBUI white outlines).
  def dbk_disable_pattern_overlay
    @dbk_pattern_overlay_disabled = true
    clear_shadow_pattern
  end

  def dbk_pattern_overlay_disabled?
    return !!@dbk_pattern_overlay_disabled
  end

  # Applies/removes the DBK Shadow pattern. Other plugins can supply their own
  # native Sprite#pattern and set pattern_type to protect it from replacement.
  def set_shadow_pattern(pokemon, override = false)
    if dbk_pattern_overlay_disabled?
      clear_shadow_pattern
      return
    end
    # Fast path: battler sprites call this from update, so avoid file checks and
    # bitmap assignment on every frame when the same Pokémon is still present.
    if @pattern_type == :shadow &&
       @dbk_shadow_pattern_pokemon.equal?(pokemon) &&
       pokemon && pokemon.respond_to?(:shadowPokemon?) && pokemon.shadowPokemon?
      return
    end
    active = pbCanUseShadowPattern?(pokemon)
    if !active
      clear_shadow_pattern
      return
    end
    return if @pattern_type && @pattern_type != :shadow && !override
    # This API is supplied by mkxp-z and is also used by Essentials v22's own
    # battle-animation mask_graphic support.
    return if !respond_to?(:pattern=) ||
              !respond_to?(:pattern) ||
              !respond_to?(:pattern_scroll_x=)
    return if self.pattern && @pattern_type != :shadow && !override
    path = Settings::DELUXE_GRAPHICS_PATH
    bitmap = RPG::Cache.load_bitmap(path, "shadow_pattern")
    return if !bitmap
    self.pattern = bitmap
    self.pattern_type = :shadow
    self.pattern_blend_type = 0 if respond_to?(:pattern_blend_type=)
    self.pattern_tile = true if respond_to?(:pattern_tile=)
    self.pattern_opacity = 150 if respond_to?(:pattern_opacity=)
    self.pattern_zoom_x = 1.0 if respond_to?(:pattern_zoom_x=)
    self.pattern_zoom_y = 1.0 if respond_to?(:pattern_zoom_y=)
    self.pattern_scroll_x = 0
    self.pattern_scroll_y = 0
    @dbk_shadow_pattern_pokemon = pokemon
    @dbk_shadow_pattern_last_step = (System.uptime / 0.1).floor
  end

  def set_shadow_icon_pattern
    set_shadow_pattern(self.respond_to?(:pokemon) ? self.pokemon : nil)
  end

  def clear_shadow_pattern
    return if @pattern_type != :shadow
    self.pattern = nil if respond_to?(:pattern=)
    @pattern_type = nil
    @dbk_shadow_pattern_pokemon = nil
    @dbk_shadow_pattern_last_step = nil
  end

  # Advances only the native pattern's scroll offset. The host Pokémon bitmap
  # and its own sprite-sheet animation are left completely untouched.
  def update_shadow_pattern
    return if @pattern_type != :shadow || !@dbk_shadow_pattern_pokemon
    step = (System.uptime / 0.1).floor
    return if step == @dbk_shadow_pattern_last_step
    elapsed_steps = [step - (@dbk_shadow_pattern_last_step || step), 1].max
    @dbk_shadow_pattern_last_step = step
    movement = Settings::SHADOW_PATTERN_MOVEMENT || [:none, :none]
    scroll_x = (respond_to?(:pattern_scroll_x)) ? pattern_scroll_x : 0
    scroll_y = (respond_to?(:pattern_scroll_y)) ? pattern_scroll_y : 0
    case movement[0]
    when :left    then scroll_x -= elapsed_steps
    when :right   then scroll_x += elapsed_steps
    when :erratic then scroll_x += rand(-5..5)
    end
    case movement[1]
    when :up      then scroll_y -= elapsed_steps
    when :down    then scroll_y += elapsed_steps
    when :erratic then scroll_y += rand(-5..5)
    end
    self.pattern_scroll_x = scroll_x if respond_to?(:pattern_scroll_x=)
    self.pattern_scroll_y = scroll_y if respond_to?(:pattern_scroll_y=)
  end

  # Compatibility extension hooks used by other DBK visual plugins.
  def set_plugin_pattern(pokemon, override = false)
    set_shadow_pattern(pokemon, override)
  end

  def set_plugin_icon_pattern
    set_shadow_icon_pattern
  end

  def update_plugin_pattern
    update_shadow_pattern if @pattern_type == :shadow
  end
end

#-------------------------------------------------------------------------------
# Pokémon sprites used for the party, storage side pane and other screens.
#-------------------------------------------------------------------------------
class PokemonSprite < Sprite
  alias dbk_shadow_setPokemonBitmap setPokemonBitmap
  def setPokemonBitmap(pokemon, back = false)
    dbk_shadow_setPokemonBitmap(pokemon, back)
    set_plugin_pattern(pokemon)
  end

  alias dbk_shadow_setPokemonBitmapSpecies setPokemonBitmapSpecies
  def setPokemonBitmapSpecies(pokemon, species, back = false)
    dbk_shadow_setPokemonBitmapSpecies(pokemon, species, back)
    set_plugin_pattern(pokemon)
  end

  alias dbk_shadow_update update
  def update
    dbk_shadow_update
    update_plugin_pattern
  end

  alias dbk_shadow_dispose dispose
  def dispose
    clear_shadow_pattern
    dbk_shadow_dispose
  end
end

#-------------------------------------------------------------------------------
# Pokémon icons used by the party and storage interfaces.
#-------------------------------------------------------------------------------
class PokemonIconSprite < Sprite
  # The optional third argument lets outline copies opt out before pokemon=
  # runs, preventing them from receiving a duplicate Shadow pattern.
  alias dbk_shadow_icon_initialize initialize
  def initialize(pokemon, viewport = nil, disable_pattern_overlay = false)
    @dbk_pattern_overlay_disabled = disable_pattern_overlay
    dbk_shadow_icon_initialize(pokemon, viewport)
  end

  alias dbk_shadow_set_pokemon pokemon=
  def pokemon=(value)
    dbk_shadow_set_pokemon(value)
    set_plugin_icon_pattern
  end

  alias dbk_shadow_icon_update update
  def update
    dbk_shadow_icon_update
    update_plugin_pattern
  end

  alias dbk_shadow_icon_dispose dispose
  def dispose
    clear_shadow_pattern
    dbk_shadow_icon_dispose
  end
end

#-------------------------------------------------------------------------------
# Pokémon sprites used for battle battlers.
# Apply the pattern when the Pokémon bitmap changes, not on every update.
# Native pattern overlays follow the battler's animated bitmap automatically.
#-------------------------------------------------------------------------------
class Battle::Visuals::BattlerSprite
  alias dbk_shadow_battler_setPokemonBitmap setPokemonBitmap
  def setPokemonBitmap(pokemon, back = false)
    dbk_shadow_battler_setPokemonBitmap(pokemon, back)
    set_plugin_pattern(pokemon)
  end

  alias dbk_shadow_battler_update update
  def update
    dbk_shadow_battler_update
    update_plugin_pattern
  end

  alias dbk_shadow_battler_dispose dispose
  def dispose
    clear_shadow_pattern
    dbk_shadow_battler_dispose
  end
end

#-------------------------------------------------------------------------------
# Older/add-on storage interfaces may still define PokemonBoxIcon.
#-------------------------------------------------------------------------------
if defined?(PokemonBoxIcon)
  class PokemonBoxIcon
    alias dbk_shadow_box_icon_refresh refresh
    def refresh
      dbk_shadow_box_icon_refresh
      set_plugin_pattern(@pokemon)
    end
  end
end
