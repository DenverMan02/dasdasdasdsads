#===============================================================================
# Animation utilities - Essentials v22 compatibility layer.
#
# This file contains only the helpers used by DBK's selected Mega Evolution
# and Primal Reversion cinematics. Unrelated v21.1 scene/animation overrides
# are intentionally not included.
#===============================================================================

#-------------------------------------------------------------------------------
# Temporarily hides the live battle scene while a full-screen DBK cinematic
# plays. Save each sprite's current visibility so windows/UI and battlers are
# restored exactly as they were, including sprites that were already hidden.
#-------------------------------------------------------------------------------
class Battle::Visuals
  def pbDBKHideBattleSprites
    visibility = []
    seen = {}
    @sprites.each_value do |sprite|
      next if !sprite || !sprite.respond_to?(:visible) || !sprite.respond_to?(:visible=)
      next if seen[sprite.object_id]
      seen[sprite.object_id] = true
      visibility.push([sprite, sprite.visible])
      sprite.visible = false
      # Pattern overlays are sibling sprites, so synchronize them immediately
      # instead of leaving a one-frame Shadow texture visible over the fade.
      sprite.update_plugin_pattern if sprite.respond_to?(:update_plugin_pattern)
    end
    return visibility
  end

  def pbDBKRestoreBattleSprites(visibility)
    visibility.each do |sprite, was_visible|
      next if !sprite
      next if sprite.respond_to?(:disposed?) && sprite.disposed?
      sprite.visible = was_visible
      sprite.update_plugin_pattern if sprite.respond_to?(:update_plugin_pattern)
    end
  end
end

class Battle::Visuals::Animation
  #-----------------------------------------------------------------------------
  # Adds a Pokémon sprite to this animation's temporary sprite collection.
  # Accepts either a Pokémon object or a sprite-data Hash for a target form.
  #-----------------------------------------------------------------------------
  def addPokeSprite(poke, back = false, origin = PictureOrigin::BOTTOM)
    sprite = PokemonSprite.new(@viewport)
    case poke
    when Pokemon
      sprite.setPokemonBitmap(poke, back)
    when Hash
      sprite.setSpeciesBitmap(
        poke[:species], poke[:gender] || 0, poke[:form] || 0,
        poke[:shiny] || false, poke[:shadow] || false, back
      )
      sprite.hue = poke[:hue] if poke.key?(:hue) && sprite.respond_to?(:hue=)
    else
      raise ArgumentError, "Expected a Pokemon or sprite-data Hash"
    end
    num = @pictureEx.length
    picture = PictureEx.new(sprite.z)
    picture.x       = sprite.x
    picture.y       = sprite.y
    picture.visible = sprite.visible
    picture.color   = sprite.color.clone
    picture.tone    = sprite.tone.clone
    picture.setOrigin(0, origin)
    @pictureEx[num] = picture
    @pictureSprites[num] = sprite
    @tempSprites.push(sprite)
    return picture
  end

  #-----------------------------------------------------------------------------
  # Finds the first non-transparent row in a sprite bitmap. Used to position
  # the Mega Stone and Mega icon relative to the visible Pokémon artwork.
  #-----------------------------------------------------------------------------
  def dbkFindTop(bitmap)
    return 0 if !bitmap
    bitmap.height.times do |y|
      bitmap.width.times do |x|
        return y if bitmap.get_pixel(x, y).alpha > 0
      end
    end
    return 0
  end

  #-----------------------------------------------------------------------------
  # Sets the backdrop for a transformation cinematic.
  #-----------------------------------------------------------------------------
  def dxSetBackdrop(checkfile, default, delay)
    if pbResolveBitmap(checkfile)
      file = checkfile
    elsif pbResolveBitmap(default)
      file = default
    else
      file = "Graphics/Pictures/evolutionbg"
    end
    picture = addNewSprite(0, 0, file)
    picture.setVisible(delay, false)
    sprite = @pictureEx.length - 1
    bitmap_height = @pictureSprites[sprite].bitmap.height
    zoom = (bitmap_height >= Graphics.height) ? 1 : 1.5
    @pictureSprites[sprite].z = 999
    picture.setZ(delay, 999)
    picture.setZoom(delay, 100 * zoom)
    return [picture, sprite]
  end

  #-----------------------------------------------------------------------------
  # Sets one or two battlefield bases. The extra base is used when a trainer
  # sprite is also shown in the Mega Evolution cinematic.
  #-----------------------------------------------------------------------------
  def dxSetBases(checkfile, default, delay, xpos, ypos, offset = false)
    file = pbResolveBitmap(checkfile) ? checkfile : default
    bases = []
    if offset
      base = addNewSprite(0, 0, file, PictureOrigin::TOP)
      base.setVisible(delay, false)
      sprite = @pictureEx.length - 1
      xoffset = @pictureSprites[sprite].bitmap.width / 2
      @pictureSprites[sprite].x = (@opposes) ? Graphics.width + xoffset : -xoffset
      @pictureSprites[sprite].y = ypos - 32
      @pictureSprites[sprite].z = 999
      base.setXY(delay, @pictureSprites[sprite].x, @pictureSprites[sprite].y)
      base.setZ(delay, 999)
      bases.push(base)
    end
    base = addNewSprite(0, 0, file, PictureOrigin::TOP)
    base.setVisible(delay, false)
    sprite = @pictureEx.length - 1
    @pictureSprites[sprite].x = xpos
    @pictureSprites[sprite].y = ypos + (offset ? 20 : 0)
    @pictureSprites[sprite].z = 999
    base.setXY(delay, @pictureSprites[sprite].x, @pictureSprites[sprite].y)
    base.setZ(delay, 999)
    bases.push(base)
    return [bases, @pictureSprites[sprite].bitmap.width]
  end

  #-----------------------------------------------------------------------------
  # Sets up a trainer sprite with an outlined Mega Ring/item sprite.
  #-----------------------------------------------------------------------------
  def dxSetTrainerWithItem(trainer, item, delay, mirror = false, base_width = 0, color = Color.white)
    trainer_picture = addNewSprite(0, 0, trainer, PictureOrigin::BOTTOM)
    trainer_picture.setVisible(delay, false)
    trainer_index = @pictureEx.length - 1
    @pictureSprites[trainer_index].y = 230
    offset_x = @pictureSprites[trainer_index].bitmap.width / 2
    offset_x += ((base_width - @pictureSprites[trainer_index].bitmap.width) / 2).floor
    delta = (base_width.to_f * 0.75).to_i
    if mirror
      @pictureSprites[trainer_index].mirror = true
      @pictureSprites[trainer_index].x = -offset_x
      trainer_end_x = @pictureSprites[trainer_index].x + delta
    else
      @pictureSprites[trainer_index].x = Graphics.width + offset_x
      trainer_end_x = @pictureSprites[trainer_index].x - delta
    end
    @pictureSprites[trainer_index].z = 999
    trainer_picture.setXY(delay, @pictureSprites[trainer_index].x, @pictureSprites[trainer_index].y)
    trainer_picture.setZ(delay, 999)
    @pictureSprites[trainer_index].to_last_frame if @pictureSprites[trainer_index].respond_to?(:to_last_frame)
    item_pictures = []
    [[2, 0], [-2, 0], [0, 2], [0, -2], [2, 2], [-2, -2], [2, -2], [-2, 2], [0, 0]].each do |offset|
      outline = addNewSprite(0, 0, item, PictureOrigin::BOTTOM)
      outline.setVisible(delay, false)
      sprite = @pictureEx.length - 1
      @pictureSprites[sprite].x = trainer_end_x + offset[0]
      @pictureSprites[sprite].y = 96 + offset[1]
      @pictureSprites[sprite].oy = @pictureSprites[sprite].bitmap.height
      @pictureSprites[sprite].z = 999
      outline.setXY(delay, @pictureSprites[sprite].x, @pictureSprites[sprite].y)
      outline.setZ(delay, 999)
      outline.setOpacity(delay, 0)
      outline.setColor(delay, color) if offset != [0, 0]
      item_pictures.push([outline, sprite])
    end
    return [trainer_picture, item_pictures]
  end

  #-----------------------------------------------------------------------------
  # Sets a Pokémon sprite in the center of the transformation backdrop.
  #-----------------------------------------------------------------------------
  def dxSetPokemon(poke, delay, mirror = false, offset = false, opacity = 100, zoom = 100)
    battle_pos = Battle::Visuals.pbBattlerPosition(1, 1)
    picture = addPokeSprite(poke, false, PictureOrigin::BOTTOM)
    picture.setVisible(delay, false)
    sprite = @pictureEx.length - 1
    @pictureSprites[sprite].mirror = mirror
    @pictureSprites[sprite].x = battle_pos[0] - 128
    @pictureSprites[sprite].y = battle_pos[1] + 80 + (offset ? 20 : 0)
    @pictureSprites[sprite].z = 999
    metrics = if poke.is_a?(Pokemon)
                GameData::SpeciesMetrics.get_species_form(poke.species, poke.form)
              else
                GameData::SpeciesMetrics.get_species_form(poke[:species], poke[:form] || 0)
              end
    metrics.apply_metrics_to_sprite(@pictureSprites[sprite], 1) if metrics
    picture.setXY(delay, @pictureSprites[sprite].x, @pictureSprites[sprite].y)
    picture.setZ(delay, 999)
    picture.setZoom(delay, zoom) if zoom != 100
    picture.setOpacity(delay, opacity) if opacity != 100
    return [picture, sprite]
  end

  #-----------------------------------------------------------------------------
  # Sets a Pokémon sprite with a white/colored outline.
  #-----------------------------------------------------------------------------
  def dxSetPokemonWithOutline(poke, delay, mirror = false, offset = false, color = Color.white)
    battle_pos = Battle::Visuals.pbBattlerPosition(1, 1)
    pictures = []
    [[2, 0], [-2, 0], [0, 2], [0, -2], [2, 2], [-2, -2], [2, -2], [-2, 2], [0, 0]].each do |outline_offset|
      picture = addPokeSprite(poke, false, PictureOrigin::BOTTOM)
      picture.setVisible(delay, false)
      sprite = @pictureEx.length - 1
      @pictureSprites[sprite].mirror = mirror
      @pictureSprites[sprite].x = battle_pos[0] + outline_offset[0] - 128
      @pictureSprites[sprite].y = battle_pos[1] + outline_offset[1] + 80 + (offset ? 20 : 0)
      @pictureSprites[sprite].z = 999
      metrics = if poke.is_a?(Pokemon)
                  GameData::SpeciesMetrics.get_species_form(poke.species, poke.form)
                else
                  GameData::SpeciesMetrics.get_species_form(poke[:species], poke[:form] || 0)
                end
      metrics.apply_metrics_to_sprite(@pictureSprites[sprite], 1) if metrics
      picture.setXY(delay, @pictureSprites[sprite].x, @pictureSprites[sprite].y)
      picture.setZ(delay, 999)
      picture.setColor(delay, color) if outline_offset != [0, 0]
      pictures.push([picture, sprite])
    end
    return pictures
  end

  #-----------------------------------------------------------------------------
  # Sets a sprite with a colored outline (e.g. the Mega Stone).
  #-----------------------------------------------------------------------------
  def dxSetSpriteWithOutline(file, delay, xpos, ypos, color = Color.white)
    pictures = []
    return pictures if !file || !pbResolveBitmap(file)
    [[2, 0], [-2, 0], [0, 2], [0, -2], [2, 2], [-2, -2], [2, -2], [-2, 2], [0, 0]].each do |offset|
      outline = addNewSprite(0, 0, file, PictureOrigin::BOTTOM)
      outline.setVisible(delay, false)
      sprite = @pictureEx.length - 1
      @pictureSprites[sprite].x = xpos + offset[0]
      @pictureSprites[sprite].y = ypos + offset[1]
      @pictureSprites[sprite].z = 999
      outline.setXY(delay, @pictureSprites[sprite].x, @pictureSprites[sprite].y)
      outline.setZ(delay, 999)
      outline.setOpacity(delay, 0)
      outline.setColor(delay, color) if offset != [0, 0]
      pictures.push([outline, sprite])
    end
    return pictures
  end

  #-----------------------------------------------------------------------------
  # Sets a generic sprite for use in a cinematic.
  #-----------------------------------------------------------------------------
  def dxSetSprite(file, delay, xpos, ypos, origin = PictureOrigin::CENTER, opacity = 100, zoom = 100)
    picture = addNewSprite(xpos, ypos, file, origin)
    sprite = @pictureEx.length - 1
    picture.setXY(delay, xpos, ypos)
    picture.setZ(delay, 999)
    picture.setZoom(delay, zoom) if zoom != 100
    picture.setOpacity(delay, opacity) if opacity != 100
    picture.setVisible(delay, false)
    return [picture, sprite]
  end

  #-----------------------------------------------------------------------------
  # Adds a full-screen overlay (e.g. the transformation burst).
  #-----------------------------------------------------------------------------
  def dxSetOverlay(file, delay)
    picture = addNewSprite(0, 0, file)
    picture.setVisible(delay, false)
    sprite = @pictureEx.length - 1
    @pictureSprites[sprite].z = 999
    picture.setZ(delay, 999)
    picture.setOpacity(delay, 0)
    return [picture, sprite]
  end

  #-----------------------------------------------------------------------------
  # Sets up the four particle sprites used by the transformation cinematics.
  #-----------------------------------------------------------------------------
  def dxSetParticles(file, delay, xpos, ypos, range, offset = false)
    particles = []
    4.times do |i|
      particle = addNewSprite(0, 0, file, PictureOrigin::CENTER)
      particle.setVisible(delay, false)
      sprite = @pictureEx.length - 1
      case i
      when 0 then @pictureSprites[sprite].x = xpos - range; @pictureSprites[sprite].y = ypos - range
      when 1 then @pictureSprites[sprite].x = xpos + range; @pictureSprites[sprite].y = ypos - range
      when 2 then @pictureSprites[sprite].x = xpos - range; @pictureSprites[sprite].y = ypos + range
      when 3 then @pictureSprites[sprite].x = xpos + range; @pictureSprites[sprite].y = ypos + range
      end
      @pictureSprites[sprite].y += 20 if offset
      @pictureSprites[sprite].z = 999
      origin_x = @pictureSprites[sprite].x
      origin_y = @pictureSprites[sprite].y
      particle.setXY(delay, origin_x, origin_y)
      particle.setZ(delay, 999)
      particles.push([particle, origin_x, origin_y])
    end
    return particles
  end

  #-----------------------------------------------------------------------------
  # Sets the cinematic skip button.
  #-----------------------------------------------------------------------------
  def dxSetSkipButton(delay)
    path = Settings::DELUXE_GRAPHICS_PATH + "skip_button"
    picture = addNewSprite(0, Graphics.height, path)
    sprite = @pictureEx.length - 1
    @pictureSprites[sprite].z = 999
    picture.setZ(delay, 999)
    return picture
  end

  #-----------------------------------------------------------------------------
  # Sets a full-screen fade overlay.
  #-----------------------------------------------------------------------------
  def dxSetFade(delay)
    path = Settings::DELUXE_GRAPHICS_PATH + "fade"
    picture = addNewSprite(0, 0, path)
    sprite = @pictureEx.length - 1
    @pictureSprites[sprite].z = 999
    picture.setZ(delay, 999)
    picture.setOpacity(delay, 0)
    return picture
  end
end

#-------------------------------------------------------------------------------
# Returns battlefield backdrop/base filenames for DBK's transformation scenes.
# Keep the helper local to Battle and only define it when v22/another plugin
# hasn't already supplied an equivalent method.
#-------------------------------------------------------------------------------
class Battle
  unless method_defined?(:pbGetBattlefieldFiles)
    def pbGetBattlefieldFiles
      time = instance_variable_get(:@time)
      backdrop_filename = instance_variable_get(:@backdrop)
      base_filename = instance_variable_get(:@backdropBase)
      base_filename ||= instance_variable_get(:@backdrop_base)
      base_filename = backdrop_filename if nil_or_empty?(base_filename)
      if nil_or_empty?(backdrop_filename)
        backdrop_filename = base_filename
      end
      if nil_or_empty?(backdrop_filename)
        backdrop_filename = "IndoorA"
      end
      base_filename = backdrop_filename if nil_or_empty?(base_filename)
      case time
      when 1 then time_suffix = "eve"
      when 2 then time_suffix = "night"
      end
      if time_suffix
        backdrop_trial = sprintf("%s_%s", backdrop_filename, time_suffix)
        if pbResolveBitmap("Graphics/Battlebacks/#{backdrop_trial}_bg")
          backdrop_filename = backdrop_trial
        end
        base_trial = sprintf("%s_%s", base_filename, time_suffix)
        if pbResolveBitmap("Graphics/Battlebacks/#{base_trial}_base1")
          base_filename = base_trial
        end
      end
      if !pbResolveBitmap("Graphics/Battlebacks/#{base_filename}_base1")
        base_filename = backdrop_filename
      end
      return backdrop_filename, base_filename
    end
  end
end
