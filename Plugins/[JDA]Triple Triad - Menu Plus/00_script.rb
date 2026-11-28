###====### ###====### ###====###
#   TRIPLE TRIAD - MENU PLUS   #
###====### ###====### ###====###

#Adds some simple extra graphics to the Triple Triad screen to make it look more interesting

# Layers (Back to Front): Background, Camera, Pokemon Sprite, Text, Card, Command Window. 

#Uses the Feral Suite shared Camera at \Graphics\UI\pluginFeralCamera\

module TripleTriadMenuPlus
	BACKGROUND = "bg"
		#Displays behind the Camera layer; only necessary if the camera layer is transparent. Located in "Graphics\UI\Triple Triad\"
	USESECONDTYPE = [:VACCINE,:DATA,:VIRUS]
		#Camera checks primary types for images - if a type is in this list, it will be skipped *unless* it is their only type. Basically, makes your most common types more interesting (e.g. including :NORMAL would mean Pidgey would show as :FLYING but Rattata would still show as :NORMAL).
	POKEMONSPRITE_X = 392
	POKEMONSPRITE_Y = 146
		#Moves the sprite of the Pokemon around.
	CAMERA_USESUBFOLDER = 2
		#If 0, then only \pluginFeralCamera\ will be checked. If 1, it will only check \pluginFeralCamera\tripletriadmenuplus. If 2, it will check \pluginFeralCamera\tripletriadmenuplus\ first and \pluginFeralCamera\ second if no image can be found (i.e. it will 'dig' for an image in both folders, preferencing the \tripletriadmenuplus\ folder).
	DEXART_USECUSTOMPOKEMON = [false,"art"] #Format is [state, "folder"]. If using my plugin DexArt, you can use custom art instead of the Pokemon graphics. It will check this folder, and use the standard Pokemon graphics if nothing is found.
	DEXART_USECUSTOMICONS = [false,"art"] #Format is [state, "folder"]. If using my plugin DexArt, you can use custom art instead of the Pokemon graphics. It will check this folder, and use the standard Pokemon graphics if nothing is found.
end


def pbTriadList
      screen = TripleTriadList.new
      screen.ftStartScene
end

class TripleTriadList
	def initialize
	end
	
	def ftStartScene
		pbTriadListCall
		ftEndScene
	end

	def pbTriadListCall
		@viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
		@viewport.z = 99999
		@sprites = {}
		@sprites["imagelayer"] = IconSprite.new(0, 0, @viewport)
		@sprites["imagelayer"].z = 200
		@sprites["backgroundlayer"] = IconSprite.new(0, 0, @viewport)
		@sprites["backgroundlayer"].z = 100
		@sprites["icon"] = PokemonSprite.new(@viewport)
		@sprites["icon"].setOffset(PictureOrigin::CENTER)
		@sprites["icon"].x = TripleTriadMenuPlus::POKEMONSPRITE_X
		@sprites["icon"].y = TripleTriadMenuPlus::POKEMONSPRITE_Y
		@sprites["icon"].z = 250
		@msgviewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
		@msgviewport.z = 99999
	  total_cards = 0
	  commands = []
	  @currentmon = []
	  @qty = []
	  @price = []
	  $PokemonGlobal.triads.length.times do |i|
		item = $PokemonGlobal.triads[i]
		price = TriadCard.new(GameData::Species.get(item[0]))
		price = price.price
		speciesname = GameData::Species.get(item[0]).name
		commands.push(_INTL("{1} x{2}", speciesname, item[1]))
		@currentmon.push(GameData::Species.get(item[0]))
		@qty.push(item[1])
		@price.push(price)
		total_cards += item[1]
	  end
	  if total_cards == 0
		pbMessage(_INTL("You have no cards."))
		return
	  end
	  cmdwindow = Window_CommandPokemonEx.newWithSize(commands, 0, 0, Graphics.width/2, Graphics.height)
	  cmdwindow.z = 1000000
	  cmdwindow.index = 0
	  @index = cmdwindow.index
	  camera = tritriGetCamera(@currentmon[0])
	  @sprites["imagelayer"].setBitmap(camera)
	  @sprites["icon"].setSpeciesBitmap(@currentmon[0].id, 0, 0, false)
	  sprite = Sprite.new
	  sprite.x = (Graphics.width / 2) + 40
	  sprite.y = 148
	  sprite.z = 1000000
	  back = TripleTriadMenuPlus::BACKGROUND
	  if pbResolveBitmap("Graphics/UI/Triple Triad/"+back)
		  bg = _INTL("Graphics/UI/Triple Triad/"+back)
		  @sprites["backgroundlayer"].setBitmap(bg)
	  end
	  done = false
	  lastIndex = -1
	  until done
		loop do
		  Graphics.update
		  Input.update
		  cmdwindow.update
		  @index = cmdwindow.index
		  camera = tritriGetCamera(@currentmon[cmdwindow.index])
		  @sprites["imagelayer"].setBitmap(camera)
		  TripleTriadMenuPlus::DEXART_USECUSTOMPOKEMON[0] ? @sprites["icon"].setArtBitmap(TripleTriadMenuPlus::DEXART_USECUSTOMPOKEMON[1], @currentmon[cmdwindow.index].id, 0, 0, false)  : @sprites["icon"].setSpeciesBitmap(@currentmon[cmdwindow.index].id, 0, 0, false)
		  if lastIndex != cmdwindow.index
			sprite.bitmap&.dispose
			if cmdwindow.index < $PokemonGlobal.triads.length
			  sprite.bitmap = TriadCard.new($PokemonGlobal.triads.get_item(cmdwindow.index)).createBitmap(1)
			end
			lastIndex = cmdwindow.index
		  end
		  if Input.trigger?(Input::BACK) ||
			 (Input.trigger?(Input::USE) && cmdwindow.index >= $PokemonGlobal.triads.length)
			done = true
			break
		  end
		end
	  end
	  cmdwindow.dispose
	  sprite.dispose
	end

	def tritriGetCamera(mon)
		if TripleTriadMenuPlus::USESECONDTYPE.include?(mon.types[0])
			if mon.types.length == 1
				type = mon.types[0].to_s.upcase
			else
				type = mon.types[1].to_s.upcase
			end
		else
			type = mon.types[0].to_s.upcase
		end
		species = mon.id.to_s.upcase
		ret = ""
		if TripleTriadMenuPlus::CAMERA_USESUBFOLDER >= 1
			folder = _INTL("Graphics/UI/pluginFeralCamera/tripletriadmenuplus/camera")
		else
			folder = _INTL("Graphics/UI/pluginFeralCamera/camera")
		end
		folder2 = _INTL("Graphics/UI/pluginFeralCamera/camera")
		ret = folder
		if pbResolveBitmap(folder+"_"+species)
			ret = _INTL(folder+"_"+species)
		elsif pbResolveBitmap(folder2+"_"+species) && TripleTriadMenuPlus::CAMERA_USESUBFOLDER == 2
			ret = _INTL(folder2+"_"+species)
		elsif pbResolveBitmap(folder+"_"+type)
			ret = _INTL(folder+"_"+type)
		elsif pbResolveBitmap(folder2+"_"+type)  && TripleTriadMenuPlus::CAMERA_USESUBFOLDER == 2
			ret = _INTL(folder2+"_"+type)
		elsif pbResolveBitmap(folder)
			ret = folder
		elsif pbResolveBitmap(folder2) && TripleTriadMenuPlus::CAMERA_USESUBFOLDER == 2 
			ret = folder2
		end
		return ret
	end
	
	def ftEndScene
		pbFadeOutIn do
			pbFadeOutAndHide(@sprites) 
			pbDisposeSpriteHash(@sprites)
			@viewport.dispose
		end
	end
end

class TriadCard

  def createBitmap(owner)
    return TriadCard.createBack if owner == 0
    bitmap = Bitmap.new(80, 96)
    if owner == 2   # Opponent
      cardbitmap = AnimatedBitmap.new("Graphics/UI/Triple Triad/card_opponent")
    else            # Player
      cardbitmap = AnimatedBitmap.new("Graphics/UI/Triple Triad/card_player")
    end
    typebitmap = AnimatedBitmap.new(_INTL("Graphics/UI/types"))
	pkmn = Pokemon.new(@species, 1)
	pkmn.form = @form
	if TripleTriadMenuPlus::DEXART_USECUSTOMICONS[0]
		iconbitmap = GameData::Species.art_icon_bitmap(TripleTriadMenuPlus::DEXART_USECUSTOMICONS[1], pkmn)
	else
		iconbitmap = AnimatedBitmap.new(GameData::Species.icon_filename(@species, @form))
	end
    numbersbitmap = AnimatedBitmap.new("Graphics/UI/Triple Triad/numbers")
    # Draw card background
    bitmap.blt(0, 0, cardbitmap.bitmap, Rect.new(0, 0, cardbitmap.width, cardbitmap.height))
    # Draw type icon
    type_number = GameData::Type.get(@type).icon_position
    typerect = Rect.new(0, type_number * 28, 64, 28)
    bitmap.blt(8, 50, typebitmap.bitmap, typerect, 192)
    # Draw Pokémon icon
	bitmap.blt(8, 24, iconbitmap.bitmap, Rect.new(0, 0, 64, 64))
    # Draw numbers
    bitmap.blt(8, 16, numbersbitmap.bitmap, Rect.new(@west * 16, 0, 16, 16))
    bitmap.blt(22, 6, numbersbitmap.bitmap, Rect.new(@north * 16, 0, 16, 16))
    bitmap.blt(36, 16, numbersbitmap.bitmap, Rect.new(@east * 16, 0, 16, 16))
    bitmap.blt(22, 26, numbersbitmap.bitmap, Rect.new(@south * 16, 0, 16, 16))
    cardbitmap.dispose
    typebitmap.dispose
    iconbitmap.dispose
    numbersbitmap.dispose
    return bitmap
  end
end