#===============================================================================
# *** FERAL TAMER - EVOLUTION HANDLER ***
# This is the long evolution handler used to process the evolution screen.
# This is used as a single source of validation rather than the individual methods that exist by default. You must still add evolution handlers so that the PBS file compiles correctly, however the pass-through method is not required and is processed here instead.
#===============================================================================

def ftEvolutionHandler(pkmn,method,data,pass,evomon)
	#pass is 0 (checking if it can evolve) or 1 (returning a description of the method). Pass 2 is used also, exclusively for 'complex' methods to check what kind of check was performed. Right now, only the Eevee methods use this.
	outcome = false
		#basic flow is: default outcome is false / cannot evolve. if the requirement is met, outcome is true / can evolve. However, if pass is set to 1, this handler instead returns a description of the evolution method itself. If pass is set to 2, the type of success is measured instead.
	method = method.to_s #YEAH I KNOW, I JUST PREFER HANDLING STRINGS
	vowels = ["A","E","I","O","U"] #incredibly lazy preposition checker
	initial_vowel = vowels.include?(data.to_s.first) ? true : false 
	data_preposition = initial_vowel ? "an" : "a" #if you're doing full sentences, using this in your text give you e.g. "an Ice Stone" and "a Fire Stone" automatically.
	if method == "Level"
		if pass == 1
			return (_INTL("<icon=evoLV> {1}.",data))
		elsif pkmn.level >= data 
			outcome = true
		end
	elsif method == "LevelMale"
		if pass == 1
			return (_INTL("<icon=Male> <icon=evoLV> {1}.",data))
		elsif pkmn.level >= data && pkmn.gender == 0 
			outcome = true
		end
	elsif method == "LevelFemale"
		if pass == 1
			return (_INTL("<icon=Female> <icon=evoLV> {1}.",data))
		elsif pkmn.level >= data && pkmn.gender == 1 
			outcome = true
		end
	elsif method == "LevelCoins"
		if pass == 1
			return (_INTL("Evolves with {1} coins.",data))
		elsif $player.coins >= data
			outcome = true
		end
	elsif method == "LevelDay"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoTime> Daytime.",data))
		elsif pkmn.level >= data && PBDayNight.isDay?
			outcome = true
		end
	elsif method == "LevelNight"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoTime> Night.",data))
		elsif pkmn.level >= data && PBDayNight.isNight?
			outcome = true
		end
	elsif method == "LevelMorning"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoTime> Mornings.",data))
		elsif pkmn.level >= data && PBDayNight.isMorning? 
			outcome = true
		end
	elsif method == "LevelAfternoon"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoTime> Afternoons.",data))
		elsif pkmn.level >= data && PBDayNight.isAfternoon? 
			outcome = true
		end
	elsif method == "LevelEvening"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoTime> Evenings.",data))
		elsif pkmn.level >= data && PBDayNight.isEvening? 
			outcome = true
		end
	elsif method == "LevelNoWeather"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoWeather> Neutral weather.",data))
		elsif pkmn.level >= data && $game_screen.weather_type == :None
			outcome = true
		end
	elsif method == "LevelSun"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoWeather> Sunny weather.",data))
		elsif pkmn.level >= data && GameData::Weather.get($game_screen.weather_type).category == :Sun 
			outcome = true
		end
	elsif method == "LevelRain"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoWeather> Wet weather.",data))
		elsif pkmn.level >= data && ( GameData::Weather.get($game_screen.weather_type).category == :Rain || GameData::Weather.get($game_screen.weather_type).category == :Fog) 
			outcome = true
		end
	elsif method == "LevelSnow"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoWeather> Cold weather.",data))
		elsif pkmn.level >= data && GameData::Weather.get($game_screen.weather_type).category == :Hail
			outcome = true
		end
	elsif method == "LevelSandstorm"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoWeather> Sandstorms.",data))
		elsif pkmn.level >= data && GameData::Weather.get($game_screen.weather_type).category == :Sandstorm 
			outcome = true
		end
	elsif method == "LevelCycling"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} while Cycling.",data))
		elsif pkmn.level >= data && $PokemonGlobal.bicycle == true 
			outcome = true
		end
	elsif method == "LevelSurfing"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} while Surfing.",data))
		elsif pkmn.level >= data && $PokemonGlobal.surfing == true 
			outcome = true
		end
	elsif method == "LevelDiving"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} while Diving.",data))
		elsif pkmn.level >= data && $PokemonGlobal.diving == true 
			outcome = true
		end
	elsif method == "LevelDarkness"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} in dark areas.",data))
		elsif pkmn.level >= data && $game_map.metadata&.dark_map
			outcome = true
		end
	elsif method == "LevelDarkInParty"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoMon> <icon=typesDARK> ",data))
		elsif pkmn.level >= data && $player.has_pokemon_of_type?(:DARK)
			outcome = true
		end
		#Exceptionally easy to add more like this - just change copy and update DARK references to your new type.
	elsif method == "LevelSteelTypeMove"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoMove> <icon=typesSTEEL> ",data))
		elsif pkmn.level >= data && (pkmn.moves.any? { |m| m && m.type == :STEEL }) 
			outcome = true
		end
	elsif method == "LevelDarkTypeMove"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoMove> <icon=typesDARK> ",data))
		elsif pkmn.level >= data && (pkmn.moves.any? { |m| m && m.type == :DARK }) 
			outcome = true
		end
	elsif method == "LevelFireTypeMove"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} <icon=evoMove> <icon=typesFIRE> ",data))
		elsif pkmn.level >= data && (pkmn.moves.any? { |m| m && m.type == :FIRE }) 
			outcome = true
		end
		#Exceptionally easy to add more like this - just change copy and update STEEL references to your new type.
	elsif method == "AttackGreater"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} if attack-oriented.",data))
		elsif pkmn.level >= data && (pkmn.attack > pkmn.defense)
			outcome = true
		end
	elsif method == "DefenseGreater"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} if defense-oriented.",data))
		elsif pkmn.level >= data && (pkmn.attack < pkmn.defense)
			outcome = true
		end
	elsif method == "StatSPATKGreater"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} if mind-oriented.",data))
		elsif pkmn.level >= data && (pkmn.spatk > pkmn.spdef)
			outcome = true
		end
	elsif method == "StatSPDEFGreater"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} if wisdom-oriented.",data))
		elsif pkmn.level >= data && (pkmn.spdef < pkmn.spatk)
			outcome = true
		end
	elsif method == "SPAtkSPDefEqual"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} if SPATK/SPDEF balanced.",data))
		elsif pkmn.level >= data && (pkmn.spdef == pkmn.spatk)
			outcome = true
		end
	elsif method == "AtkDefEqual"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} if ATK/DEF balanced.",data))
		elsif pkmn.level >= data && (pkmn.attack == pkmn.defense)
			outcome = true
		end
	elsif method == "Happiness"
		if pass == 1
			return (_INTL("<icon=evoHappy> "))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220))
			outcome = true
		end
	elsif method == "HappinessLevel"
		if pass == 1
			return (_INTL("<icon=evoHappy> <icon=evoLV> {1}.",data))
		elsif pkmn.level >= data && (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220))
			outcome = true
		end
	elsif method == "HappinessMale"
		if pass == 1
			return (_INTL("<icon=Male> <icon=evoHappy> "))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && pkmn.gender == 0 
			outcome = true
		end
	elsif method == "HappinessFemale"
		if pass == 1
			return (_INTL("<icon=Female> <icon=evoHappy> "))
		elsif  (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && pkmn.gender == 1 
			outcome = true
		end
	elsif method == "HappinessDay"
		if pass == 1
			return (_INTL("<icon=evoHappy> <icon=evoTime> Daytime."))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && PBDayNight.isDay?
			outcome = true
		end
	elsif method == "HappinessNight"
		if pass == 1
			return (_INTL("<icon=evoHappy> <icon=evoTime> Night."))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && PBDayNight.isNight?
			outcome = true
		end
	elsif method == "HappinessMorning"
		if pass == 1
			return (_INTL("<icon=evoHappy> <icon=evoTime> Daytime."))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && PBDayNight.isMorning? 
			outcome = true
		end
	elsif method == "HappinessAfternoon"
		if pass == 1
			return (_INTL("<icon=evoHappy> <icon=evoTime> Daytime."))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && PBDayNight.isAfternoon? 
			outcome = true
		end
	elsif method == "HappinessEvening"
		if pass == 1
			return (_INTL("<icon=evoHappy> <icon=evoTime> Daytime."))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && PBDayNight.isEvening? 
			outcome = true
		end
	elsif method == "HappinessWeather"
		if pass == 1
			return (_INTL("<icon=evoHappy> <icon=evoWeather> {1}.",data.to_s))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && GameData::Weather.get($game_screen.weather_type).category == data
			outcome = true
		end
	elsif method == "HappinessMove"
		if pass == 1
			return (_INTL("<icon=evoHappy> <icon=evoMove> {1}.",GameData::Move.try_get(data).name))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && ( pkmn.moves.any? { |m| m && m.id == data } )
			outcome = true
		end
	elsif method == "HappinessMoveType"
		if pass == 1
			return (_INTL("<icon=evoHappy> <icon=evoMove> <icon=types{1}> ",GameData::Type.try_get(data).name.upcase))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && ( pkmn.moves.any? { |m| m && m.type == data } )
			outcome = true
		end
	elsif method == "MaxHappiness"
		if pass == 1
			return (_INTL("<icon=evoHappy><icon=evoMAX> "))
		elsif (pkmn.happiness == 255) 
			outcome = true
		end
	elsif method == "Beauty"
		if pass == 1
			return (_INTL("Evolves when exceptionally beautiful."))
		elsif (pkmn.beauty >= data) 
			outcome = true
		end
		#Exceptionally easy to add more like this - just change copy and update Beauty references to your contest stat.
	elsif method == "HasMove"
		if pass == 1
			return (_INTL("<icon=evoMove> {1}.",GameData::Move.try_get(data).name))
		elsif (pkmn.moves.any? { |m| m && m.id == data }) 
			outcome = true
		end
	elsif method == "HasMoveMale"
		if pass == 1
			return (_INTL("<icon=Male> <icon=evoMove> {1}.",GameData::Move.try_get(data).name))
		elsif (pkmn.moves.any? { |m| m && m.id == data }) && pkmn.gender == 0 
			outcome = true
		end
	elsif method == "HasMoveFemale"
		if pass == 1
			return (_INTL("<icon=Female> <icon=evoMove> {1}.",GameData::Move.try_get(data).name))
		elsif (pkmn.moves.any? { |m| m && m.id == data }) && pkmn.gender == 1
			outcome = true
		end
	elsif method == "HasMoveType"
		if pass == 1
			return (_INTL("<icon=evoMove> <icon=types{1}> ",data.to_s.upcase))
		elsif (pkmn.moves.any? { |m| m && m.type == data }) 
			outcome = true
		end
	elsif method == "HasMoveTypeMale"
		if pass == 1
			return (_INTL("<icon=Male> <icon=evoMove> <icon=types{1}> ",data.to_s.upcase))
		elsif (pkmn.moves.any? { |m| m && m.type == data }) && pkmn.gender == 0 
			outcome = true
		end
	elsif method == "HasMoveTypeFemale"
		if pass == 1
			return (_INTL("<icon=Female> <icon=evoMove> <icon=types{1}> ",data.to_s.upcase))
		elsif (pkmn.moves.any? { |m| m && m.type == data }) && pkmn.gender == 0 
			outcome = true
		end
	elsif method == "HasInParty"
		if pass == 1
			return (_INTL("<icon=evoMon> {1} ",GameData::Species.try_get(data).name))
		elsif $player.has_species?(data)
			outcome = true
		end
	elsif method == "Location"
		if pass == 1
			name = GameData::MapMetadata.try_get(id)&.name
			return (_INTL("Evolves while in {1}.",name))
		elsif $game_map.map_id == data
			outcome = true
		end
	elsif method == "LocationFlag"
		#A tricky one - Flags are just text so multi-word flags can't be translated. By default, only Magnetic, MossRock and IceRock are used for this method - and so I have defined the two multi-word names and will let any others through (magnetic, for example, does not adjusting).
		if pass == 1
			if data == "IceRock"
				name = "Frozen"
			elsif data == "MossRock"
				name = "Mossy"
			elsif data == "DeepestOcean"
				name = "Deep Ocean"
			elsif data == "HighestPeak"
				name = "Exceptionally High"
			elsif data == "DistortionWorld"
				name = "Distorted"
			else
				name = data
			end
			return (_INTL("Evolves while in {1} areas.",name))
		elsif $game_map.metadata&.has_flag?(data)
			outcome = true
		end
	elsif method == "Region"
		#Regions are kinda fake, so for expediency's sake you just define them here.
		if data == 0
			name = "Kanto"
		elsif data == 1
			name = "Johto"
		elsif data == 2
			name = "Hoenn"
		elsif data == 3
			name = "Sinnoh"
		elsif data == 4
			name = "Unova"
		else 
			name = "Faraway"
		end
		if pass == 1
			return (_INTL("Evolves while in {1}.",name))
		elsif pbGetCurrentRegion == data
			outcome = true
		end
	elsif method == "AfterBattleCounter" 
		if pass == 1
			return (_INTL("Evolves after a certain number of battles."))
		else 
			$player.party.each do
				index = 0
				if $player.pokemon_party[index] == pkmn
					break
				else
					index += 1
				end
			end
			if $game_temp.party_critical_hits_dealt && $game_temp.party_critical_hits_dealt[index] && $game_temp.party_critical_hits_dealt[index] >= data
				outcome = true
			end
		end
	elsif method == "BattleDealCriticalHit" #This has been removed in v22, I'm leaving it here purely for example purposes.
		if pass == 1
			return (_INTL("Evolves after dealing critical hits."))
		else 
			$player.party.each do
				index = 0
				if $player.pokemon_party[index] == pkmn
					break
				else
					index += 1
				end
			end
			if $game_temp.party_critical_hits_dealt && $game_temp.party_critical_hits_dealt[index] && $game_temp.party_critical_hits_dealt[index] >= data
				outcome = true
			end
		end
	elsif method == "Event"
		#adjusted to check if a switch is on. Pass the switch id as the parameter on the Pokemon PBS. E.g. Evolutions = Urshifu,Event,69. Note this does not set form, but since Form is just set via the same menu, it's much of a muchness.
		if pass == 1
			return (_INTL("Evolves under the right conditions."))
		else 
			switch = $game_switches[data]
			if switch == true
				outcome = true
			end
		end
	elsif method == "EventAfterDamageTaken"  #This has been removed in v22, I'm leaving it here purely for example purposes.
		#adjusted to check if a switch is on. Pass the switch id as the parameter on the Pokemon PBS. E.g. Evolutions = Runerigus,EventAfterDamageTaken,69
		if pass == 1
			return (_INTL("Evolves when suffering in the right place."))
		else 
			switch = $game_switches[data]
			if pkmn.ready_to_evolve == true && switch == true
				outcome = true
			end
		end
	elsif method == "EventReady"  
		#adjusted to check if a switch is on. Pass the switch id as the parameter on the Pokemon PBS. E.g. Evolutions = Runerigus,EventReady,69
		if pass == 1
			return (_INTL("Evolves when suffering in the right place."))
		else 
			switch = $game_switches[data]
			if pkmn.ready_to_evolve == true && switch == true
				outcome = true
			end
		end
	elsif method == "LocationAfterDamageTaken"
		#Variant that uses LocationFlag. E.g. Evolutions = Runerigus,EventAfterDamageTaken,Magnetic
		if pass == 1
			if data == "IceRock"
				name = "Frozen"
			elsif data == "MossRock"
				name = "Mossy"
			elsif data == "DeepestOcean"
				name = "Deep Ocean"
			elsif data == "HighestPeak"
				name = "Exceptionally High"
			elsif data == "DistortionWorld"
				name = "Distorted"
			else
				name = data
			end
			return (_INTL("Evolves under pressure in {1} areas.",name))
		else 
			switch = $game_switches[data]
			if pkmn.ready_to_evolve == true && $game_map.metadata&.has_flag?(data)
				outcome = true
			end
		end
	elsif method == "PreviouslyOwned"
		if pass == 1
			return (_INTL("Have previously owned this Pokemon."))
		elsif $player.owned?(evomon)
			outcome = true
		end
	elsif method == "HasSameTypeMoveAsTargetType"
		if pass == 1
			type1 = evomon.types[0].to_s.upcase
			type1 = _INTL("<icon=types"+type1+"> ")
			if evomon.types[1]
				type2 = evomon.types[1].to_s.upcase
				type2 = _INTL("<icon=types"+type2+"> ")
			else
			type2 = _INTL(" ")
			end
			return (_INTL("<icon=evoMove> {1} {2} ",type1,type2))
		elsif (pkmn.moves.any? { |m| m && m.type == evomon.types[0] }) ||(pkmn.moves.any? { |m| m && m.type == evomon.types[1] })
			outcome = true
		end
	elsif method == "FormChange"
		if pass == 1
			return (_INTL("<icon=evoPoke> Changes form."))
		else
			outcome = true
		end
	elsif method == "HasRibbon"
		if pass == 1
			name = GameData::Ribbon.try_get(data).name
			return (_INTL("<icon=evoRibbon> {1}.",name))
		elsif pkmn.hasRibbon?(data)
			outcome = true
		end
	elsif method == "HasNature"
		if pass == 1
			name = GameData::Nature.try_get(data).name
			return (_INTL("Evolves when nature is {1}.",name))
		elsif pkmn.hasNature?(data)
			outcome = true
		end
	elsif method == "HasStatus"
		if pass == 1
			return (_INTL("<icon=status{1}> ",data.to_s))
		elsif pkmn.status == data
			outcome = true
		end
	elsif method == "WeatherEvo"
		if pass == 1
			name = GameData::Weather.try_get(data).name
			return (_INTL("<icon=evoWeather> {1}.",name))
		elsif $game_screen.weather_type == data
			outcome = true
		end
	elsif method == "AnyOtherWeatherEvo"
		if pass == 1
			name = GameData::Weather.try_get(data).name
			return (_INTL("<icon=evoWeather> except {1}.",name))
		elsif $game_screen.weather_type == data
			outcome = true
		end
	elsif method == "WeatherCategoryEvo"
		if pass == 1
			return (_INTL("<icon=evoWeather> {1}.",data.to_s))
		elsif GameData::Weather.get($game_screen.weather_type).category == data
			outcome = true
		end
	elsif method == "FusionDevoOnly"
		if pass == 1
			name = GameData::Species.try_get(data).name
			return (_INTL("<icon=evoDivide> {1}.",name))
		else
			outcome = true
		end
	elsif method == "FusionEvoOnly"
		if pass == 1
			name = GameData::Species.try_get(data).name
			return (_INTL("<icon=evoFusion> {1}.",name))
		elsif $player.has_species?(data,0) && 
			outcome = true
		end
	elsif method == "LevelShiny"
		if pass == 1
			return (_INTL(" <icon=evoShiny> <icon=evoLV> {1}.",data))
		elsif pkmn.level >= data && pkmn.shiny?
			outcome = true
		end
	elsif method == "HappinessShiny"
		if pass == 1
			return (_INTL("<icon=evoHappy> <icon=evoShiny> ",data))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && pkmn.shiny?
			outcome = true
		end
	elsif method == "ItemShiny"
		if pass == 1
			name = GameData::Item.try_get(data).name
			return (_INTL(" <icon=evoShiny> <icon=evoItem> {1}.",name))
		elsif $bag.has?(data) && pkmn.shiny?
			outcome = true
		end
	elsif method == "Shiny"
		if pass == 1
			return (_INTL("<icon=evoShiny> ",data))
		elsif pkmn.shiny?
			outcome = true
		end
			
		
	#METHODS BELOW THIS LINE involve items. 
		#Hold items are converted to in-bag items, same as standard item handlers. This is just for expediency's sake - when going through this menu, there's truly no point in making sure they're *also* holding it.
		#A matching check is performed after evolving to remove the item. See the second method below (ftPostEvolutionHandler). Key items and Mega Stones are not removed. This is done by checking the item's flags, not pocket, so make sure these are set up correctly.
	elsif method == "HappinessHoldItem" || method == "HoldItemHappiness" || method == "ItemHappiness"
		if pass == 1
			name = GameData::Item.try_get(data).name
			return (_INTL("<icon=evoHappy> <icon=evoItem> {1}.",name))
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && $bag.has?(data)
			outcome = true
		end
	elsif method == "HoldItem" || method == "Item"
		if pass == 1
			name = GameData::Item.try_get(data).name
			return (_INTL("<icon=evoItem> {1}.",name))
		elsif $bag.has?(data)
			outcome = true
		end
	elsif method == "HoldItemMale" || method == "ItemMale"
		if pass == 1
			name = GameData::Item.try_get(data).name
			return (_INTL("<icon=Male> <icon=evoItem> {1}.",name))
		elsif $bag.has?(data) && pkmn.gender == 0 
			outcome = true
		end
	elsif method == "HoldItemFemale" || method == "ItemFemale"
		if pass == 1
			name = GameData::Item.try_get(data).name
			return (_INTL("<icon=Female> <icon=evoItem> {1}.",name))
		elsif $bag.has?(data) && pkmn.gender == 1
			outcome = true
		end
	elsif method == "DayHoldItem" || method == "ItemDay"
		if pass == 1
			name = GameData::Item.try_get(data).name
			return (_INTL("<icon=evoItem> {1} <icon=evoTime> Daytime.",name))
		elsif $bag.has?(data) && PBDayNight.isDay?
			outcome = true
		end
	elsif method == "NightHoldItem" || method == "ItemNight"
		if pass == 1
			name = GameData::Item.try_get(data).name
			return (_INTL("<icon=evoItem> {1} <icon=evoTime> Night.",name))
		elsif $bag.has?(data) && PBDayNight.isNight?
			outcome = true
		end
		
	#METHODS BELOW THIS LINE are trade handlers. Note that these will change based on your TRADE_STYLE in setup - so you will need to adjust the description appropriately.
		#Like held items, trade held items are just compared to the bag.
		#Note - trade species has been adjusted to work like HasInParty.
	elsif method == "Trade"
		if pass == 1 
			item = ftTradeEvoItem(evomon)
			return (_INTL("{1}.",item))
		elsif ftTradeCheck(pkmn,evomon) == true
			outcome = true
		end
	elsif method == "TradeMale"
		if pass == 1 
			item = ftTradeEvoItem(evomon)
			return (_INTL("<icon=Male> {1}.",item))
		elsif ftTradeCheck(pkmn,evomon) == true && pkmn.gender == 0 
			outcome = true
		end
	elsif method == "TradeFemale"
		if pass == 1 
			item = ftTradeEvoItem(evomon)
			return (_INTL("<icon=Female> {1}.",item))
		elsif ftTradeCheck(pkmn,evomon) == true && pkmn.gender == 1
			outcome = true
		end
	elsif method == "TradeDay"
		if pass == 1
			item = ftTradeEvoItem(evomon)
			return (_INTL("{1} <icon=evoTime> Daytime.",item))
		elsif ftTradeCheck(pkmn,evomon) == true && PBDayNight.isDay?
			outcome = true
		end
	elsif method == "TradeNight"
		if pass == 1
			item = ftTradeEvoItem(evomon)
			return (_INTL("{1} <icon=evoTime> Night.",item))
		elsif ftTradeCheck(pkmn,evomon) == true && PBDayNight.isNight?
			outcome = true
		end
	elsif method == "TradeItem"
		if pass == 1
			item2 = ftTradeEvoItem(evomon)
			item = GameData::Item.try_get(data).name
			return (_INTL("<icon=evoItem> {1} {2} ",item,item2))
		elsif ftTradeCheck(pkmn,evomon) == true && $bag.has?(data) 
			outcome = true
		end
	elsif method == "TradeSpecies"
		if pass == 1
			item = ftTradeEvoItem(evomon)
			name = GameData::Species.try_get(data).name
			return (_INTL("{2} <icon=evoMon> {1}.",name,item))
		elsif ftTradeCheck(pkmn,evomon) == true &&  $player.has_species?(data)
			outcome = true
		end
	elsif method == "TradeType"
		if pass == 1
			item = ftTradeEvoItem(evomon)
			return (_INTL("{1} <icon=evoMon> <icon=types{2}> ",item,data.to_s.upcase))
		elsif ftTradeCheck(pkmn,evomon) == true &&  $player.has_pokemon_of_type?(data)
			outcome = true
		end
		
	#EEVEE METHODS - combines three methods per Eeveelution. Item, LocationFlag and Condition.
		#ITEM - e.g. Fire Stone, this is the passed-through parameter so you can make it whatever you like; #LOCATIONFLAG - e.g. MossRock, IceRock, Magnetic, IntenseHeat, TorrentialWater, SacredPlace, CursedPlace, FaePlace. These are just text, so can be whatever you like; #CONDITION - these are the more traditional conditions for e.g. Espeon, like Happiness + Daytime. Note the weathers here are specific weathers, not categories.
	elsif method == "FlareonEvo" 
		if pass == 1
			item = GameData::Item.try_get(data).name
			return (_INTL("Loves heat like <icon=evoItem>{1}s.",item))
		elsif $game_map.metadata&.has_flag?("IntenseHeat")
			if pass == 2
				return "Location"
			else
				outcome = true
			end
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && $game_screen.weather_type == :Sun
			if pass == 2
				return "Happiness"
			else
				outcome = true
			end
		elsif $bag.has?(data)
			if pass == 2
				return "Item"
			else
				outcome = true
			end
		end
	elsif method == "VaporeonEvo" 
		if pass == 1
			item = GameData::Item.try_get(data).name
			return (_INTL("Loves damp like <icon=evoItem>{1}s.",item))
		elsif $game_map.metadata&.has_flag?("TorrentialWater")
			if pass == 2
				return "Location"
			else
				outcome = true
			end
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && $game_screen.weather_type == :Rain
			if pass == 2
				return "Happiness"
			else
				outcome = true
			end
		elsif $bag.has?(data)
			if pass == 2
				return "Item"
			else
				outcome = true
			end
		end
	elsif method == "JolteonEvo" 
		if pass == 1
			item = GameData::Item.try_get(data).name
			return (_INTL("Loves currents like <icon=evoItem>{1}s.",item))
		elsif $game_map.metadata&.has_flag?("Magnetic")
			if pass == 2
				return "Location"
			else
				outcome = true
			end
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && $game_screen.weather_type == :Storm
			if pass == 2
				return "Happiness"
			else
				outcome = true
			end
		elsif $bag.has?(data)
			if pass == 2
				return "Item"
			else
				outcome = true
			end
		end
	elsif method == "GlaceonEvo" 
		if pass == 1
			item = GameData::Item.try_get(data).name
			return (_INTL("Loves cold like <icon=evoItem>{1}s.",item))
		elsif $game_map.metadata&.has_flag?("IceRock")
			if pass == 2
				return "Location"
			else
				outcome = true
			end
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && $game_screen.weather_type == :Blizzard
			if pass == 2
				return "Happiness"
			else
				outcome = true
			end
		elsif $bag.has?(data)
			if pass == 2
				return "Item"
			else
				outcome = true
			end
		end
	elsif method == "LeafeonEvo" 
		if pass == 1
			item = GameData::Item.try_get(data).name
			return (_INTL("Loves nature like <icon=evoItem>{1}s.",item))
		elsif $game_map.metadata&.has_flag?("MossRock")
			if pass == 2
				return "Location"
			else
				outcome = true
			end
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && $game_screen.weather_type == :Sandstorm
			if pass == 2
				return "Happiness"
			else
				outcome = true
			end
		elsif $bag.has?(data)
			if pass == 2
				return "Item"
			else
				outcome = true
			end
		end
	elsif method == "EspeonEvo" 
		if pass == 1
			item = GameData::Item.try_get(data).name
			return (_INTL("Loves light like <icon=evoItem>{1}s.",item))
		elsif $game_map.metadata&.has_flag?("SacredPlace")
			if pass == 2
				return "Location"
			else
				outcome = true
			end
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && PBDayNight.isDay?
			if pass == 2
				return "Happiness"
			else
				outcome = true
			end
		elsif $bag.has?(data)
			if pass == 2
				return "Item"
			else
				outcome = true
			end
		end
	elsif method == "UmbreonEvo" 
		if pass == 1
			item = GameData::Item.try_get(data).name
			return (_INTL("Loves darkness like <icon=evoItem>{1}s.",item))
		elsif $game_map.metadata&.has_flag?("CursedPlace")
			if pass == 2
				return "Location"
			else
				outcome = true
			end
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && PBDayNight.isNight
			if pass == 2
				return "Happiness"
			else
				outcome = true
			end
		elsif $bag.has?(data)
			if pass == 2
				return "Item"
			else
				outcome = true
			end
		end
	elsif method == "SylveonEvo" 
		if pass == 1
			item = GameData::Item.try_get(data).name
			return (_INTL("Loves curiosities like <icon=evoItem>{1}s.",item))
		elsif $game_map.metadata&.has_flag?("FaePlace")
			if pass == 2
				return "Location"
			else
				outcome = true
			end
		elsif (pkmn.happiness >= (Settings::APPLY_HAPPINESS_SOFT_CAP ? 160 : 220)) && ( pkmn.moves.any? { |m| m && m.type == :FAIRY } )
			if pass == 2
				return "Happiness"
			else
				outcome = true
			end
		elsif $bag.has?(data)
			if pass == 2
				return "Item"
			else
				outcome = true
			end
		end
		
	#METHODS BELOW THIS LINE are basic stats
	elsif method == "StatTotalHP"
		if pass == 1
			return (_INTL("Evolves when Max HP is over {1}.",data))
		elsif pkmn.totalhp >= data 
			outcome = true
		end
	elsif method == "StatLowHP"
		if pass == 1
			return (_INTL("Evolves when HP is lower than {1}.",data))
		elsif pkmn.hp <= data 
			outcome = true
		end
	elsif method == "StatATK"
		if pass == 1
			return (_INTL("Evolves when Attack is over {1}.",data))
		elsif pkmn.attack >= data 
			outcome = true
		end
	elsif method == "StatDEF"
		if pass == 1
			return (_INTL("Evolves when Defense is over {1}.",data))
		elsif pkmn.defense >= data 
			outcome = true
		end
	elsif method == "StatSPATK"
		if pass == 1
			return (_INTL("Evolves when Special Attack is over {1}.",data))
		elsif pkmn.spatk >= data 
			outcome = true
		end
	elsif method == "StatSPDEF"
		if pass == 1
			return (_INTL("Evolves when Special Defense is over {1}.",data))
		elsif pkmn.spdef >= data 
			outcome = true
		end
	elsif method == "StatSPD"
		if pass == 1
			return (_INTL("Evolves when Speed is over {1}.",data))
		elsif pkmn.speed >= data 
			outcome = true
		end
	#METHODS BELOW THIS LINE are compatible additions for Feral Tank.
	elsif method == "HasEquipped"
		data = data.to_sym #you must pass a symbol to ftEquipped; easy as just putting .to_sym after
		if PluginManager.installed?("[FT07]Feral Tank")
			if pass == 1
				item = GameData::Item.try_get(data).name
				return (_INTL("Equipped with {1}.",item))
			elsif ftEquipped?(data,pkmn,true) 
				outcome = true
			end
		else
			if pass == 1
				return (_INTL("Requires Feral Tank to use.",data))
			end
		end
	elsif method == "HasEquippedType"
		if PluginManager.installed?("[FT07]Feral Tank")
			if pass == 1
				if data == "Swords"
					dataN = "any sword"
				elsif data == "Mythril"
					dataN = "Mythril Equipment"
				else
					dataN = "Unknown Equipment Type"
				end
				return (_INTL("Equipped with {1}.",dataN))
			else
				if data == "Swords"
					dataA = [:WOODENSWORD,:MYTHRILSWORD,:KINGSSWORD]
				elsif data == "Mythril"
					dataA = [:MYTHRILSWORD,:MYTHRILSHIELD,:MYTHRILCROWN,:MYTHRILARMOR,:MYTHRILBOOTS,:MYTHRILCLOAK,:MYTHRILGLOVES,:MYTHRILGLASSES]
				else
					dataA = []
				end
				dataA.each do |i|
					outcome = ftEquipped?(i,pkmn,true)
					break if outcome == true
				end
			end
		else
			if pass == 1
				return (_INTL("Requires Feral Tank to use.",data))
			end
		end
		
	#METHODS BELOW THIS LINE are included only for completion purposes but are not recommended as they are designed for a one-time-evolution system. 
	elsif method == "Silcoon"
		#It is recommended to just change these Pokemon to a standard level check.
		if pass == 1
			return (_INTL("<icon=evoLV> {1} if predisposed.",data))
		elsif pkmn.level >= data && ( ( ( (pkmn.personalID >> 16) & 0xFFFF) % 10) < 5)
			outcome = true
		end
	elsif method == "Cascoon"
		if pass == 1
			return (_INTL("<icon=evoLV> {1} if predisposed.",data))
		elsif pkmn.level >= data && ( ( ( (pkmn.personalID >> 16) & 0xFFFF) % 10)  >= 5)
			outcome = true
		end
	elsif method == "Ninjask"
		#Shedinja is implemented via Ribbon - a Ribbon is given in the Post-Evolution handler to denote this Ninjask has previously shed it's skin. Shedinja is only generated when Ninjask does not have this ribbon (i.e. the First Time). This is a workaround at best.
		if pass == 1
			return (_INTL("<icon=evoLV> {1}...",data))
		elsif pkmn.level >= data 
			outcome = true
		end
	elsif method == "Shedinja" || method == "CannotDevolve"
		#Purely to prevent crashes.
		if pass == 1
			return (_INTL("It's just not possible..."))
		else
			outcome = false
		end
	end
	return outcome
end

def ftPostEvolutionHandler(pkmn,method,data,originalmon)
	consumableMethods = ["HappinessHoldItem","HoldItem","HoldItemMale","HoldItemFemale","DayHoldItem","NightHoldItem","HoldItemHappiness","Item","ItemMale","ItemFemale","ItemDay","ItemNight","ItemHappiness","TradeItem","ItemShiny"]
		#This is a long array of every method where an item listed in the evo definition is consumed to perform the evolution. The item is not consumed until the evo is successful. Place the name of the method in this list if adding your own item handler.
	complexmethods = [:FlareonEvo,:JolteonEvo,:VaporeonEvo,:EspeonEvo,:UmbreonEvo,:LeafeonEvo,:GlaceonEvo,:SylveonEvo]
		#Used in checking when pass is set to 2 in the main handler - this is the list of valid evo methods that have 2nd pass to check at all.
	if pkmn.hasRibbon?("SHEDSKINRIBBON") == false && method.to_s == "Ninjask"
		if $player.party_full? 
			pbMessage(_INTL("Something strange started to happen, but the party was full..."))
		else
			pkmn.giveRibbon("SHEDSKINRIBBON")
			DigivolutionScene.pbDuplicatePokemon(pkmn, :SHEDINJA)
		end
	elsif method.to_s.include?("Item") && ( GameData::Item.get(data).is_key_item? == false || GameData::Item.get(data).is_mega_stone? == false )
		data = GameData::Item.try_get(data)
		$bag.remove(data)
	elsif complexmethods.include?(method)
		data = GameData::Item.try_get(data)
		$bag.remove(data) if ftEvolutionHandler(pkmn,method,data,2,pkmn.species) == "Item"
	end
	if FeralTamerConfig::TRADE_STYLE[0] == 1  && ( GameData::Item.get(FeralTamerConfig::TRADE_STYLE[1]).is_key_item? == false || GameData::Item.get(FeralTamerConfig::TRADE_STYLE[1]).is_mega_stone? == false )
		data = GameData::Item.try_get(FeralTamerConfig::TRADE_STYLE[1])
		$bag.remove(data)
	end
	if FeralTamerConfig::TRADE_STYLE[0] == 4  && ( method.to_s.include?("Trade") )
		itemindex = (FeralTamerConfig::TRADE_ITEMS.find_index(pkmn.types[0]) + 1)
		data = GameData::Item.try_get(FeralTamerConfig::TRADE_ITEMS[itemindex])
		$bag.remove(data)
	end
	if pkmn.fused && method.to_s == "FusionDevoOnly"
		fusion = pkmn.fused
		fusion.fused = nil
		pbAddPokemonSilent(fusion)
		pkmn.fused = nil
		pbMessage(_INTL("{1} split from {2}!", pkmn.name,fusion.name))
	elsif method.to_s == "FusionEvoOnly"
		ind = 0
		@usedata = 99
		@usedata = pkmn.form if GameData::Species.try_get(data).id.to_sym == pkmn.species.to_sym 
		$player.party.each do |i|
			if i.species == GameData::Species.try_get(data).id.to_sym && i.form != @usedata
				break
			else
				ind += 1
			end
		end
		other_pkmn = $player.party[ind]
		other_pkmn.fused = originalmon
		pkmn.fused = other_pkmn
		pbMessage(_INTL("{1} absorbed {2}!", pkmn.name,other_pkmn.name))
		$player.remove_pokemon_at_index(ind)
	end
end

def ftTradeCheck(pkmn,evomon)
	#Quick check of what the setting for Trade handling is. 
	ret = false
	if FeralTamerConfig::TRADE_STYLE[0] == 0
		if (pkmn.happiness >= (FeralTamerConfig::TRADE_STYLE[1]))
			ret = true
		end
	elsif FeralTamerConfig::TRADE_STYLE[0] == 1
		if $bag.has?(FeralTamerConfig::TRADE_STYLE[1])
			ret = true
		end
	elsif FeralTamerConfig::TRADE_STYLE[0] == 2
		if pkmn.hasRibbon?(FeralTamerConfig::TRADE_STYLE[1])
			ret = true
		end
	elsif FeralTamerConfig::TRADE_STYLE[0] == 3
		if $player.badges.count >= FeralTamerConfig::TRADE_STYLE[1]
			ret = true
		end
	elsif FeralTamerConfig::TRADE_STYLE[0] == 4
		if FeralTamerConfig::TRADE_ITEMS.include?(GameData::Species.try_get(evomon).types[0])
			index =  FeralTamerConfig::TRADE_ITEMS.find_index(GameData::Species.try_get(evomon).types[0])
			index += 1
			if $bag.has?(FeralTamerConfig::TRADE_ITEMS[index])
				ret = true
			end
		else
			ret = false
		end
	else
			ret = true
	end
	return ret
end

def ftTradeEvoItem(evomon)
	if FeralTamerConfig::TRADE_STYLE[0] == 4
		index =  FeralTamerConfig::TRADE_ITEMS.find_index(GameData::Species.try_get(evomon).types[0])
		index += 1
		item = GameData::Item.try_get(FeralTamerConfig::TRADE_ITEMS[index]).name.to_s
		item = _INTL("<icon=evoItem> "+item)
	elsif FeralTamerConfig::TRADE_STYLE[0] == 2
		item == GameData::Ribbon.try_get(FeralTamerConfig::TRADE_STYLE[1]).name.to_s
		item == _INTL("<icon=evoRibbon> "+item)
	elsif FeralTamerConfig::TRADE_STYLE[0] == 3
		item == FeralTamerConfig::TRADE_STYLE[1].to_s
		item == _INTL("<icon=evoBadge> Badges:")
	elsif FeralTamerConfig::TRADE_STYLE[0] == 1
		item = GameData::Item.try_get(FeralTamerConfig::TRADE_STYLE[1]).name.to_s
		item = _INTL("<icon=evoItem> "+item)
	elsif FeralTamerConfig::TRADE_STYLE[0] == 0
		if FeralTamerConfig::TRADE_STYLE[1] == 255
			item = "<icon=evoHappy><icon=evoMax>  "
		else
			item = "<icon=evoHappy> "
		end
	end
	return item
end

##CUSTOM EVO TYPES
	#These are mostly dummied out as this is just to make their basic entries in the system - where the level_up_proc is included, that is mostly just for reference as to what it's used for.

GameData::Evolution.register({
  :id            => :PreviouslyOwned
})

GameData::Evolution.register({
  :id            => :HasSameTypeMoveAsTargetType
})

GameData::Evolution.register({
  :id            => :FormChange
})

GameData::Evolution.register({
  :id            => :StatTotalHP,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.totalhp >= parameter 
  }
})

GameData::Evolution.register({
  :id            => :StatLowHP,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.hp <= parameter 
  }
})

GameData::Evolution.register({
  :id            => :StatATK,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.attack >= parameter 
  }
})

GameData::Evolution.register({
  :id            => :StatDEF,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.defense >= parameter 
  }
})

GameData::Evolution.register({
  :id            => :StatSPATK,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.spatk >= parameter 
  }
})

GameData::Evolution.register({
  :id            => :StatSPDEF,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.spdef >= parameter 
  }
})

GameData::Evolution.register({
  :id            => :StatSPD,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.speed >= parameter 
  }
})
GameData::Evolution.register({
  :id            => :HappinessLevel,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.level >= parameter 
  }
})

GameData::Evolution.register({
  :id            => :StatSPATKGreater,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.spatk >= pkmn.spdef
  }
})

GameData::Evolution.register({
  :id            => :StatSPDEFGreater,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.spdef >= pkmn.spatk 
  }
})

GameData::Evolution.register({
  :id            => :SPAtkSPDefEqual,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.spdef >= pkmn.spatk 
  }
})

GameData::Evolution.register({
  :id            => :ObtainMethod,
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.obtain_method == parameter 
  }
})

GameData::Evolution.register({
  :id            => :HasStatus,
  :parameter     => String,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.status == parameter 
  }
})

GameData::Evolution.register({
  :id            => :HasRibbon,
  :parameter     => String,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.ribbon.include?(parameter)
  }
})

GameData::Evolution.register({
  :id            => :HasNature,
  :parameter     => String,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.hasNature?(parameter)
  }
})

GameData::Evolution.register({
  :id            => :TradeType,
  :parameter     => :Type
})

#Eeveelution specials - see handlers. Combines three methods (stone, weather, locationflag).
GameData::Evolution.register({
  :id            => :JolteonEvo,
  :parameter     => :Item
})

GameData::Evolution.register({
  :id            => :VaporeonEvo,
  :parameter     => :Item
})

GameData::Evolution.register({
  :id            => :FlareonEvo,
  :parameter     => :Item
})

GameData::Evolution.register({
  :id            => :GlaceonEvo,
  :parameter     => :Item
})

GameData::Evolution.register({
  :id            => :LeafeonEvo,
  :parameter     => :Item
})

GameData::Evolution.register({
  :id            => :SylveonEvo,
  :parameter     => :Item
})

GameData::Evolution.register({
  :id            => :EspeonEvo,
  :parameter     => :Item
})

GameData::Evolution.register({
  :id            => :UmbreonEvo,
  :parameter     => :Item
})

GameData::Evolution.register({
  :id            => :WeatherEvo,
  :parameter     => :Weather
})

GameData::Evolution.register({
  :id            => :HappinessWeather,
  :parameter     => :Weather
})


GameData::Evolution.register({
  :id            => :HappinessShiny,
  :parameter     => String
})

GameData::Evolution.register({
  :id            => :LevelShiny,
  :parameter     => Integer
})

GameData::Evolution.register({
  :id            => :ItemShiny,
  :parameter     => :Item
})

GameData::Evolution.register({
  :id            => :Shiny,
  :parameter     => String
})

GameData::Evolution.register({
  :id            => :HasMoveTypeFemale,
  :parameter     => :Type
})

GameData::Evolution.register({
  :id            => :HasMoveTypeMale,
  :parameter     => :Type
})

GameData::Evolution.register({
  :id            => :LevelSteelTypeMove,
  :parameter     => Integer
})

GameData::Evolution.register({
  :id            => :LevelDarkTypeMove,
  :parameter     => Integer
})

GameData::Evolution.register({
  :id            => :LevelFireTypeMove,
  :parameter     => Integer
})

GameData::Evolution.register({
  :id            => :AnyOtherWeatherEvo,
  :parameter     => :Weather
})

GameData::Evolution.register({
  :id            => :HasMoveMale,
  :parameter     => :Move
})

GameData::Evolution.register({
  :id            => :HasMoveFemale,
  :parameter     => :Move
})

GameData::Evolution.register({
  :id            => :LocationAfterDamageTaken,
  :parameter     => String
})

GameData::Evolution.register({
  :id            => :HappinessMorning
})


GameData::Evolution.register({
  :id            => :HappinessEvening
})


GameData::Evolution.register({
  :id            => :HappinessAfternoon
})


GameData::Evolution.register({
  :id            => :HasEquipped,
  :parameter     => String
})


GameData::Evolution.register({
  :id            => :HasEquippedType,
  :parameter     => String
})


	#THIS IS ONLY USED FOR FUSIONS, AND SHOULD NOT BE USED AS EVOLUTION METHODS
GameData::Evolution.register({
  :id            => :FusionDevoOnly,
  :parameter     => String
})

GameData::Evolution.register({
  :id            => :FusionEvoOnly,
  :parameter     => String
})

	#THIS IS USED ONLY BY THE MENU AND SHOULD NOT BE USED AS AN EVOLUTION METHOD
GameData::Evolution.register({
  :id            => :CannotDevolve,
  :parameter     => String
})