#===============================================================================
# *** FERAL TAMER - CONVERT SCREEN - UNDERLYING CODE ***
#===============================================================================



class PokemonGlobalMetadata
    attr_accessor :convertarray
end

class Pokemon
    attr_accessor :evolutionhistory
end

class GameStats
    attr_accessor :timesconverted
    attr_accessor :timesfused
    attr_accessor :timesdevolved
    attr_accessor :timesevolved
    attr_accessor :devolutionlostxp
    attr_accessor :lastconversion
    attr_accessor :lastevolution
    attr_accessor :lastdevolution
    attr_accessor :lastfusion
    attr_accessor :firstconversion
    attr_accessor :firstevolution
    attr_accessor :firstdevolution
    attr_accessor :firstfusion
end

def ftInitTamer
	$PokemonGlobal.convertarray = []
	$stats.timesfused = 0
	$stats.timesconverted = 0
	$stats.timesdevolved = 0
	$stats.timesevolved = 0
	$stats.devolutionlostxp = 0
    $stats.lastconversion = "None"
    $stats.lastevolution = "None"
    $stats.lastdevolution = "None"
    $stats.lastfusion = "None"
    $stats.firstconversion = "None"
    $stats.firstevolution = "None"
    $stats.firstdevolution = "None"
    $stats.firstfusion = "None"
end

def ftConvertCheck(battler,type, wild = false,form = 0, shiny = false)
		if wild == true
		  ftConvertEffect(battler,type, true,form,shiny)		
		elsif opposes?(battler)  		
		  ftConvertEffect(battler,type,false)		
		  if !@convertscanned.include?(battler.pokemonIndex)
			@convertscanned.push(battler.pokemonIndex)			
		  end
		end													
end

def ftConvertEffect(battler,type,wild = false,form = 0, shiny = false)
	continue = true
	spec = battler
	index = "none"
	rate = FeralTamerConfig::CONVERTRATE_BASE
	if wild == false
		spec = battler.species
		index = battler.pokemonIndex
		form = battler.form
		shiny = battler.shiny?
	end
	if FeralTamerConfig::CONVERTRATE_MODIFIER_SHINY[0] && shiny == true
		rate = (rate *  FeralTamerConfig::CONVERTRATE_MODIFIER_SHINY[1])
	end
	skipswitch = FeralTamerConfig::CONVERT_TOGGLE_GAMESWITCH
	if FeralTamerConfig::CONVERTRATE_MODIFIER_VARIABLE[0]
		ratemodifier = FeralTamerConfig::CONVERTRATE_MODIFIER_VARIABLE[1]
		ratemodifier = $game_variables[ratemodifier]
		rate += ratemodifier
	end
	flags = FeralTamerConfig::CONVERTRATE_MODIFIER_FLAGS
	flagindex = 0
	flags.each do |i|
		flagrate = FeralTamerConfig::CONVERTRATE_MODIFIER_RATES
		if GameData::Species.get(spec).has_flag?(i)
			rate += flagrate[flagindex]
		end
		flagindex += 1
	end
	if rate < 0
		rate = 0
	elsif rate > 200
		rate = 200
	end
	if $game_switches[skipswitch] == true
		continue = false
	elsif type == 0 && FeralTamerConfig::CONVERT_STYLE == 1
		continue = false
	elsif type == 1 && FeralTamerConfig::CONVERT_STYLE == 0
		continue = false
	elsif @convertscanned.include?(index)
		continue = false
	elsif GameData::Species.get(spec).mega_stone != nil
		continue = false
	elsif GameData::Species.get(spec).has_flag?("NoConvert")
		continue = false
	end
	if FeralTamerConfig::IGNOREFORMS.include?(spec) || FeralTamerConfig::RANDOMFORMS.include?(spec) 
		form = 0
	end
	if continue == true
		push = false
		array = $PokemonGlobal.convertarray
		getdataindex = array.find_index { |dat| dat.include?(spec) &&  dat.include?(form)}
		if getdataindex
			getdata = []
			getdata = array[getdataindex]
			oldrate = getdata[1]
			if oldrate >= 200
				rate = 0
			end
			rate = oldrate + rate
			if getdata[3] == true
				shiny = true
			end
			$PokemonGlobal.convertarray.delete(getdata)
			push = true
		else
			push = true
		end
		if push == true
			$PokemonGlobal.convertarray.push([spec,rate,form,shiny])
			if rate != 0
				ftShowConversionSplash(spec,rate,form,shiny)
			end
		end
	end
end

def ftShowConversionSplash(spec,rate,form,shiny)
		@viewportabil = Viewport.new(0, 0, Graphics.width, Graphics.height)
		@viewportabil.z = 9999999
		@sprites = {}
		@abilimage    = IconSprite.new(0,0,@viewportabil)
		@sprites["pkmnicon"] = PokemonSpeciesIconSprite.new(nil, @viewportabil)
		if rate >= 200
			@abilimage.name    = "Graphics/UI/pluginFeralTamer/convert_bar_max"
		elsif rate >= 100
			@abilimage.name    = "Graphics/UI/pluginFeralTamer/convert_bar_full"
		else
			@abilimage.name    = "Graphics/UI/pluginFeralTamer/convert_bar"
		end
		@sprites["textlayer"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewportabil)
		@sprites["textlayer"].z = 9999
		specdata = spec.to_sym
		@sprites["pkmnicon"].pbSetParams(specdata, 0, form, shiny)
		@sprites["pkmnicon"].x = (FeralTamerConfig::SHOWRATE_X - 70)
		@sprites["pkmnicon"].y = (FeralTamerConfig::SHOWRATE_Y - 26)
		pkmnicon = @sprites["pkmnicon"]
		pbSetSystemFont(@sprites["textlayer"].bitmap)
		baseColor   = Color.new(210, 210, 210)
		shadowColor = Color.new(75,75,75)
		textlayer = @sprites["textlayer"]
		textlayerb = textlayer.bitmap
		pbSetSystemFont(textlayer.bitmap)
		@sprites["textlayer"].x += 256
		@abilimage.x += 256
		@sprites["pkmnicon"].x += 256
		  textPositions = [
		  [_INTL("{1}%",rate), FeralTamerConfig::SHOWRATE_X,FeralTamerConfig::SHOWRATE_Y, :left, baseColor, shadowColor]
		  ]
		pbDrawTextPositions(textlayerb, textPositions)
		waittime = FeralTamerConfig::RATESHOWTIME
		poptime = (FeralTamerConfig::RATEPOPTIME)/64
		16.times do 
			@abilimage.x -= 16
			textlayer.x -= 16
			pkmnicon.x -= 16
			pbWait(poptime)
		end
		if rate >= 200
			filename = FeralTamerConfig::CONVERSION_BATTLE_SE_0
		elsif rate >= 100
			filename = FeralTamerConfig::CONVERSION_BATTLE_SE_100
		else
			filename = FeralTamerConfig::CONVERSION_BATTLE_SE_200
		end
		pbSEPlay(RPG::AudioFile.new(filename, 90, 100)) rescue nil
		pbWait(waittime)
		16.times do 
			@abilimage.x += 16
			textlayer.x += 16
			pkmnicon.x += 16
			pbWait(poptime)
		end
		@viewportabil.dispose
end

def ftTamerConvertManualAdd(mon,rate = 0,form = 0,shiny = false)
	$PokemonGlobal.convertarray = [] if $PokemonGlobal.convertarray == nil
	array = $PokemonGlobal.convertarray
	getdataindex = array.find_index { |dat| dat.include?(mon) && dat.include?(form)}
	if getdataindex
		getdata = array[getdataindex]
		shiny = getdata[3]
		oldrate = getdata[1]
		if rate + oldrate >= 200
			rate = 200
		else
			rate = oldrate + rate
		end
		if getdata[3] == true
			shiny = true
		end
		$PokemonGlobal.convertarray.delete(getdata)
	end
	$PokemonGlobal.convertarray.push([mon,rate,form,shiny])
end

def ftDebugTamerRateMax
	array = $PokemonGlobal.convertarray
	array.each do |a|
		if a[1] > 200
			k = a[0]
			r = a[1]	
			f = a[2]
			s = a[3]
			arrslot = [k,r,f,s]
			$PokemonGlobal.convertarray.delete(arrslot)
			arrslot = [k,200,f,s]
			$PokemonGlobal.convertarray.push(arrslot)
		end
	end
end

def ftTamerConvertManualClear(mon,form)
	array = $PokemonGlobal.convertarray
	getdataindex = array.find_index { |dat| dat.include?(mon) && dat.include?(form)}
	if getdataindex
		getdata = array[getdataindex]
		$PokemonGlobal.convertarray.delete(getdata)
	end
end

def ftTamerDebugClearConvertArray
	$PokemonGlobal.convertarray = []
end

def ftTamerDebugPrintConvertArray
	pbMessage(_INTL("{1}",$PokemonGlobal.convertarray))
end

def ftDebugCheckPokemonLevels
	high = ftTamerGetHighestLevel
	avg = (pbBalancedLevel($player.pokemon_party) - 2)
	pbMessage(_INTL("Highest: {1}. Balanced: {2}",high,avg))
end

class Battle
  	def ftConvertTrainerGet(sent)
		case sent.length
			when 1									
				mons = [0] 											
			when 2									
				mons = [0,1] 										
			when 3		
				mons = [0,1,2] 																
			end
			mons.each do |i| 								
			  battler = @battlers[sent[i]]
			  ftConvertCheck(battler,1)							
		end 		
	end

	def ftConvertWildGet(foeParty)
		  case foeParty.length
		  when 1
			mons = [0] 											
		  when 2
			mons = [0,1] 										
		  when 3
			mons = [0,1,2] 										
		  end
		  index = 0
		  mons.each do |i| 					
			  form = 0
			  shiny = false
			  if foeParty[i].shiny? == true
				shiny = true
			  elsif foeParty[i].super_shiny?
				shiny = true
			  end
			  if foeParty[i].form != 0
			    form = foeParty[i].form
			  end
			  ftConvertCheck(foeParty[i].species,0,true,form,shiny)	
			  index += 1
		  end 												
	end		
end