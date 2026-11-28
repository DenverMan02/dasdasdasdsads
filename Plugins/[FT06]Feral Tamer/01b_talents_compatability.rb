#===============================================================================
# *** FERAL TAMER - COMPATABILITY WITH FERAL TALENTS ***
# Only necessary when using the Feral Talents plugin from the Feral Trainer suite. 
# These are settings for handling how Feral Talents reads your Feral Tamer-specific stats.
#===============================================================================

module FeralTalentsConfig

		#for all subsequent lines, format is ["display text", "value text", always on state]. if the third value / always on state is true, it will always show. if it is false, it will only show if greater than or equal to 1 and/or is not "None"/nil. they cannot be fully turned on and off mid-game without resetting the value.
	TAMER_CONVERSIONS = ["Pokémon Converted","x",true] #"conversions"
	TAMER_FUSIONS = ["Times Fused","x",true] #"fusions"
	TAMER_DEVOLUTIONS = ["Times Devolved","x",true] #"devolutions"
	TAMER_LOSTXP = ["Devolution - Lost XP","XP",true] #"lostxp"
	TAMER_EVOLUTIONS = ["Times Evolved","x",true] #"evolutions"
		#Note this is only 'upward' evolutions - distinct from the default essentials count of evolutions with its own settings in Feral Talents, which tracks *any* evolution.
	
	TAMER_FIRSTCONVERSION = ["First Conversion","",true] #"firstconversion"
	TAMER_LASTCONVERSION = ["Latest Conversion","",true] #"lastconversion"
	TAMER_FIRSTEVOLUTION = ["First Evolution","",true] #"firstevolution"
	TAMER_LASTEVOLUTION = ["Latest Evolution","",true] #"lastevolution"
	TAMER_FIRSTDEVOLUTION = ["First Devolution","",true] #"firstdevolution"
	TAMER_LASTDEVOLUTION = ["Latest Devolution","",true] #"lastdevolution"
	TAMER_FIRSTFUSION = ["First Fusion","",true] #"firstfusion"
	TAMER_LASTFUSION = ["Latest Fusion","",true] #"lastfusion"

end