#===============================================================================
# *** FERAL TAMER - SCREEN - DISPLAY CODE ***
#===============================================================================

#===============================================================================
#Convert
#===============================================================================

  def ftFeralTamerConvertMenu_Call
    a = $PokemonGlobal.convertarray
	a = a.sort { |a,b,c,d| a[0]<=>b[0]}
	a = a.sort { |a,b,c,d| a[1].abs<=>b[1].abs}.reverse
	$PokemonGlobal.convertarray = a
    $game_temp.menu_calling = false
    $game_temp.in_menu = true
    $game_player.straighten
    $game_map.update
	if $PokemonGlobal.convertarray == []
		error = FeralTamerConfig::CONVERSIONSCREEN_ERROR
		pbMessage(_INTL("{1}",error))
	else
		sscene = FeralTamerConvertMenu_Scene.new
		sscreen = FeralTamerConvertMenu.new(sscene)
		sscreen.pbStartConvertMenu
	end
    $game_temp.in_menu = false
  end


class FeralTamerConvertMenu_Scene
  def pbStartScene
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99999
    @viewport2 = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport2.z = 99999
    @sprites = {}
	@sprites["backgroundlayer_camera"] = IconSprite.new(0, 0, @viewport)
	@sprites["backgroundlayer_camera"].z = 0
	@sprites["backgroundlayer_shiny"] = IconSprite.new(0, 0, @viewport)
	@sprites["backgroundlayer_shiny"].z = 2
	@sprites["backgroundlayer_rate"] = IconSprite.new(0, 0, @viewport)
	@sprites["backgroundlayer_rate"].z = 1
	@sprites["backgroundlayer_rate"].visible = false
	@sprites["backgroundlayer_shiny"].visible = false
    @sprites["cmdwindow"] = Window_AdvancedCommandPokemon_Tamer.new([])
    @sprites["cmdwindow"].visible = false
    @sprites["cmdwindow"].viewport = @viewport
	@sprites["cmdwindow"].setSkin(FeralTamerConfig::CONVERSIONSCREEN_WINDOW_CHOICES)
	@sprites["cmdwindow"].z = 12
    @sprites["infowindow"] = Window_UnformattedTextPokemon.newWithSize("", 0, 0, 32, 32, @viewport)
    @sprites["infowindow"].visible = false
	@sprites["infowindow"].setSkin(FeralTamerConfig::CONVERSIONSCREEN_WINDOW_RATE)
	@sprites["infowindow"].z = 11
    @sprites["helpwindow"] = Window_AdvancedTextPokemon.newWithSize("", 0, 0, 32, 32, @viewport)
    @sprites["helpwindow"].visible = false
	@sprites["helpwindow"].setSkin(FeralTamerConfig::CONVERSIONSCREEN_WINDOW_HELP)
	@sprites["helpwindow"].z = 10
    @sprites["pkmnicon"] = PokemonIconSprite.new(nil, @viewport)
    @sprites["pkmnicon"].setOffset(PictureOrigin::TOP_LEFT)
    @sprites["pkmnicon"].x = 250
    @sprites["pkmnicon"].y = 38
    @sprites["pkmnicon"].z = 2
    @sprites["pkmnicon"].visible = false
    @sprites["pokemon"] = PokemonSprite.new(@viewport)
    @sprites["pokemon"].setOffset(PictureOrigin::TOP_LEFT)
	@sprites["pokemon"].x = 64
	@sprites["pokemon"].y = 96
	@sprites["pokemon"].z = 3
    @sprites["overlay"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport2)
    @sprites["overlay3"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport2)
    @sprites["overlay"].z = 4
    @sprites["overlay3"].z = 5
    @basestats    = AnimatedBitmap.new("Graphics/UI/pluginFeralTamer/basestats")
    @ratebar    = AnimatedBitmap.new("Graphics/UI/pluginFeralTamer/ratebar")
    pbSetSystemFont(@sprites["overlay"].bitmap)
    @typebitmap = AnimatedBitmap.new(_INTL("Graphics/UI/Pokedex/types"))
	GameData::Stat.each_main do |s|
		@sprites["overlay#{s.id}"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport2)
	end
    @sprites["backgroundlayer"] = IconSprite.new(0, 0, @viewport)
	@sprites["backgroundlayer"].z = 2
	bg = (_INTL("Graphics/UI/pluginFeralTamer/screen_convert"))
	@sprites["backgroundlayer"].setBitmap(bg)
    @infostate = false
    @helpstate = false
	@pause = false
	@ball = nil
	@highrate =  ftTamerGetHighestLevel
	@balancedrate = (pbBalancedLevel($player.pokemon_party) - 2)
  end

  def ftConvertBallCheck(rate = 100, first = false)
	if FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 0
		if FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE_HELP == nil
			ret = FeralTamerConfig::CONVERSIONSCREEN_BALL_DATA[0]
		else
			ret = FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE_HELP
		end
	elsif FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 1
		ret = FeralTamerConfig::CONVERSIONSCREEN_BALL_DATA[0]
	elsif FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 2
		FeralTamerConfig::CONVERSIONSCREEN_BALL_DATA.each do |i|
			if i[0] == nil
				break
			elsif rate < 100 
				ret = FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE_HELP
			elsif rate >= i[0].to_i 
				ret = i[1]
			else
				break
			end
		end
	elsif FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 3
			ret = FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE_HELP
		if first == false
			ret = ftTamerPokeballSelect
		end
		if ret == nil
		  ret = FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE_HELP
		end
	end
	@ball = ret
	return ret
  end

  def pbShowInfo(text)
    @sprites["infowindow"].resizeToFit(text, Graphics.height)
		ts = [72, 72, 72]
		tb = [240, 240, 240]
    @sprites["infowindow"].baseColor    = Color.new(tb[0],tb[1],tb[2])
    @sprites["infowindow"].shadowColor    = Color.new(ts[0],ts[1],ts[2])
    @sprites["infowindow"].text    = text
    @sprites["infowindow"].visible = true
    pbBottomLeft(@sprites["infowindow"])
    @infostate = true
  end

  def pbShowHelp(ball)
	if GameData::Item.try_get(ball)
		item = GameData::Item.get(ball)
		qty = $bag.quantity(item)
		itemname = item.name
		if FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 1 || FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 3
			if qty >= 1
				text = ("<icon=bagPocketPokeBalls>" +	ball.to_s + " (" + qty.to_s + "x)")
			elsif FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 3
				text = FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE_HELP
			end
		else
			text = ("<icon=bagPocketPokeBalls>" +	ball.to_s )
		end
		@sprites["helpwindow"].text    = text
	else
		text = ball
		@sprites["helpwindow"].text    = text
	end
    @sprites["helpwindow"].resizeToFit(text, Graphics.height)
    @sprites["helpwindow"].visible = true
    @helpstate = true
  end

  def pbShowMenu
    @sprites["cmdwindow"].visible = true
    @sprites["infowindow"].visible = @infostate
    @sprites["helpwindow"].visible = @helpstate
  end

  def pbHideMenu
    @sprites["cmdwindow"].visible = false
    @sprites["infowindow"].visible = false
    @sprites["helpwindow"].visible = false
  end

  def pbShowCommands(commands,rate,key,first = false,form,shiny)
	@highrate =  ftTamerGetHighestLevel
	@balancedrate = (pbBalancedLevel($player.pokemon_party) - 2)
    ret = 0
    overlay = @sprites["overlay"].bitmap
	overlay3 = @sprites["overlay3"].bitmap
    cmdwindow = @sprites["cmdwindow"]	
    cmdwindow.commands = commands
    cmdwindow.resizeToFit(commands)
    cmdwindow.x        = Graphics.width - cmdwindow.width
    cmdwindow.y        = 0
    cmdwindow.visible  = true
	cmdwindow.index = 0
	currentmon_form = key[cmdwindow.index]
	randomform_array = []
	rformind = 0
	FeralTamerConfig::RANDOMFORMS.each do |i|
		rrange = FeralTamerConfig::RANDOMFORMS_RANGE[rformind]
		if rrange == nil
			break
		end
		randomform_array.push(rand(0..rrange))
		rformind += 1
	end
    loop do
	  ind = cmdwindow.index
	  if first == true
		@ball = ftConvertBallCheck(rate[ind],true)
	  end
	  r = rate[ind]
	  f = form[ind]
	  s = shiny[ind]
	  k = key[ind]
	  form_const = _INTL(k.to_s+"_"+f.to_s)
		camera_species_type = "Nothing has been found"
	  if FeralTamerConfig::CONVERSIONSCREEN_CAMERASUBFOLDER >= 1
		folder = _INTL("Graphics/UI/pluginFeralCamera/feraltamer_conversion/camera")
	  else
		folder = _INTL("Graphics/UI/pluginFeralCamera/camera")
	  end
		folder2 = _INTL("Graphics/UI/pluginFeralCamera/camera")
		shinybg = (_INTL(folder+"_shiny"))
		shinybg = (_INTL(folder+"_shiny")) if !pbResolveBitmap(_INTL(folder+"_shiny"))
		@sprites["backgroundlayer_shiny"].setBitmap(shinybg)
		use = 1
	  if pbResolveBitmap(folder+"_" + form_const)
		camera_species_type = form_const
	  elsif pbResolveBitmap(folder2+"_" + form_const) && FeralTamerConfig::CONVERSIONSCREEN_CAMERASUBFOLDER == 2
		camera_species_type = form_const
		use = 2
	  elsif pbResolveBitmap(folder+"_" + k.to_s)
		camera_species_type = k.to_s
	  elsif pbResolveBitmap(folder2+"_" + k.to_s) && FeralTamerConfig::CONVERSIONSCREEN_CAMERASUBFOLDER == 2
		camera_species_type = k.to_s
		use = 2
	  elsif pbResolveBitmap(folder+"_" + GameData::Species.get_species_form(k,f).types[0].to_s) 
		camera_species_type = GameData::Species.get_species_form(k,f).types[0]
	  elsif FeralTamerConfig::CONVERSIONSCREEN_CAMERASUBFOLDER == 2
		camera_species_type = GameData::Species.get_species_form(k,f).types[0]
		use = 2
	  end
		if pbResolveBitmap(folder+"_" + camera_species_type.to_s)
			bg = (_INTL(folder+"_" + camera_species_type.to_s))
			@sprites["backgroundlayer_camera"].setBitmap(bg)
		elsif pbResolveBitmap(folder2+"_" + camera_species_type.to_s) && use == 2
			bg = (_INTL(folder2+"_" + camera_species_type.to_s))
			@sprites["backgroundlayer_camera"].setBitmap(bg)
		else
			bg = (_INTL(folder))
			@sprites["backgroundlayer_camera"].setBitmap(bg)
		end
		if s == true
			@sprites["backgroundlayer_shiny"].visible = true
		else
			@sprites["backgroundlayer_shiny"].visible = false
		end
	  if r == nil
		r = 0
	  end
	  overlay.clear
	  overlay3.clear
		GameData::Stat.each_main do |s|
			overlay2 = @sprites["overlay#{s.id}"].bitmap
			overlay2.clear
		end
	    pbShowHelp(@ball)
		#set conversion level
		if r == 200
			rateindex = 5
		elsif r >= 180
			rateindex = 4
		elsif r >= 160
			rateindex = 3
		elsif r >= 140
			rateindex = 2
		elsif r >= 120
			rateindex = 1
		elsif r >= 100
			rateindex = 0
		else
			rateindex = -1
		end
		if r == 200
			bg = pbResolveBitmap(_INTL(folder+"_max")) ? (_INTL(folder+"_max")) : (_INTL(folder2+"_max"))
			@sprites["backgroundlayer_rate"].setBitmap(bg)
			@sprites["backgroundlayer_rate"].visible = true
		elsif r >= 100
			bg = pbResolveBitmap(_INTL(folder+"_ready")) ?  (_INTL(folder+"_ready")) : (_INTL(folder2+"_ready"))
			@sprites["backgroundlayer_rate"].setBitmap(bg)
			@sprites["backgroundlayer_rate"].visible = true
		else
			@sprites["backgroundlayer_rate"].visible = false
		end
		if r >= 100
			if FeralTamerConfig::RATE_STYLE == 0
				if rate[ind] == 200
					monlevel = @highrate
				else
					monlevel = @balancedrate
				end
			elsif FeralTamerConfig::RATE_STYLE == 1
				if rate[ind] == 200
					monlevel = @highrate
				else
					monlevel = (@balancedrate + FeralTamerConfig::RATE_MODIFIER_DATA[rateindex])
				end
			elsif FeralTamerConfig::RATE_STYLE == 2
				monlevel = (@balancedrate + FeralTamerConfig::RATE_MODIFIER_DATA[rateindex])
			end
			if monlevel <= FeralTamerConfig::LEVEL_LOWESTPOSSIBLE
				monlevel = FeralTamerConfig::LEVEL_LOWESTPOSSIBLE
			end
			text = _INTL(FeralTamerConfig::LEVELDISPLAY_ABLE_PRE + monlevel.to_s + FeralTamerConfig::LEVELDISPLAY_ABLE_POST)
			pbShowInfo(text)
		else
			pbShowInfo(FeralTamerConfig::LEVELDISPLAY_UNABLE)
		end
		##
		# Draw Images
#		pbMessage(_INTL("K{1} F{2} S{3} ind{4} cmdwindow length {5}",k,f,s,ind,cmdwindow.commands.length))
		imagepkmn = Pokemon.new(k, 1)
		imagepkmn.form = f
		imagepkmn.shiny = s
		if FeralTamerConfig::DEXART_USECUSTOMICONS_CONVERSION[0]
			@sprites["pkmnicon"].setArtBitmap(FeralTamerConfig::DEXART_USECUSTOMICONS_CONVERSION[1], imagepkmn)
		else
			@sprites["pkmnicon"].pokemon = imagepkmn
		end
		@sprites["pkmnicon"].visible = true
		viewform = f
		if FeralTamerConfig::RANDOMFORMS.include?(k) 
			vfindex = FeralTamerConfig::RANDOMFORMS.find_index(k)
			viewform = randomform_array[vfindex]
		end
		if FeralTamerConfig::DEXART_USECUSTOMPOKEMON_CONVERSION[0]
			@sprites["pokemon"].setArtBitmap(FeralTamerConfig::DEXART_USECUSTOMPOKEMON_CONVERSION[1], k, 0, viewform, s, false)
		else
			@sprites["pokemon"].setSpeciesBitmap(k,0,viewform,s)
		end
		# Draw Pokémon type(s)
		species_data = GameData::Species.get_species_form(k,f)
		type_x = 4
		type_y = 56
		  species_data.types.each_with_index do |type, i|  
			type_number = GameData::Type.get(type).icon_position
			type_rect = Rect.new(0, type_number * 32, 96, 32)
			overlay.blt(type_x, type_y, @typebitmap.bitmap, type_rect)
			type_x += 100
		  end
			imagePositions = []
		if shiny[ind] == true
			imagePositions.push(["Graphics/UI/pluginFeralTamer/shiny", 250, 80])
		    pbDrawImagePositions(overlay3, imagePositions)
		end
		if FeralTamerConfig::RANDOMFORMS.include?(key[ind]) == true
			imagePositions.push(["Graphics/UI/pluginFeralTamer/form", 294, 80])
		    pbDrawImagePositions(overlay3, imagePositions)
		end
		# Draw Base Stats
		base_stats = species_data.base_stats
		maxbase = FeralTamerConfig::CONVERSIONSCREEN_BASESTAT_MAX
		stat_x = 204
		stat_y = 258
		GameData::Stat.each_main do |s|
			overlay2 = @sprites["overlay#{s.id}"].bitmap
			  stat = base_stats[s.id].to_i
			  w = stat
			  w = 1 if w < 1
			  w = ((w / 3).round) * 1.5   # Round to the nearest 2 pixels
			  hpzone = 0
			  hpzone = 1 if stat <= (maxbase / 2).floor
			  hpzone = 2 if stat <= (maxbase / 4).floor
			  hprect = Rect.new(0, hpzone * 8, w, 8)
			  overlay2.blt(stat_x, stat_y, @basestats.bitmap, hprect)
			  stat_y += 12
		end
		overlay3 = @sprites["overlay3"].bitmap
		imagePositions = []
		#draw rate
		  if rate[ind] == 200
			ratezone = 0
		  elsif rate[ind] >= 100
			ratezone = 1
		  else
			ratezone = 2
		  end
		  raterect = Rect.new(0, ratezone * 8, rate[ind], 8)
		  overlay3.blt(0, 320, @ratebar.bitmap, raterect)
		  if rate[ind] == 200
			imagePositions.push(["Graphics/UI/pluginFeralTamer/conv_ready_max", 0, 298])
		  pbDrawImagePositions(overlay3, imagePositions)
		  elsif rate[ind] >= 100
			imagePositions.push(["Graphics/UI/pluginFeralTamer/conv_ready", 0, 298])
		  pbDrawImagePositions(overlay3, imagePositions)
		  end
		#end rate
      cmdwindow.update
      Graphics.update
      Input.update
      pbUpdateSceneMap
	  if FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 2
		@ball = ftConvertBallCheck(rate[ind],true)
	  end
      if first == true
		ret = 0
		break
	  elsif Input.trigger?(Input::BACK)
        ret = -99999
        break
	  elsif Input.trigger?(Input.const_get(FeralTamerConfig::CONVERT_BUTTONS[1])) && FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 3
		ftConvertBallCheck(rate[ind],false)
	  elsif Input.trigger?(Input.const_get(FeralTamerConfig::CONVERT_BUTTONS[0])) && FeralTamerConfig::CONVERT_SHOWHELPMESSAGE[0] == true
			pbCommonEvent(FeralTamerConfig::CONVERT_SHOWHELPMESSAGE[1])
      elsif Input.trigger?(Input::USE) && @pause == false
	    continue = false
		if rate[ind] >= 100
			continue = true
		end
		if (FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 3 || FeralTamerConfig::CONVERSIONSCREEN_BALL_STYLE == 1) && rate[ind] >= 100
			if GameData::Item.try_get(@ball) 
				item = GameData::Item.get(@ball)
				qty = $bag.quantity(item)
				if qty >= 1 && GameData::Item.get(@ball).is_poke_ball?
					continue = true
					$bag.remove(@ball, 1)
				else 
					continue = false
				end
			else
				continue = false
			end
		end
		if continue == true
			@pause = true
			pkmn = Pokemon.new(k, monlevel) 
			pkmn.shiny = s
			pkmn.poke_ball = @ball
			#set random form for relevant mons
			if FeralTamerConfig::RANDOMFORMS.include?(k) 
				formindex = FeralTamerConfig::RANDOMFORMS.find_index(k)
				formrange = FeralTamerConfig::RANDOMFORMS_RANGE[formindex]
				pkmn.form = rand(0..formrange)
			else
				pkmn.form = f
			end
			pkmn.evolutionhistory = [k,pkmn.form,0,"base"]
			#determine held item
			if FeralTamerConfig::HELDITEMS
				if pkmn.wildHoldItems[0]
					citem = pkmn.wildHoldItems[0]
				else
					citem = nil
				end
				if pkmn.wildHoldItems[1]
					ucitem = pkmn.wildHoldItems[1]
				else
					ucitem = nil
				end
				if pkmn.wildHoldItems[2]
					ritem = pkmn.wildHoldItems[2]
				else
					ritem = nil
				end
				if r >= 200
					ratebracket = 4
				elsif r >= 175
					ratebracket = 3
				elsif r >= 150
					ratebracket = 2
				elsif r >= 125
					ratebracket = 1
				else
					ratebracket = 0
				end
				itemchance = FeralTamerConfig::HELDITEMCHANCE[ratebracket]
				itemchanceget = rand(1..100)
				if itemchanceget <= itemchance
					rarechanceget = rand(1..100)
					if rarechanceget <= FeralTamerConfig::HELDITEMRARITY[0] && ritem != nil
						helditem = ritem
					elsif  rarechanceget <= FeralTamerConfig::HELDITEMRARITY[1] && ucitem != nil
						helditem = ucitem
					else
						helditem = citem
					end
					pkmn.item = helditem[0]
				end
			end
			choice = ftConversionAnimation(@ball,pkmn)
			if choice == true
				array = $PokemonGlobal.convertarray
				getdataindex = array.find_index { |dat| dat.include?(key[ind]) && dat.include?(form[ind])}
				getdata = array[getdataindex]
				$PokemonGlobal.convertarray.delete(getdata)
			end
			@pause = false
			break
		else
			pbPlayBuzzerSE
		end
      end
    end
  return ret
  end

	def pbEndScene
		pbFadeOutIn do
			pbDisposeSpriteHash(@sprites)
			@viewport.dispose
		end
	end

  def pbRefresh; end
end

#===============================================================================
#
#===============================================================================
class FeralTamerConvertMenu
  def initialize(scene)
    @scene = scene
  end

  def pbShowMenu
    @scene.pbRefresh
    @scene.pbShowMenu
  end

  def pbShowInfo; end

  def pbStartConvertMenu(first = false)
    if $PokemonGlobal.convertarray == nil
      if $DEBUG
        pbMessage(_INTL("Convert Array has not been set up; please run ftTamerInit"))
      end
      return
    end
	pbFadeOutIn do
		@scene.pbStartScene
		array = $PokemonGlobal.convertarray
		convtext = FeralTamerConfig::CONVERSION_OKTEXT[0] ? FeralTamerConfig::CONVERSION_OKTEXT[1] : "<icon=convOK>"
		commands_list = []
		rate = []
		commands =  []
		key =  []
		form =  []
		shiny =  []
		array.each do |i|
			r = i[1].to_i
			commands.push(i[0].to_s, i[1].to_i,i[2].to_i,i[3])
			if r >= 100
				name = GameData::Species.try_get(i[0]).name
				commands_list.push(convtext+name.to_s)
			else
				name = GameData::Species.try_get(i[0]).name
				commands_list.push(name.to_s)
			end
			rate.push(i[1].to_i)
			key.push(i[0])
			form.push(i[2])
			shiny.push(i[3])
		end
      @scene.pbShowCommands(commands_list,rate,key,true,form,shiny)
	end
    # Show extra info window if relevant
    # Get all commands
    # Main loop
    end_scene = false
    loop do
		array = $PokemonGlobal.convertarray
		commands_list = []
		rate = []
		commands =  []
		key =  []
		form =  []
		shiny =  []
		array.each do |i|
			r = i[1].to_i
			commands.push(i[0].to_s, i[1].to_i,i[2].to_i,i[3])
			if r >= 100
				name = GameData::Species.try_get(i[0]).name
				convtext = FeralTamerConfig::CONVERSION_OKTEXT[0] ? FeralTamerConfig::CONVERSION_OKTEXT[1] : "<icon=convOK>"
				commands_list.push(convtext+name.to_s)
			else
				name = GameData::Species.try_get(i[0]).name
				commands_list.push(name.to_s)
			end
			rate.push(i[1].to_i)
			key.push(i[0])
			form.push(i[2])
			shiny.push(i[3])
		end
      choice = @scene.pbShowCommands(commands_list,rate,key,false,form,shiny)
      if  $PokemonGlobal.convertarray == [] || choice == -99999
        pbPlayCloseMenuSE
        end_scene = true
        break
      end
    end
    @scene.pbEndScene if end_scene
  end
end


#===============================================================================

#===============================================================================
#Digivolution
#===============================================================================

	def ftDigivolveScreen(pkmn,startscreen = 0)
		$game_temp.menu_calling = false
		$game_temp.in_menu = true
		$game_player.straighten
		$game_map.update
		loop do
			scene = FeralTamerDigivolveMenu_scene.new
			screen = FeralTamerDigivolveMenu.new(scene,pkmn)
			state = screen.ftStartDigivolveMenu(startscreen)
			if state == -1
				break
			end
		end
		$game_temp.in_menu = false
	end
	
class FeralTamerDigivolveMenu_scene

	def ftStartScene(pkmn)
		@viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
		@viewport.z = 99999
		@sprites = {}
		@sprites["backgroundlayer"] = IconSprite.new(0, 0, @viewport)
		@sprites["backgroundlayer"].z = 1
		bg = (_INTL("Graphics/UI/pluginFeralTamer/screen_digi"))
		@sprites["backgroundlayer"].setBitmap(bg)
		@sprites["backgroundlayer_camera"] = IconSprite.new(0, 0, @viewport)
		@sprites["backgroundlayer_camera"].z = 0
		@sprites["backgroundlayer_lower"] = IconSprite.new(0, 0, @viewport)
		@sprites["backgroundlayer_lower"].z = 3
		@sprites["pkmnicon"] = PokemonIconSprite.new(pkmn, @viewport)
		@sprites["pkmnicon"].setOffset(PictureOrigin::CENTER)
		@sprites["pkmnicon"].z = 4
		@sprites["pkmnicon"].x = Graphics.width/2
		@sprites["pkmnicon"].y = 28
		@sprites["pkmnicon"].active = true
		if FeralTamerConfig::DEXART_USECUSTOMICONS_EVOLUTION[0]
			@sprites["pkmnicon"].setArtBitmap(FeralTamerConfig::DEXART_USECUSTOMICONS_EVOLUTION[1], pkmn)
		end
		@sprites["pokemon"] = PokemonSprite.new(@viewport)
		@sprites["pokemon"].setOffset(PictureOrigin::TOP_LEFT)
		@sprites["pokemon"].y = 80
		@sprites["pokemon"].z = 2
		@sprites["textlayer"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
		@sprites["textlayer"].z = 4
		@sprites["overlay"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
		@sprites["overlay"].z = 4
		overlay = @sprites["textlayer"].bitmap
		@typebitmap = AnimatedBitmap.new(_INTL("Graphics/UI/Pokedex/types"))
		pbSetSystemFont(overlay)
	    @history = pkmn.evolutionhistory
		  iconindex = 1
		  if FeralTamerConfig::SHOW_EVOHISTORY
			histlength = @history.length
			@history.each do |i|
				if histlength != iconindex
					name = i[0]
					@sprites[name] = PokemonSpeciesIconSprite.new(nil, @viewport)
					iconindex += 1
				end
			end
		  end
		GameData::Stat.each_main do |s|
			@sprites["stats#{s.id}"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
			@sprites["stats#{s.id}"].z = 101
		end
		GameData::Stat.each_main do |s|
			@sprites["currentstats#{s.id}"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
			@sprites["currentstats#{s.id}"].z = 100
		end
		tb = Color.new(230, 230, 230)
		ts = Color.new(72, 72, 72)
		  textPositions = [
		  [_INTL("{1}", pkmn.name), Graphics.width/2,52, :center, tb, ts]
		  ]
		pbDrawTextPositions(overlay, textPositions)
		@sprites["helpwindow"] = Window_AdvancedTextPokemon.newWithSize("", 0, Graphics.height - 48, 32, 48, @viewport)
		@sprites["helpwindow"].setSkin(FeralTamerConfig::EVOLUTION_DESCRIPTIONBOX)
		@sprites["helpwindow"].z = 200
	end

	def ftDigivolveShowCommands( commands,side = 2, pkmn,prelength,postlength,species,form,evocheck,evodetails,ft,method)
	  return -1 if !commands
	  cmdwindow = Window_AdvancedCommandPokemon_Tamer.new(commands)
	  cmdwindow.z = 99999
	  cmdwindow.visible = true
	  cmdwindow.resizeToFit(cmdwindow.commands)
	  cmdwindow.width = 200
	  if cmdwindow.height >= 354
		cmdwindow.height = 354
	  end
	  camera_species_type = nil
	  cmdwidth = cmdwindow.width
	  @species = species
	  pbTamerPosChoiceWindow(cmdwindow, side)
	  @basestatscurrent    = AnimatedBitmap.new("Graphics/UI/pluginFeralTamer/basestats_shadow")
      @basestats    = AnimatedBitmap.new("Graphics/UI/pluginFeralTamer/basestats")
	  overlay = @sprites["overlay"].bitmap
	  if side == 1
		cmdwindow.setSkin(FeralTamerConfig::EVOLUTION_WINDOWSKIN_DEVO)
		bg = (_INTL("Graphics/UI/pluginFeralTamer/screen_digi_pre"))
		@sprites["backgroundlayer"].setBitmap(bg)
		@sprites["pokemon"].x = (Graphics.width - 200)
		bg = (_INTL("Graphics/UI/pluginFeralTamer/screen_digi_pre_lower"))
		@sprites["backgroundlayer_lower"].setBitmap(bg)
	  elsif side == 2
		cmdwindow.setSkin(FeralTamerConfig::EVOLUTION_WINDOWSKIN_EVO)
		bg = (_INTL("Graphics/UI/pluginFeralTamer/screen_digi_post"))
		@sprites["backgroundlayer"].setBitmap(bg)
		@sprites["pokemon"].x = (200-128)
		bg = (_INTL("Graphics/UI/pluginFeralTamer/screen_digi_post_lower"))
		@sprites["backgroundlayer_lower"].setBitmap(bg)
	  end
	  iconx = (Graphics.width/2)
	  iconindex = 0
	  if FeralTamerConfig::SHOW_EVOHISTORY
		histlength = @history.length
		histlength -= 1
		@history.each do |i|
			if histlength != iconindex
				name = i[0]
				@sprites[name].dispose
				iconindex += 1
			end
		end
		iconindex = 0
		@history.each do |i|
			if histlength != iconindex
				name = i[0]
				form = i[1]
				@sprites[name] = PokemonIconSprite.new(nil, @viewport)
				imagepkmn = Pokemon.new(i[0], 1)
				imagepkmn.form = i[1]
				imagepkmn.gender = pkmn.gender
				imagepkmn.shiny = pkmn.shiny?
				if FeralTamerConfig::DEXART_USECUSTOMICONS_EVOLUTION[0]
					@sprites[name].setArtBitmap(FeralTamerConfig::DEXART_USECUSTOMICONS_EVOLUTION[1], imagepkmn)
				else
					@sprites[name].pokemon = imagepkmn
				end
				@sprites[name].y = 28
				@sprites[name].z = 4
				if FeralTamerConfig::FADE_EVOHISTORY[0] == true
					faderate = FeralTamerConfig::FADE_EVOHISTORY[1] 
					maxfade = FeralTamerConfig::FADE_EVOHISTORY[2] 
					@sprites[name].opacity = maxfade / (faderate * (histlength - iconindex))
				end
				@sprites[name].setOffset(PictureOrigin::CENTER)
				if side == 2
					@sprites[name].x = iconx - (52 * (histlength - iconindex))
				else
					@sprites[name].x = iconx + (52 * (histlength - iconindex))
				end
				iconindex += 1
			end
		end
	  end
	  cmdwindow.index = 0
	  command = 0
	  loop do
		#draw camera 
		if FeralTamerConfig::EVOLUTION_CAMERASUBFOLDER >= 1
			folder = _INTL("Graphics/UI/pluginFeralCamera/feraltamer_evolution/camera")
		else
			folder = _INTL("Graphics/UI/pluginFeralCamera/camera")
		end
		folder2 = _INTL("Graphics/UI/pluginFeralCamera/camera")
		if (pkmn.types[0] == GameData::Species.get_species_form(species[cmdwindow.index],form[cmdwindow.index]).types[0]) && (pkmn.types[1] != GameData::Species.get_species_form(species[cmdwindow.index],form[cmdwindow.index]).types[1]) && pkmn.species == species[cmdwindow.index]
			camera_species_type = GameData::Species.get_species_form(species[cmdwindow.index],form[cmdwindow.index]).types[1]
				#tries to find a unique type combo to show the image for when form changing.
		elsif FeralTamerConfig::CAMERA_FORCESECONDTYPE.include?(species[cmdwindow.index])
			camera_species_type = GameData::Species.get_species_form(species[cmdwindow.index],form[cmdwindow.index]).types[1]
		else
			camera_species_type = GameData::Species.get_species_form(species[cmdwindow.index],form[cmdwindow.index]).types[0]
		end
		  form_const = _INTL(species[cmdwindow.index].to_s+"_"+form[cmdwindow.index].to_s)
		if pbResolveBitmap(folder+"_" + form_const)
			camera_species_type = form_const
		elsif pbResolveBitmap(folder+"_" + species[cmdwindow.index].to_s)
			camera_species_type = species[cmdwindow.index].to_s
		end
		if camera_species_type == nil
			camera_species_type = GameData::Species.get_species_form(species[cmdwindow.index],form[cmdwindow.index]).types[0]
		end
		bg = (_INTL(folder))
		if pbResolveBitmap(folder+"_" + camera_species_type.to_s)
			bg = (_INTL(folder+"_" + camera_species_type.to_s))
		elsif pbResolveBitmap(folder2+"_" + camera_species_type.to_s) && FeralTamerConfig::EVOLUTION_CAMERASUBFOLDER == 2
			bg = (_INTL(folder2+"_" + camera_species_type.to_s))
		elsif !pbResolveBitmap(_INTL(folder)) && FeralTamerConfig::EVOLUTION_CAMERASUBFOLDER == 2
			bg = (_INTL(folder2))
		end
		@sprites["backgroundlayer_camera"].setBitmap(bg)
		#draw sprites
		f = form[cmdwindow.index]
		overlay.clear
		if FeralTamerConfig::DEXART_USECUSTOMPOKEMON_EVOLUTION[0]
			@sprites["pokemon"].setArtBitmap(FeralTamerConfig::DEXART_USECUSTOMPOKEMON_EVOLUTION[1],species[cmdwindow.index],pkmn.gender,f,pkmn.shiny?,false)
		else
			@sprites["pokemon"].setSpeciesBitmap(species[cmdwindow.index],pkmn.gender,f,pkmn.shiny?)
		end
		was_owned = $player.owned?(species[cmdwindow.index])
		if !was_owned
			@sprites["pokemon"].setPokemonBitmapToneTamer(-250,-250,-250,-250)
		else
			@sprites["pokemon"].setPokemonBitmapToneTamer(0,0,0,0)
		end
		#draw stats
		base_stats = GameData::Species.try_get(pkmn.species).base_stats
		maxbase = FeralTamerConfig::EVOLUTIONSCREEN_MAXSTAT
		if side == 1
			stat_x = (Graphics.width - 100)
		else
			stat_x = 102
		end
		stat_y = 252
		GameData::Stat.each_main do |s|
			overlay2 = @sprites["currentstats#{s.id}"].bitmap
			overlay2.clear
			stat = base_stats[s.id].to_i
			w = stat
			w = 1 if w < 1
			w = ((w.to_f * (200.to_f/maxbase.to_f)).round)   # Round to the nearest 2 pixels
			w = w.to_i
			if side == 1
				adj = w
			else
				adj = 0
			end
			zone = 0
			zone = 1 if stat <= (maxbase / 2).floor
			zone = 2 if stat <= (maxbase / 4).floor
			rect = Rect.new(0, zone * 8, w, 8)
			overlay2.blt(stat_x - adj, stat_y, @basestatscurrent.bitmap, rect)
			stat_y += 16
		end
		base_stats = GameData::Species.get_species_form(species[cmdwindow.index],f).base_stats
		maxbase = FeralTamerConfig::EVOLUTIONSCREEN_MAXSTAT
		if side == 1
			stat_x = (Graphics.width - 100)
		else
			stat_x = 102
		end
		stat_y = 256
		GameData::Stat.each_main do |s|
			overlay2 = @sprites["stats#{s.id}"].bitmap
			overlay2.clear
			stat = base_stats[s.id].to_i
			w = stat
			w = 1 if w < 1
			w = ((w.to_f * (200.to_f/maxbase.to_f)).round)    # Round to the nearest 2 pixels
			w = w.to_i
			if side == 1
				adj = w
			else
				adj = 0
			end
			zone = 0
			zone = 1 if stat <= (maxbase / 2).floor
			zone = 2 if stat <= (maxbase / 4).floor
			rect = Rect.new(0, zone * 8, w, 8)
			overlay2.blt(stat_x - adj, stat_y, @basestats.bitmap, rect)
			stat_y += 16
		end
		#draw types
		species_data = pkmn
		if side == 1
			type_x = Graphics.width - 98 - 98
		else
			type_x = 2
		end
		type_y = 16
		if FeralTamerConfig::SHOW_EVOHISTORY
			type_y = 194
		end
		species_data.types.each_with_index do |type, i|  
			type_number = GameData::Type.get(type).icon_position
			type_rect = Rect.new(0, type_number * 32, 96, 32)
			overlay.blt(type_x, type_y, @typebitmap.bitmap, type_rect)
			type_x += 98
		end
		species_data = GameData::Species.get_species_form(species[cmdwindow.index],form[cmdwindow.index])
		if side == 1
			type_x = Graphics.width - 98 
		else
			type_x = 2
		end
		type_y = 254
		species_data.types.each_with_index do |type, i|  
			type_number = GameData::Type.get(type).icon_position
			type_rect = Rect.new(0, type_number * 32, 96, 32)
			overlay.blt(type_x, type_y, @typebitmap.bitmap, type_rect)
			type_y += 34
		end
		if evocheck[cmdwindow.index]  == true
			text = _INTL("<icon=evoOK>" + " " +	evodetails[cmdwindow.index].to_s )
		else 
			text = _INTL("<icon=evoNO>" + " " +	evodetails[cmdwindow.index].to_s  )
		end
			@sprites["helpwindow"].letterbyletter     = false
			@sprites["helpwindow"].width = Graphics.width
			@sprites["helpwindow"].height = 72
			@sprites["helpwindow"].text    = text
			@sprites["helpwindow"].resizeToFit(text)
			@sprites["helpwindow"].visible = true
		Graphics.update
		Input.update
		cmdwindow.update
		yield if block_given?
		if ft
			command = -4
			break
		elsif Input.trigger?(Input::BACK)
			command = -1
			pbPlayCloseMenuSE
			break
		elsif Input.trigger?(Input::USE) && evocheck[cmdwindow.index]  == true
			continue = true
			methodcheck = method[cmdwindow.index]
			if pkmn.fused && methodcheck[0].to_sym == :FusionEvoOnly
				fusionA = pkmn.name
				fusionB = pkmn.fused.name
				fusionC = pkmn.fused.fused.name.to_s.downcase.capitalize
				message = (_INTL("{1} is already made from {2} and {3}. If you continue, {2} will be destroyed forever. This may prevent future devolution. Are you certain?",fusionA,fusionB,fusionC))
				continue = ftConfirmMessageTamer(message,"No","Yes")
			end
			if continue == true
			  command = cmdwindow.index
			  break
			end
		elsif Input.trigger?(Input::USE) && evocheck[cmdwindow.index]  == false
			pbPlayBuzzerSE
		elsif Input.trigger?(Input.const_get(FeralTamerConfig::EVO_BUTTONS[0])) && FeralTamerConfig::EVOLUTION_SHOWHELPMESSAGE[0] == true 
			pbCommonEvent(FeralTamerConfig::EVOLUTION_SHOWHELPMESSAGE[1])
		elsif Input.trigger?(Input.const_get(FeralTamerConfig::EVO_BUTTONS[1])) && side == 2 && prelength > 0 && ( ( FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 1 || FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 3 || FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 4) || (FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 2 && $game_switches[FeralTamerConfig::DEVOLUTION_ALLOWED[1]] == true) )
			command = -2
			break
		elsif Input.trigger?(Input.const_get(FeralTamerConfig::EVO_BUTTONS[2])) && side == 1 && postlength > 0 
			command = -3
			break
		end
		pbUpdateSceneMap
	  end
	  ret = command
	  cmdwindow.dispose
	  Input.update
	  return ret
	end
	
	def ftEndScene
		pbTamerFadeOutInUglyHack do
			@viewport.dispose
		end
	end
end

class FeralTamerDigivolveMenu
  def initialize(scene,pkmn)
	duration = 0.4   # In seconds
	col = Color.new(0, 0, 0, 0)
	@viewportfadehack = Viewport.new(0, 0, Graphics.width, Graphics.height)
	@viewportfadehack.z = 99999999
	timer_start = System.uptime
	loop do
	col.set(0, 0, 0, lerp(0, 255, duration, timer_start, System.uptime))
	@viewportfadehack.color = col
	Graphics.update
	Input.update
	break if col.alpha == 255
	end
	pbPushFade
	begin
	val = 0
	val = yield if block_given?
	ensure
	pbPopFade
	end
	if pkmn.evolutionhistory == nil
		pkmn.evolutionhistory = [[pkmn.species,0,"base"]]
	end
    @scene = scene
	@option = 0
	@pkmn = pkmn
	@firsttime = true
	@scene.ftStartScene(@pkmn)
  end
  
  def endFade			
	timer_start = System.uptime
	loop do
		duration = 0.4   # In seconds
		col = Color.new(0, 0, 0, 0)
		col.set(0, 0, 0, lerp(255, 0, duration, timer_start, System.uptime))
		@viewportfadehack.color = col
		Graphics.update
		Input.update
		break if col.alpha == 0
	end
	@viewportfadehack.dispose

  end
  
  def ftStartDigivolveMenu(option = 0)
		@option = option
		species_data = @pkmn.species
		precommands = ftPreEvo(@pkmn)
		if FeralTamerConfig::EVO_SORT == true
			a = precommands
			a = a.sort { |a,b,c,d| a[0]<=>b[0]}
			precommands = a
		end
		postcommands =  ftPostEvo(@pkmn)
		if FeralTamerConfig::EVO_SORT == true
			a = postcommands
			a = a.sort { |a,b,c,d| a[0]<=>b[0]}
			postcommands = a
		end
		prelength = precommands.length
		postlength = postcommands.length
		prevomethods = FeralTamerConfig::DEVOLVE_STYLE
		@commands = []
		@species = []
		@form = []
		@evocheck = []
		@evodetails = []
		@evomethod = []
	loop do
		if Input.trigger?(Input::BACK)
			@option = -1
		elsif (Input.trigger?(Input.const_get(FeralTamerConfig::EVO_BUTTONS[1])) && ( ( FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 1 || FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 3 || FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 4) || (FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 2 && $game_switches[FeralTamerConfig::DEVOLUTION_ALLOWED[1]] == true) ) || @option == 1 ) && prelength > 0 
			@commands = []
			@species = []
			@form = []
			@evocheck = []
			@evodetails = []
			@evomethod = []
			@option = 1
			precommands.each do |i|
				evoltext = FeralTamerConfig::EVOLUTION_OKTEXT[0] ? FeralTamerConfig::EVOLUTION_OKTEXT[1] : "<icon=evoOK_menu>"
				@newspecies = GameData::Species.get(i[0])
				@form.push( i[3] )
				was_owned = $player.owned?(@newspecies)
				@species.push(@newspecies.id.to_sym)
				prevocheck = false
				if @pkmn.fused && ftPreEvoFusionCheck(@pkmn) > 0
					if @pkmn.level < FeralTamerConfig::DEVOLUTION_PENALTY[2] && FeralTamerConfig::DEVOLUTION_PENALTY[3] == true && FeralTamerConfig::DEVOLUTION_PENALTY[0] != 0
						prevocheck = false
					else
						prevocheck = true
					end
					@evocheck.push(ftEvolutionHandler(@pkmn,"FusionDevoOnly",i[2],0,@newspecies))
					@evodetails.push(ftEvolutionHandler(@pkmn,"FusionDevoOnly",i[2],1,@newspecies))
					@evomethod.push(["FusionDevoOnly",i[0]])
				else
					prevomethods.each do |i|
						if @pkmn.level < FeralTamerConfig::DEVOLUTION_PENALTY[2] && FeralTamerConfig::DEVOLUTION_PENALTY[0] != 0
							prevocheck = false
						elsif ftEvolutionHandler(@pkmn,i[0],i[1],0,@newspecies) == true
							@evocheck.push(ftEvolutionHandler(@pkmn,i[0],i[1],0,@newspecies))
							@evodetails.push(ftEvolutionHandler(@pkmn,i[0],i[1],1,@newspecies))
							@evomethod.push([i[0],i[1]])
							prevocheck = true
							break
						else 
							prevocheck = false
						end
					end
				end
				if prevocheck == false && @pkmn.level < FeralTamerConfig::DEVOLUTION_PENALTY[2]  && FeralTamerConfig::DEVOLUTION_PENALTY[0] != 0
					@evocheck.push(false)
					prevofallback = [:CannotDevolve,0]
					@evodetails.push(ftEvolutionHandler(@pkmn,prevofallback[0],prevofallback[1],1,@newspecies))
					@evomethod.push([prevofallback[0],prevofallback[1]])
				elsif prevocheck == false
					@evocheck.push(false)
					prevofallback = prevomethods[0]
					@evodetails.push(ftEvolutionHandler(@pkmn,prevofallback[0],prevofallback[1],1,@newspecies))
					@evomethod.push([prevofallback[0],prevofallback[1]])
				end
				if was_owned && prevocheck
					@commands.push(evoltext+@newspecies.name)
				elsif was_owned 
					@commands.push(@newspecies.name)
				elsif prevocheck
					@commands.push(evoltext+"???")
				else 
					@commands.push("???")
				end
			end
		elsif Input.trigger?(Input.const_get(FeralTamerConfig::EVO_BUTTONS[2]))|| @option == 2 && postlength > 0
			@commands = []
			@species = []
			@form = []
			@evocheck = []
			@evodetails = []
			@evomethod = []
			@option = 2
			postcommands.each do |i|
				formtext = FeralTamerConfig::EVOLUTION_OKTEXT[0] ? FeralTamerConfig::EVOLUTION_OKTEXT[2] : "<icon=evoOK_form>"
				formnotext = FeralTamerConfig::EVOLUTION_OKTEXT[0] ? FeralTamerConfig::EVOLUTION_OKTEXT[3] : "<icon=evoNO_form>"
				menutext = FeralTamerConfig::EVOLUTION_OKTEXT[0] ? FeralTamerConfig::EVOLUTION_OKTEXT[1] : "<icon=evoOK_menu>"
				@newspecies = GameData::Species.get(i[0])
				@form.push( i[3] )
				was_owned = $player.owned?(@newspecies)
				@evocheck.push(ftEvolutionHandler(@pkmn,i[1],i[2],0,@newspecies))
				currentevocheck = ftEvolutionHandler(@pkmn,i[1],i[2],0,@newspecies)
				if (FeralTamerConfig::FORMNAME_ALWAYS.include?(@newspecies.id.to_sym) && i[3] != 0 )
					formname = GameData::Species.get_species_form(@newspecies.id.to_sym,i[3]).form_name
					if currentevocheck
						@commands.push(_INTL(formtext+formname))
					else
						@commands.push(_INTL(formnotext+formname))
					end
				elsif @newspecies == GameData::Species.get(@pkmn.species)
					formname = GameData::Species.get_species_form(@pkmn.species.to_sym,i[3]).form_name
					if currentevocheck
						@commands.push(_INTL(formtext+formname))
					else
						@commands.push(_INTL(formnotext+formname))
					end
				elsif was_owned && i[3] != 0
					formname = GameData::Species.get_species_form(@newspecies,i[3]).form_name
					specname = GameData::Species.get(i[0]).name 
					if FeralTamerConfig::DIRECTFORM_NAMESTYLE == 0
						if currentevocheck
							@commands.push(_INTL(menutextspecname))
						else
							@commands.push(_INTL(specname))
						end
					elsif FeralTamerConfig::DIRECTFORM_NAMESTYLE == 1
						if currentevocheck
							@commands.push(_INTL(menutextformname))
						else
							@commands.push(_INTL(formname))
						end
					elsif FeralTamerConfig::DIRECTFORM_NAMESTYLE == 2
						name = _INTL(specname +" ("+formname+")")
						if currentevocheck
							@commands.push(_INTL(menutextname))
						else
							@commands.push(_INTL(name))
						end
					elsif FeralTamerConfig::DIRECTFORM_NAMESTYLE == 3
						name = _INTL(formname+" "+specname)
						if currentevocheck
							@commands.push(_INTL(menutextname))
						else
							@commands.push(_INTL(name))
						end
					end
				elsif was_owned 
					if currentevocheck
						@commands.push(_INTL(menutext+@newspecies.name))
					else
						@commands.push(_INTL(@newspecies.name))
					end
				else 
					if currentevocheck
						@commands.push(_INTL(menutext+"???"))
					else
						@commands.push(_INTL("???"))
					end
				end
				@species.push(@newspecies.id)
				@evodetails.push(ftEvolutionHandler(@pkmn,i[1],i[2],1,@newspecies))
				@evomethod.push([i[1],i[2]])
			end
		end
		if @option == 1 || @option == 2
			choice = @scene.ftDigivolveShowCommands(@commands,@option,@pkmn,prelength,postlength,@species,@form,@evocheck,@evodetails,@firsttime,@evomethod)
		elsif @option == -1
			break
		end
		if choice == -2
			@option = 1
		elsif choice == -3
			@option = 2
		elsif choice == -1
			@scene.ftEndScene
			break
		elsif choice == -4
			endFade
			@firsttime = false
		else
			pbFadeOutIn do
			  $game_system.bgm_memorize
			  $game_system.bgs_memorize
			  methoddetails = @evomethod[choice]
			  @evo = DigivolutionScene.new
			  @evo.pbStartScreen(@pkmn, @species[choice],@form[choice],methoddetails[0],methoddetails[1],@option)
			  evol = @evo.pbEvolution(true)
			  @evo.pbEndScreen
			  $game_system.bgm_restore
			  $game_system.bgs_restore
			  @scene.ftEndScene
			end
			@firsttime = false
			Graphics.update
			Input.update
			@commands = []
			@species = []
			@form = []
			@evocheck = []
			@evodetails = []
			@evomethod = []
		    break
		end
	end
	return -1
  end
  
end


MenuHandlers.add(:pokemon_debug_menu, :evohistory_menu, {
  "name"   => _INTL("Evolution..."),
  "parent" => :main
})


MenuHandlers.add(:pokemon_debug_menu, :evohistory, {
  "name"   => _INTL("Show Evolution History"),
  "parent" => :evohistory_menu,
  "effect" => proc { |pkmn|
	if pkmn.evolutionhistory == nil
		pkmn.evolutionhistory = [[pkmn.species,pkmn.form,0,"base"]]
	end
   pbMessage(_INTL("Format species, form, style, method. Styles are 0 = base form, -1 = devolved, 1 = evolved, 2 = fused. {1}",pkmn.evolutionhistory))
  }
})


MenuHandlers.add(:pokemon_debug_menu, :resetevohistory, {
  "name"   => _INTL("Reset Evolution History"),
  "parent" => :evohistory_menu,
  "effect" => proc { |pkmn|
    pkmn.evolutionhistory = [[pkmn.species,pkmn.form,0,"base"]]
  }
})
