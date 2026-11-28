#===============================================================================
# *** FERAL TAMER - DIGIVOLUTION SCREEN - UNDERLYING CODE ***
#===============================================================================

##

def ftPreEvo(poke)
	continue = false
	ret = []
	if poke.fused 
		fusionspecies = poke.species.to_sym
		fusionpair = poke.fused.species.to_sym
		array = FeralTamerConfig::FUSIONFORMS
		ret = []
		array.each do |i|
			if i[0] == fusionspecies && (i[2] == fusionpair && i[4] == poke.fused.fused.to_sym)  && poke.form == i[1] 
				ret.push([i[4],:FusionDevoOnly,i[2],0])
			elsif i[0] == fusionspecies && (i[4] == fusionpair && i[2] == poke.fused.fused.to_sym ) && poke.form == i[1]
				ret.push([i[2],:FusionDevoOnly,i[4],0])
			end
		end
		if ret == []
			continue = true
		end
	end
	if ret == []
		continue = true
	end
	devoswitch = FeralTamerConfig::DEVOLUTION_ALLOWED[1]
	if FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 3
		continue = false
	end
	if FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 4 && $game_switches[devoswitch] == false
		continue = false
	end
	if continue == true
		array = []
		evo = nil
		form = 0
		dat = GameData::Species.try_get(poke.species)
		key = dat.id.to_sym
		GameData::Species.each_species do |i|
			array.push(i)
		end
		array.each do |specdata|
			dat2 = GameData::Species.try_get(specdata)
			dat2.get_evolutions(true).each do |evo|   # [new_species, method, parameter, boolean
				if GameData::Species.try_get(evo[0]) == dat
					edat = GameData::Species.try_get(evo[0])
					ekey = edat.id.to_sym
					if FeralTamerConfig::MAINTAINFORMS.include?(key) && FeralTamerConfig::MAINTAINFORMS.include?(ekey)
						form = poke.form
					else
						form = 0
					end
					next if evo[3]   # Prevolution
					ret.push(
					[GameData::Species.try_get(dat2).id, evo[1], evo[2],form]	
					)
				end
			end
		end
	end
	return ret
end

def ftPostEvo(poke)
	ret = []
	dat = GameData::Species.try_get(poke.species)
	key = dat.id.to_sym
	form = 0
		dat.get_evolutions(true).each do |evo|   # 
			  next if evo[3]   # Prevolution
				edat = GameData::Species.try_get(evo[0])
				ekey = edat.id.to_sym
				if FeralTamerConfig::MAINTAINFORMS.include?(key) && FeralTamerConfig::MAINTAINFORMS.include?(ekey)
					form = poke.form
				else form = 0
				end
				ret.push(
				[GameData::Species.try_get(evo[0]).id, evo[1], evo[2],form]	
				)
		end
		directforms = FeralTamerConfig::DIRECTFORMS
		directforms.each do |i|
			base = i[0]
			basef = i[1]==-1 ? poke.form : i[1]
			baseg = i[2]==-1 ? poke.gender : i[2]
			bases =	i[3]==-1 ? poke.shiny? : i[3]
			method = i[4]
			data =	i[5]
			dest = i[6]
			destf = i[7]==-1 ? poke.form : i[7]
			if base == dat.id && baseg == poke.gender && basef == poke.form && bases == poke.shiny? 
				ret.push([dest,method,data,destf])
			end
		end
		const = key.to_s
		const = _INTL(const + "_FORMS")
		fctype = FeralTamerConfig::FORMCHANGE_STYLE[0]
		fcdata = FeralTamerConfig::FORMCHANGE_STYLE[1]
		if FeralTamerConfig.const_defined?(const)
			form = poke.form
			formset = FeralTamerConfig.const_get(const)
			formset.each do |i|
				if i != poke.form
					ret.push(
						[GameData::Species.try_get(poke.species).id, fctype, fcdata,i]	
						)
				end
			end
		end
		spconst = key.to_s
		spconst = _INTL(spconst + "_SPECIALFORMS")
		if FeralTamerConfig.const_defined?(spconst)
			form = poke.form
			formset = FeralTamerConfig.const_get(spconst)
			formset.each do |sp|
				spfctype = sp[1]
				spfcdata = sp[2]
				spfcform = sp[0]
					if spfcform != poke.form
						ret.push(
							[GameData::Species.try_get(poke.species).id, spfctype, spfcdata,spfcform]	
							)
					end
		    end
		end
		fusionarray = FeralTamerConfig::FUSIONFORMS
		fusionarray.each do |i|
			if i[2] == dat.id.to_sym && poke.form == i[3]
				ret.push([i[0],:FusionEvoOnly,i[4],i[1]])
			elsif i[4] == dat.id.to_sym && poke.form == i[5]
				ret.push([i[0],:FusionEvoOnly,i[2],i[1]])
			end
		end
	return ret
end

def ftPreEvoCount(poke)
	pokeraw = poke
	poke = poke.species
	array = []
	ret = 0
	continue = true
	if pokeraw.fused 
		array = FeralTamerConfig::FUSIONFORMS
		array.each do |i|
			if i[0] == poke
				ret += 1
			end
		end
		if ret == 0
			continue = true
		else
			continue = false
		end
	end
	devoswitch = FeralTamerConfig::DEVOLUTION_ALLOWED[1]
	if FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 3
		continue = false
	end
	if FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 4 && $game_switches[devoswitch] == false
		continue = false
	end
	if continue == true
		array = []	
		evo = nil
		GameData::Species.each_species do |i|
			array.push(i)
		end
		array.each do |specdata|
			dat = GameData::Species.try_get(specdata)
			dat.get_evolutions(true).each do |evo|   # [new_species, method, parameter, boolean]
				if GameData::Species.try_get(evo[0]) == GameData::Species.try_get(poke)
				  next if evo[3]   # Prevolution
					ret += 1
				end
			end
		end
	end
	return ret
end

def ftPostEvoCount(poke)
	spec = poke.species
	ret = 0
	dat = GameData::Species.try_get(spec)
		dat.get_evolutions(true).each do |evo|   # [new_species, method, parameter, boolean]
			  next if evo[3]   # Prevolution
				ret += 1
	end
	const = spec.to_s
	const = _INTL(const + "_FORMS")
	if FeralTamerConfig.const_defined?(const)
		form = poke.form
		formset = FeralTamerConfig.const_get(const)
		formset.each do |i|
			if i != poke.form
				ret += 1
			end
		end
	end
	spconst = spec.to_s
	spconst = _INTL(spconst + "_SPECIALFORMS")
	if FeralTamerConfig.const_defined?(spconst)
		formset = FeralTamerConfig.const_get(spconst)
		formset.each do |sp|
			spfcform = sp[0]
				if spfcform != poke.form
					ret += 1
				end
		end
	end
	fusionarray = FeralTamerConfig::FUSIONFORMS
	fusionarray.each do |i|
		if i[2] == spec && poke.form == i[3]
				ret += 1
		elsif i[4] == spec && poke.form == i[5]
				ret += 1
		end
	end
	directforms = FeralTamerConfig::DIRECTFORMS
	directforms.each do |i|
		base = i[0]
		basef = i[1]==-1 ? poke.form : i[1]
		baseg = i[2]==-1 ? poke.gender : i[2]
		bases =	i[3]==-1 ? poke.shiny? : i[3]
		if base == dat.id && baseg == poke.gender && basef == poke.form && bases == poke.shiny? 
				ret += 1
		end
	end
	return ret
end

def ftPreEvoFusionCheck(poke)
	pokeraw = poke
	poke = poke.species
	array = []
	ret = 0
	if pokeraw.fused 
		array = FeralTamerConfig::FUSIONFORMS
		array.each do |i|
			if i[0] == poke
				ret += 1
			end
		end
	end
	return ret
end

module GameData
	class Species
		def get_all_evolutions(exclude_invalid = false)
		  ret = []		  
		  @evolutions.each do |evo|
			next if evo[1] == :None && exclude_invalid
			ret.push([evo[0], evo[1], evo[2]])   # [Species, method, parameter]
		  end
		  return ret
		end
	
		def get_all_prevos(species)
		  ret = []		
		  spec = self.each_species
		  spec.each do |evo|
		    if spec.get_evolutions.include?(species)
				index = spec.find_index { |dat| dat.include?(species)}
				ret.push(spec[index])   # [Species, method, parameter]
			end
		  end
		  return ret
		end
	end
end