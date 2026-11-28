#===============================================================================
# *** FERAL TANK - SETUP ***
# A classical RPG equipment system for your Pokemon! 
# Includes minor QoL adjustments to held items!
# You can find various settings for the system here.
#===============================================================================

module FeralTankSettings

	#EQUIPMENT SETTINGS
		#Equipment slots are simply a definition of itemflag, menu icon and game switch.
			#itemflag is a flag given in the items.txt PBS definition. If this flag is present on the item, it can be equipped in that slot. Multiple can be given to equip an item in multiple slots. This is a simple text string.
				#Pokemon can be banned from using specific slots (see below) - you can override that ban by giving the item the flag itemflag_any, e.g. Flags = eqrighthand_any - the _any suffix will bypass the block.
				#You can also give additional suffixes like eqhead_male or helditem _happy - see the readme for the full list.
			#menu_icon is a graphic file present in \pluginFeralTank\Icons
			#game switch is the ID of a simple default in-game switch. when true / on, this slot will be usable, when false / off it will be locked. Set to 0 to not use / have the slot always be unlocked. Otherwise, you can regulate how many slots are available - maybe it's badge based!
				#note - the first slot cannot be locked, ever. A valid game switch turned on will still be ignored.
				#You can, however, make EQUIP_SLOTS = [] to have no equip slots at all - should you, for example, just want to have an elaborate Held Item menu.
 	EQUIP_SLOTS = [
	["eqrighthand","icon_sword",0], #format is itemflag,menu icon,game switch. 
	["eqlefthand","icon_shield",0],
	["eqhead","icon_head",0],
	["eqbody","icon_body",200],
	["eqfeet","icon_feet",0]
	]
		#IMPORTANT NOTE!! Default spacing allows for 6 slots, including the Held Item if enabled. You can fit more with narrower slots, but Icon display will be affected. Current spacing is to accomodate the 48px item icons of default essentials - if your item icons are smaller, you may well fit more rows neatly!
		#The menu_icon for Held Items is icon_held
	INCLUDE_HELDITEMS = true #If true, held items will be included as the final equipment slot.
	COLLAPSE_UNUSABLE = false #if true, locked slots will be skipped. If false, locked slots will show with the equipslotbg_locked variant. This does *not* impact banned slots per Pokemon - only global game switch-hidden slots.
	CAMERA_USESUBFOLDER = 2 #An integer of number 0, 1 or 2.
		# If 2, will check \UI\pluginFeralCamera\FeralTank\ first and then \UI\pluginFeralCamera\ if no valid image can be found. Non-Background UI elements will use \UI\pluginFeralTank if no backup can be found.
		# If 1, will check \UI\pluginFeralCamera\FeralTank\.  Non-Background UI elements will use \UI\pluginFeralTank if no backup can be found.
		# If 0, will check \UI\pluginFeralCamera\.  Non-Background UI elements will use \UI\pluginFeralTank if no backup can be found.
	SHOW_POKEMON = true #if true, shows the Pokemon's sprite beneath their name.
	DEXART_USECUSTOMPOKEMON = [false,"art"] #Format is [state, "folder"]. If using my plugin DexArt, you can use custom art instead of the Pokemon graphics. It will check this folder, and use the standard Pokemon Front Sprites if nothing is found. Only checked if SHOW_POKEMON is true.
	DEXART_USECUSTOMICONS = [false,"art"] #Format is [state, "folder"]. If using my plugin DexArt, you can use custom art instead of the Pokemon icons. It will check this folder, and use the standard Pokemon icons if nothing is found.
		#Do not switch on either DEXART setting if not using my DexArt plugin!!
	
	EQUIPMENTSLOTS_X = 210
	EQUIPMENTSLOTS_ICON_X = 462
	EQUIPMENTSLOTS_MENUICON_WIDTH = 48
	EQUIPMENTSLOTS_Y = 64
	EQUIPMENTSLOTS_HEIGHT = 48
		#Placement details for the equipment slots.
	EQUIPMENTSLOTS_TEXT_X = 228
	EQUIPMENTSLOTS_TEXT_Y = 78
		#Placement details for the equipment slots' text details. Spacing is the same as the boxes.
	TEXT_COLOR = [40, 40, 40]
	TEXT_SHADOW = [150, 150, 150]
		#RGB color for the equipment text.
	
	NAME_X = 6
	NAME_Y = 60
	NAME_TEXT_COLOR = [250, 250, 250]
	NAME_TEXT_SHADOW = [80, 80, 80]
		#Same values, but just for the current Pokemon's name display.
	
	STATS_X = 80
	STATS_Y = 260
	STATS_SPACING = 32
	STATS_COLUMN_SPACING = 82
	STATS_TEXT_COLOR = [250, 250, 250]
	STATS_TEXT_SHADOW = [80, 80, 80]
	STATS_ORDER = ["hp","speed","attack","defense","spattack","spdefense"]
		#order that stats are written, 2 per column in this order (i.e. 1,2,new line,3,4). 
		#valid values are "hp","speed","attack","defense","spattack","spdefense"
	ABILITY = [true,30,232] 
		#Format [show?,x,y] - if show is true, will write the Pokemon's ability at the x and y coordinates.
		
	DESCRIPTIONLINES = 1 #if 1, renders a single line of text at the bottom of the screen. 2 or higher, displays a fullsize message window of that many lines instead.
	DESCRIPTION_SHOWWINDOW = true #if true and DESCRIPTIONLINES is 2 or higher, the window skin of the message box will be shown. If false, it will be hidden.
		
	DESCRIPTION_EMPTYTEXT = "Nothing equipped." #displays when selecting an item without a description.
	DESCRIPTION_BANTEXT = "Only special equipment may be used." #displays when selecting an item without a description.
	DESCRIPTION_LOCKTEXT = "Nothing can be equipped right now." #displays when the slot is locked.
	
	BUTTONS = ["QUICK_UP","ACTION","SHIFT","QUICK_DOWN"] #[Unequip, AutoEquip Toggle, Help, Unequip All]. Valid buttons are "QUICK_UP", "QUICK_DOWN" "ACTION", "SHIFT" by default - see the new v22 Input mapping to add more - Shift is added by this plugin (see the bottom of this page).
	HELP_COMMONEVENT = [true,11] #Format is [state, Common Event Id]. If state is true, will run the common event of the given id when pushing the "help" button. Use this to call a message with your help text (etc) - I am using this method to make it as easy as possible by using the standard essentials editor text markup rather than setting this in a text box.
	
	#BANNED SLOTS - an array of arrays in the same order as your equip slots. If a pokemon is present, they cannot use that slot - no items will appear. 
		#FORMAT is :[SPECIES,form] ; if form is -1, form will not be checked. Gender or other identifiers are not accounted for as these do not, in default Pokemon logic, have a large enough impact on design compared to (for example) Wash Rotom, Fan Rotom and Heat Rotom having grip-capable "hands" that base, Mow, Stereo and arguably Frost do not. By the same token, the Weather Genies do not have legs in their Incarnate forms, so it would make sense to lock those.
		#IMPORTANT: at this time, equipment is *not* affected when a form change occurs, so un-Reveal Glass-ing the Weather Genies as per the above example would leave their Leg Slots equipped. No intention to support this is currently in development. Locked slots can still have their items removed with the unequip hotkey.
			#You can unequip a pokemon by running ftUnequipAll(pkmn). This can be added to your formchange scripts if you know what you're doing.
		#You cannot ban HeldItems.
	BAN_SLOTS = [
	[[:TYNAMO,-1],[:GOLDEEN,-1],[:SEAKING,-1]],
	[[:TYNAMO,-1],[:GOLDEEN,-1],[:SEAKING,-1]],
	[[:KYUREM,1],[:KYUREM,2],[:ROTOM,-1],[:SEAKING,-1]],
	[[:ROTOM,-1],[:MAGIKARP,-1],[:GYARADOS,-1]],
	[[:ROTOM,-1],[:MAGIKARP,-1],[:GYARADOS,-1],[:GOLDEEN,-1],[:SEAKING,-1]]
	]
	BAN_SLOTS_SHOWLOCKED = false #if true, will use the different slot graphics for banned slots. Set to false if you want to give a Pokemon a unique item to compensate, for example - otherwise your player won't ever know it's possible! Unlike locked slots when _COLLAPSE is false, these slots can still be interacted with - this is just aesthetic.
		#Uses the _banned variant of the selectbox graphics.
	
	#For Hold Items, the standard can_hold? rules are observed within the essentials definition of Items (i.e. the items is not marked is_important?, which is Key Items, HMs and TMs). Below is a list of flags (i.e. Flags = IconMail,KeyItem etc in the items.txt PBS). If these flags are present, those items *also* won't be assignable as hold items. Flags are just strings of text not actually defined anywhere - so you can give all of your equipment the flag "NotHeld" and then put "NotHeld" below, for example, and it will batch-exclude all of those without including every individual permutation of possible equipment flag. 
		#Please note that held items are also compatible with the same flag_tags as EQUIP_SLOTS, using the flag HeldItem - e.g. "HeldItem_male". You can override any bans, including the standard can_hold? rules, with these flag variants - so be careful!
	HOLDITEM_ADDITIONALBANS = ["eqhead","eqbody","eqfeet","eqrighthand","eqlefthand"]
	
	ALLOW_PARTYMENU_HELDITEMS = false #if false, disables the Party Menu held items management option. If true, operates as normal. Adjustments have been made to the Party Menu item functions to accomodate. Using these will automatically disable Auto-Equip (to avoid bugs).
	
	#AUTO-EQUIP:  A Quality of Life adjustment that allows Pokemon to automatically add another of their held item *after battle* if one is present. Only takes effect after battle, so you can't stock 99 anti-confusion berries and let this make you immune.
	ENABLE_AUTOEQUIP = true #If true, every Pokemon will always be able to use Auto-Equip.
	TOGGLESWITCH_AUTOEQUIP = 0 #Auto-Equip can only be used when this switch is turned on. Set to 0 to not use, otherwise set to a Game Switch ID. 
	RIBBON_AUTOEQUIP = :AUTOEQUIPRIBBON #As a final option, you can toggle Auto-Equip availability per Pokemon via ribbons. Set to RIBBON_AUTOEQUIP = nil if you don't want to use.
	
	#MOVE LEARNING:
	UNIVERSALMOVES = true #if true, any move learnable from a piece of equipment can be learned by any Pokemon. If false, it must still be traditionally compatible (listed as a tutor move or egg move etc).
	FORGETMOVES = true #if true, any moves taught by equipment items will be forgotten when the item is unequipped.
	FORGETMESSAGE_SHOW = true #if true, show the message below.
	FORGETMESSAGE = ["Oh! "," forgot how to use ","..."] #An array of three parts of a message - displays in the format (part1)(pokemon name)(part2)(move name)(part3) without spaces - e.g. "Oh! Pikachu forgot how to use Thunderbolt..." would be ["Oh! "," forgot how to use ","..."]. You can leave a portion blank by just using "".
	LEARNONCE = true #if true, a Pokemon can only learn a move from a piece of equipment once. This is a per-individual-Pokemon block; that item will still teach the same move to other Pokemon once.
		#Note, move learning plays by the same rules as applying a TM/HM - you will only get a confirmation check if you have to overwrite a move. If you equip an item to a Pokemon with empty slots, it will learn the move and will not be able to again in the future if this is true.
		#If an item teaches multiple moves, a Pokemon can learn one (or multiple) and not all of them. If this happens, the next time the item is equipped, only moves previously learned will be skipped; any that have not been learned before from that item will have an opportunity to be learned.
	
end

#With the changes to v22's handling of keybinding, I have added Shift here to ensure the default behaviour of this script is preserved from v21.1 (here replacing the Special key).
module Input
  SHIFT = 21
end