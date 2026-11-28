#===============================================================================
# *** FERAL TANK - MAIN CALCULATIONS ***
# Adjustments to the Pokemon class to get your new, equipment-based calculations.
#===============================================================================

class Pokemon
  attr_accessor   :equipment
  attr_accessor   :helditemauto
  attr_accessor   :equipmentmoves
  attr_accessor   :equipmentmovestrail
  attr_accessor   :revertform
    
  #STAT REWRITES FOR BASIC HANDLING - both calcHP and calcStat are totally rewritten, unfortunately. The formula is the same, just with the (potential) boosts added to each value.  
  #The only rewrites to default Essentials code are between these lines. Everything else is additive or entirely new.
#------------------------------------------------#
  def calcHP(base, level, iv, ev)
    return 1 if base == 1   # For Shedinja
	stat = :HP
    iv = ev = 0 if Settings::DISABLE_IVS_AND_EVS
	boosts = ftGetStatBoost(self,stat) #array of [base,iv,ev,level,flat]
    return ((((base +  boosts[0]) * 2) + (iv +  boosts[1]) + ((ev +  boosts[2]) / 4)) * (level +  boosts[3]) / 100).floor + (level +  boosts[3]) + 10 +  boosts[4]
  end

  def calcStat(base, level, iv, ev, nat,stat)
    iv = ev = 0 if Settings::DISABLE_IVS_AND_EVS
	boosts = ftGetStatBoost(self,stat) #array of [base,iv,ev,level,flat]
    return ((((((base + boosts[0]) * 2) + (iv + boosts[1]) + ((ev + boosts[2]) / 4)) * (level + boosts[3]) / 100).floor + 5) * nat / 100).floor + boosts[4]
  end

  # Recalculates this Pokémon's stats. !FERALTANK! - this only rewrites the line beginning "stats[s.id] = calcStat" so it can pass the current stat being checked, and the line "this_nature = self.nature_for_stats". I've marked both with !!rewritten line!!
  #Fallbacks for potential negative stat drops have also been implemented - this affects everything past a certain point, as noted below.
  def calc_stats
    base_stats = self.baseStats
    this_level = self.level
    this_IV    = self.calcIV
    # Format stat multipliers due to nature
    nature_mod = {}
    GameData::Stat.each_main { |s| nature_mod[s.id] = 100 }
    this_nature = ftGetNatureOverride(self) == 0 ? self.nature_for_stats : GameData::Nature.try_get(ftGetNatureOverride(self))  #!!rewritten line!!
    if this_nature
      this_nature.stat_changes.each { |change| nature_mod[change[0]] += change[1] }
    end
    # Calculate stats
    stats = {}
    GameData::Stat.each_main do |s|
      if s.id == :HP
        stats[s.id] = calcHP(base_stats[s.id], this_level, this_IV[s.id], @ev[s.id])
      else
        stats[s.id] = calcStat(base_stats[s.id], this_level, this_IV[s.id], @ev[s.id], nature_mod[s.id],s.id) #!!rewritten line!!
      end
    end
	#!!all lines below have been rewritten!!
	hp_check = stats[:HP] >= 2 ? stats[:HP] : 1
    hp_difference = hp_check - @totalhp
    @totalhp = stats[:HP] >= 2 ? stats[:HP] : 1
    self.hp = [@hp + hp_difference, 1].max if @hp > 0 || hp_difference > 0
    @attack  = stats[:ATTACK] >= 2 ? stats[:ATTACK] : 1
    @defense = stats[:DEFENSE] >= 2 ? stats[:DEFENSE] : 1
    @spatk   = stats[:SPECIAL_ATTACK] >= 2 ? stats[:SPECIAL_ATTACK] : 1
    @spdef   = stats[:SPECIAL_DEFENSE] >= 2 ? stats[:SPECIAL_DEFENSE] : 1
    @speed   = stats[:SPEED] >= 2 ? stats[:SPEED] : 1
  end
end

## EVOLUTION REWRITE: reapplies equipment on evolution.
class PokemonEvolutionScene
	def pbEvolutionMethodAfterEvolution
		@pokemon.action_after_evolution(@newspecies)
		ftReapplyEquipment(@pokemon)
	end
end

#------------------------------------------------#

def ftDefaultEquipment(pkmn)
	eq_length = FeralTankSettings::EQUIP_SLOTS.length
	if pkmn.equipment == nil
		pkmn.equipment = [0]
	end
	if pkmn.equipmentmoves == nil
		pkmn.equipmentmoves = []
	end
	if pkmn.equipmentmovestrail == nil
		pkmn.equipmentmovestrail = []
	end
	if pkmn.equipment.length < eq_length
		t = eq_length - pkmn.equipment.length 
		t.times do 
			pkmn.equipment.push(0)
		end
	end
end

def ftForceUnequipParty(steal = false, held = false)
	$player.party.each do |i|
		ftDefaultEquipment(i) #if Pokemon has not had it's defaults set, sets them now. Does not override anything.
		ftUnequipAll(i,steal,held)
		ftHoldItemAutoEquip(i,steal,held)
	end
end

def ftHoldItemAutoEquip
	$player.party.each do |i|
		if i.helditemauto && !i.item
			if $bag.has?(i.helditemauto)
				$bag.remove(i.helditemauto)
				i.item = i.helditemauto
			else
				i.helditemauto = nil
			end
		end
	end
end

def ftUnequipAll(pkmn,steal = false, held = false)
	ftDefaultEquipment(pkmn) #if Pokemon has not had it's defaults set, sets them now. Does not override anything.
	index = 0
	pkmn.equipment.each do |i|
		if GameData::Item.try_get(i.to_s)
			$bag.add(GameData::Item.get(i.to_s)) if steal == false
			pkmn.equipment[index] = 0
			ftEquipmentMoves(pkmn,i,false)	
			ftEquipmentAbility($player.party[@index],i,2)	
			ftEquipmentForm($player.party[@index],i,2)		
		end
		index += 1
	end
	if FeralTankSettings::INCLUDE_HELDITEMS && held == true
		if pkmn.item
			$bag.add(pkmn.item)
			pkmn.item = nil
			pkmn.helditemauto = nil
			ftEquipmentMoves(pkmn,pkmn.item,false)	
			ftEquipmentAbility($player.party[@index],pkmn.item,2)	
			ftEquipmentForm($player.party[@index],pkmn.item,2)		
		end
	end
end

def ftUnequipSlot(pkmn,slot,steal = false)
	ftDefaultEquipment(pkmn) #if Pokemon has not had it's defaults set, sets them now. Does not override anything.
	if slot == "HeldItem"
		if pkmn.item
			$bag.add(pkmn.item) if steal == false
			pkmn.item = nil
			pkmn.helditemauto = nil
			ftEquipmentMoves(pkmn,item,false)
			ftEquipmentAbility($player.party[@index],item,2)	
			ftEquipmentForm($player.party[@index],item,2)		
		end
	else
		sindex = 0
		FeralTankSettings::EQUIP_SLOTS.each do |i|
			if i[0] == slot
				break
			end
			sindex += 1
		end
		i = pkmn.equipment[sindex]
		if GameData::Item.try_get(i.to_s)
			$bag.add(GameData::Item.get(i.to_s)) if steal == false
			pkmn.equipment[sindex] = 0
			ftEquipmentMoves(pkmn,item,false)
			ftEquipmentAbility($player.party[@index],item,2)	
			ftEquipmentForm($player.party[@index],item,2)		
		end
	end
end

def ftRevertBaseAbility(pkmn)
	abils = pkmn.getAbilityList
	ind = pkmn.ability_index
	abil1 = nil
	abil2 = nil
	abils.each do |i|
	  abil1 = i[0] if i[1] == 0
	  abil2 = i[0] if i[1] == 1
	end
	getAbility = GameData::Ability.try_get(ind == 0 ? abil1 : abil2)
	getAbility = GameData::Ability.try_get(abil1) if getAbility == nil
	pkmn.ability = getAbility
end

def ftGetStatBoost(pkmn,stat)
	ftDefaultEquipment(pkmn) #if Pokemon has not had it's defaults set, sets them now. Does not override anything.
	base = ftEquipmentBoosts(pkmn,stat,"base") 
	iv = ftEquipmentBoosts(pkmn,stat,"iv")
	ev = ftEquipmentBoosts(pkmn,stat,"ev")
	lvl = ftEquipmentBoosts(pkmn,stat,"level")
	flt = ftEquipmentBoosts(pkmn,stat,"flat")
	boost = [base,iv,ev,lvl,flt] #array of [base,iv,ev,level,flat]
	return boost
end

def ftGetNatureOverride(pkmn)
	ftDefaultEquipment(pkmn) #if Pokemon has not had it's defaults set, sets them now. Does not override anything.
	overwrite = ftNatureBoosts(pkmn)
	return overwrite
end

def ftPartyRecalcStats
	$player.party.each do |i|
		ftDefaultEquipment(pkmn) #if Pokemon has not had it's defaults set, sets them now. Does not override anything.
		i.calc_stats
	end
end

def ftEquipped?(item,pkmn,held = false)
	ftDefaultEquipment(pkmn) #if Pokemon has not had it's defaults set, sets them now. Does not override anything.
	ret = false
	pkmn.equipment.each do |i|
		if i != 0
			if i == item
				ret = true
			end
		end
	end
	if held == true
		if pkmn.item
			ret = true if GameData::Item.try_get(pkmn.item).id == item
		end
	end
	return ret
end

def ftForceEquip(item,pkmn,slotid)
	ftDefaultEquipment(pkmn) #if Pokemon has not had it's defaults set, sets them now. Does not override anything.
	if pkmn.equipment[slotid] != 0
		ftEquipmentMoves($player.party[@index],pkmn.equipment[slotid],false) 
	end
	pkmn.equipment[slotid] = item
	ftEquipmentMoves(pkmn,item,true)
end

module GameData
	class Item
		def includes_flag?(flagarray)
			ret = false
			flagarray.each do |i|
				if has_flag?(i)
					ret = true
				end
			end
			return ret
		end
	end
end

def ftEquipmentMoves(pkmn,item,learn = true, silent = false)
	getMove = ftGetMoveFromEquipment(item)
	getMove.each do |move|
		if !pkmn.hasMove?(move) && learn && (FeralTankSettings::UNIVERSALMOVES || pkmn.compatible_with_move?(move)) && (FeralTankSettings::LEARNONCE && !pkmn.equipmentmovestrail.include?([move,item]) || !FeralTankSettings::LEARNONCE) 
			learnmove = pbLearnMove(pkmn,move,true,false)
			if learnmove
				pkmn.equipmentmoves.push(move)
				pkmn.equipmentmovestrail.push([move,item])
			end
		elsif pkmn.hasMove?(move) && !learn && pkmn.equipmentmoves.include?(move) && FeralTankSettings::FORGETMOVES
			pkmn.forget_move(move)
			pkmn.equipmentmoves.delete(move)
			if !pkmn.hasMove?(move) && (FeralTankSettings::FORGETMESSAGE_SHOW && silent == false)
				pbMessage(_INTL("{1}{2}{3}{4}{5}",FeralTankSettings::FORGETMESSAGE[0],pkmn.name,FeralTankSettings::FORGETMESSAGE[1],GameData::Move.try_get(move).name,FeralTankSettings::FORGETMESSAGE[2]))
			end
		end
	end
	pkmn.equipmentmoves.each do |move|
		if !pkmn.hasMove?(move)
			pkmn.equipmentmoves.delete(move)
		end
	end
end

def ftEquipmentAbility(pkmn,item,state = 0)
	getAbility = ftGetAbilityFromEquipment(item)
	if getAbility && state == 1
		pkmn.ability = getAbility
	elsif state == 2
		ftRevertBaseAbility(pkmn)
	end
end

def ftEquipmentForm(pkmn,item,state = 0)
	arrayForm = ftGetFormFromEquipment(item)
	if arrayForm 
		ind = arrayForm.find_index(pkmn.species)
		if ind
			if arrayForm[ind] == pkmn.species and arrayForm[ind + 1] == pkmn.form && state == 1
				getForm = arrayForm[ind + 2]
				pkmn.form = getForm
			elsif arrayForm[ind] == pkmn.species and arrayForm[ind + 2] == pkmn.form && state == 2
				getForm = arrayForm[ind + 1]
				pkmn.form = getForm
			end
		end
	end
end

def ftGetRevertForm(pkmn,item)
	arrayForm = ftGetFormFromEquipment(item)
	getForm = pkmn.form
	if arrayForm 
		ind = arrayForm.find_index(pkmn.species)
		if ind
			if arrayForm[ind] == pkmn.species and arrayForm[ind + 2] == pkmn.form 
				getForm = arrayForm[ind + 1]
			elsif arrayForm[ind] == pkmn.species and arrayForm[ind + 1] == pkmn.form 
				getForm = arrayForm[ind + 1]
			end
		end
	end
	return getForm
end

def ftReapplyEquipmentParty(reapplymoves = false)
	$player.party.each do |i|
		ftReapplyEquipment(i,reapplymoves)
	end
end

def ftReapplyEquipment(pkmn,reapplymoves = false)
	ftDefaultEquipment(pkmn) #if Pokemon has not had it's defaults set, sets them now. Does not override anything.
	frm = pkmn.form
	chngfrmitem = nil
	chngablitem = nil
	slotindex = 0
	fullslots = []
	FeralTankSettings::EQUIP_SLOTS.each do |s|
		fullslots.push(s[0])
	end
	fullslots.push("HeldItem") if FeralTankSettings::INCLUDE_HELDITEMS
	fullslots.each do |f|
		currentformchange = false
		currentabilchange = false
		selectitem = pkmn.equipment[slotindex] if f != "HeldItem"
		selectitem = pkmn.item if f == "HeldItem"
		ability = 0
		form = 0
		if selectitem != 0
			arrayindex = 0
			if ftGetAbilityFromEquipment(selectitem)
				ability = 1
			end
			if ftGetFormFromEquipment(selectitem)
				form = 1
			end
		end
		ftEquipmentMoves(pkmn,selectitem,true) if reapplymoves
		ftEquipmentForm(pkmn,selectitem,form)	
		getAbility = ftGetAbilityFromEquipment(selectitem)
		if getAbility
			ftEquipmentAbility(pkmn,selectitem,ability)	
			currentabilchange = true
		end
		if frm != ftGetRevertForm(pkmn,selectitem)
			currentformchange = true
		end
		chngfrmitem = selectitem if currentformchange
		chngablitem = selectitem if currentabilchange
	end
	ftRevertBaseAbility(pkmn) if !chngablitem
	ftEquipmentForm(pkmn,chngfrmitem,2) 	if chngfrmitem
	pkmn.calc_stats
end