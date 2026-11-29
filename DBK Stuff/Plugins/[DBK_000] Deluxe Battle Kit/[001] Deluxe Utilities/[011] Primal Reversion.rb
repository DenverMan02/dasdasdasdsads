#===============================================================================
# Primal Reversion - Essentials v22 compatibility layer.
#
# Essentials owns the form change. DBK supplies the optional transformation
# cinematic and preserves custom common-animation support.
#===============================================================================

#-------------------------------------------------------------------------------
# Returns the form a Pokémon will change into when it Primal Reverts.
# Essentials v22 uses MultipleForms callbacks for Primal form data but does not
# expose the original DBK convenience getter used by its cinematic.
#-------------------------------------------------------------------------------
class Pokemon
  unless method_defined?(:getPrimalForm)
    def getPrimalForm
      primal_form = MultipleForms.call("getPrimalForm", self)
      return primal_form || form_simple
    end
  end

  unless method_defined?(:getUnprimalForm)
    def getUnprimalForm
      primal_form = MultipleForms.call("getUnprimalForm", self)
      return primal_form || 0
    end
  end
end

#===============================================================================
# Custom Primal Reversion animation.
#===============================================================================
class Battle::Visuals::Animation::BattlerPrimalReversion < Battle::Visuals::Animation
  def initialize(sprites, viewport, idxBattler, battle)
    @idxBattler = idxBattler
    @battle     = battle
    @battler    = @battle.battlers[idxBattler]
    @opposes    = @battle.opposes?(idxBattler)
    @pkmn       = @battler.pokemon
    @primal = {
      :pokemon => @pkmn,
      :species => @pkmn.species,
      :gender  => @pkmn.gender,
      :form    => @pkmn.getPrimalForm,
      :shiny   => @pkmn.shiny?,
      :shadow  => (@pkmn.respond_to?(:shadowPokemon?) && @pkmn.shadowPokemon?)
    }
    @primal[:hue] = @pkmn.super_shiny_hue if @pkmn.respond_to?(:super_shiny_hue)
    @cry_file = GameData::Species.cry_filename(@primal[:species], @primal[:form])
    case @pkmn.species
    when :GROUDON then @bg_color = Color.new(255, 0, 0, 180)
    when :KYOGRE  then @bg_color = Color.new(0, 0, 255, 180)
    else               @bg_color = Color.new(0, 0, 0, 180)
    end
    @path = Settings::DELUXE_GRAPHICS_PATH
    backdrop_filename, base_filename = @battle.pbGetBattlefieldFiles
    @bg_file   = "Graphics/Battlebacks/" + backdrop_filename + "_bg"
    @base_file = "Graphics/Battlebacks/" + base_filename + "_base1"
    super(sprites, viewport)
  end

  def createProcesses
    delay = 0
    center_x, center_y = Graphics.width / 2, Graphics.height / 2
    # Background, base and overlay.
    bg_data = dxSetBackdrop(@path + "Primal/bg", @bg_file, delay)
    picBG = bg_data[0]
    base_data = dxSetBases(@path + "Primal/base", @base_file, delay,
                           center_x, center_y)
    arrBASES = base_data[0]
    overlay_data = dxSetOverlay(@path + "burst", delay)
    picOVERLAY = overlay_data[0]
    # Current Pokémon and transformation props.
    poke_data = dxSetPokemon(@pkmn, delay, !@opposes)
    picPOKE, sprPOKE = poke_data[0], poke_data[1]
    orb_data = dxSetSprite(@path + "Primal/orb_" + @pkmn.species.to_s,
                           delay, center_x, center_y, PictureOrigin::CENTER, 0, 0)
    picORB, sprORB = orb_data[0], orb_data[1]
    shine_data = dxSetSprite(@path + "shine", delay, center_x, center_y)
    picSHINE = shine_data[0]
    arrPOKE = dxSetPokemonWithOutline(@primal, delay, !@opposes)
    arrPOKE.last[0].setColor(delay, Color.white)
    icon_data = dxSetSprite(
      @path + "Primal/icon_" + @pkmn.species.to_s,
      delay, center_x, center_y, PictureOrigin::CENTER, 0
    )
    picICON, sprICON = icon_data[0], icon_data[1]
    arrPARTICLES = dxSetParticles(@path + "particle", delay, center_x, center_y, 200)
    pulse_data = dxSetSprite(@path + "pulse", delay, center_x, center_y,
                             PictureOrigin::CENTER, 100, 50)
    picPULSE = pulse_data[0]
    picBUTTON = dxSetSkipButton(delay)
    picFADE = dxSetFade(delay)

    # Fade into the transformation scene.
    picFADE.moveOpacity(delay, 8, 255)
    delay = picFADE.totalDuration
    picBG.setVisible(delay, true)
    arrBASES.first.setVisible(delay, true)
    picPOKE.setVisible(delay, true)
    picFADE.moveOpacity(delay, 8, 0)
    delay = picFADE.totalDuration
    picBUTTON.moveDelta(delay, 6, 0, -38)
    picBUTTON.moveDelta(delay + 36, 6, 0, 38)

    # Darken the battlefield and brighten the Pokémon.
    picPOKE.setSE(delay, "DX Action")
    picBG.moveTone(delay, 15, Tone.new(-200, -200, -200))
    arrBASES.first.moveTone(delay, 15, Tone.new(-200, -200, -200))
    picPOKE.moveTone(delay, 8, Tone.new(-255, -255, -255, 255))
    picPOKE.moveColor(delay + 8, 6, Color.white)

    # Energy particles draw toward the Pokémon.
    repeat = delay
    2.times do |t|
      repeat -= 4 if t > 0
      arrPARTICLES.each_with_index do |particle, i|
        particle[0].setVisible(repeat + i, true)
        particle[0].moveXY(repeat + i, 4, center_x, center_y)
        repeat = particle[0].totalDuration
        particle[0].setVisible(repeat + i, false)
        particle[0].setXY(repeat + i, particle[1], particle[2])
        particle[0].setZoom(repeat + i, 100)
        repeat = particle[0].totalDuration - 2
      end
    end
    particle_end = arrPARTICLES.last[0].totalDuration
    delay = picPOKE.totalDuration + 4

    # Orb engulfs the Pokémon; the Primal icon appears.
    picORB.setVisible(delay, true)
    picICON.setVisible(delay, true)
    picORB.moveZoom(delay, 8, 100)
    picORB.moveOpacity(delay, 8, 255)
    picPOKE.moveOpacity(delay + 8, 4, 0)
    picICON.setSE(particle_end, "Anim/Scary Face")
    picICON.moveOpacity(particle_end, 16, 255)
    delay = picICON.totalDuration
    picSHINE.setVisible(delay, true)
    picSHINE.moveOpacity(delay, 4, 255)
    if @bg_color
      picBG.moveColor(delay, 12, @bg_color)
      arrBASES.first.moveColor(delay, 12, @bg_color)
    end

    # The orb pulses before bursting outward.
    t = 0.5
    16.times do |i|
      picORB.setSE(delay, "Anim/Wring Out", 100, 60) if i == 0
      picORB.moveXY(delay, t, @pictureSprites[sprORB].x + 2, @pictureSprites[sprORB].y)
      picICON.moveXY(delay, t, @pictureSprites[sprICON].x + 2, @pictureSprites[sprICON].y)
      picORB.moveXY(delay + t, t, @pictureSprites[sprORB].x - 2, @pictureSprites[sprORB].y)
      picICON.moveXY(delay + t, t, @pictureSprites[sprICON].x - 2, @pictureSprites[sprICON].y)
      delay = picICON.totalDuration
    end
    picICON.setSE(delay, "Anim/Explosion")
    picICON.moveZoom(delay, 8, 1000)
    picICON.moveOpacity(delay, 8, 0)
    arrPOKE.each { |picture, _sprite| picture.setVisible(delay + 6, true) }
    picORB.moveZoom(delay + 6, 8, 1000)
    picORB.moveOpacity(delay + 6, 8, 0)

    # Colored flash, then reveal the Primal form.
    picFADE.setColor(delay + 4, @bg_color || Color.white)
    picFADE.moveOpacity(delay + 4, 12, 255)
    delay = picFADE.totalDuration
    arrPOKE.last[0].setColor(delay, Color.black)
    picFADE.moveOpacity(delay, 6, 0)
    picFADE.setColor(delay + 6, Color.black)
    delay = picFADE.totalDuration
    picOVERLAY.setVisible(delay, true)
    picOVERLAY.moveOpacity(delay, 5, 0)
    picSHINE.setVisible(delay, true)
    picPULSE.setVisible(delay, true)
    picPULSE.moveZoom(delay, 5, 1000)
    picPULSE.moveOpacity(delay + 2, 5, 0)
    arrPOKE.last[0].moveColor(delay, 8, Color.new(0, 0, 0, 0))

    # Shake and reveal the Pokémon; flash the overlay before fading away.
    16.times do |i|
      if i > 0
        arrPOKE.each do |picture, sprite|
          picture.moveXY(delay, t, @pictureSprites[sprite].x, @pictureSprites[sprite].y + 2)
          picture.moveXY(delay + t, t, @pictureSprites[sprite].x, @pictureSprites[sprite].y - 2)
        end
        picOVERLAY.moveOpacity(delay + t, 2, 160)
        picSHINE.moveOpacity(delay + t, 2, 160)
      else
        picPOKE.setSE(delay + t, @cry_file) if @cry_file
      end
      picOVERLAY.moveOpacity(delay + t, 2, 240)
      picSHINE.moveOpacity(delay + t, 2, 240)
      delay = arrPOKE.last[0].totalDuration
    end
    picOVERLAY.moveOpacity(delay, 4, 0)
    picSHINE.moveOpacity(delay, 4, 0)
    picFADE.moveOpacity(delay + 20, 8, 255)
  end
end

#===============================================================================
# Battle visuals runner for DBK's Primal Reversion cinematic.
#===============================================================================
class Battle::Visuals
  def pbDBKCanShowPrimalReversion?(battler)
    return false if !battler || !battler.pokemon
    species = battler.pokemon.species.to_s
    path = Settings::DELUXE_GRAPHICS_PATH
    return false if !pbResolveBitmap(path + "Primal/orb_" + species)
    return false if !pbResolveBitmap(path + "Primal/icon_" + species)
    return true
  end

  def pbShowPrimalReversion(idxBattler)
    hidden_sprites = pbDBKHideBattleSprites
    animation = nil
    begin
      animation = Battle::Visuals::Animation::BattlerPrimalReversion.new(
        @sprites, @viewport, idxBattler, @battle
      )
      loop do
        if Input.trigger?(Input::ACTION)
          pbSEPlay("GUI sel cancel")
          break
        end
        animation.update
        pbUpdate
        break if animation.animDone?
      end
    ensure
      begin
        animation.dispose if animation
      ensure
        pbDBKRestoreBattleSprites(hidden_sprites)
      end
    end
  end
end

#===============================================================================
# Native v22 Primal Reversion with DBK presentation fallback.
#===============================================================================
class Battle
  def pbPrimalReversion(idxBattler)
    battler = @battlers[idxBattler]
    return if !battler || !battler.pokemon || battler.fainted?
    return if !battler.hasPrimal? || battler.primal?
    $stats.primal_reversion_count += 1 if battler.pbOwnedByPlayer?

    animation_name = "Primal" + battler.pokemon.speciesName
    if @visuals.find_common_animation(animation_name, battler.index)
      pbCommonAnimation(animation_name, battler)
    elsif Settings::SHOW_PRIMAL_ANIM &&
          defined?($PokemonSystem) && $PokemonSystem &&
          $PokemonSystem.battlescene == 0 &&
          @visuals.pbDBKCanShowPrimalReversion?(battler)
      @visuals.pbShowPrimalReversion(battler.index)
    end

    battler.pokemon.makePrimal
    battler.form = battler.pokemon.form
    battler.pbUpdate(true)
    @visuals.pbChangePokemon(battler, battler.pokemon)
    @visuals.pbRefreshOne(idxBattler)
    pbCommonAnimation(animation_name + "2", battler)
    pbDisplay(_INTL("{1} Primal Reversion!\nIt reverted to its primal form!", battler.pbOfThis))
  end
end
