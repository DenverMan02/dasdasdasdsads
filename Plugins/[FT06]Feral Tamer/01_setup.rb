#===============================================================================
# *** FERAL TAMER - SETUP ***
# Settings for the Feral Tamer functions (Convert and Digivolution).
#===============================================================================

module FeralTamerConfig

	#====== CONVERSION SETTINGS ========#
	
	CONVERT_STYLE = 2 #Styles are 0 (wild only), 1 (trainer only), 2 (wild and trainer).
	CONVERT_TOGGLE_GAMESWITCH = 60 #When this switch is on, you won't gain conversion %.
	CONVERTRATE_BASE = 20
	CONVERTRATE_MODIFIER_VARIABLE = [true,60] 
		#this is added to the base rate in battle. Manual calls (ftTamerConvertManualAdd) are not affected. Values are [state,variable number]. State is true/false - this just determines whether the check happens at all. If it is true, the variable number will be checked. This is the number of a standard game variable as handled by RMXP. You just change that variable and it will be added to your rate until you change it again. Set the variable to 0 whenever not using. If you set it to a negative number (-10 etc) then it will be subtracted. Rate cannot go below 0!
	CONVERTRATE_MODIFIER_FLAGS = ["Rookie","Champion","Ultimate","Mega"]
	CONVERTRATE_MODIFIER_RATES = [30,10,0,-10]
		#if you give a pokemon a flag you list in this array, the base rate will be modified by the matching amount in the _RATES array. e.g. 1st slot in flags gives 1st slot in rates. You can add negatives/reductions, but it cannot go below 0.
	CONVERTRATE_MODIFIER_SHINY = [true,2]
		#values are [state,multiplier]. Your base rate (pre-modifiers) will be multiplied by this amount if you encounter a shiny. Note this is a multiplier, not an addition. 
	
	#MODIFIER ORDER OF OPERATIONS: (Base * Shiny?) + Variable + Flag?
		
	CONVERSION_BATTLE_SE_0 = "Voltorb Flip point"
	CONVERSION_BATTLE_SE_100 = "Voltorb Flip level up"
	CONVERSION_BATTLE_SE_200 = "Mining reveal"
		#SE that plays when conversion rate is above each number.
	RATESHOWTIME = 0.5
		#Time the rate change graphic stays on screen in battle.
	RATEPOPTIME = 0.125
		#Time the rate change graphic takes to pop in and out.
	SHOWRATE_X = 462
	SHOWRATE_Y = 64
		#wait display location X and Y. This affects only the Pokemon's Icon and Rate text; the background is a screen-sized image. This is the literal location of the Rate text - the Icon displays offset to the left-hand side.
		#note - it will always appear from the right-hand-side, so it is not recommended that you change the X except for fine-tuning.
	
	CONVERSIONSCREEN_ERROR = "Nothing to convert!"
		#Displays when there's nothing to convert
	CONVERSIONSCREEN_CAMERASUBFOLDER = 2 # an integer of value 0, 1 or 2.
		#If 2, will check \UI\pluginFeralCamera\FeralTamer_Conversion\ first and then \UI\pluginFeralCamera\ if no valid image can be found.
		#If 1, will check \UI\pluginFeralCamera\FeralTamer_Conversion\.
		#If 0, will check \UI\pluginFeralCamera\
		
	DEXART_USECUSTOMPOKEMON_CONVERSION = [false,"Art"] # Format is [state, "folder"]. If using my plugin DexArt, you can use custom art instead of the Pokemon graphics. It will check this folder, and use the standard Pokemon Front Sprites if nothing is found. 
	DEXART_USECUSTOMICONS_CONVERSION = [false,"Art"] #  Format is [state, "folder"]. If using my plugin DexArt, you can use custom art instead of the Pokemon icons. It will check this folder, and use the standard Pokemon icons if nothing is found.
		#Do not switch on either DEXART setting if not using my DexArt plugin!
		
	CONVERSION_MESSAGE_PRE = ""
	CONVERSION_MESSAGE_POST = " emerged!"
		#Modifies message on conversion. The display is _PRE(Pokemon's Name)_POST (no spaces, so include them in your text), e.g. "A Weedle emerged!"
	CONVERSION_OKTEXT = [false,"*"] #format [state, "text"]. If state is true, displays the given text instead of the icon convOK. If false, the icon is used and the text is ignored.
	
	CONVERSION_FIRST_ME = "Evolution success"
	CONVERSION_ME = "Voltorb Flip win"
		#Plays different MEs based on whether the Pokemon is new to you or not. Set to the same value to not use this feature.
	
	CONVERSIONSCREEN_WINDOW_CHOICES = "Graphics/UI/pluginFeralTamer/choice tech"
	CONVERSIONSCREEN_WINDOW_RATE = "Graphics/UI/pluginFeralTamer/choice 0"
	CONVERSIONSCREEN_WINDOW_HELP = "Graphics/UI/pluginFeralTamer/choice 0"
		#Window Frames can be shown beneath the three main text areas. Use a transparent frame if you are building the area into your graphic.
	
	CONVERSIONSCREEN_BASESTAT_MAX = 250
		#Determines the color of the base stat display bars. By default, if a Base Stat is 1/4 of this amount, it is green. 1/2 is yellow. The remainder is red.
		
	CONVERSIONSCREEN_BALL_STYLE = 3
	CONVERSIONSCREEN_BALL_DATA = []
	CONVERSIONSCREEN_BALL_STYLE_HELP = "Please select a Pokeball"
		#styles are:		
			#0 - use a specific Pokeball every time. Data should be e.g. ["POKEBALL"]. Nothing is used from the player's bag.
				#if _HELP is defined, this will be shown instead. _HELP value should be either nil or "Your text here"
			#1 - use a specific Pokeball every time. Data should be e.g. ["POKEBALL"]. Player must have at least 1 in the bag.
			#2 - use a Pokeball depending on conversion rate. Nothing is used from the player's bag. Data should be e.g. [[100,"POKEBALL"],[125,"PREMIERBALL"],[150,"GREATBALL"],[175,"ULTRABALL"],[200,"MASTERBALL"]]
				#Define _HELP, this will show when a Pokemon cannot be converted (e.g. set to "Unable to convert")
			#3 - select a Pokeball from the player's bag. Player must have at least 1 Pokeball in the bag. Any Pokeball in the Pokeball tab may be used!! _DATA is not used but _HELP is - this is what will display when no Ball is selected.
	
	CONVERT_SHOWHELPMESSAGE = [true,9] #[state,common event id]
		#if true, pressing the SPECIAL key will activate the associated Common Event Id. Use this to call a message with your help text (etc) - I am using this method to make it as easy as possible by using the standard essentials editor text markup rather than setting this in a text box.
	CONVERT_BUTTONS = ["QUICK_UP","ACTION"] #[Help Message,Pokeball Select (if enabled)].
		#Changes the buttons used to activate commands within the menu. Options are "ACTION" (default button Z or Shift), "SPECIAL" (default button D), "JUMPUP" (A), "JUMPDOWN" (S), "AUX1" (Q) and "AUX2" (W). USE (space/C) and BACK (escape/X) are reserved for basic interactions and cannot be used. Both buttons must be assigned, even if not used.

	RATE_STYLE = 1
	RATE_MODIFIER_DATA = [-7,-5,-3,-1,0,1]
		#styles are:
			#0 - 100% = balanced party level, 200% = highest party level.
			#1  - 100% = balanced party + modifier index 0, 120% = bp + mod1, 140% = bp + mod2, 160% = bp + mod3, 180% = bp + mod4, 200% = highest party level.
			#2 - same as 1, except 200% uses bp + mod5
		#Balanced party level uses the default essentials pbBalancedPartyLevel call - any modifications to this by another plugin will affect your output.
	LEVEL_LOWESTPOSSIBLE = 5
		#conversion level can never go below this, even with the rate modifiers above.
		#Note: if you want to generate every Pokemon at level 1 regardless of conversion rate (same as Digimon Story), set lowest possible to 1, RATE_STYLE = 2 and set all MODIFIER_DATA values to -100
	LEVELDISPLAY_UNABLE = "NOT YET ABLE TO CONVERT"
	LEVELDISPLAY_ABLE_PRE = "LEVEL "
	LEVELDISPLAY_ABLE_POST = " AFTER CONVERSION"
		#Modifies the bottom-left of the screen. If less than 100%, _UNABLE displays. Otherwise, the display is _PRE(Level After Conversion)_POST (no spaces, so include them in your text).
	
	IGNOREFORMS = [:CASTFORM, :ROTOM, :PIKACHU, :PICHU, :DEOXYS, :CHERRIM, :DIALGA, :PALKIA, :GIRATINA, :SHAYMIN, :ARCEUS, :TORNADUS, :LANDORUS, :THUNDURUS, :ENAMORUS,  :KELDEO, :MELOETTA, :GENESECT, :GRENINJA, :FURFROU,:AEGISLASH,:XERNEAS,:ZYGARDE,:HOOPA,:WISHIWASHI,:SILVALLY,:MINIOR,:MIMIKYU,:NECROZMA,:MAGEARNA,:CRAMORANT,:TOXTRICITY,:EISCUE,:MORPEKO,:ZACIAN,:ZAMAZENTA,:ETERNATUS,:CALYREX,:INDEEDEE]
		#Any mons in this array will still be scanned but have their form ignored and set to 0 - and thus can be used to make Castform / Rotom / Arceus etc be picked up as their 'correct' form. You can still manually add a specific form, this check is only done when scanning them in battle.
		#The Pokemon.txt PBS flag NoConvert will skip the check entirely. That is recommended instead for Mega forms / 'temporary' forms that occur mid-battle.
	RANDOMFORMS = [:UNOWN,:SHELLOS,:GASTRODON, :BURMY,:WORMADAM, :BASCULIN,:DEERLING,:SAWSBUCK,:VIVILLON,:FLABEBE,:FLORGES,:FLOETTE,:PUMPKABOO,:GOURGEIST,:ORICORIO,:LYCANROC,:MINOR,:SINISTEA,:POLTEAGEIST,:ALCREMIE,:URSHIFU]
	RANDOMFORMS_RANGE = [27,1,1,2,2,3,3,19,4,4,4,3,3,3,2,6,2,2,62,1]
		#Any mons in this array will still be scanned but have their form set to a random one when converted. Their index in the RANDOMFORMS array will be compared to the _RANGE array which will return a random form between 0 and that number. Remember this is 0 indexed, so the 28 forms of Unown convert to 27 possible because A = 0. To prevent accidentally getting e.g. Eternal Flower Floette, make sure that form is a higher ID than the maximum form index in the range.
		#They will appear on the conversion screen as form 0. 
		#They will be scanned as form 0, so do not need including in IGNOREFORMS above as the same check will be performed here.
		
	HELDITEMS = true
	HELDITEMCHANCE = [5,15,25,40,55]
		#If true, 'mons will have a chance for held items. Uses an array equivalent to [100%, 125%, 150%, 175%, 200%] - e.g. the second index of HELDITEMCHANCE will be used when the conversion rate is between 125 and 149%. Chance is out of 100 (e.g. 50 = 50%)
	HELDITEMRARITY = [10,35] 
		#Rate of encountering rare and uncommon held items (respectively), out of 100. Rarity check is a d100 roll based on these markers, so if the array is [10,35] then 1-10 will return a rare item, 11-35 will return an uncommon item and 36-100 will return the common item.
		#This is not how catching handles held items, but that relies on a system where (in theory) you can catch 5 Pokemon in turn 1 of 5 sequential fights, so this alternate method is used to compensate.
		#Rarity will descend - so if you get the rare chance, but they have no rare item defined, the uncommon will be checked (and so on).

	#======= EVOLUTION SCREEN SETTINGS =======#
	
	FIRSTTIME_ME = "Evolution success"
	EVOLUTION_ME = "Evolution success"
	DEVOLUTION_ME = "Egg get"
		#These MEs will play on a successful evolution. FIRSTTIME will always play if it is your first time encountering a 'mon entirely (forms do not count). Otherwise, EVOLUTION and DEVOLUTION will play as appropriate.
	
	EVOLUTION_WINDOWSKIN_EVO = "Graphics/UI/pluginFeralTamer/choice tech"
	EVOLUTION_WINDOWSKIN_DEVO = "Graphics/UI/pluginFeralTamer/choice tech"
	EVOLUTION_DESCRIPTIONBOX = "Graphics/UI/pluginFeralTamer/choice 0"
		#Box drawn behind the evolution description. Set to a blank image to hide the graphic; text will still display.
	
	EVOLUTION_SHOWHELPMESSAGE = [true,10] #[state,common event id]
		#if true, pressing the SPECIAL key will activate the associated Common Event Id. Use this to call a message with your help text (etc) - I am using this method to make it as easy as possible by using the standard essentials editor text markup rather than setting this in a text box.
	EVO_BUTTONS = ["ACTION","QUICK_UP","QUICK_DOWN"] #[Help Message, Change to Devolution, Change to Evolution].
		#Changes the buttons used to activate commands within the menu. Options are "ACTION" (default button Z or Shift), "SPECIAL" (default button D), "JUMPUP" (A), "JUMPDOWN" (S), "AUX1" (Q) and "AUX2" (W). USE (space/C) and BACK (escape/X) are reserved for basic interactions and cannot be used. All buttons must be assigned, even if not used.
	DEVOLUTION_ALLOWED = [1,65] #[style, game switch]
		#Styles are: 
			#0 - devolution is totally blocked and cannot be enabled.
			#1 - devolution is enabled and cannot be turned off.
			#2 - devolution is turned on only by the game switch given.
			#3 - devolution is only applicable to fusions and is otherwise blocked.
			#4 - devolution is only applicable to fusions until the game switch is turned on.
		#Game switch is a simple id of a game switch, e.g. 65 = game switch 65.
		#Note this only affects default methods of menu access (i.e. the default party menu handler and the evolution screen toggle) and does not disable the system entirely if the player is somehow able to directly access the devolution screen. Please specify a switch even if set to 1 or 0, just to avoid unseen bugs.
	
	EVOLUTION_CAMERASUBFOLDER = 2 # an integer of value 0, 1 or 2.
		#If 2, will check \UI\pluginFeralCamera\FeralTamer_Evolution\ first and then \UI\pluginFeralCamera\ if no valid image can be found.
		#If 1, will check \UI\pluginFeralCamera\FeralTamer_Evolution\.
		#If 0, will check \UI\pluginFeralCamera\
		
	DEXART_USECUSTOMPOKEMON_EVOLUTION = [false,"Art"] # Format is [state, "folder"]. If using my plugin DexArt, you can use custom art instead of the Pokemon graphics. It will check this folder, and use the standard Pokemon Front Sprites if nothing is found. 
	DEXART_USECUSTOMICONS_EVOLUTION = [false,"Art"] #  Format is [state, "folder"]. If using my plugin DexArt, you can use custom art instead of the Pokemon icons. It will check this folder, and use the standard Pokemon icons if nothing is found.
		#Do not switch on either DEXART setting if not using my DexArt plugin!
	EVOLUTION_OKTEXT = [false,"*","*","*"] #format [state, "general text", "form text", "form text (cannot evolve)"]. If state is true, displays the given text instead of the icon `evoOK_menu` (etc). If false, the icon is used and the text is ignored.
	
	EVOLUTIONSCREEN_MAXSTAT = 255
		#This is considered the 'full' length of the bar. No Pokemon in your game should have a base stat higher than this in any category. This is used to scale the bars on the drawing area. If your Pokemon has a base stat even one point higher, it will draw over the area. 
		#This is also used to calculate stat 'tiers'. Base stats less than 1/4 of this value are tier 1, less than 1/2 are tier 2, and above 1/2 are tier 3. This is just color coding for the bars.
		
	EVOLUTION_HISTORYLENGTH = 5
		#Whenever your Pokemon evolves or devolves, an entry is added to it's history. This is a cap on how many entries will be recorded before the oldest will be purged. Setting to 0 will just keep adding every time and never remove any.
			#This is not currently read by any features implemented, but is presented for those who want to use it for anything.
	SHOW_EVOHISTORY = true
		#if true, shows icons for the pokemon's evo history on the top-line alongside the Pokemon's icon. Types are moved down one row. If false, types are show on that row instead.
	FADE_EVOHISTORY = [true,1,200] #format state, fade rate, max fade
		#if true, will fade out the icons of previous evolutions visually to indicate history. Fade Rate is how quickly they fade out, higher = quicker. Max Fade is the first non-current Pokemon icon's opacity before removal of (rate * 1) (i.e. you can kickstart the intensity a bit lower).
		#the full calculation for fade is opacity = max fade / (fade rate * (icons - index)) where index is the current number counting along and icons is the total number of evolutions.

	DEVOLVE_STYLE = [ 
					[:PreviouslyOwned,0],[:Happiness,0], [:HasSameTypeMoveAsTargetType,0], [:Item,"RARECANDY"]
					]
		#An array of arrays in format [Evolution Method, Data]. Checks occur left-to-right, so if you put :PreviouslyOwned in front of :Item, when the 'mon has been previously owned then the :Item will not be consumed. If you put :Item first, it will be consumed if even if the 'mon was :PreviouslyOwned as :Item will be used as the primary valid condition. As a result, :Item condition(s) should always go last.
		#First in the list will display if no conditions are met. 
	DEVOLUTION_PENALTY = [2,2,5,false] #[style,modifier,lowest possible level,fusions included]
		#Styles are:
			#0 - no penalty is applied when devolving.
			#1 - level% of XP will be lost when devolving (e.g. if at level 33 with 100 XP, XP will reduce by 33 to 67). More XP is lost the higher the Pokemon's level.
			#2 - level/modififer% of XP will be lost (e.g. at level 33, with modifier 3, 33/3 = 11% of XP). More XP is lost the higher the Pokemon's level.
			#3 - 100-level% of XP will be lost when devolving (e.g. at level 33, 67% of XP). Less XP is lost the higher the Pokemon's level.
			#4 - 100-(level/modifier)% of XP will be lost when devolving (e.g. at level 34 with modifier 3, 66/3 = 22% of XP). Less XP is lost the higher the Pokemon's level.
			#5 - flat rate percentage equal to modifier (i.e. modifier 95 = 95% of XP lost).
		#Note that while level can go below Lowest Possible Level, you will not be able to select a devolution if your Pokemon is of a level lower than that number (i.e. a level 5 can drop to level 4, but that level 4 will not be able to devolve again until it returns to level 5). If somehow your EXP drops below 0, it will be set to 1 instead.
		#Fusions are exempt from Devolution Penalties if 'Fusions Included' is false. Note that only if Fusions Included is true, Lowest Possible Level will prevent splitting fusions as appropriate.
			

	TRADE_STYLE = [4,160]
		#Format is [Style Id, Data]. Valid styles are:
			#	0	 =	Happiness. Trades are handled at the number set in data. Defaults are 160 (low cap) or 220 (high cap), but can be whatever you like. Max is 255.
			#	1	 =	Item. Trades are handled by processing the item defined in Data alongside any other requirements. Only the Data item is used, *not* the _ITEMS array below.
			#	2	 =	Ribbon. Trades are handled by checking if the defined ribbon in data has been received.
			#	3	 =	Badges. Trades are handled by checking if the player has the number of badges shown in data.
			#	4	 =  Items (plural). Same as item, but with a defined item per primary type. Leave Data as "", and use the _ITEMS array below.
	TRADE_ITEMS = [ 	:FIRE,		:FIRESTONE, 	:WATER, 	:WATERSTONE, 	:ELECTRIC, 	:THUNDERSTONE, 
						:GRASS,		:LEAFSTONE, 	:ICE, 		:ICESTONE,		:PSYCHIC,	:DAWNSTONE,
						:GHOST,		:DUSKSTONE,		:FAIRY,		:MOONSTONE,		:BUG,		:LEAFSTONE,
						:STEEL,		:SHINYSTONE,	:GROUND,	:HARDSTONE,		:ROCK,		:HARDSTONE,
						:FLYING,	:FLOATSTONE,	:NORMAL,	:OVALSTONE,		:DARK,		:DUSKSTONE,
						:POISON,	:OVALSTONE,		:DRAGON,	:EVERSTONE,		:FIGHTING,	:FLOATSTONE,
						:QMARKS,	:SHINYSTONE
					]
		#Only used by Trade Style 4, you can disregard otherwise. In simple terms, it looks for the type, then returns the next thing in the list. It does not stack items - so if you set :STEEL to :METALCOAT and then use the method STEELIX,TradeItem,METALCOAT, it will be successful if you have 1 Metal Coat in your inventory. IT WILL, however, try to remove 2, whether you have 1, 3, 99 etc. Your items in this list should not overlap with the TradeItem definitions in the Pokemon.txt PBS.
		#Descriptions are set-up to auto-update but can be easily overwritten in 01a_evolutionhandler in the section ftTradeEvoItem

	EVO_SORT = true
		#if true, will sort the list of Evolutions alphabetically by species' name (not form name). Otherwise, appears as they are compiled in 03_code_digivolution, which is:
			#Evos as per Pokemon.txt PBS > Direct Forms > Form Changes > Fusions.
			#E.g. Unsorted: Gastrodon,Wartortle,Tirtouga(As ordered in the PBS file),Gastrodon East Sea(Added by Direct Form),Shellos East Sea(Added by Form Change),White Kyurem(Added by Fusion)
			#E.g. Sorted: Gastrodon,Gastrodon East Sea,White Kyurem,Tirtouga,Shellos East Sea,Wartortle
	
	FORMCHANGE_STYLE = [:Item,"STARPIECE"]
		#Format is [Evolution Method, Data]. Any valid evolution method *should* work including new ones, as long as you have set it up in the evolutionhandler page. A new option called :FormChange has been added with no critera.
	
	#If you define the ID of a mon followed by _FORMS here, the subsequent array will be valid forms that will appear on the Post-Evolution list. The 'mon's current form will not appear, so if you define [0,1], only 1 will show when 0 is the Pokemon's current form. These handlers are messy but let you treat e.g. Shellos and Meowth differently to Castform's weather modes, Indeedee's gender differences and Pikachu('s Hats). The Digimon Story games only really had forms in specific circumstances, which means the much more complicated Regionals etc of Pokemon do not translate neatly. You can use this method to define 'standard' forms and prevent special or automatic ones (like Mega forms or held-item forms).
		#Name appears in the list as just the form name, as it is the same Species.
	SHELLOS_FORMS = [0,1]
	GASTRODON_FORMS = [0,1]
	MINIOR_FORMS = [7,8,9,10,11,12,13]
	
	#Special forms with unique change styles can also be designated. Do not include these in the _FORMS above, otherwise they'll appear twice. These are a series of nested arrays in the format [FormNumber,evolution method,data]. Evolution method is the same as any other valid evolution method.
		#Name appears in the list as just the form name, as it is the same Species.
	GENESECT_SPECIALFORMS = [ [0,:FormChange,""] , [1,:Item,"SHOCKDRIVE"] , [2,:Item,"BURNDRIVE"] , [3,:Item,"CHILLDRIVE"] , [4,:Item,"DOUSEDRIVE"] ]
	ROTOM_SPECIALFORMS = [ [0,:FormChange,""] ,[1,:Item,"FIRESTONE"] , [2,:Item,"WATERSTONE"] , [3,:Item,"ICESTONE"] , [4,:Item,"SUNSTONE"], [5,:Item,"LEAFSTONE"] ]
	MINIOR_SPECIALFORMS = [ [8,:Item,"STARDUST"],  [9,:Item,"STARDUST"],  [10,:Item,"STARDUST"],  [11,:Item,"STARDUST"],  [12,:Item,"STARDUST"],  [13,:Item,"STARDUST"] ]
	UNOWN_SPECIALFORMS = [ [0,:Item,"RELICCOPPER"],[1,:Item,"RELICCOPPER"],[2,:Item,"RELICCOPPER"],[3,:Item,"RELICCOPPER"],[4,:Item,"RELICCOPPER"],[5,:Item,"RELICCOPPER"],[6,:Item,"RELICCOPPER"],[7,:Item,"RELICCOPPER"],[8,:Item,"RELICCOPPER"],[9,:Item,"RELICCOPPER"],[10,:Item,"RELICCOPPER"],[11,:Item,"RELICSILVER"],[12,:Item,"RELICSILVER"],[13,:Item,"RELICSILVER"],[14,:Item,"RELICSILVER"],[15,:Item,"RELICSILVER"],[16,:Item,"RELICSILVER"],[17,:Item,"RELICSILVER"],[18,:Item,"RELICSILVER"],[19,:Item,"RELICSILVER"],[20,:Item,"RELICSILVER"],[21,:Item,"RELICGOLD"],[22,:Item,"RELICGOLD"],[23,:Item,"RELICGOLD"],[24,:Item,"RELICGOLD"],[25,:Item,"RELICGOLD"],[26,:Item,"RELICSTATUE"],[27,:Item,"RELICSTATUE"]
	]
	DEOXYS_SPECIALFORMS = [ [0,:Item,"COMETSHARD"], [1,:Item,"COMETSHARD"], [2,:Item,"COMETSHARD"], [3,:Item,"COMETSHARD"] ]
	
	#Specify specific evolutions for forms. Essentials can't handle these by default (SHELLOS_1 is not defined in a way Pokemon.txt PBS can read) so special workarounds are needed. Things like setting Marowak's form when on evolving the right map, for example. If you don't want to do it that way (e.g. letting Cubone evolve into either form of Marowak on different conditions), define non-form 0 versions below. This is a really messy way of handling it but it's less annoying for your players than giving them a full menu for evolutions then making them fly from Kanto to Alola.
		#Format is:		[:BASIC,Form Number,Gender Number,Shiny Status,:EvolutionMethod,DATA,:EVOLUTION,Form Number] (or to put it another way, start/method/finish). For Form,Gender and Shiny, -1 will mean it is ignored / maintained, as appropriate. Form cannot be -1 for the evolution, but can be for the source (i.e. any form of Meowth can become Form 1 Alolan Persian, but it doesn't make sense to target 'any form of Persian'); this is the id as per Pokemon_Forms.txt PBS. -1 Shiny means any Shiny Status, but false means non-shiny and true means shiny. -1 gender means any/genderless, 0 means male, 1 means female. Shiny and Form cannot be set as part of the evolution (currently), and are only used to validate the evolution appearing in the list at all.
	DIRECTFORMS = [ 
	[:CUBONE,-1,-1,-1,:HappinessMoveType,:GHOST,:MAROWAK,1]	,	[:PIKACHU,-1,-1,-1,:Item,:SUNSTONE,:RAICHU,1] 
	]
	DIRECTFORM_NAMESTYLE = 3
		#Styles are:
			#	0	:	SPECIES			- (Exeggutor)
			#	1	:	FORM 			- (Alolan)
			#	2	:	SPECIES (FORM) 	- (Exeggutor (Alolan))
			#	3	:	FORM SPECIES 	- (Alolan Exeggutor)
		#Note - long names in the window get squished, as it is intended for roughly a Feraligatr/Electabuzz in length. Options are given here but consider this limitation when designing names.
		#Note 2 - if using EVO_SORT, it will still sort by Species name (e.g. Alolan Raichu sorts as Raichu).
		#Note 3 - you can override name display entirely for certain 'mons using FORMNAME_ALWAYS below, allowing both Exeggutor (Alolan) and White Kyurem to be valid direct form names to display.
	
	#Any mons in this list will maintain their form ID when evolving - if valid. All other 'mons will change to form 0. This is a bit of a workaround to stop misaligned forms from taking priority. Form will only be mainted if origin and destination Pokemon are both in this list, otherwise form 0 will be used - so e.g. Form 1 Shellos can move to form 1 Gastrodon but Shellos will lose it's form moving to a new single-form evolution. Flags = InheritFormFromMother is for Eggs / Breeding and does not impact this.
 	MAINTAINFORMS = [:SHELLOS,:GASTRODON,:MEOWTH]
	
	#Fusion forms - these are handled the same way as forms, so no need to add them to the Evolutions list in the PBS. Format is a nested array of [ [:TARGET MON, Form Number,:PAIRED MON 1,:PAIRDED MON 2], [:T,F,:P1,:P2], [:T,F,:P1,P2] ] - as many or as few as you like. Fused 'mons can only devolve via defusion.
		#Name appears in the list as the fusion species, this can be overriden below using FORMNAME_ALWAYS.
	FUSIONFORMS = [ 
	[:KYUREM,1,:RESHIRAM,0, :KYUREM,0], [:KYUREM,2,:ZEKROM,0, :KYUREM,0],[:NECROZMA,1,:SOLGALEO,0,:NECROZMA,0 ], [:NECROZMA,2,:LUNALA,0,:NECROZMA,0 ], [:CALYREX,1,:GLASTRIER,0,:CALYREX,0 ], [:CALYREX,2,:SPECTRIER,0,:CALYREX,0 ], [:PALKIA,0,:MESPRIT,0, :NIDOKING,0], [:DIALGA,0,:AZELF,0, :NIDOQUEEN,0], [:PALKIA,0,:MESPRIT,0, :LAPRAS,0], [:DIALGA,0,:AZELF,0, :AGGRON,0], [:GIRATINA,0,:UXIE,0, :DUSKNOIR,0], [:REGIGIGAS,0,:REGIROCK,0,:REGICE,0], [:REGIGIGAS,0,:REGISTEEL,0,:REGICE,0] , [:REGIGIGAS,0,:REGIROCK,0,:REGISTEEL,0]  , [:ARCEUS,0,:REGIGIGAS,0,:GIRATINA,0], [:LUGIA,0,:ARTICUNO,0,:ZAPDOS,0], [:LUGIA,0,:MOLTRES,0,:ZAPDOS,0], [:LUGIA,0,:ARTICUNO,0,:MOLTRES,0], [:HOOH,0,:SUICUNE,0,:ENTEI,0], [:HOOH,0,:RAIKOU,0,:ENTEI,0], [:HOOH,0,:SUICUNE,0,:RAIKOU,0],[:CELEBI,0,:LEAFEON,0,:CHIMECHO,0],[:VICTINI,0,:FLAREON,0,:CHIMECHO,0], [:JIRACHI,0,:CHIMECHO,0, :ESPEON,0], [:KELDEO,0,:CHIMECHO,0, :VAPOREON,0], [:DIANCIE,0,:CARBINK,0, :CLEFABLE,0], [:MELOETTA,0,:WIGGLYTUFF,0, :LILLIGANT,0],[:MEWTWO,0,:MEW,0, :MRMIME,0],[:SHAYMIN,0,:ZORUA,0, :JUMPLUFF,0],[:MAGEARNA,0,:MAGNEZONE,0, :GARDEVOIR,0]
	]
		#UNFIXABLE BUG: If you fuse a fusion, you will delete the original fused 'mons data - e.g. if Arcanine is a fusion of Growlithe and Rapidash, but then evolves into Entei, then devolves into... and evventually becomes Growlithe again without defusing. This is because fused data is just stored in a field and is wiped each time it is set. The second mon has the fusion pair's species store in it's fused data for integrity checking so that will *also* be deleted. TL;DR - you can't stack fusions. You can only split fusions by being the fused species and devolving.
	
	FORMNAME_ALWAYS = [:KYUREM,:NECROZMA,:CALYREX]
		#Will always show the form name of this 'mon if it is *not* form 0 - i.e. when not included, Reshiram will just say it can fusion evolve into Kyurem. When included, it will say 'White Kyurem' directly. By default, form names only show for the same 'mon changing their own form. This overrides any other settings, like DIRECTFORM_NAMESTYLE.
	CAMERA_FORCESECONDTYPE = [:KYUREM,:NECROZMA,:CALYREX]
		#When checking Type to show unique graphics on the 'camera' layer, second type here will be checked first - for fusion or combined Pokemon of any kind, the first type is usually the same, so for example this means Calyrex Ice will show Ice Graphics, Calyrex Shadow will show Ghost, and normal will show Grass. This will happen to all forms, and is overridden by unique species (/ form) graphics.

end

#===MENU HANDLERS====#

#EVOLUTION SCREEN - triggers from the Party Screen menu, does not trigger from boxes (no reason why you can't add this yourself, however, as long as you know what you're doing). Note that you can swap between Evolve and Devolve in the same menu with Quick Up/Quick Down if possible, so you can condense this to a single command if you account for the fact that some 'mons don't have devos and some don't have evos.
MenuHandlers.add(:party_screen_interact, :digivolve, {
  "name"      => _INTL("Evolve"),
  "order"     => 11,
  "condition" => proc { | screen| next ftPostEvoCount(screen.pokemon) > 0 && !screen.pokemon.egg? },
})

MenuHandlers.add(:party_screen_interact, :dedigivolve, {
  "name"      => _INTL("Devolve"),
  "order"     => 12,
  "condition" => proc { | screen| next ftPreEvoCount(screen.pokemon) > 0 && !screen.pokemon.egg?  && ( ( FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 1 || FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 3 || FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 4) || (FeralTamerConfig::DEVOLUTION_ALLOWED[0] == 2 && $game_switches[FeralTamerConfig::DEVOLUTION_ALLOWED[1]] == true) ) },
})
class UI::Party < UI::BaseScreen
  ACTIONS.add(:digivolve, {
    :effect => proc { |screen|
		ftDigivolveScreen(screen.pokemon,2)
			#ftDigivolveScreen needs to be passed the Pokemon and the 'direction'. 2 = Evolve, 1 = Devolve, 0 = none. Currently, 0 is just a fallback.
		screen.refresh_party
			#This must be included to refresh the party screen after changes are made, especially when dealing with Fusions, as it refreshes everything and makes sure changes are fe
    }
  })

  ACTIONS.add(:dedigivolve, {
    :effect => proc { |screen|
		ftDigivolveScreen(screen.pokemon,1)
		screen.refresh_party
    }
  })
end

#CONVERSION SCREEN - triggers from the main pause menu (Bag / Party / Trainer Card etc).
#This is the default menu handler to add the conversion screen to the pause menu. By default, the only condition is that you have at least one 'mon in the conversion array. Modify at your leisure. If you want to also stop players from doing so before a specific switch is turned on, change the condition line to:
	#	"condition" => proc { next $PokemonGlobal.convertarray.length >= 1  && $game_switches[switch id]  },
# where switch id is the number of your game switch to use, e.g. $game_switches[69]

MenuHandlers.add(:pause_menu, :convert_menu, {
  "name"      => _INTL("Conversion"),
  "order"     => 22,
  "condition" => proc { next $PokemonGlobal.convertarray != nil && $PokemonGlobal.convertarray != [] },
  "effect"    => proc { |menu|
    pbPlayDecisionSE
    ftFeralTamerConvertMenu_Call
    next false
  }
})

##===## Traditional Evo Nullification ##===##
#overwrites the basic evolution calls so that only the menu can trigger evolution. Simple delete if you would rather use both methods.
def pbEvolutionCheck
	return false
end