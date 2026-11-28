#===============================================================================
# *** KEYRING ***
# This is a simple script that adds a 'keyrings' - simple strings of data that can be used in place of setting up and handling individual items within a set, intended primarily to handle things that can pile up and clog up the key items list like door keys. 
# COMMANDS:
	# keyringAdd("identifier","Display Name","image","description") - adds a key to your keyring. Will also updated existing keys (e.g. keyringAdd("unknownkey","??? Key","key_unknown","Who owns this?") will add a mystery key; later, when it's owner is revealed, you can use keyringAdd("unknownkey","Clefable's Key","key_Clefable","It's Clefable's key.") to identify the key's real owner).
		# keyringAdd("identifier") is also valid - this will pull the name and image from either a match in PREDEFINED_KEYS below or the default values.
	# keyringRemove("identifier") - removes that key from your keyring. This cannot be undone; it must be added again as if brand new.
	# keyringOwned?("identifier") and keyringOwned?("identifier",consume(true/false)?) - returns true or false depending on whether the key is owned by the player. If you add "true" after the identifier, it will delete the key after doing the check - mainly used for simple key checks where the key is consumed after using, only if you'd like to simplify things.
	# keyringEverOwned?("identifier") - returns true or false if they key has ever been owned by the player, regardless of whether it is currently in their possession.
	# keyringOpen - opens the keyring screen.
# VALUES: 
	# $PokemonGlobal.krKeyring - your keys are stored in here as a readable array, if you know what you're doing.
	# $PokemonGlobal.krKeytrail - stores an array of just the key identifiers you have ever given the player, should you want to check if e.g. a key has been obtained and then removed.
#===============================================================================

module KeyringSetup
	
	DEFAULT_BG = "bg_default"	#Located in Graphics/UI/pluginKeyring/backgrounds/. 
		#A custom background will be checked for using the identifier of the key, this will be used if that cannot be found.
	WINDOWSKIN = "choice 10" #Overrides the Windowskin when generating the list of keys. Set to "default" to use your player's current in-game windowskin. Located in the default windowskin folder.
	MESSAGESKIN = "default" #Overrides the Message Box Windowskin when generating the description of keys. Set to "default" to use your player's current in-game windowskin. Located in the default windowskin folder.
	DEFAULT_KEYNAME = "Key" #Fallback used in case of error. Should never actually end up being used in game.
	DEFAULT_KEYGRAPHIC = "keyimg_default" #Used if a given key graphic does not exist. 
		#All images of keys are kept in Graphics/UI/pluginKeyring/keyimages/
	DEFAULT_DESCRIPTION = "A normal looking key." #Used if no description has been set.
	IMAGESTYLE = [1,0,0] #Style, X modifier, Y modifier.
		#Styles are:
			# 0 - "absolute" style. Places the key image at coordinate 0,0 (top-left), modified by the X and Y values given.
			# 1 - "relative" style. Centers the key image horizontally at halfway between the left-edge of the screen and the left-edge of the key list windowbox, and halfway down the screen vertically, both modified by the X and Y value given.
	NOKEYS_TEXT = "You have no keys!"
	SORTING = 1 #your keyring will be sorted every time you add a new record by one of three methods:
		# 0 = no sorting, will just be the order they were added
		# 1 = sort by Display Name
		# 2 = sort by identifier
		# 3 = sort by display name, then image (for grouping kinds of keys by visual)
	PREDEFINED_KEYS = [ 
	["simplekey","Simple Key","keyimg_simple","A simple key."], ["passkey","Pass Key","keyimg_pass","There's nothing remarkable about this pass key."], ["ornatekey","Ornate Key","keyimg_ornate","The craftsmanship is incredible."]
	#Format is ["identifier","Display Name","image","description"]. Note that all values must be "wrapped in quote marks". Separate keys with an , between each array, e.g. [A,B,C],[D,E,F],[H,I,J]
	]

end

# MENU HANDLERS 
	# Use whichever you like. 

MenuHandlers.add(:pause_menu, :pm_keyring, {
  "name"      => _INTL("Keyring"),
  "order"     => 40,
  "condition" => proc { next true },
  "effect"    => proc { 
	keyringOpen
    next false
  }
})

MenuHandlers.add(:pokegear_menu, :map, {
  "name"      => _INTL("Keyring"),
  "icon_name" => "map",
  "order"     => 10,
  "condition" => proc { next true },
  "effect"    => proc { 
	keyringOpen
  }
})

ItemHandlers::UseFromBag.add(:KEYRING, proc { |item|	
  next 2
})

ItemHandlers::UseInField.add(:KEYRING, proc { |item|
	keyringOpen
  next true
})

class PokemonGlobalMetadata
	attr_accessor :krKeyring #yes this is a bit of a goofy name but it helps keep it from clashing with other plugins.
	attr_accessor :krKeytrail #this is an array of keys you've ever added to the player, when they were added. Multiple entries may be added if a key is updated.
	attr_accessor :krWindowskin #just used to preserve windowskins
	attr_accessor :krMsgWindowskin #just used to preserve windowskins
end

def keyringInitialise
	if $PokemonGlobal.krKeyring == nil
		$PokemonGlobal.krKeyring = []
	end
	if $PokemonGlobal.krKeytrail == nil
		$PokemonGlobal.krKeytrail = []
	end
	ind = 0
	$PokemonGlobal.krKeyring.each do |i|
		if !i[1]
			$PokemonGlobal.krKeyring[ind][1] == KeyringSetup::DEFAULT_KEYNAME
		end
		ind += 1
	end
	ind = 0
	$PokemonGlobal.krKeyring.each do |i|
		if !i[2]
			$PokemonGlobal.krKeyring[ind][2] == KeyringSetup::DEFAULT_KEYGRAPHIC
		end
		ind += 1
	end
	ind = 0
	$PokemonGlobal.krKeyring.each do |i|
		if !i[3]
			$PokemonGlobal.krKeyring[ind][3] == KeyringSetup::DEFAULT_DESCRIPTION
		end
		ind += 1
	end
end

def keyringAdd(identifier,name = -1,image = -1,description = nil)
	keyringInitialise
	key = [identifier,name,image,description]
	KeyringSetup::PREDEFINED_KEYS.each do |i|
		if i[0] == identifier
			key = i
			break
		end
	end
	$PokemonGlobal.krKeyring.each do |i|
		if i[0] == identifier
			key = i
			$PokemonGlobal.krKeyring.delete(i)
			break
		end
	end
	if name != -1
		key[1] = name
	elsif key[1] == -1
		key[1] = KeyringSetup::DEFAULT_KEYNAME
	end
	if image != -1
		key[2] = image
	elsif key[2] == -1
		key[2] = KeyringSetup::DEFAULT_KEYGRAPHIC
	end
	if !pbResolveBitmap("Graphics/UI/pluginKeyring/keyimages/" + key[2])
		key[2] = KeyringSetup::DEFAULT_KEYGRAPHIC
	end
	if description != nil
		key[3] = description
	elsif key[3] == nil
		key[3] = KeyringSetup::DEFAULT_DESCRIPTION
	end
	$PokemonGlobal.krKeyring.push(key)
	$PokemonGlobal.krKeytrail.push(key[0])
	if KeyringSetup::SORTING == 1
		$PokemonGlobal.krKeyring = $PokemonGlobal.krKeyring.sort_by { |a| a[1] }
	elsif KeyringSetup::SORTING == 2
		$PokemonGlobal.krKeyring = $PokemonGlobal.krKeyring.sort_by { |a| a[0] }
	elsif KeyringSetup::SORTING == 3
		$PokemonGlobal.krKeyring = $PokemonGlobal.krKeyring.sort_by { |a| a[1] }
		$PokemonGlobal.krKeyring = $PokemonGlobal.krKeyring.sort_by { |a| a[2] }
	end
end

def keyringRemove(identifier)
	$PokemonGlobal.krKeyring.each do |i|
		if i[0] == identifier
			$PokemonGlobal.krKeyring.delete(i)
			break
		end
	end
end

def keyringOwned?(identifier,consume = false)
	keyring = $PokemonGlobal.krKeyring
	ret = false
	keyring.each do |i|
		if i[0] == identifier
			ret = true
			break
		end
	end
	if consume == true
		keyringRemove(identifier)
	end
	return ret
end

def keyringEverOwned?(identifier)
	if $PokemonGlobal.krKeytrail.include?(identifier)
		return true
	else
		return false
	end
end

def keyringOpen
	keyringInitialise
	skinfile =  KeyringSetup::WINDOWSKIN
	mskinfile =  KeyringSetup::MESSAGESKIN
	keyring = $PokemonGlobal.krKeyring
	if keyring == [] || keyring == nil
		pbMessage(_INTL(KeyringSetup::NOKEYS_TEXT))
		return
	end
	if MessageConfig.pbGetSystemFrame != "Graphics/Windowskins/" + skinfile
		$PokemonGlobal.krWindowskin = MessageConfig.pbGetSystemFrame
	end
	if pbResolveBitmap("Graphics/Windowskins/" + skinfile) && skinfile != "default"
		MessageConfig.pbSetSystemFrame("Graphics/Windowskins/" + skinfile)
	end
	if MessageConfig.pbGetSpeechFrame != "Graphics/Windowskins/" + mskinfile
		$PokemonGlobal.krMsgWindowskin = MessageConfig.pbGetSpeechFrame
	end
	if pbResolveBitmap("Graphics/Windowskins/" + mskinfile) && mskinfile != "default"
		MessageConfig.pbSetSpeechFrame("Graphics/Windowskins/" + mskinfile)
	end
	pbFadeOutIn { keyringShowScreen }
	MessageConfig.pbSetSystemFrame($PokemonGlobal.krWindowskin)
	MessageConfig.pbSetSpeechFrame($PokemonGlobal.krMsgWindowskin)
end

def keyringShowScreen
  commands = []
  images = []
  @descriptions = []
  keyring = $PokemonGlobal.krKeyring
  keyring.each do |i|
    commands.push(_INTL("{1}", i[1]))
	RPG::Cache.load_bitmap("Graphics/UI/pluginKeyring/keyimages", i[2]) if pbResolveBitmap("Graphics/UI/pluginKeyring/keyimages" + i[2])
	RPG::Cache.load_bitmap("Graphics/UI/pluginKeyring/backgrounds", i[2]) if pbResolveBitmap("Graphics/UI/pluginKeyring/backgrounds" + i[2])
	RPG::Cache.retain("Graphics/UI/pluginKeyring/keyimages", i[2]) if pbResolveBitmap("Graphics/UI/pluginKeyring/keyimages" + i[2])
	RPG::Cache.retain("Graphics/UI/pluginKeyring/backgrounds", i[2]) if pbResolveBitmap("Graphics/UI/pluginKeyring/backgrounds" + i[2])
	images.push(i[2])
	if i[3]
		descr = i[3]
	else
		descr = KeyringSetup::DEFAULT_DESCRIPTION
	end
	@descriptions.push(descr)
  end
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 100000
	cmdwindow = Window_CommandPokemonEx.new(commands)
	cmdwindow.x = Graphics.width - cmdwindow.width
	cmdwindow.height = 290 if cmdwindow.height >= 290
	cmdwindow.z = 100005
    @sprites = {}
	@sprites["background"] = AnimatedPlane.new(@viewport)
	@sprites["background"].setBitmap("Graphics/UI/pluginKeyring/backgrounds/" + KeyringSetup::DEFAULT_BG)
	@sprites["image"] = IconSprite.new(Graphics.width, Graphics.height, @viewport)
	@sprites["image"].z = 200
	@sprites["image"].setBitmap("Graphics/UI/pluginKeyring/keyimages/" + KeyringSetup::DEFAULT_KEYGRAPHIC)
    @sprites["text"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
    pbSetSystemFont(@sprites["text"].bitmap)
    @sprites["msgwindow"] = pbCreateMessageWindow(@viewport)
	@sprites["msgwindow"].x = 0
	@sprites["msgwindow"].y = 290
	currentimage = "Graphics/UI/pluginKeyring/keyimages/" + images[0].to_s
	currentbg = "Graphics/UI/pluginKeyring/backgrounds/" + images[0].to_s
	if pbResolveBitmap(currentimage)
		@sprites["image"].setBitmap(currentimage)
		if KeyringSetup::IMAGESTYLE[0] == 0
			@sprites["image"].x = KeyringSetup::IMAGESTYLE[1]
			@sprites["image"].y = KeyringSetup::IMAGESTYLE[2]
		else
			w = cmdwindow.width 
			@sprites["image"].x = ((Graphics.width - w) / 2) + KeyringSetup::IMAGESTYLE[1] - (@sprites["image"].bitmap.width / 2)
			@sprites["image"].y = (145 + KeyringSetup::IMAGESTYLE[2]) - (@sprites["image"].bitmap.height / 2)
		end
	end
	if pbResolveBitmap(currentbg)
		@sprites["background"].setBitmap(currentbg)
	else 
		@sprites["background"].setBitmap("Graphics/UI/pluginKeyring/backgrounds/" + KeyringSetup::DEFAULT_BG)
	end
	if KeyringSetup::IMAGESTYLE[0] == 0
		@sprites["image"].x = KeyringSetup::IMAGESTYLE[1]
		@sprites["image"].y = KeyringSetup::IMAGESTYLE[2]
	else
		w = cmdwindow.width 
		@sprites["image"].x = ((Graphics.width - w) / 2) + KeyringSetup::IMAGESTYLE[1] - (@sprites["image"].bitmap.width / 2)
		@sprites["image"].y = (145 + KeyringSetup::IMAGESTYLE[2]) - (@sprites["image"].bitmap.height / 2)
	end
  done = false
  lastIndex = -1
  until done
    loop do
	  index = cmdwindow.index
		@sprites["msgwindow"].letterbyletter = false
	  @sprites["msgwindow"].text = @descriptions[index] 
		@sprites["msgwindow"].update
      if lastIndex != cmdwindow.index
		currentimage = "Graphics/UI/pluginKeyring/keyimages/" + images[index].to_s
		currentbg = "Graphics/UI/pluginKeyring/backgrounds/" + images[index].to_s
		defaultbg = "Graphics/UI/pluginKeyring/backgrounds/" + KeyringSetup::DEFAULT_BG
		if pbResolveBitmap(currentimage)
			@sprites["image"].setBitmap(currentimage)
			if KeyringSetup::IMAGESTYLE[0] == 0
				@sprites["image"].x = KeyringSetup::IMAGESTYLE[1]
				@sprites["image"].y = KeyringSetup::IMAGESTYLE[2]
			else
				w = cmdwindow.width 
				@sprites["image"].x = ((Graphics.width - w) / 2) + KeyringSetup::IMAGESTYLE[1] - (@sprites["image"].bitmap.width / 2)
				@sprites["image"].y = (145 + KeyringSetup::IMAGESTYLE[2]) - (@sprites["image"].bitmap.height / 2)
			end
		end
		if pbResolveBitmap(currentbg)
			@sprites["background"].setBitmap(currentbg)
		else 
			@sprites["background"].setBitmap(defaultbg)
		end
        lastIndex = cmdwindow.index
      end
      Graphics.update
      Input.update
      cmdwindow.update
      if Input.trigger?(Input::BACK) 
        done = true
        break
      end
    end
  end
	cmdwindow.dispose
	pbDisposeMessageWindow(@sprites["msgwindow"]) if @sprites["msgwindow"]
	@viewport.dispose
end