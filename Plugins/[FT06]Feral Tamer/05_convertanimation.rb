#===============================================================================
# *** FERAL TAMER - SCREEN - CONVERT ANIMATION ***
#===============================================================================
def ftConversionAnimation(item,new_species)
      pbFadeOutInWithMusic do
        evo = FeralTamerConvertAnimationScene.new
        evo.pbStartScreen(item,new_species)
        @choice = evo.pbEvolution
        evo.pbEndScreen
      end
	  return @choice
end

class FeralTamerConvertAnimationScene

  def pbStartScreen(pokemon,newspecies)
	@pkmn = newspecies
    @pokemon = pokemon
    @newspecies = newspecies.species
    @sprites = {}
    @bgviewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @bgviewport.z = 99999
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99999
    @msgviewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @msgviewport.z = 99999
    addBackgroundOrColoredPlane(@sprites, "background", "pluginFeralTamer/convert_bg",
                                Color.new(248, 248, 248), @bgviewport)
    rsprite1 = ItemIconSprite.new((Graphics.width / 2), ((Graphics.height - 64) / 2), nil, @viewport)
    rsprite1.setOffset(PictureOrigin::CENTER)
    rsprite1.item = GameData::Item.get(pokemon)
    rsprite1.x = Graphics.width / 2
    rsprite1.y = (Graphics.height - 64) / 2
    rsprite2 = PokemonSprite.new(@viewport)
    rsprite2.setOffset(PictureOrigin::CENTER)
		rsprite2.setPokemonBitmap(@pkmn)
    rsprite2.x       = rsprite1.x
    rsprite2.y       = rsprite1.y
    rsprite2.visible = false
    @sprites["rsprite1"] = rsprite1
    @sprites["rsprite2"] = rsprite2
    @sprites["msgwindow"] = pbCreateMessageWindow(@msgviewport)
    set_up_animation
    pbFadeInAndShow(@sprites) { pbUpdate }
  end

  def set_up_animation
    sprite = PictureEx.new(0)
    sprite.setVisible(0, true)
    sprite.setColor(0, Color.new(255, 255, 255, 0))
    sprite2 = PictureEx.new(0)
    sprite2.setVisible(0, true)
    sprite2.setZoom(0, 0.0)
    sprite2.setColor(0, Color.new(255, 255, 255, 255))
    # Make sprite turn white
    sprite.moveColor(0, 25, Color.new(255, 255, 255, 255))
    total_duration = 9 * 20   # 9 seconds
    duration = 25 + 15
    zoom_duration = 12
    loop do
      # Shrink prevo sprite, enlarge evo sprite
      sprite.moveZoom(duration, zoom_duration, 0)
      sprite2.moveZoom(duration, zoom_duration, 110)
      duration += zoom_duration
      # If animation has played for long enough, end it now while the evo sprite is large
      break if duration >= total_duration
      # Enlarge prevo sprite, shrink evo sprite
      sprite.moveZoom(duration, zoom_duration, 110)
      sprite2.moveZoom(duration, zoom_duration, 0)
      duration += zoom_duration
      # Shorten the duration of zoom changes for the next cycle
      zoom_duration = [(zoom_duration / 1.2).round, 2].max
    end
    @picture1 = sprite
    @picture2 = sprite2
  end

  # Opens the evolution screen
  def pbEvolution(cancancel = true)
    pbBGMStop
    pbMessageDisplay(@sprites["msgwindow"], "\\se[]" + _INTL("Converting...") + "\1") { pbUpdate }
    pbPlayDecisionSE
    timer_start = System.uptime
    loop do
      Graphics.update
      Input.update
      pbUpdate
      break if System.uptime - timer_start >= 1
    end
    pbBGMPlay("Evolution")
    pbMEPlay("Evolution start")
    canceled = false
    timer_start = System.uptime
    loop do
      pbUpdateNarrowScreen(timer_start)
      @picture1.update
      setPictureSprite(@sprites["rsprite1"], @picture1)
      if @sprites["rsprite1"].zoom_x > 1.0
        @sprites["rsprite1"].zoom_x = 1.0
        @sprites["rsprite1"].zoom_y = 1.0
      end
      @picture2.update
      setPictureSprite(@sprites["rsprite2"], @picture2)
      if @sprites["rsprite2"].zoom_x > 1.0
        @sprites["rsprite2"].zoom_x = 1.0
        @sprites["rsprite2"].zoom_y = 1.0
      end
      Graphics.update
      Input.update
      pbUpdate(true)
      if Input.trigger?(Input::BACK) || Input.trigger?(Input::ACTION)
        pbBGMStop
        canceled = true
        break
      end
      break if !@picture1.running? && !@picture2.running?
    end
    pbFlashInOut(canceled)
    choice = pbEvolutionSuccess
	return choice
  end

  def pbUpdateNarrowScreen(timer_start)
    return if @bgviewport.rect.y >= 80
    buffer = 80
    @bgviewport.rect.height = Graphics.height - lerp(0, 64 + (buffer * 2), 0.7, timer_start, System.uptime).to_i
    @bgviewport.rect.y = lerp(0, buffer, 0.5, timer_start + 0.2, System.uptime).to_i
    @sprites["background"].oy = @bgviewport.rect.y
  end

  def pbUpdateExpandScreen(timer_start)
    return if @bgviewport.rect.height >= Graphics.height
    buffer = 80
    @bgviewport.rect.height = Graphics.height - lerp(64 + (buffer * 2), 0, 0.7, timer_start, System.uptime).to_i
    @bgviewport.rect.y = lerp(buffer, 0, 0.5, timer_start, System.uptime).to_i
    @sprites["background"].oy = @bgviewport.rect.y
  end

  def pbFlashInOut(canceled)
    timer_start = System.uptime
    loop do
      Graphics.update
      pbUpdate(true)
      pbUpdateExpandScreen(timer_start)
      tone = lerp(0, 255, 0.7, timer_start, System.uptime)
      @viewport.tone.set(tone, tone, tone, 0)
      break if tone >= 255
    end
    @bgviewport.rect.y      = 0
    @bgviewport.rect.height = Graphics.height
    @sprites["background"].oy = 0
    if canceled
      @sprites["rsprite1"].visible     = false
      @sprites["rsprite2"].visible     = true
      @sprites["rsprite2"].zoom_x      = 1.0
      @sprites["rsprite2"].zoom_y      = 1.0
      @sprites["rsprite2"].color.alpha = 0
    else
      @sprites["rsprite2"].visible     = true
      @sprites["rsprite2"].zoom_x      = 1.0
      @sprites["rsprite2"].zoom_y      = 1.0
      @sprites["rsprite2"].color.alpha = 0
    end
    timer_start = System.uptime
    loop do
      Graphics.update
      pbUpdate(true)
      break if System.uptime - timer_start >= 0.25
    end
    timer_start = System.uptime
    loop do
      Graphics.update
      pbUpdate
      pbUpdateExpandScreen(timer_start)
      tone = lerp(255, 0, 0.4, timer_start, System.uptime)
      @viewport.tone.set(tone, tone, tone, 0)
      break if tone <= 0
    end
  end

  def pbEvolutionSuccess
	if 	$stats.timesconverted == nil
		$stats.timesconverted = 0
	end
	if 	$stats.firstconversion == nil || $stats.firstconversion == "None"
		$stats.firstconversion = GameData::Species.get(@newspecies).name
	end
	$stats.lastconversion = GameData::Species.get(@newspecies).name
    $stats.timesconverted += 1
    cry_time = GameData::Species.cry_length(@newspecies, 0)
    Pokemon.play_cry(@newspecies, 0)
    timer_start = System.uptime
    loop do
      Graphics.update
      pbUpdate
      break if System.uptime - timer_start >= cry_time
    end
    pbBGMStop
    # Success jingle/message
    was_owned = $player.owned?(@newspecies)
	if was_owned
		pbMEPlay(FeralTamerConfig::CONVERSION_ME)
	else	
		pbMEPlay(FeralTamerConfig::CONVERSION_FIRST_ME)
	end
    newspeciesname = GameData::Species.get(@newspecies).name
    pbMessage(_INTL("{1}{2}{3}", FeralTamerConfig::CONVERSION_MESSAGE_PRE,newspeciesname,FeralTamerConfig::CONVERSION_MESSAGE_POST)) { pbUpdate }
    # See and own evolved species
      @sprites["msgwindow"].text = ( _INTL(" ")) 
	choice = pbTamerAddPokemonNoFanfare(@pkmn, true)
    # Show Pokédex entry for new species if it hasn't been owned before
    $player.pokedex.set_owned(@newspecies)
	return choice
  end

  def pbUpdate(animating = false)
    if animating      # Pokémon shouldn't animate during the evolution animation
      @sprites["background"].update
    else
      pbUpdateSpriteHash(@sprites)
    end
  end

  # Closes the evolution screen.
  def pbEndScreen(need_fade_out = true)
    pbDisposeMessageWindow(@sprites["msgwindow"]) if @sprites["msgwindow"]
    if need_fade_out
      pbFadeOutAndHide(@sprites) { pbUpdate }
    end
    pbDisposeSpriteHash(@sprites)
    @viewport.dispose
    @bgviewport.dispose
    @msgviewport.dispose
  end
end

#===============================================================================
# Digivolution screen
#===============================================================================
class DigivolutionScene
  def self.pbDuplicatePokemon(pkmn, new_species)
    new_pkmn = pkmn.clone
    new_pkmn.species   = new_species
    new_pkmn.name      = nil
    new_pkmn.markings  = []
    new_pkmn.poke_ball = :POKEBALL
    new_pkmn.item      = nil
    new_pkmn.clearAllRibbons
    new_pkmn.calc_stats
    new_pkmn.heal
    # Add duplicate Pokémon to party
    $player.party.push(new_pkmn)
    # See and own duplicate Pokémon
    $player.pokedex.register(new_pkmn)
    $player.pokedex.set_owned(new_species)
  end

  def pbStartScreen(pokemon, newspecies,form,method,data,direction)
    @pokemon = pokemon
    @newspecies = newspecies
	if method == :FusionEvoOnly
		@fusionspecies = data
	else
		@fusionspecies = nil
	end
    @sprites = {}
	@form = form
	@method = method
	@data = data
	@level = pokemon.level
	@direction = direction
    @bgviewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @bgviewport.z = 99999
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99999
    @msgviewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @msgviewport.z = 99999
	if direction == 2
		addBackgroundOrColoredPlane(@sprites, "background", "evolution_bg", Color.new(248, 248, 248), @bgviewport)
	else
		addBackgroundOrColoredPlane(@sprites, "background", "pluginFeralTamer/devolution_bg", Color.new(248, 248, 248), @bgviewport)
	end
    rsprite1 = PokemonSprite.new(@viewport)
    rsprite1.setOffset(PictureOrigin::CENTER)
    rsprite1.setPokemonBitmap(@pokemon, false)
    rsprite1.x = Graphics.width / 2
    rsprite1.y = (Graphics.height - 64) / 2
    rsprite2 = PokemonSprite.new(@viewport)
    rsprite2.setOffset(PictureOrigin::CENTER)
	poke2 = Pokemon.new(@newspecies,1)
	if @fusionspecies != nil
		poke2 = Pokemon.new(@fusionspecies,1)
	end
	poke2.gender = @pokemon.gender
	poke2.form = @form
    rsprite2.setPokemonBitmap(poke2, false)
    rsprite2.x       = rsprite1.x
    rsprite2.y       = rsprite1.y
    rsprite2.visible = false
    @sprites["rsprite1"] = rsprite1
    @sprites["rsprite2"] = rsprite2
    @sprites["msgwindow"] = pbCreateMessageWindow(@msgviewport)
    set_up_animation
    pbFadeInAndShow(@sprites) { pbUpdate }
  end

  def set_up_animation
    sprite = PictureEx.new(0)
    sprite.setVisible(0, true)
    sprite.setColor(0, Color.new(255, 255, 255, 0))
    sprite2 = PictureEx.new(0)
    sprite2.setVisible(0, true)
    sprite2.setZoom(0, 0.0)
    sprite2.setColor(0, Color.new(255, 255, 255, 255))
    # Make sprite turn white
    sprite.moveColor(0, 25, Color.new(255, 255, 255, 255))
    total_duration = 9 * 20   # 9 seconds
    duration = 25 + 15
    zoom_duration = 12
    loop do
      # Shrink prevo sprite, enlarge evo sprite
      sprite.moveZoom(duration, zoom_duration, 0)
      sprite2.moveZoom(duration, zoom_duration, 110)
      duration += zoom_duration
      # If animation has played for long enough, end it now while the evo sprite is large
      break if duration >= total_duration
      # Enlarge prevo sprite, shrink evo sprite
      sprite.moveZoom(duration, zoom_duration, 110)
      sprite2.moveZoom(duration, zoom_duration, 0)
      duration += zoom_duration
      # Shorten the duration of zoom changes for the next cycle
      zoom_duration = [(zoom_duration / 1.2).round, 2].max
    end
    @picture1 = sprite
    @picture2 = sprite2
  end

  # Opens the evolution screen
  def pbEvolution(cancancel = true)
    pbBGMStop
	if !$player.owned?(@newspecies)
		pbMessageDisplay(@sprites["msgwindow"], "\\se[]" + _INTL("What?") + "\1") { pbUpdate }
		pbPlayDecisionSE
	end
    @pokemon.play_cry
	if @pokemon.species == @newspecies
		@sprites["msgwindow"].text = _INTL("{1} is changing form!", @pokemon.name)
	else
		@sprites["msgwindow"].text = _INTL("{1} is evolving!", @pokemon.name)
	end
    timer_start = System.uptime
    loop do
      Graphics.update
      Input.update
      pbUpdate
      break if System.uptime - timer_start >= 1
    end
    pbMEPlay("Evolution start")
    pbBGMPlay("Evolution")
    canceled = false
    timer_start = System.uptime
    loop do
#      pbUpdateNarrowScreen(timer_start)
      @picture1.update
      setPictureSprite(@sprites["rsprite1"], @picture1)
      if @sprites["rsprite1"].zoom_x > 1.0
        @sprites["rsprite1"].zoom_x = 1.0
        @sprites["rsprite1"].zoom_y = 1.0
      end
      @picture2.update
      setPictureSprite(@sprites["rsprite2"], @picture2)
      if @sprites["rsprite2"].zoom_x > 1.0
        @sprites["rsprite2"].zoom_x = 1.0
        @sprites["rsprite2"].zoom_y = 1.0
      end
      Graphics.update
      Input.update
      pbUpdate(true)
      if Input.trigger?(Input::BACK) && cancancel
        pbBGMStop
        pbPlayCancelSE
        canceled = true
        break
      elsif Input.trigger?(Input::ACTION) 
        pbBGMStop
        break
      end
      break if !@picture1.running? && !@picture2.running?
    end
    pbFlashInOut(canceled)
    if canceled
      $stats.evolutions_cancelled += 1
      pbMessageDisplay(@sprites["msgwindow"],
                       _INTL("Huh? {1} stopped evolving!", @pokemon.name)) { pbUpdate }
	  return false
    else
      pbEvolutionSuccess
	  return true
    end
  end

  def pbUpdateNarrowScreen(timer_start)
    return if @bgviewport.rect.y >= 80
    buffer = 80
    @bgviewport.rect.height = Graphics.height - lerp(0, 64 + (buffer * 2), 0.7, timer_start, System.uptime).to_i
    @bgviewport.rect.y = lerp(0, buffer, 0.5, timer_start + 0.2, System.uptime).to_i
    @sprites["background"].oy = @bgviewport.rect.y
  end

  def pbUpdateExpandScreen(timer_start)
    return if @bgviewport.rect.height >= Graphics.height
    buffer = 80
    @bgviewport.rect.height = Graphics.height - lerp(64 + (buffer * 2), 0, 0.7, timer_start, System.uptime).to_i
    @bgviewport.rect.y = lerp(buffer, 0, 0.5, timer_start, System.uptime).to_i
    @sprites["background"].oy = @bgviewport.rect.y
  end

  def pbFlashInOut(canceled)
    timer_start = System.uptime
    loop do
      Graphics.update
      pbUpdate(true)
#      pbUpdateExpandScreen(timer_start)
      tone = lerp(0, 255, 0.7, timer_start, System.uptime)
      @viewport.tone.set(tone, tone, tone, 0)
      break if tone >= 255
    end
    @bgviewport.rect.y      = 0
    @bgviewport.rect.height = Graphics.height
    @sprites["background"].oy = 0
    if canceled
      @sprites["rsprite1"].visible     = true
      @sprites["rsprite1"].zoom_x      = 1.0
      @sprites["rsprite1"].zoom_y      = 1.0
      @sprites["rsprite1"].color.alpha = 0
      @sprites["rsprite2"].visible     = false
    else
      @sprites["rsprite1"].visible     = false
		poke2 = Pokemon.new(@newspecies,1)
		poke2.gender = @pokemon.gender
		poke2.form = @form
		@sprites["rsprite2"].setPokemonBitmap(poke2, false)
      @sprites["rsprite2"].visible     = true
      @sprites["rsprite2"].zoom_x      = 1.0
      @sprites["rsprite2"].zoom_y      = 1.0
      @sprites["rsprite2"].color.alpha = 0
    end
    timer_start = System.uptime
    loop do
      Graphics.update
      pbUpdate(true)
      break if System.uptime - timer_start >= 0.25
    end
    timer_start = System.uptime
    loop do
      Graphics.update
      pbUpdate
      pbUpdateExpandScreen(timer_start)
      tone = lerp(255, 0, 0.4, timer_start, System.uptime)
      @viewport.tone.set(tone, tone, tone, 0)
      break if tone <= 0
    end
  end

  def pbEvolutionSuccess
	$stats.evolution_count += 1
    # Play cry of evolved species
    cry_time = GameData::Species.cry_length(@newspecies, @pokemon.form)
    Pokemon.play_cry(@newspecies, @pokemon.form)
    timer_start = System.uptime
    loop do
      Graphics.update
      pbUpdate
      break if System.uptime - timer_start >= cry_time
    end
    pbBGMStop
    was_owned = $player.owned?(@newspecies)
	newspeciesname = GameData::Species.get(@newspecies).name
    # Success jingle/message
	formname = GameData::Species.get_species_form(@newspecies,@form).form_name
	if formname == nil
		formname = "it's standard form"
	end
	if !was_owned
		pbMEPlay(FeralTamerConfig::FIRSTTIME_ME)
		if @pokemon.species == @newspecies
			pbMessageDisplay(@sprites["msgwindow"],
							 "\\se[]" + _INTL("Congratulations! Your {1} changed into {2}!",
											  @pokemon.name, formname) + "\\wt[40]") { pbUpdate }
		else
			pbMessageDisplay(@sprites["msgwindow"],
							 "\\se[]" + _INTL("Congratulations! Your {1} evolved into {2}!",
											  @pokemon.name, newspeciesname) + "\\wt[40]") { pbUpdate }
		end
	elsif @direction == 2
		pbMEPlay(FeralTamerConfig::EVOLUTION_ME)
		if @pokemon.species == @newspecies
					pbMessageDisplay(@sprites["msgwindow"],
						 "\\se[]" + _INTL("{1} changed into {2}!",
										  @pokemon.name, formname) + "\\wt[20]") { pbUpdate }
		else
					pbMessageDisplay(@sprites["msgwindow"],
						 "\\se[]" + _INTL("{1} evolved into {2}!",
										  @pokemon.name, newspeciesname) + "\\wt[20]") { pbUpdate }
		end
	else 
		pbMEPlay(FeralTamerConfig::DEVOLUTION_ME)
		if @pokemon.species == @newspecies
					pbMessageDisplay(@sprites["msgwindow"],
						 "\\se[]" + _INTL("{1} changed into {2}!",
										  @pokemon.name, formname) + "\\wt[20]") { pbUpdate }
		else
					pbMessageDisplay(@sprites["msgwindow"],
						 "\\se[]" + _INTL("{1} has become {2}!",
										  @pokemon.name, newspeciesname) + "\\wt[20]") { pbUpdate }
		end
		
	end
    @sprites["msgwindow"].text = ""
    # Check for consumed item and check if Pokémon should be duplicated
    # Modify Pokémon to make it evolved
    was_fainted = @pokemon.fainted?
	originalmon = @pokemon.species
    @pokemon.species = @newspecies
    @pokemon.hp = 0 if was_fainted
    @pokemon.calc_stats
	@pokemon.form = @form
    @pokemon.ready_to_evolve = false
	#gender adjustment; 95% of the time this would be a devolution side-effect if your evo methods are set up to respect gender-specific evolution. protect the dolls.
	genderratio = GameData::Species.get(@newspecies).gender_ratio
	if GameData::GenderRatio.get(genderratio) == :AlwaysMale
		@pokemon.gender == 0
	elsif GameData::GenderRatio.get(genderratio) == :AlwaysFemale
		@pokemon.gender == 1
	elsif GameData::GenderRatio.get(genderratio) == :Genderless
		@pokemon.gender == 2
	elsif GameData::GenderRatio.get(genderratio) != :Genderless && @pokemon.gender == 2
		female_chance = GameData::GenderRatio.get(genderratio).female_chance
        @pokemon.gender = ((@personalID & 0xFF) < female_chance) ? 1 : 0
	end
    ftPostEvolutionHandler(@pokemon,@method,@data,originalmon)
	#because of growth rates, pokemon can level down or up in rare cases (usually just when debugging honestly). this is a bad little hack to avoid that.
	if @pokemon.level != @level
		@pokemon.level=@level
	end
    # See and own evolved species
    $player.pokedex.register(@pokemon)
    $player.pokedex.set_owned(@newspecies)
    moves_to_learn = []
    movelist = @pokemon.getMoveList
    movelist.each do |i|
      next if i[0] != 0 && i[0] != @pokemon.level   # 0 is "learn upon evolution"
      moves_to_learn.push(i[1])
    end
	evolength = FeralTamerConfig::EVOLUTION_HISTORYLENGTH
	if @pokemon.evolutionhistory.length >= evolength && evolength >= 1
		@pokemon.evolutionhistory.delete_at(0)
	end
	if @direction == 1
		@pokemon.evolutionhistory.push([@newspecies,@pokemon.form,-1,@method.to_s])
		if $stats.timesdevolved == nil
			$stats.timesdevolved = 0
		end
		$stats.timesdevolved += 1
		$stats.lastdevolution == GameData::Species.get(@newspecies).name
		if $stats.firstdevolution == "None" || $stats.firstdevolution == nil
			$stats.firstdevolution == GameData::Species.get(@newspecies).name
		end
	else
		if @method != :FusionEvoOnly
			@pokemon.evolutionhistory.push([@newspecies,@pokemon.form,1,@method.to_s])
		end
		if $stats.timesevolved == nil
			$stats.timesevolved = 0
		end
		$stats.timesevolved += 1
		$stats.lastevolution == GameData::Species.get(@newspecies).name
		if $stats.firstevolution == "None" || $stats.firstevolution == nil
			$stats.firstevolution == GameData::Species.get(@newspecies).name
		end
	end
	if @method == :FusionEvoOnly
		@pokemon.evolutionhistory.push([@newspecies,@pokemon.form,2,@method.to_s])
		if !defined?($stats.timesfused)
			$stats.timesfused = 0
		elsif $stats.timesfused == nil
			$stats.timesfused = 0
		end
		$stats.timesfused += 1
		$stats.lastfusion == GameData::Species.get(@newspecies).name
		if $stats.firstfusion == "None" || $stats.firstfusion == nil
			$stats.firstfusion == GameData::Species.get(@newspecies).name
		end
	end
		continue = true
	if FeralTamerConfig::DEVOLUTION_PENALTY[3] == true && @method == 'FusionEvoOnly'
		continue = true
	elsif FeralTamerConfig::DEVOLUTION_PENALTY[3] == true && @method == 'FusionDevoOnly'
		continue = true
	elsif @method == 'FusionEvoOnly'
		continue = false
	elsif @method == 'FusionDevoOnly'
		continue = false
	end
	if @direction == 1 && FeralTamerConfig::DEVOLUTION_PENALTY[0] !=0 && continue == true
		#calculate percentage
		if FeralTamerConfig::DEVOLUTION_PENALTY[0] == 1
			penalty = @pokemon.level
		elsif FeralTamerConfig::DEVOLUTION_PENALTY[0] == 2
			penalty = @pokemon.level
			penalty = penalty / FeralTamerConfig::DEVOLUTION_PENALTY[1]
		elsif FeralTamerConfig::DEVOLUTION_PENALTY[0] == 3
			penalty = @pokemon.level
			penalty = 100 - penalty
		elsif FeralTamerConfig::DEVOLUTION_PENALTY[0] == 4
			penalty = @pokemon.level
			penalty = penalty / FeralTamerConfig::DEVOLUTION_PENALTY[1]
			penalty = 100 - penalty
		elsif FeralTamerConfig::DEVOLUTION_PENALTY[0] == 5
			penalty = FeralTamerConfig::DEVOLUTION_PENALTY[1]
		end
			penalty = penalty.to_f
			penalty = penalty/100
		oldlevel = @pokemon.level
		oldxp = @pokemon.exp
		if $stats.devolutionlostxp == nil
			$stats.devolutionlostxp = 0
		end
		$stats.devolutionlostxp += ((@pokemon.exp * penalty).floor)
		if (@pokemon.exp * penalty).floor >= @pokemon.exp
			newxp = 1
		else
			newxp = @pokemon.exp - ((@pokemon.exp * penalty).floor)
		end
		@pokemon.exp = newxp
		newlevel = @pokemon.level
		if oldlevel == newlevel
		  pbMessageDisplay(@sprites["msgwindow"],
						   _INTL("{1} lost experience...", @pokemon.name)) { pbUpdate }
		else
		  pbMessageDisplay(@sprites["msgwindow"],
						   _INTL("{1} lost experience and dropped from {2} to {3}...", @pokemon.name,oldlevel,newlevel)) { pbUpdate }
		end
	end
    # Show Pokédex entry for new species if it hasn't been owned before
    if Settings::SHOW_NEW_SPECIES_POKEDEX_ENTRY_MORE_OFTEN && !was_owned &&
       $player.has_pokedex && $player.pokedex.species_in_unlocked_dex?(@pokemon.species)
      pbMessageDisplay(@sprites["msgwindow"],
                       _INTL("{1}'s data was added to the Pokédex.", newspeciesname)) { pbUpdate }
      $player.pokedex.register_last_seen(@pokemon)
      pbFadeOutIn do
        pbShowPokedexEntry(@pokemon.species, true, true)
        @sprites["msgwindow"].text = "" if moves_to_learn.length > 0
        pbEndScreen(false) if moves_to_learn.length == 0
      end
    end
    # Learn moves upon evolution for evolved species
    moves_to_learn.each do |move|
      pbLearnMove(@pokemon, move, true) { pbUpdate }
    end
	if PluginManager.installed?("[FT07] Feral Tank")
		ftReapplyEquipment(@pokemon)
	end
  end

  def pbUpdate(animating = false)
    if animating      # Pokémon shouldn't animate during the evolution animation
      @sprites["background"].update
      @sprites["msgwindow"].update
    else
      pbUpdateSpriteHash(@sprites)
    end
  end

  # Closes the evolution screen.
  def pbEndScreen(need_fade_out = true)
    pbDisposeMessageWindow(@sprites["msgwindow"]) if @sprites["msgwindow"]
    if need_fade_out
      pbFadeOutAndHide(@sprites) { pbUpdate }
    end
    pbDisposeSpriteHash(@sprites)
    @viewport.dispose
    @bgviewport.dispose
    @msgviewport.dispose
  end
end
