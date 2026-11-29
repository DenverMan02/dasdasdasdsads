#===============================================================================
# Shadow Pokémon animated overlay - Essentials v22 compatibility layer.
#
# Uses a separate, alpha-masked sprite layer because v22's Sprite classes do not
# expose the old DBK pattern/pattern_scroll properties.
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
# These are deliberately available for other plugins to chain into.
#===============================================================================
class Sprite
  # Applies or removes the DBK Shadow overlay for the given Pokémon.
  def set_shadow_pattern(pokemon)
    active = pbCanUseShadowPattern?(pokemon)
    if !active
      clear_shadow_pattern
      return
    end
    if @dbk_shadow_pattern_active &&
       @dbk_shadow_pattern_pokemon.equal?(pokemon) &&
       @dbk_shadow_pattern_source.equal?(self.bitmap)
      sync_shadow_pattern_sprite
      return
    end
    clear_shadow_pattern
    return if !self.bitmap
    @dbk_shadow_pattern_pokemon = pokemon
    @dbk_shadow_pattern_source = self.bitmap
    @dbk_shadow_pattern_scroll_x = 0
    @dbk_shadow_pattern_scroll_y = 0
    @dbk_shadow_pattern_last_step = nil
    @dbk_shadow_pattern_active = true
    @dbk_shadow_pattern_sprite = Sprite.new(self.viewport)
    rebuild_shadow_pattern_bitmap
    sync_shadow_pattern_sprite
  end

  def set_shadow_icon_pattern
    set_shadow_pattern(self.respond_to?(:pokemon) ? self.pokemon : nil)
  end

  def clear_shadow_pattern
    if @dbk_shadow_pattern_sprite
      @dbk_shadow_pattern_sprite.bitmap = nil
      @dbk_shadow_pattern_sprite.dispose if !@dbk_shadow_pattern_sprite.disposed?
      @dbk_shadow_pattern_sprite = nil
    end
    if @dbk_shadow_pattern_bitmap
      @dbk_shadow_pattern_bitmap.dispose
      @dbk_shadow_pattern_bitmap = nil
    end
    @dbk_shadow_pattern_pokemon = nil
    @dbk_shadow_pattern_source = nil
    @dbk_shadow_pattern_active = false
  end

  # Updates scrolling and keeps the overlay aligned with its source sprite.
  def update_shadow_pattern
    return if !@dbk_shadow_pattern_active
    if !self.bitmap || !@dbk_shadow_pattern_source.equal?(self.bitmap)
      set_shadow_pattern(@dbk_shadow_pattern_pokemon)
      return
    end
    step = (System.uptime / 0.05).floor
    if step != @dbk_shadow_pattern_last_step
      @dbk_shadow_pattern_last_step = step
      if step.even?
        movement = Settings::SHADOW_PATTERN_MOVEMENT || [:none, :none]
        case movement[0]
        when :left    then @dbk_shadow_pattern_scroll_x -= 1
        when :right   then @dbk_shadow_pattern_scroll_x += 1
        when :erratic then @dbk_shadow_pattern_scroll_x += rand(-5..5)
        end
        case movement[1]
        when :up      then @dbk_shadow_pattern_scroll_y -= 1
        when :down    then @dbk_shadow_pattern_scroll_y += 1
        when :erratic then @dbk_shadow_pattern_scroll_y += rand(-5..5)
        end
        rebuild_shadow_pattern_bitmap
      end
    end
    sync_shadow_pattern_sprite
  end

  # Compatibility extension hooks used by other DBK visual plugins.
  def set_plugin_pattern(pokemon, override = false)
    set_shadow_pattern(pokemon)
  end

  def set_plugin_icon_pattern
    set_shadow_icon_pattern
  end

  def update_plugin_pattern
    update_shadow_pattern
  end

  private

  # Builds a texture bitmap whose alpha channel is clipped to the Pokémon sprite.
  def rebuild_shadow_pattern_bitmap
    return if !self.bitmap
    path = Settings::DELUXE_GRAPHICS_PATH + "shadow_pattern"
    return if !pbResolveBitmap(path)
    pattern = Bitmap.new(path)
    new_bitmap = Bitmap.new(self.bitmap.width, self.bitmap.height)
    self.bitmap.height.times do |y|
      pattern_y = (y + @dbk_shadow_pattern_scroll_y) % pattern.height
      self.bitmap.width.times do |x|
        source_alpha = self.bitmap.get_pixel(x, y).alpha
        next if source_alpha <= 0
        pattern_color = pattern.get_pixel(
          (x + @dbk_shadow_pattern_scroll_x) % pattern.width, pattern_y
        )
        alpha = (pattern_color.alpha * source_alpha * 150 / (255 * 255)).to_i
        next if alpha <= 0
        new_bitmap.set_pixel(
          x, y,
          Color.new(pattern_color.red, pattern_color.green, pattern_color.blue, alpha)
        )
      end
    end
    if @dbk_shadow_pattern_bitmap
      @dbk_shadow_pattern_bitmap.dispose
    end
    @dbk_shadow_pattern_bitmap = new_bitmap
    pattern.dispose
    @dbk_shadow_pattern_sprite.bitmap = @dbk_shadow_pattern_bitmap if @dbk_shadow_pattern_sprite
  end

  # Copies the host sprite's transform, frame and visibility to the overlay.
  def sync_shadow_pattern_sprite
    return if !@dbk_shadow_pattern_sprite || !@dbk_shadow_pattern_bitmap
    overlay = @dbk_shadow_pattern_sprite
    overlay.x         = self.x
    overlay.y         = self.y
    overlay.ox        = self.ox
    overlay.oy        = self.oy
    overlay.z         = self.z + 1
    overlay.opacity   = self.opacity
    overlay.visible   = self.visible
    overlay.mirror    = self.mirror
    overlay.angle     = self.angle
    overlay.zoom_x    = self.zoom_x
    overlay.zoom_y    = self.zoom_y
    overlay.blend_type = self.blend_type
    overlay.color = self.color.clone
    overlay.tone  = self.tone.clone
    if self.respond_to?(:src_rect) && overlay.respond_to?(:src_rect)
      overlay.src_rect.set(
        self.src_rect.x, self.src_rect.y,
        self.src_rect.width, self.src_rect.height
      )
    end
  end
end

#-------------------------------------------------------------------------------
# Pokémon sprites used in the party, storage side pane and other screens.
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
#-------------------------------------------------------------------------------
class Battle::Visuals::BattlerSprite
  alias dbk_shadow_battler_update update
  def update
    dbk_shadow_battler_update
    set_plugin_pattern(@pkmn)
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
# Keep the same refresh hook when that class is present, without requiring it.
#-------------------------------------------------------------------------------
if defined?(PokemonBoxIcon)
  class PokemonBoxIcon < IconSprite
    alias dbk_shadow_box_icon_refresh refresh
    def refresh
      dbk_shadow_box_icon_refresh
      set_shadow_pattern(@pokemon) if @pokemon
    end

    alias dbk_shadow_box_icon_dispose dispose
    def dispose
      clear_shadow_pattern
      dbk_shadow_box_icon_dispose
    end
  end
end
