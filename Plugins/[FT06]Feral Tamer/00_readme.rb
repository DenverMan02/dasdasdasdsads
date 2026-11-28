#===============================================================================
# *** FERAL TAMER - README ***
# Adds adapted versions of the Conversion mechanics from Digimon Story games.
#===============================================================================

##CURRENT VERSION##
# Sun (1.0.2)
#=# Initial Release
#===# Bugfixes version 03-08-26
# Planned Roadmap (subject to change):
#=#  Moon (2.0) - New feature
#=#  UltraSun (3.0) - Tweaks
#=#  UltraMoon (4.0) - Final Release 

#Adds the two essential mechanics of the Digimon Story games (modelled most directly off the most recent iteration, Digimon Story: Time Stranger). 
#Both functions are optional; to disable Conversion, remove the file marked 06_optional_convert_battlecode.

	#CONVERT
		#Every battle increases the conversion rate of a Pokemon by a set amount. When at or above 100%, they can be converted into a usable Pokemon.
		#Options include:
			#Pokeball Styles: Always the same, thresholds (normal at 100, great at 125, ultra at 150 etc) or select from bag. The latter can be used to ensure conversion can only occur with a valid Pokeball.
			#Level Styles: Match Party Highest, Match Party Average, Match Party Lowest, Badge-Based, Level 1*, Conversion Rate - define what level your converted Pokemon will start at, with thresholds (100% conversion and Match Party Highest might be Highest Level x 0.75 as opposed to 200% meaning x1.0, for example.
			#Conversion Triggers: define wild-only, trainer-only or both! Also set a switch that, when false, prevents conversion entirely.
			#Conversion Rate Limit: default 200%, allowing conversion at 100%, but both values can be adjusted. Note that this will have some flow-on impacts with other settings!
			#Conversion Rate Frequency: set level, wild/trainer differences and/or flag-based (a 'rookie' first-stage Pokemon converts faster than a 'mega' final stage one!). Also set when the rate increase actually applies (start of battle, end of battle or both)!
		#Graphics layers:
			#Shiny layer - a layer that shows behind the Pokemon's graphic to indicate it is shiny.
			#Rate layer - a layer that shows based on conversion rate (Shown if above 100%, hidden if below 100%). Has two graphics, one that shows at 200% and one that shows at 100%.
			#Camera layer - a graphic that displays behind everything else, including the window graphics. This displays either a generic image or, if present, a graphic based on the Pokemon's first type (e.g. showing a Water scene for a Water Pokemon). Custom images can be used! If a file called CAMERA_UNOWN, for example, is present, Unown will show a custom image. Will work for any Pokemon as long as the name is CAMERA_ID as per the Pokemon PBS. Forms are included using the standard essentials combined notation, e.g. UNOWN_1, KYUREM_1 - just note that if they are included in the RANDOMFORMS array in setup, the menu treats that as form 0 until it is time to create the 'mon.
			
		#Forms are treated as separate Pokemon, unless included in either the IGNOREFORMS or RANDOMFORMS settings. Pokemon that set forms on creation (e.g. Indeedee, which sets form based on Gender) should be included in IGNOREFORMS to avoid adding INDEEDEE form 0 and INDEEDEE form 1 as separate entries. 
		#Add the flag NoConvert to any Pokemon / forms you don't want to convert (e.g. Megas, special bosses etc). e.g. Flags = NoConvert
		#If you encounter a Shiny, the Shiny attribute will be permanently added to that Pokemon *until* you convert them, so you *will* get your shiny. Once converted, the shiny attribute will be dropped from the next species of that Pokemon unless you encounter another.
		
		#Modifiers can be set to adjust rate of learning pokemon - including species flags, game variables and on shiny encounter.		
			
		#Conversion data is stored in an array in the $PokemonGlobal data - $PokemonGlobal.convertarray; BE VERY CAREFUL if manipulating this directly! Please use the special commands below if you can.
		#Code changes may be incompatible with some battle-based plugins. They are designed to be easy to make compatible with other plugins that make small changes - see 06_optional_convert_battlecode for the lines and where to put them, the changed sections are clearly marked.
		#CODE CHANGED: 
			#class Battle > pbStartBattleFirstMessage
			#class Battle > pbSendOut
			#method added to the pause menu to call the conversion screen.
			
	#EVOLUTION MENU
		#Note on form changes - you can handle form changes manually with this method, where previously they would be triggered by something else. If you do this, be aware that it does not automatically overwrite FormHandlers that come default in Essentials. ROTOM, for example, has a specific handler to learn certain moves on form change. If you set ROTOM up to change via the Evolution Menu, these moves can be handled in the traditional way (i.e. making it a level 0 move in that Form's learnset) as those checks are done every time you evolve. If you do not clear out the ROTOM FormHandler, you will likely get a double up. This is equally true of Pokemon whose forms change based on certain situations (e.g. if you want to change Burmy to 'select a form' instead of 'based on environment', you will need to remove the Burmy FormHandler).
			#It is recommended you create a new script to supercede the default Essentials scripts rather than modify them. The below line, for example, will remove the default essentials ROTOM handler if placed in a new script without the # at the start.
			# MultipleForms.register(:ROTOM, { "onSetForm" => proc { |pkmn, form, oldForm|	return true }	})
		#Swap between Evolve and Devolve (if possible) with AUX1/AUX2 (default Q/W).
			
			
	#SPECIAL COMMANDS:
		#	ftFeralTamerConvertMenu_Call - opens the conversion screen. 
		#	ftTamerConvertManualAdd(:mon,rate,form,shiny)
			#e.g. ftTamerConvertManualAdd(:KIRLIA,200,0,true) will add a full rate shiny Kirlia to your conversion list. If you have a Kirlia already in your list, it will add 200 to the existing recorded rate (i.e. set it to the Maximum) and turn it Shiny. (:KIRLIA,-100,0,false) will remove 100 from that same Kirlia's conversion rate - but it won't turn it non-shiny, as the shiny state takes precedence.
		#	ftTamerConvertManualClear(:mon,form)
			#deletes the matching record, effectively resetting that 'mon; e.g. (:KIRLIA,0) will nuke Kirlia from your list.
		# 	ftTamerDebugClearConvertArray
			#emergency use only! totally wipes out your conversion list.
		#	ftTamerDebugPrintConvertArray
			#For debugging - prints out the conversion array in the format [[:mon,rate,form,shiny],[:mon,rate,form,shiny],etc].
		#	ftDebugCheckPokemonLevels
			#For debugging - prints out the base numbers for conversion levels (highest level and balanced party level).
		#	ftDebugTamerRateMax
			#You shouldn't ever need this, but just in case your conversion rate somehow ends up over 200, this will pull it back down.
			
#KNOWN BUGS:
	#EVOLUTION MENU:
		#CANNOT BE FIXED: If you fuse a fusion, you will delete the original fused 'mons data - e.g. if Arcanine is a fusion of Growlithe and Rapidash, but then evolves into Entei, then devolves into... and evventually becomes Growlithe again without defusing. This is because fused data is just stored in a field and is wiped each time it is set. The second mon has the fusion pair's species store in it's fused data for integrity checking so that will *also* be deleted. TL;DR - you can't stack fusions. You can only split fusions by being the fused species and devolving. A confirmation message is shown in this instance to prevent accidental overwriting.