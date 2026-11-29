#===============================================================================
# Mega Evolution - Essentials v22 compatibility layer.
#
# Reuses Essentials' native form, ability and battle-state handling. DBK adds
# the optional wild-Mega battle mode and its custom transformation cinematic.
#===============================================================================

#===============================================================================
# Configurable Mega Evolution button placement in the native v22 Fight menu.
#===============================================================================
class Battle::Visuals::FightMenu
  def initialize_mega_evolution_button
    add_icon_sprite(
      :mega_evolution, Settings::MEGA_EVOLUTION_BUTTON_X, -46,
      graphics_folder + "cursor_mega"
    )
    @sprites[:mega_evolution].z = -1
    @sprites[:mega_evolution].src_rect.height = 46
    @sprites[:mega_evolution].visible = false
    record_values(:mega_evolution)
  end
end

#===============================================================================
# Custom Mega Evolution animation.
#===============================================================================
class Battle::Visuals::Animation::BattlerMegaEvolve < Battle::Visuals::Animation
  def initialize(sprites, viewport, idxBattler, battle)
    @battle  = battle
    @battler = @battle.battlers[idxBattler]
    @opposes = @battle.opposes?(idxBattler)
    @pkmn    = @battler.pokemon
    @mega = {
      :pokemon => @pkmn,
      :species => @pkmn.species,
      :gender  => @pkmn.gender,
      :form    => @pkmn.getMegaForm,
      :shiny   => @pkmn.shiny?,
      :shadow  => (@pkmn.respond_to?(:shadowPokemon?) && @pkmn.shadowPokemon?)
    }
    @mega[:hue] = @pkmn.super_shiny_hue if @pkmn.respond_to?(:super_shiny_hue)
    @cry_file = GameData::Species.cry_filename(@mega[:species], @mega[:form])
    if @battler.item && @battler.item.is_mega_stone?
      @megastone_file = "Graphics/Items/" + @battler.item_id.to_s
    end
    # Trainer and Key Stone details are only shown for non-wild battles.
    if !@battler.wild?
      trainer_item = :MEGARING
      trainer = @battle.pbGetOwnerFromBattlerIndex(idxBattler)
      if @battle.pbOwnedByPlayer?(idxBattler)
        @trainer_file = GameData::TrainerType.player_front_sprite_filename(trainer.trainer_type)
        @battle.mega_rings.each do |item|
          trainer_item = item if $bag.has?(item)
        end
      else
        @trainer_file = GameData::TrainerType.front_sprite_filename(trainer.trainer_type)
        trainer_items = @battle.pbGetOwnerItems(idxBattler)
        @battle.mega_rings.each do |item|
          trainer_item = item if trainer_items&.include?(item)
        end
      end
      @item_file = "Graphics/Items/" + trainer_item.to_s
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
    # Background and bases.
    bg_data = dxSetBackdrop(@path + "Mega/bg", @bg_file, delay)
    picBG = bg_data[0]
    base_data = dxSetBases(@path + "Mega/base", @base_file, delay,
                           center_x, center_y, !@battler.wild?)
    arrBASES, base_width = base_data[0], base_data[1]
    # Trainer and Key Stone, if this is a trainer battle.
    if !@battler.wild?
      trainer_data = dxSetTrainerWithItem(@trainer_file, @item_file, delay,
                                          !@opposes, base_width)
      picTRAINER, arrITEM = trainer_data[0], trainer_data[1]
    end
    # Background overlay and current Pokémon.
    overlay_data = dxSetOverlay(@path + "burst", delay)
    picOVERLAY = overlay_data[0]
    poke_data = dxSetPokemon(@pkmn, delay, !@opposes, !@battler.wild?)
    picPOKE, sprPOKE = poke_data[0], poke_data[1]
    # Mega Stone.
    pkmn_sprite = @pictureSprites[sprPOKE]
    item_y = pkmn_sprite.y - pkmn_sprite.bitmap.height +
             dbkFindTop(pkmn_sprite.bitmap)
    arrSTONE = dxSetSpriteWithOutline(@megastone_file, delay, center_x, item_y)
    # Mega orb and shine.
    offset_y = (@battler.wild?) ? center_y : center_y + 20
    orb_data = dxSetSprite(@path + "Mega/orb_1", delay, center_x, offset_y,
                           PictureOrigin::CENTER, 0, 0)
    picORB, sprORB = orb_data[0], orb_data[1]
    shine_data = dxSetSprite(@path + "Mega/shine", delay, center_x, offset_y)
    picSHINE = shine_data[0]
    # New form, second orb, particles and pulse.
    arrPOKE = dxSetPokemonWithOutline(@mega, delay, !@opposes, !@battler.wild?)
    arrPOKE.last[0].setColor(delay, Color.white)
    orb2_data = dxSetSprite(@path + "Mega/orb_2", delay, center_x, offset_y,
                            PictureOrigin::CENTER, 0)
    picORB2, sprORB2 = orb2_data[0], orb2_data[1]
    arrPARTICLES = dxSetParticles(@path + "particle", delay, center_x, center_y, 200)
    pulse_data = dxSetSprite(@path + "pulse", delay, center_x, offset_y,
                             PictureOrigin::CENTER, 100, 50)
    picPULSE = pulse_data[0]
    # Mega icon, skip button and fade.
    pkmn_sprite = @pictureSprites[arrPOKE.last[1]]
    icon_y = pkmn_sprite.y - pkmn_sprite.bitmap.height +
             dbkFindTop(pkmn_sprite.bitmap) - 20
    icon_data = dxSetSprite(@path + "Mega/icon", delay, center_x, icon_y,
                            PictureOrigin::BOTTOM, 0)
    picICON = icon_data[0]
    picBUTTON = dxSetSkipButton(delay)
    picFADE = dxSetFade(delay)

    # Fade into the cinematic.
    picFADE.moveOpacity(delay, 8, 255)
    delay = picFADE.totalDuration
    picBG.setVisible(delay, true)
    arrBASES.last.setVisible(delay, true)
    picPOKE.setVisible(delay, true)
    picFADE.moveOpacity(delay, 8, 0)
    delay = picFADE.totalDuration
    picBUTTON.moveDelta(delay, 6, 0, -38)
    picBUTTON.moveDelta(delay + 36, 6, 0, 38)

    # Trainer and Key Stone sequence.
    if !@battler.wild?
      picTRAINER.setVisible(delay + 4, true)
      arrBASES.first.setVisible(delay + 4, true)
      delta = (base_width.to_f * 0.75).to_i
      delta = -delta if @opposes
      picTRAINER.moveDelta(delay + 4, 8, delta, 0)
      arrBASES.first.moveDelta(delay + 4, 8, delta, 0)
      delay = picTRAINER.totalDuration + 1
      picTRAINER.setSE(delay, "DX Action")
      arrITEM.each do |picture, _sprite|
        picture.setVisible(delay, true)
        picture.moveDelta(delay, 15, 0, -20)
        picture.moveOpacity(delay, 15, 255)
        picture.moveOpacity(delay + 15, 8, 0)
      end
      delay = picTRAINER.totalDuration
    end

    # Mega Stone appears; the background darkens and the Pokémon glows.
    arrSTONE.each do |picture, _sprite|
      picture.setVisible(delay, true)
      picture.moveDelta(delay, 15, 0, -20)
      picture.moveOpacity(delay, 15, 255)
      picture.moveOpacity(delay + 15, 8, 0)
    end
    picBG.setSE(delay, "DX Power Up") if @battler.wild?
    picBG.moveTone(delay, 15, Tone.new(-200, -200, -200))
    arrBASES.each { |picture| picture.moveTone(delay, 15, Tone.new(-200, -200, -200)) }
    picPOKE.moveTone(delay, 8, Tone.new(-255, -255, -255, 255))
    picPOKE.moveColor(delay + 8, 6, Color.white)

    # Energy particles draw into the Pokémon.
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

    # The orb engulfs the Pokémon before expanding into the reveal.
    picORB.setVisible(delay, true)
    picORB2.setVisible(delay, true)
    picORB.setSE(delay, "Anim/Psych Up")
    picORB.moveZoom(delay, 12, 100)
    picORB.moveOpacity(delay, 12, 255)
    picORB2.moveOpacity(particle_end, 16, 255)
    delay = picORB2.totalDuration
    picSHINE.setVisible(delay, true)
    picSHINE.moveOpacity(delay, 4, 255)
    picPOKE.setVisible(delay, false)
    t = 0.5
    16.times do
      picORB.moveXY(delay, t, @pictureSprites[sprORB].x + 2, @pictureSprites[sprORB].y)
      picORB2.moveXY(delay, t, @pictureSprites[sprORB2].x + 2, @pictureSprites[sprORB2].y)
      picORB.moveXY(delay + t, t, @pictureSprites[sprORB].x - 2, @pictureSprites[sprORB].y)
      picORB2.moveXY(delay + t, t, @pictureSprites[sprORB2].x - 2, @pictureSprites[sprORB2].y)
      delay = picORB2.totalDuration
    end
    picORB2.setSE(delay, "Anim/fog2")
    picORB2.moveZoom(delay, 8, 1000)
    picORB2.moveOpacity(delay, 8, 0)
    arrPOKE.each { |picture, _sprite| picture.setVisible(delay + 6, true) }
    picORB.moveZoom(delay + 6, 8, 1000)
    picORB.moveOpacity(delay + 6, 8, 0)

    # White flash, then reveal the Mega form and its icon.
    picFADE.setColor(delay + 4, Color.white)
    picFADE.moveOpacity(delay + 4, 12, 255)
    delay = picFADE.totalDuration
    arrPOKE.last[0].setColor(delay, Color.black)
    picFADE.moveOpacity(delay, 6, 0)
    picFADE.setColor(delay + 6, Color.black)
    delay = picFADE.totalDuration
    picOVERLAY.setVisible(delay, true)
    picOVERLAY.moveOpacity(delay, 5, 0)
    picSHINE.setVisible(delay, true)
    picICON.setVisible(delay, true)
    picICON.moveOpacity(delay + 4, 8, 255)
    picPULSE.setVisible(delay, true)
    picPULSE.moveZoom(delay, 5, 1000)
    picPULSE.moveOpacity(delay + 2, 5, 0)
    arrPOKE.last[0].moveColor(delay, 8, Color.new(0, 0, 0, 0))

    # Shake, cry and pulse the overlay before fading out.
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
# Battle visuals runner for DBK's Mega Evolution cinematic.
#===============================================================================
class Battle::Visuals
  def pbShowMegaEvolution(idxBattler)
    hidden_sprites = pbDBKHideBattleSprites
    animation = nil
    begin
      animation = Battle::Visuals::Animation::BattlerMegaEvolve.new(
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
# Wild Mega Evolution and native v22 battle flow.
#===============================================================================
class Battle::Battler
  alias dbk_v22_native_hasMega? hasMega?
  def hasMega?
    return false if @pokemon && @pokemon.respond_to?(:shadowPokemon?) && @pokemon.shadowPokemon?
    return false if wild? && @battle.wildBattleMode != :mega
    return dbk_v22_native_hasMega?
  end
end

class Battle
  attr_reader :mega_rings

  # Wild Pokémon automatically Mega Evolve at the start of the attack phase
  # when the wildMegaEvolution battle rule has selected :mega mode.
  def pbAttackPhaseMegaEvolution
    clearStagesChangeRecords
    pbPriority.each do |b|
      next unless @choices[b.index][0] == :UseMove && !b.fainted?
      if b.wild?
        next if !pbCanMegaEvolve?(b.index)
        pbMegaEvolve(b.index)
        next
      end
      owner = pbGetOwnerIndexFromBattlerIndex(b.index)
      next if @megaEvolution[b.idxOwnSide][owner] != b.index
      pbMegaEvolve(b.index)
    end
    checkStatChangeResponses
  end

  def pbCanMegaEvolve?(idxBattler)
    battler = @battlers[idxBattler]
    return false if !battler
    return false if $game_switches[Settings::NO_MEGA_EVOLUTION]
    return false if !battler.hasMega?
    return false if battler.effects[PBEffects::SkyDrop] >= 0
    # Wild Pokémon don't need a Key Stone; the rule is their authorization.
    if battler.wild?
      return false if @wildBattleMode != :mega
      side = battler.idxOwnSide
      return false if @megaEvolution[side]&.include?(-2)
      return true
    end
    return true if $DEBUG && Input.press?(Input::CTRL)
    return false if !pbHasMegaRing?(idxBattler)
    side  = battler.idxOwnSide
    owner = pbGetOwnerIndexFromBattlerIndex(idxBattler)
    return @megaEvolution[side][owner] == -1
  end

  def pbMegaEvolve(idxBattler)
    battler = @battlers[idxBattler]
    return if !battler || !battler.pokemon
    return if !battler.hasMega? || battler.mega?
    $stats.mega_evolution_count += 1 if battler.pbOwnedByPlayer?
    old_ability = battler.ability_id
    if battler.hasActiveAbility?(:ILLUSION)
      Battle::AbilityEffects.triggerOnBeingHit(battler.ability, nil, battler, nil, self)
    end

    # Wild Pokémon have no trainer or Key Stone message.
    if battler.wild?
      case battler.pokemon.megaMessage
      when 1
        pbDisplay(_INTL("{1} radiates with Mega energy!", battler.pbThis))
      else
        pbDisplay(_INTL("{1}'s {2} radiates with Mega energy!",
                        battler.pbThis, battler.itemName))
      end
    else
      trainer_name = pbGetOwnerName(idxBattler)
      case battler.pokemon.megaMessage
      when 1
        pbDisplay(_INTL("{1}'s fervent wish has reached {2}!",
                        trainer_name, battler.pbThis))
      else
        pbDisplay(_INTL("{1} {2} is reacting to {3}'s {4}!",
                        battler.pbOfThis, battler.itemName,
                        trainer_name, pbGetMegaRingName(idxBattler)))
      end
    end

    # Prefer user-authored common animations; DBK's cinematic is the fallback.
    if @visuals.find_common_animation("MegaEvolution", battler.index)
      pbCommonAnimation("MegaEvolution", battler)
    elsif Settings::SHOW_MEGA_ANIM &&
          defined?($PokemonSystem) && $PokemonSystem &&
          $PokemonSystem.battlescene == 0
      @visuals.pbShowMegaEvolution(battler.index)
    end

    battler.pokemon.makeMega
    battler.form = battler.pokemon.form
    battler.pbUpdate(true)
    @visuals.pbChangePokemon(battler, battler.pokemon)
    @visuals.pbRefreshOne(idxBattler)
    pbCommonAnimation("MegaEvolution2", battler)

    mega_name = battler.pokemon.megaName
    mega_name = _INTL("Mega {1}", battler.pokemon.speciesName) if nil_or_empty?(mega_name)
    pbDisplay(_INTL("{1} has Mega Evolved into {2}!", battler.pbThis, mega_name))

    if !battler.wild?
      side  = battler.idxOwnSide
      owner = pbGetOwnerIndexFromBattlerIndex(idxBattler)
      @megaEvolution[side][owner] = -2
    end
    MultipleForms.call("changePokemonOnMegaEvolving", battler, battler.pokemon)
    if battler.isSpecies?(:GENGAR) && battler.mega?
      battler.effects[PBEffects::Telekinesis] = 0
    end
    battler.pbOnLosingAbility(old_ability)
    battler.pbTriggerAbilityOnGainingIt
    pbCalculatePriority(false, [idxBattler]) if Settings::RECALCULATE_TURN_ORDER_AFTER_MEGA_EVOLUTION
  end
end
