#===============================================================================
#
#===============================================================================
def findBottom(bitmap)
  return 0 if !bitmap
  (1..bitmap.height).each do |i|
    bitmap.width.times do |j|
      return bitmap.height - i if bitmap.get_pixel(j, bitmap.height - i).alpha > 0
    end
  end
  return 0
end

  def pbAutoPositionAll
    t = System.uptime
    GameData::Species.each do |sp|
      if System.uptime - t >= 5
        t += 5
        Graphics.update
      end
      metrics = GameData::SpeciesMetrics.get_species_form(sp.species, sp.form)
      bitmap = GameData::Species.sprite_bitmap(sp.species, sp.form)
      if bitmap&.bitmap
        metrics.front_sprite[0] = 0
        metrics.front_sprite[1] = (bitmap.height - (findBottom(bitmap.bitmap) + 1)) / 2
        metrics.front_sprite[1] += 4   # Preserve original front-sprite adjustment.
      end
      metrics.front_sprite_altitude = 0
      metrics.sync_back_sprite_metrics
      metrics.shadow_x              = 0
      metrics.shadow_size           = 2
      bitmap&.dispose
    end
    GameData::SpeciesMetrics.save
    Compiler.write_pokemon_metrics
  end

#===============================================================================
#
#===============================================================================
class SpritePositioner
  def pbOpen
    @sprites = {}
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99_999
    battlebg = "Graphics/Battlebacks/indoor1_bg"
    sharedbase = "Graphics/Battlebacks/indoor1_base1"
    @sprites["battle_bg"] = AnimatedPlane.new(@viewport)
    @sprites["battle_bg"].setBitmap(battlebg)
    @sprites["battle_bg"].z = 0
    baseX, baseY = Battle::Visuals.pbBattlerPosition(0)
    @sprites["base_0"] = IconSprite.new(baseX, baseY, @viewport)
    @sprites["base_0"].setBitmap(sharedbase)
    if @sprites["base_0"].bitmap
      @sprites["base_0"].ox = @sprites["base_0"].bitmap.width / 2
      @sprites["base_0"].oy = @sprites["base_0"].bitmap.height / 2
    end
    @sprites["base_0"].mirror = true
    @sprites["base_0"].z = 1
    baseX, baseY = Battle::Visuals.pbBattlerPosition(1)
    @sprites["base_1"] = IconSprite.new(baseX, baseY, @viewport)
    @sprites["base_1"].setBitmap(sharedbase)
    if @sprites["base_1"].bitmap
      @sprites["base_1"].ox = @sprites["base_1"].bitmap.width / 2
      @sprites["base_1"].oy = @sprites["base_1"].bitmap.height / 2
    end
    @sprites["base_1"].mirror = false
    @sprites["base_1"].z = 1
    @sprites["messageBox"] = IconSprite.new(0, Graphics.height - 96, @viewport)
    @sprites["messageBox"].setBitmap("Graphics/UI/Debug/battle_message")
    @sprites["messageBox"].z = 2
    @sprites["shadow_1"] = IconSprite.new(0, 0, @viewport)
    @sprites["shadow_1"].z = 3
    @sprites["pokemon_0"] = PokemonSprite.new(@viewport)
    @sprites["pokemon_0"].setOffset(PictureOrigin::BOTTOM)
    @sprites["pokemon_0"].z = 4
    @sprites["pokemon_1"] = PokemonSprite.new(@viewport)
    @sprites["pokemon_1"].setOffset(PictureOrigin::BOTTOM)
    @sprites["pokemon_1"].z = 4
    @sprites["info"] = Window_UnformattedTextPokemon.new("")
    @sprites["info"].viewport = @viewport
    @sprites["info"].visible  = false
    @oldSpeciesIndex = 0
    @species = nil
    @form = 0
    @metricsChanged = false
    refresh
    @starting = true
  end

  def pbClose
    if @metricsChanged && pbConfirmMessage(_INTL("Some metrics have been edited. Save changes?"))
      pbSaveMetrics
      @metricsChanged = false
    else
      GameData::SpeciesMetrics.load   # Clear all changes to metrics
    end
    pbFadeOutAndHide(@sprites) { update }
    pbDisposeSpriteHash(@sprites)
    @viewport.dispose
  end

  def pbSaveMetrics
    GameData::SpeciesMetrics.save
    Compiler.write_pokemon_metrics
  end

  def update
    pbUpdateSpriteHash(@sprites)
  end

  def refresh
    if !@species
      @sprites["pokemon_0"].visible = false
      @sprites["pokemon_1"].visible = false
      @sprites["shadow_1"].visible = false
      return
    end
    metrics_data = GameData::SpeciesMetrics.get_species_form(@species, @form)
    2.times do |i|
      sprite = @sprites["pokemon_#{i}"]
      sprite.setOffset(PictureOrigin::BOTTOM)
      sprite.mirror = (i.even?)
      pos = Battle::Visuals.pbBattlerPosition(i, 1)
      sprite.x = pos[0]
      sprite.y = pos[1]
      metrics_data.apply_front_sprite_metrics_to_sprite(sprite, i)
      sprite.visible = true
      next if i != 1
      @sprites["shadow_1"].x = pos[0]
      @sprites["shadow_1"].y = pos[1]
      if @sprites["shadow_1"].bitmap
        @sprites["shadow_1"].x -= @sprites["shadow_1"].bitmap.width / 2
        @sprites["shadow_1"].y -= @sprites["shadow_1"].bitmap.height / 2
      end
      metrics_data.apply_metrics_to_sprite(@sprites["shadow_1"], i, true)
      @sprites["shadow_1"].visible = true
    end
  end

  def pbAutoPosition
    metrics_data = GameData::SpeciesMetrics.get_species_form(@species, @form)
    bitmap = @sprites["pokemon_1"].bitmap
    return if !bitmap
    old_front_sprite = metrics_data.front_sprite.clone
    old_front_altitude = metrics_data.front_sprite_altitude
    old_back_sprite = metrics_data.back_sprite.clone
    new_y = (bitmap.height - (findBottom(bitmap) + 1)) / 2
    new_y += 4   # Preserve Essentials' original front-sprite auto-positioning.
    metrics_data.front_sprite[0] = 0
    metrics_data.front_sprite[1] = new_y
    metrics_data.front_sprite_altitude = 0
    metrics_data.sync_back_sprite_metrics
    if metrics_data.front_sprite != old_front_sprite ||
       old_front_altitude != 0 || metrics_data.back_sprite != old_back_sprite
      @metricsChanged = true
      refresh
    end
  end

  def pbChangeSpecies(species, form)
    @species = species
    @form = form
    return if !@species
    species_data = GameData::Species.get_species_form(@species, @form)
    return if !species_data
    # Load the front sprite for both previews; mirror only the player's preview.
    @sprites["pokemon_0"].setSpeciesBitmap(@species, 0, @form)
    @sprites["pokemon_0"].mirror = true
    @sprites["pokemon_1"].setSpeciesBitmap(@species, 0, @form)
    @sprites["pokemon_1"].mirror = false
    @sprites["shadow_1"].setBitmap(GameData::Species.shadow_filename(@species, @form))
  end

  def pbShadowSize
    pbChangeSpecies(@species, @form)
    refresh
    metrics_data = GameData::SpeciesMetrics.get_species_form(@species, @form)
    if pbResolveBitmap(sprintf("Graphics/Pokemon/Shadow/%s_%d", metrics_data.species, metrics_data.form)) ||
       pbResolveBitmap(sprintf("Graphics/Pokemon/Shadow/%s", metrics_data.species))
      pbMessage("This species has its own shadow sprite in Graphics/Pokemon/Shadow/. The shadow size metric cannot be edited.")
      return false
    end
    oldval = metrics_data.shadow_size
    cmdvals = [0]
    commands = [_INTL("None")]
    defindex = 0
    i = 0
    loop do
      i += 1
      fn = sprintf("Graphics/Pokemon/Shadow/%d", i)
      break if !pbResolveBitmap(fn)
      cmdvals.push(i)
      commands.push(i.to_s)
      defindex = cmdvals.length - 1 if oldval == i
    end
    cw = Window_CommandPokemon.new(commands)
    cw.index    = defindex
    cw.viewport = @viewport
    ret = false
    oldindex = cw.index
    loop do
      Graphics.update
      Input.update
      cw.update
      self.update
      if cw.index != oldindex
        oldindex = cw.index
        metrics_data.shadow_size = cmdvals[cw.index]
        pbChangeSpecies(@species, @form)
        refresh
      end
      if Input.trigger?(Input::ACTION)   # Cycle to next option
        pbPlayDecisionSE
        @metricsChanged = true if metrics_data.shadow_size != oldval
        ret = true
        break
      elsif Input.trigger?(Input::BACK)
        metrics_data.shadow_size = oldval
        pbPlayCancelSE
        break
      elsif Input.trigger?(Input::USE)
        pbPlayDecisionSE
        @metricsChanged = true if metrics_data.shadow_size != oldval
        break
      end
    end
    cw.dispose
    return ret
  end

  def pbSetParameter(param)
    return if !@species
    return pbShadowSize if param == 2
    if param == 4
      pbAutoPosition
      return false
    end
    metrics_data = GameData::SpeciesMetrics.get_species_form(@species, @form)
    case param
    when 0   # Shared front-sprite X/Y position
      sprite = @sprites["pokemon_1"]
      xpos = metrics_data.front_sprite[0]
      ypos = metrics_data.front_sprite[1]
    when 1   # Shared front-sprite altitude
      sprite = @sprites["pokemon_1"]
      xpos = 0
      ypos = metrics_data.front_sprite_altitude
    when 3   # Shadow X position
      sprite = @sprites["shadow_1"]
      xpos = metrics_data.shadow_x
      ypos = 0
    end
    oldxpos = xpos
    oldypos = ypos
    @sprites["info"].visible = true
    ret = false
    loop do
      sprite.visible = ((System.uptime * 8).to_i % 4) < 3
      Graphics.update
      Input.update
      self.update
      case param
      when 0 then @sprites["info"].setTextToFit("Sprite Position = #{xpos},#{ypos}")
      when 1 then @sprites["info"].setTextToFit("Sprite Altitude = #{ypos}")
      when 3 then @sprites["info"].setTextToFit("Shadow Position = #{xpos}")
      end
      if (Input.repeat?(Input::UP) || Input.repeat?(Input::DOWN)) && param != 3
        if param == 1
          ypos += (Input.repeat?(Input::DOWN)) ? -1 : 1
        else
          ypos += (Input.repeat?(Input::DOWN)) ? 1 : -1
        end
        case param
        when 0
          metrics_data.front_sprite[1] = ypos
          metrics_data.sync_back_sprite_metrics
        when 1
          metrics_data.front_sprite_altitude = ypos
        end
        refresh
      end
      if param != 1 && (Input.repeat?(Input::LEFT) || Input.repeat?(Input::RIGHT))
        xpos += (Input.repeat?(Input::RIGHT)) ? 1 : -1
        case param
        when 0
          metrics_data.front_sprite[0] = xpos
          metrics_data.sync_back_sprite_metrics
        when 3
          metrics_data.shadow_x = xpos
        end
        refresh
      end
      if Input.repeat?(Input::ACTION) && param != 3
        @metricsChanged = true if xpos != oldxpos || ypos != oldypos
        ret = true
        pbPlayDecisionSE
        break
      elsif Input.repeat?(Input::BACK)
        case param
        when 0
          metrics_data.front_sprite[0] = oldxpos
          metrics_data.front_sprite[1] = oldypos
          metrics_data.sync_back_sprite_metrics
        when 1
          metrics_data.front_sprite_altitude = oldypos
        when 3
          metrics_data.shadow_x = oldxpos
        end
        pbPlayCancelSE
        refresh
        break
      elsif Input.repeat?(Input::USE)
        @metricsChanged = true if xpos != oldxpos || (param != 3 && ypos != oldypos)
        pbPlayDecisionSE
        break
      end
    end
    @sprites["info"].visible = false
    sprite.visible = true
    return ret
  end

  def pbMenu
    refresh
    cw = Window_CommandPokemon.new(
      [_INTL("Set Sprite Position"),
       _INTL("Set Sprite Altitude"),
       _INTL("Set Shadow Size"),
       _INTL("Set Shadow Position"),
       _INTL("Auto-Position Sprites")]
    )
    cw.x        = Graphics.width - cw.width
    cw.y        = Graphics.height - cw.height
    cw.viewport = @viewport
    ret = -1
    loop do
      Graphics.update
      Input.update
      cw.update
      self.update
      if Input.trigger?(Input::USE)
        pbPlayDecisionSE
        ret = cw.index
        break
      elsif Input.trigger?(Input::BACK)
        pbPlayCancelSE
        break
      end
    end
    cw.dispose
    return ret
  end

  def pbChooseSpecies
    if @starting
      pbFadeInAndShow(@sprites) { update }
      @starting = false
    end
    cw = Window_CommandPokemonEx.newEmpty(0, 0, 260, 176, @viewport)
    cw.rowHeight = 24
    pbSetSmallFont(cw.contents)
    cw.x = Graphics.width - cw.width
    cw.y = Graphics.height - cw.height
    allspecies = []
    GameData::Species.each do |sp|
      name = (sp.form == 0) ? sp.name : _INTL("{1} (form {2})", sp.real_name, sp.form)
      allspecies.push([sp.id, sp.species, sp.form, name]) if name && !name.empty?
    end
    allspecies.sort! { |a, b| a[3] <=> b[3] }
    commands = []
    allspecies.each { |sp| commands.push(sp[3]) }
    cw.commands = commands
    cw.index    = @oldSpeciesIndex
    ret = false
    oldindex = -1
    loop do
      Graphics.update
      Input.update
      cw.update
      if cw.index != oldindex
        oldindex = cw.index
        pbChangeSpecies(allspecies[cw.index][1], allspecies[cw.index][2])
        refresh
      end
      self.update
      if Input.trigger?(Input::BACK)
        pbChangeSpecies(nil, nil)
        refresh
        break
      elsif Input.trigger?(Input::USE)
        pbChangeSpecies(allspecies[cw.index][1], allspecies[cw.index][2])
        ret = true
        break
      end
    end
    @oldSpeciesIndex = cw.index
    cw.dispose
    return ret
  end
end

#===============================================================================
#
#===============================================================================
class SpritePositionerScreen
  def initialize(scene)
    @scene = scene
  end

  def pbStart
    @scene.pbOpen
    loop do
      species = @scene.pbChooseSpecies
      break if !species
      loop do
        command = @scene.pbMenu
        break if command < 0
        loop do
          par = @scene.pbSetParameter(command)
          break if !par
          command = (command + 1) % 4
        end
      end
    end
    @scene.pbClose
  end
end
