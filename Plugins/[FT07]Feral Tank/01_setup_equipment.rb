#===============================================================================
# *** FERAL TANK - EQUIPMENT SETUP ***
# These are the default supported attributes. It's as simple as adding the :ITEMID for your item to this list under the appropriate heading. Items can go under multiple headings.
#===============================================================================

#SECTIONS: 
#- BOOST DEFINITIONS
#- NATURE DEFINITIONS
#- MOVE LEARNING
#- DESCRIPTION OVERRIDES

#How ftEquipmentBoosts works - it checks each equipped item on the Pokemon. It adds together every matching boost for the combo of stat, type and item (base stats, ivs, evs, levels and flat rate). It then pushes that boost to the appropriate part of the boost array for that stat.

# BOOST DEFINITIONS
def ftEquipmentBoosts(pkmn,stat,type)
	boost = 0
	equip = []
	pkmn.equipment.each do |i|
		equip.push(i)
	end
	item = pkmn.item
	equip.push(GameData::Item.try_get(item).id) if item
	if equip != []
		equip.each do |i|
			if i != "0"
			#HP Modifiers
				if stat == :HP
					if type == "base"
						if [:WOODENCROWN,:MYTHRILCROWN,:KINGSCROWN].include?(i)
							boost += 10
						end
					elsif type == "iv"
						if [:MYTHRILCROWN].include?(i)
							boost += 20
						end
					elsif type == "ev"
					elsif type == "level"
					elsif type == "flat"
						if [:KINGSCROWN].include?(i)
							boost += 20
						end
					end
			#ATTACK Modifiers
				elsif stat == :ATTACK
					if type == "base"
						if [:WOODENSWORD,:MYTHRILSWORD,:KINGSSWORD].include?(i)
							boost += 10
						elsif [:WOODENCLOAK,:MYTHRILCLOAK,:KINGSCLOAK].include?(i)
							boost += 5
						end
					elsif type == "iv"
						if [:MYTHRILSWORD].include?(i)
							boost += 20
						end
					elsif type == "ev"
						if [:MYTHRILCLOAK,:KINGSCLOAK].include?(i)
							boost += 10
						end
					elsif type == "level"
					elsif type == "flat"
						if [:KINGSSWORD].include?(i)
							boost += 20
						elsif [:KINGSCLOAK].include?(i)
							boost += 8
						end
					end
			#DEFENSE Modifiers
				elsif stat == :DEFENSE
					if type == "base"
						if [:WOODENSHIELD,:MYTHRILSHIELD,:KINGSSHIELD].include?(i)
							boost += 10
						elsif [:WOODENARMLET,:MYTHRILARMLET,:KINGSARMLET].include?(i)
							boost += 5
						end
					elsif type == "iv"
						if [:MYTHRILSHIELD].include?(i)
							boost += 20 
						end
					elsif type == "ev"
						if [:MYTHRILARMLET,:KINGSARMLET].include?(i)
							boost += 10
						end
					elsif type == "level"
					elsif type == "flat"
						if [:KINGSSHIELD].include?(i)
							boost += 20
						elsif [:KINGSARMLET].include?(i)
							boost += 15 
						elsif [:LAGGINGTAIL].include?(i)
							boost = 10 - (($player.party.length - 1 ) * 2)
						end
					end
			#SPECIAL_ATTACK Modifiers
				elsif stat == :SPECIAL_ATTACK
					if type == "base"
						if [:WOODENGLOVES, :MYTHRILGLOVES,:KINGSGLOVES].include?(i)
							boost += 10
						elsif [:WOODENCLOAK,:MYTHRILCLOAK,:KINGSCLOAK].include?(i)
							boost += 5
						elsif [:WOODENGLASSES,:MYTHRILGLASSES,:KINGSGLASSES].include?(i)
							boost += 5
						end
					elsif type == "iv"
						if [:MYTHRILGLOVES].include?(i)
							boost += 20
						end
					elsif type == "ev"
						if [:MYTHRILCLOAK,:KINGSCLOAK].include?(i)
							boost += 10
						end
					elsif type == "level"
					elsif type == "flat"
						if [:KINGSGLOVES].include?(i)
							boost += 20 
						elsif [:KINGSCLOAK].include?(i)
							boost += 8
						elsif [:TWISTEDSPOON].include?(i)
							boost = ($player.party.length - 1 ) * 2
						end
					end
			#SPECIAL_DEFENSE Modifiers
				elsif stat == :SPECIAL_DEFENSE
					if type == "base"
						if [:WOODENARMOR,:MYTHRILARMOR,:KINGSARMOR].include?(i)
							boost += 10
						elsif [:WOODENARMLET,:MYTHRILARMLET,:KINGSARMLET].include?(i)
							boost += 5
						elsif [:WOODENGLASSES,:MYTHRILGLASSES,:KINGSGLASSES].include?(i)
							boost += 5
						end
					elsif type == "iv"
						if [:MYTHRILARMOR].include?(i)
							boost += 20
						end
					elsif type == "ev"
						if [:MYTHRILARMLET,:KINGSARMLET].include?(i)
							boost += 10
						end
					elsif type == "level"
					elsif type == "flat"
						if [:KINGSARMOR].include?(i)
							boost += 20
						elsif [:KINGSARMLET].include?(i)
							boost += 15 
						end
					end
			#SPEED Modifiers
				elsif stat == :SPEED
					if type == "base"
						if [:WOODENBOOTS,:MYTHRILBOOTS,:KINGSBOOTS].include?(i)
							boost += 10
						end
					elsif type == "iv"
						if [:MYTHRILBOOTS].include?(i)
							boost += 20 
						end
					elsif type == "ev"
					elsif type == "level"
					elsif type == "flat"
						if [:KINGSBOOTS].include?(i)
							boost += 20
						elsif [:LAGGINGTAIL].include?(i)
							boost -= 200
						end
					end
				end
			end
		end
	end
	return boost
end

#NATURE OVERRIDES - only impacts direct stat calculations. The Pokemon's nature is unchanged for the purposes of battle or other effects.
def ftNatureBoosts(pkmn)
	nature = 0
	equip = pkmn.equipment
	if equip != [] && equip != nil
		equip.each do |i|
			if [:WOODENCLOAK,:MYTHRILCLOAK,:KINGSCLOAK].include?(i)
				nature = :HASTY
			elsif [:WOODENBOOTS,:MYTHRILBOOTS,:KINGSBOOTS].include?(i)
				nature = :GENTLE
			elsif [:MYTHRILSWORD,:KINGSSWORD].include?(i)
				nature = :RASH
			end
		end
	end
	return nature
end

#MOVE LEARNING - if the :ITEM is equipped, the :MOVE(s) will be learned (depending on your settings).
def ftGetMoveFromEquipment(item)
	move = []
	if [:WOODENSWORD,:MYTHRILSWORD].include?(item)
		move = [:FALSESWIPE,:HONECLAWS]
	elsif [:KINGSSHIELD,:KINGSSWORD].include?(item)
		move = [:FURYCUTTER]
	elsif [:KINGSBOOTS].include?(item)
		move = [:EXTREMESPEED]
	elsif [:WOODENGLASSES,:MYTHRILGLASSES,:KINGSGLASSES].include?(item)
		move = [:FORESIGHT,:PSYWAVE,:TELEKINESIS]
	end
	return move
end

#ABILITY OVERWRITING - if the :ITEM is equipped, the :ABILITY will be used until it is removed.
def ftGetAbilityFromEquipment(item)
	ability = false
	if [:WOODENSWORD,:MYTHRILSWORD].include?(item)
		ability = :INTIMIDATE
	elsif [:KINGSSHIELD,:KINGSSWORD].include?(item)
		ability = :STURDY
	elsif [:KINGSBOOTS].include?(item)
		ability = :LEVITATE
	elsif [:WOODENGLASSES,:MYTHRILGLASSES,:KINGSGLASSES].include?(item)
		ability = :COMPOUNDEYES
	end
	return ability
end

#FORM OVERWRITING - if the :ITEM is equipped, the :POKEMON's form will change to the number specified until it is unequipped. Format is [:POKEMON, previous form, new form, :POKEMON, previous form, new form, :POKEMONetc etc etc].
def ftGetFormFromEquipment(item)
	form = []
	if [:WOODENSWORD,:MYTHRILSWORD].include?(item)
		form = [:ROTOM,0,1,:ZACIAN,0,1,:ZAMAZENTA,0,1,:AEGISLASH,0,1,:DEOXYS,0,1]
	elsif [:KINGSSHIELD,:KINGSSWORD].include?(item)
		form = [:ROTOM,0,2,:TORNADUS,0,1,:DEOXYS,0,2]
	elsif [:KINGSBOOTS].include?(item)
		form = [:ROTOM,0,3,:LANDORUS,0,1,:DEOXYS,0,3]
	elsif [:WOODENGLASSES,:MYTHRILGLASSES,:KINGSGLASSES].include?(item)
		form = [:ROTOM,0,4,:THUNDURUS,0,1]
	end
	return form
end

# DESCRIPTION OVERRIDES - will display instead of the item's description text if defined. While many held items descriptions are fine (yeah, we get it, it's a weird twisted spoon) and it doesn't matter too much if the description goes over the screen's 44-character limit, if you have a specific value of importance that needs communicating you can do so here in a shorter form if you wish.
def ftEquipmentDescriptions(item)
	description = -1
	if item == :WOODENSWORD
		description = "+10 base ATK."
	elsif item == :MYTHRILSWORD
		description = "+10 base ATK. +20 ATK IV. Nature: Rash."
	elsif item == :KINGSSWORD
		description = "bATK+10. ATK+20. N: Rash. A: Sturdy. Volatile."
	elsif item == :WOODENCROWN
		description = "+10 base HP."
	elsif item == :MYTHRILCROWN
		description = "+10 base HP. +20 HP IV."
	elsif item == :KINGSCROWN
		description = "+10 base HP. +20 HP."
	elsif item == :WOODENSHIELD
		description = "+10 base DEF."
	elsif item == :MYTHRILSHIELD
		description = "+10 base DEF. +20 DEF IV."
	elsif item == :KINGSSHIELD
		description = "+10 base DEF. +20 DEF."
	elsif item == :WOODENGLOVES
		description = "+10 base SpATK."
	elsif item == :MYTHRILGLOVES
		description = "+10 base SpATK. +20 SpATK IV."
	elsif item == :KINGSGLOVES
		description = "+10 base SpATK. +20 SpATK."
	elsif item == :WOODENARMOR
		description = "+10 base SpDEF."
	elsif item == :MYTHRILARMOR
		description = "+10 base SpDEF. +20 SpDEF IV."
	elsif item == :KINGSARMOR
		description = "+10 base SpDEF. +20 SpDEF."
	elsif item == :WOODENBOOTS
		description = "+10 base SPD. Nature: Gentle."
	elsif item == :MYTHRILBOOTS
		description = "+10 base SPD. +20 SPD IV. Nature: Gentle."
	elsif item == :KINGSBOOTS
		description = "+10 base SPD. +20 SPD. Nature: Gentle."
	elsif item == :WOODENCLOAK
		description = "+5 base ATK/SpATK. Nature: Hasty."
	elsif item == :MYTHRILCLOAK
		description = "+5 base/+10 EV ATK/SpATK. Nature: Hasty."
	elsif item == :KINGSCLOAK
		description = "+5 base/+8 flat ATK/SpATK. Nature: Hasty."
	elsif item == :WOODENARMLET
		description = "+5 base DEF/SpDEF."
	elsif item == :MYTHRILARMLET
		description = "+5 base DEF/SpDEF. +10 DEF/SpDEF EV."
	elsif item == :KINGSARMLET
		description = "+5 base DEF/SpDEF. +8 DEF/SpDEF."
	elsif item == :WOODENGLASSES
		description = "+5 base SpATK/SpDEF."
	elsif item == :WOODENGLASSES
		description = "+5 base SpATK/SpDEF. +10 SpATK/SpDEF EV."
	elsif item == :WOODENGLASSES
		description = "+5 base SpATK/SpDEF. +8 SpATK/SpDEF."
	end
	return description
end