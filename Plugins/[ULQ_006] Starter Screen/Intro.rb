module IntroStarter
	module_function

	DEFAULT = proc {
		pbChooseStarter([:FUECOCO, :POPPLIO, :SNIVY], 5, true)
	}

	TYPE_TABLE = {
		NORMAL: proc { pbChooseStarter([:RATTATA, :ZIGZAGOON, :PATRAT], 5, true) },
		FIGHTING:   proc { pbChooseStarter([:MANKEY, :TIMBURR, :SNUBBULL], 5, true) },
		FLYING:  proc { pbChooseStarter([:PIDOVE, :FLETCHLING, :HOPPIP], 5, true) }
	}

	POKEMON_TABLE = {
		# CHARMANDER: [:SPEED, :SPECIAL_ATTACK],
		# SQUIRTLE:   [:HP, :DEFENSE],
		# BULBASAUR:  [:HP, :SPECIAL_ATTACK]
	}

	def choose
		(TYPE_TABLE[$PokemonGlobal.challenge_monotype_type] || DEFAULT).call
	end

def get_final_species(species)
	loop do
		evos = GameData::Species.get(species).get_evolutions(true)
		break if evos.empty?
		species = evos[0][0]
	end
	return species
end

def get_perfect_ivs(species)
	return POKEMON_TABLE[species] if POKEMON_TABLE.key?(species)

	final_species = get_final_species(species)
	data = GameData::Species.get(final_species)

	stats = data.base_stats.sort_by { |_, value| -value }

	return stats.first(2).map(&:first)
end

	def apply
		pkmn = $player.first_pokemon
		return if !pkmn

		stats = get_perfect_ivs(pkmn.species)

		stats.each do |stat|
			pkmn.iv[stat] = 31
		end

		pkmn.calc_stats
		pkmn.giveRibbon(:PARTNER)
		pkmn.poke_ball = :ULTRABALL
	end
end