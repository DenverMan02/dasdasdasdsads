#===============================================================================
# *** FERAL TANK - README ***
# A classical RPG equipment system for your Pokemon! 
# Includes minor QoL adjustments to held items!
#===============================================================================

##CURRENT VERSION##
# SWORD (1.2)
#=# Initial Release
# Potential Roadmap (possible, not currently planned):
#=# SHIELD - Trainer support/Trainers.txt integration, Job System
#=# ARMOR - Optional Item.txt integration, Advanced Job System
#=# CROWN - Additional features and updates, Skill Trees?

#Welcome to Feral Tank, a simple equipment system for Pokemon Essentials v21.1! 
#Feral Tank introduces simple new properties to the behind-the-scenes definitions of Pokemon to allow storage of 'equipment'. To make life simple, it also lets you handle Held Items!
#You can define equip slots in the settings and then give any item the same definition as an item flag - then as long as your Player has that item, they can equip it to that slot on any Pokemon!
	#Individual slots can be locked until a game switch is enabled.
		#You can still equip to locked slots, the player can't touch them at all - if you want, you can force certain slots to be set by an event until you're ready to let the player have full freedom!
		#You can totally hide locked slots if you like!
	#Individual Pokemon can be banned from using specific slots based on a combo of species and form.
		#Item flags can override these - so you can stop your Rotom from holding Weapons but still give him a special Rotom Weapon all of his own!
	#Wild Event Pokemon can have their Equipment set also - so yes, you can capture a fully equipped Armored Mewtwo!
		#Trainers are not current supported as this requires additional alteration to how trainer data is defined; similar effects can be natively achieved with the default EV/IV calculations.
	#Equipment does not visually display on Pokemon, it is just behind-the-scenes.
	#Equipment effects are defined in a script, not in Items.txt. This helps keep things as compatible as possible with other plugins.
		#Similarly, any item (including held items) can be given a second definition via the same script to display as shortened 'help text' on the Equipment menu only.
		#Held Items can be given the same bonuses as equipment - meaning yes, your players can sacrifice this slot for more armor, and existing items can give bonuses!
		#Bonuses can be negative - but they can't go below 1, for obvious reasons.
		#Effects as supported in version 1.1 are stats, nature and learnable moves.
			#Stats are HP, Attack, SpAttack, Defense, SpDefense and Speed.
				#Boosts may be given to base stats, IVs, EVs, Level bonuses and 'flat rate' bonuses (i.e. a flat rate bonus of 20 is whatever the stat calculates to, + 20 additional points).
				#Boosts are temporary based on the equipment only and reset when the equipment is removed.
				#Boosts are additive; you can have a boost for every stat and type of bonus possible on a single item.
					#Additionally, as long as the line in 01_setup_equipment returns a valid integer, you can do math if you'd like. The default files gives the example of the Twisted Spoon adding 2 SpAtk per other Pokemon are in the party at a flat rate, and the lagging tail providing the opposite effect for Defense (+2 for every empty slot!)
					#Note that stat calculations are not automatic, they're a script that is run - so math on things like the party will actually only take effect *when* the player's stats are calculated.
			#Natures are not actually changed, it just adjusts what nature is used for the Pokemon's stat calculations - meaning an Eevee of Rash nature equipping an item that makes it Hasty will still show as Rash, and Rash will be used as normal when that item is unequipped. Item and Move effects requiring specific natures will use the Pokemon's actual nature, not the equipment nature.
				#Nature overwrites are on a 'last one wins' basis - if multiple nature-affecting equipment items are checked, the last one checked will be the nature used. I encourage limiting nature changes to a specific slot.
			#Moves are per-item.
				#Items can teach more than one move.
				#Depending on your settings, moves can be taught universally or based on standard tutor move restrictions.
				#Depending on your settings, moves can be restricted to each Pokemon only successfully learning them once from a specific item.
				#Depending on your settings, moves can be forgotten when the item is unequipped.
	#Equipment does not natively read as 'additional' held items - so, for example, if you make the POISONBARB a weapon, it won't trigger the effect unless in the standard held item slot.
		#Similarly, moves impacted by the presence of a held item will not be affected unless that item is in the traditional held item slot.
		#Implementation of equipment into item and move effects is left to individual fan game developers.
	#'Auto-Equip' is introduced as an option. You can toggle Held Items to be automatically re-equipped after battle as long as one is present in the bag. This occurs *after* battle, so you can't just keep curing your confusion mid-battle.
	#Non-Standard Buttons can be remapped in the setup file - these are Unequip Slot, Unequip All, Auto-Equip Toggle and Show Help.
		#Show Help calls a Common Event to simplify showing potentially complicated text. In theory, this button can be repurposed.
	#Feral Camera is integrated to adjust various graphics based on the criteria of default, Pokemon's First Type, Pokemon's Species and Pokemon's Species+Form, in priority order lowest to highest.
		#Affects the menu pane, background, auto-equip icon, category icons and equipment item boxes.
		#This is entirely optional, the defaults may be used in all cases with no downside.
		
#FUNCTIONS:
	#ftUnequipAll(pkmn,steal?,held?)
		#unequips all equipment from a specified Pokemon. If steal is true, the player does not get the items in their bag. If it is false, the equipped items are added to the bag. If held is true, held items will be affected also.
	#ftForceUnequipParty(steal?,held?)
		#same as ftForceUnequip but processes the entire party.
	#ftUnequipSlot(pkmn,slot,steal?)
		#Same as ftUnequipAll except only touches a single slot. 
			#Slot will be the identifier as per the setup file - "HeldItem" is the name of the held item slot.
	#ftForceEquip(item,pkmn,slotid)
		#Adds the given item to the Pokemon's equipment in the slot id.
			#Slot ids are 0-index, so slot 0 is the first, slot 1 is the second etc.
		#This does not add from the bag - so will be the same as giving the player an item. 
	#ftEquipped?(item,pkmn,held?)
		#A simple true/false check if an item is equipped to a Pokemon in any slot. Can be used for puzzles, doors, moves etc.
		#Item should be in the format e.g. :POTION. 
		#If held is true, held item will be checked also. If false, it won't be.
	#ftGetStatBoost(pkmn,stat)
		#A debug command - tells you what the boosts to each level will be for an item. This is the method called by the revised stat calculations. stats possible to select are :HP, :ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED.
	#ftGetNatureOverride(pkmn)
		#A debug command - tells you if the Pokemon's nature is being overriden for stat calculations.
	#ftPartyRecalcStats 
		#Debug command - Quickly forces the party's stats to be recalculated. 
	#ftFlagPass(item,pkmn,slot)
		#Debug command - confirms if an item is valid for a pokemon and slot combo by checking flags beyond the default permissions. Returns true or false as appropriate - in theory, you could check if the pokemon in your first party slot can wield the legendary sword Excalibur by passing ftFlagPass(:EXCALIBUR,$player.party[0],"eqrighthand_shiny").
		#"helditem" is the slot name for held items.
	#Item.includes_flag?(["array","of","flags"]) has been added, so you can check if any from a list of flags passed as an array is present on an item, same as the default item.has_flag?
	
	#New in v1.2:
		#ftReapplyEquipmentParty and ftReapplyEquipment(pkmn) - reapplies all equipment effects on a Pokemon (or the party) based on their current equipment. This also recalculates stats.
	
#COMPATABILITY
	#Adds to class Pokemon the following attributes: :equipment, :helditemauto.
	#Overwrites the following class Pokemon scripts: calcHP, calcStat, calc_stats
		#calcHP, calcStat are broad rewrites. calc_stats only adjusts two lines and adds fallback minimums to a few others.
	#The following MenuHandlers have been adjusted: 
		#	:pause_menu (addition of :ftequipmentmenu	)
		#	:party_menu 
			#	addition of :ftequipmentmenu_party	
			#	rewrite to conditions of :item
			#	rewrite of submenu :party_menu_item (:give and :take)
	#A non-overwriting addition has been made to the following EventHandler: :on_end_battle
	#NEW IN v1.2: A change has been added to class PokemonEvolutionScene > pbEvolutionMethodAfterEvolution. Adds the following call. If you have another script that changes this, delete or comment out this section in 02_main (it is clearly marked) and insert the following call after @pokemon.action...:
		#		ftReapplyEquipment(@pokemon) 

#ITEM FLAGS
	#You can add the name of any slot to an item as a flag to make it valid for that slot.
		#HeldItem is the name of the HeldItem slot, but this is not a valid flag. It is instead used as the slotname for the flag additions below. HeldItems will still be valid by the standard held item rules (no HM/TM, no Key Items).
	#The following suffixes can be added to any slot to make a new, valid flag, that will be checked as per various rules. These overwrite slot ban settings. Note these are the formats e.g. eqrighthand_male, helditem_fused, eqfeet_notshiny. 
		#	_male , _female , _genderless 
		#	_notmale , _notfemale , _notgenderless
		#	_shiny , _notshiny
		#	_SPECIES (i.e. eqrighthand_PIKACHU)
		#	_SPECIES_FORM (i.e. eqrighthand_PIKACHU_1)
		#	_fused , _notfused
		#	_POKEBALL (e.g. eqrighthand_MASTERBALL )
		#	_obtain_id (0 (met), 1 (as ), 2 (traded), 4 (fateful encounter) (e.g. eqrighthand_obtain_4 would be a fateful)
		#	_happy , _veryhappy , _maxhappy (160,220,255 or higher, respectively)
		#	_neutral , _unhappy (less than 160, 100 respectively)
		#	_cool , _beauty , _cute , _smart , _tough , _sheen (must be 160 or higher each, same as base modern happiness)
		#	_type_TYPE (e.g. eqrighthand_type_WATER ); can be first or second type
		#	_type1_TYPE , type2_TYPE (must be that respective type in that type slot; so a FIRE,FIGHTING will not be type2_FIRE)