#===============================================================================
# Animated sprite pattern overlays - Essentials v22 compatibility layer.
#
# Recreates DBK's pattern/pattern_type/opacity/scroll extension API with a
# separate alpha-masked sibling sprite, then uses it for Shadow Pokémon.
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
  attr_accessor :pattern_type
  attr_reader :pattern

  # Generic animated overlay pattern API. The supplied pattern Bitmap is tiled
  # over this sprite and clipped to the source sprite's alpha channel.
  def pattern=(bitmap)
    clear_pattern_overlay
    @pattern_type = nil
    @dbk_shadow_pattern_pokemon = nil
    @pattern = bitmap
    @dbk_pattern_source_bitmap = bitmap
    @dbk_pattern_source_owned = false
    @dbk_shadow_pattern_opacity ||= 150
    @dbk_shadow_pattern_scroll_x ||= 0
    @dbk_shadow_pattern_scroll_y ||= 0
    rebuild_pattern_overlay_bitmap
  end

  def pattern_opacity
    return @dbk_shadow_pattern_opacity || 150
  end

  def pattern_opacity=(value)
    @dbk_shadow_pattern_opacity = [[value.to_i, 0].max, 255].min
    rebuild_pattern_overlay_bitmap
  end

  def pattern_scroll_x
    return @dbk_shadow_pattern_scroll_x || 0
  end

  def pattern_scroll_x=(value)
    @dbk_shadow_pattern_scroll_x = value.to_i
    rebuild_pattern_overlay_bitmap
  end

  def pattern_scroll_y
    return @dbk_shadow_pattern_scroll_y || 0
  end

  def pattern_scroll_y=(value)
    @dbk_shadow_pattern_scroll_y = value.to_i
    rebuild_pattern_overlay_bitmap
  end

  # Applies or removes the DBK Shadow overlay for the given Pokémon.
  # An existing non-Shadow pattern is preserved unless a plugin explicitly
  # requests an override through set_plugin_pattern(pokemon, true).
  def set_shadow_pattern(pokemon, override = false)
    active = pbCanUseShadowPattern?(pokemon)
    if !active
      clear_shadow_pattern
      return
    end
    return if @pattern_type && @pattern_type != :shadow && !override
    if @pattern_type == :shadow &&
       @dbk_shadow_pattern_pokemon.equal?(pokemon)
      update_pattern_overlay
      return
    end
    clear_pattern_overlay
    path = Settings::DELUXE_GRAPHICS_PATH + "shadow_pattern"
    @pattern_type = :shadow
    @dbk_shadow_pattern_pokemon = pokemon
    @dbk_shadow_pattern_opacity = 150
    @dbk_shadow_pattern_scroll_x = 0
    @dbk_shadow_pattern_scroll_y = 0
    @dbk_shadow_pattern_last_step = nil
    @dbk_pattern_source_bitmap = Bitmap.new(path)
    @pattern = @dbk_pattern_source_bitmap
    @dbk_pattern_source_owned = true
    rebuild_pattern_overlay_bitmap
  end

  def set_shadow_icon_pattern
    set_shadow_pattern(self.respond_to?(:pokemon) ? self.pokemon : nil)
  end

  def clear_shadow_pattern
    return if @pattern_type != :shadow
    clear_pattern_overlay
    @pattern_type = nil
    @dbk_shadow_pattern_pokemon = nil
  end

  # Advances the Shadow texture at the configured speed/direction.
  def update_shadow_pattern
    return if @pattern_type != :shadow || !@dbk_pattern_source_bitmap
    step = (System.uptime / 0.05).floor
    if step != @dbk_shadow_pattern_last_step
      @dbk_shadow_pattern_last_step = step
      if step.even?
        movement = Settings::SHADOW_PATTERN_MOVEMENT || [:none, :none]
        scroll_x = pattern_scroll_x
        scroll_y = pattern_scroll_y
        case movement[0]
        when :left    then scroll_x -= 1
        when :right   then scroll_x += 1
        when :erratic then scroll_x += rand(-5..5)
        end
        case movement[1]
        when :up      then scroll_y -= 1
        when :down    then scroll_y += 1
        when :erratic then scroll_y += rand(-5..5)
        end
        if scroll_x != pattern_scroll_x || scroll_y != pattern_scroll_y
          @dbk_shadow_pattern_scroll_x = scroll_x
          @dbk_shadow_pattern_scroll_y = scroll_y
          rebuild_pattern_overlay_bitmap
        end
      end
    end
    update_pattern_overlay
  end

  # Compatibility extension hooks used by other DBK visual plugins.
  def set_plugin_pattern(pokemon, override = false)
    set_shadow_pattern(pokemon, override)
  end

  def set_plugin_icon_pattern
    set_shadow_icon_pattern
  end

  def update_plugin_pattern
    if @pattern_type == :shadow
      update_shadow_pattern
    else
      update_pattern_overlay
    end
  end

  # Synchronizes any pattern layer with the host sprite. Other plugin pattern
  # implementations can call this after changing their own pattern state.
  def update_pattern_overlay
    return if !@dbk_pattern_source_bitmap
    return if !self.bitmap
    if !@dbk_pattern_mask_source.equal?(self.bitmap) || !@dbk_shadow_pattern_bitmap
      rebuild_pattern_overlay_bitmap
    else
      sync_pattern_overlay_sprite
    end
  end

  # Removes both the rendered overlay and its texture. Textures supplied by
  # another plugin remain owned by that plugin; DBK disposes only its own copy.
  def clear_pattern_overlay
    if @dbk_shadow_pattern_sprite
      @dbk_shadow_pattern_sprite.bitmap = nil
      @dbk_shadow_pattern_sprite.dispose if !@dbk_shadow_pattern_sprite.disposed?
      @dbk_shadow_pattern_sprite = nil
    end
    if @dbk_shadow_pattern_bitmap
      @dbk_shadow_pattern_bitmap.dispose
      @dbk_shadow_pattern_bitmap = nil
    end
    if @dbk_pattern_source_owned && @dbk_pattern_source_bitmap &&
       !@dbk_pattern_source_bitmap.disposed?
      @dbk_pattern_source_bitmap.dispose
    end
    @dbk_pattern_source_bitmap = nil
    @pattern = nil
    @dbk_pattern_source_owned = false
    @dbk_pattern_mask_source = nil
  end

  private

  # Creates the alpha-masked output texture from the current host sprite and
  # pattern texture, then attaches it to a sibling Sprite.
  def rebuild_pattern_overlay_bitmap
    pattern = @dbk_pattern_source_bitmap
    mask = self.bitmap
    return if !pattern || !mask
    return if pattern.disposed? || mask.disposed?
    return if pattern.width <= 0 || pattern.height <= 0
    return if mask.width <= 0 || mask.height <= 0
    new_bitmap = Bitmap.new(mask.width, mask.height)
    opacity = pattern_opacity
    scroll_x = pattern_scroll_x
    scroll_y = pattern_scroll_y
    mask.height.times do |y|
      pattern_y = (y + scroll_y) % pattern.height
      mask.width.times do |x|
        mask_alpha = mask.get_pixel(x, y).alpha
        next if mask_alpha <= 0
        pattern_color = pattern.get_pixel(
          (x + scroll_x) % pattern.width, pattern_y
        )
        alpha = (pattern_color.alpha * mask_alpha * opacity / (255 * 255)).to_i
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
    @dbk_pattern_mask_source = mask
    @dbk_shadow_pattern_sprite ||= Sprite.new(self.viewport)
    @dbk_shadow_pattern_sprite.bitmap = @dbk_shadow_pattern_bitmap
    sync_pattern_overlay_sprite
  end

  # Copies the host sprite's transform, frame and visibility to the overlay.
  def sync_pattern_overlay_sprite
    return if !@dbk_shadow_pattern_sprite || !@dbk_shadow_pattern_bitmap
    overlay = @dbk_shadow_pattern_sprite
    # PokémonIconSprite uses logical coordinates and adds animation offsets
    # when assigning its actual Sprite position. Read both parts so the overlay
    # follows the rendered icon, not just its unadjusted logical position.
    host_x = @logical_x
    host_x = self.x if host_x.nil?
    host_x = 0 if host_x.nil?
    host_y = @logical_y
    host_y = self.y if host_y.nil?
    host_y = 0 if host_y.nil?
    host_x += (@adjusted_x || 0)
    host_y += (@adjusted_y || 0)
    # RGSS/MKXP Sprite position setters require integer coordinates.
    overlay.x          = host_x.to_i
    overlay.y          = host_y.to_i
    overlay.ox         = self.ox.to_i
    overlay.oy         = self.oy.to_i
    overlay.z          = self.z.to_i + 1
    overlay.opacity    = self.opacity
    overlay.visible    = self.visible
    overlay.mirror     = self.mirror
    overlay.angle      = self.angle
    overlay.zoom_x     = self.zoom_x
    overlay.zoom_y     = self.zoom_y
    overlay.blend_type = self.blend_type
    overlay.color = self.color.clone
    overlay.tone  = self.tone.clone
    if self.respond_to?(:src_rect) && overlay.respond_to?(:src_rect) && self.src_rect
      overlay.src_rect.set(
        self.src_rect.x, self.src_rect.y,
        self.src_rect.width, self.src_rect.height
      )
    end
  end
end

# Every Sprite can own an overlay layer, so clean up the sibling layer when its
# host is disposed. The nested overlay Sprite safely passes through this hook.
class Sprite
  alias dbk_pattern_engine_native_dispose dispose
  def dispose
    clear_pattern_overlay
    @pattern_type = nil
    dbk_pattern_engine_native_dispose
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

  # UI_Load and some other screens position icon sprites after calling
  # pokemon=. Keep the sibling overlay attached when those coordinates change.
  alias dbk_shadow_icon_set_x x=
  def x=(value)
    dbk_shadow_icon_set_x(value)
    sync_pattern_overlay_sprite if @dbk_shadow_pattern_sprite
  end

  alias dbk_shadow_icon_set_y y=
  def y=(value)
    dbk_shadow_icon_set_y(value)
    sync_pattern_overlay_sprite if @dbk_shadow_pattern_sprite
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
  class PokemonBoxIcon
    alias dbk_shadow_box_icon_refresh refresh
    def refresh
      dbk_shadow_box_icon_refresh
      set_plugin_pattern(@pokemon)
    end

  end
end
