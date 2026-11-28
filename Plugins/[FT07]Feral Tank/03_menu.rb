#===============================================================================
# *** FERAL TANK - MENU SCRIPT ***
# Handles the visual menu for equipment.
#===============================================================================

MenuHandlers.add(:pause_menu, :ftequipmentmenu, {
  "name"      => _INTL("Equipment"),
  "order"     => 50,
  "effect"    => proc { |menu|
    pbPlayDecisionSE
    pbFadeOutIn do
      screen = FTEquipmentMenu.new(-1)
      screen.ftStartScreen
      menu.pbRefresh
    end
    next false
  }
})

MenuHandlers.add(:party_menu, :ftequipmentmenu_party, {
  "name"      => _INTL("Equipment"),
  "order"     => 10,
  "condition" => proc { |screen, party, party_idx| next !party[party_idx].egg? },
  "effect"    => proc { |screen, party, party_idx|
    pbPlayDecisionSE
    pbFadeOutIn do
      eqscreen = FTEquipmentMenu.new(party_idx)
      eqscreen.ftStartScreen
      screen.pbRefresh
    end
    next false
  }
})

EventHandlers.add(:on_end_battle, :ftHoldItemAutoEquip_check,
  proc { 
    ftHoldItemAutoEquip
  }
)

MenuHandlers.add(:party_menu, :item, {
  "name"      => _INTL("Item"),
  "order"     => 50,
  "condition" => proc { |screen, party, party_idx| next !party[party_idx].egg? && !party[party_idx].mail && FeralTankSettings::ALLOW_PARTYMENU_HELDITEMS },
  "effect"    => proc { |screen, party, party_idx|
    # Get all commands
    command_list = []
    commands = []
    MenuHandlers.each_available(:party_menu_item, screen, party, party_idx) do |option, hash, name|
      command_list.push(name)
      commands.push(hash)
    end
    command_list.push(_INTL("Cancel"))
    # Choose a menu option
    choice = screen.scene.pbShowCommands(_INTL("Do what with an item?"), command_list)
    next if choice < 0 || choice >= commands.length
    commands[choice]["effect"].call(screen, party, party_idx)
  }
})

MenuHandlers.add(:party_menu_item, :give, {
  "name"      => _INTL("Give"),
  "order"     => 20,
  "effect"    => proc { |screen, party, party_idx|
    pkmn = party[party_idx]
    item = screen.scene.pbChooseItem($bag) do
      screen.scene.pbSetHelpText((party.length > 1) ? _INTL("Choose a Pokémon.") : _INTL("Choose Pokémon or cancel."))
    end
    next if !item || !pbGiveItemToPokemon(item, pkmn, screen, party_idx)
	if pkmn.helditemauto != nil
		pkmn.helditemauto = nil
	end
    screen.pbRefreshSingle(party_idx)
  }
})

MenuHandlers.add(:party_menu_item, :take, {
  "name"      => _INTL("Take"),
  "order"     => 30,
  "condition" => proc { |screen, party, party_idx| next party[party_idx].hasItem? },
  "effect"    => proc { |screen, party, party_idx|
    pkmn = party[party_idx]
    next if !pbTakeItemFromPokemon(pkmn, screen)
	if pkmn.helditemauto != nil
		pkmn.helditemauto = nil
	end
    screen.pbRefreshSingle(party_idx)
  }
})


class FTEquipmentMenu
  def initialize(startindex = -1)
	if startindex == -1
		startindex = 0 
	end
	if startindex > ($player.party.length - 1)
		startindex = ($player.party.length - 1)
	end
	@viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
	@viewport.z = 99999
	@sprites = {}
	@party = $player.party
	pokemon = @party[startindex]
	loop do
		if pokemon.egg?
			startindex += 1
			pokemon = @party[startindex]
		else
			break
		end
	end
	camera = ftEquipmentCamera(pokemon,"camera")
	@sprites["camera"] = IconSprite.new(0, 0, @viewport)
	@sprites["camera"].setBitmap(camera)
	@sprites["camera"].z = 3
	menupane = ftEquipmentCamera(pokemon,"menupane")
	@sprites["menupane"] = IconSprite.new(0, 0, @viewport)
	@sprites["menupane"].setBitmap(menupane)
	@sprites["menupane"].z = 5
	@sprites["pselect"] = IconSprite.new(0, 0, @viewport)
	selection = "Graphics/UI/pluginFeralTank/selection"
	selection = ftEquipmentCamera(pokemon,"selection") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selection"))
	@sprites["pselect"].setBitmap(selection)
	@sprites["pselect"].x = 44
	@sprites["pselect"].y = 8
	@sprites["pselect"].z = 7
    @sprites["textlayer"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
    @sprites["textlayer"].z = 10
    @sprites["pokemon"] = PokemonSprite.new(@viewport)
    @sprites["pokemon"].setOffset(PictureOrigin::TOP_LEFT)
	@sprites["pokemon"].x = 8
	@sprites["pokemon"].y = 96
	@sprites["pokemon"].z = 4
	if FeralTankSettings::DESCRIPTIONLINES >= 2
		@sprites["msgwindow"] = pbCreateMessageWindow(@viewport)
		@sprites["msgwindow"].x = 0
		@sprites["msgwindow"].y = 380 - ((FeralTankSettings::DESCRIPTIONLINES + 1) * 32)
		@sprites["msgwindow"].height = ((FeralTankSettings::DESCRIPTIONLINES + 1) * 32)
		@sprites["msgwindow"].letterbyletter = false
		@sprites["msgwindow"].windowskin = nil if !FeralTankSettings::DESCRIPTION_SHOWWINDOW
	end
	@sprites["pokemon"].setSpeciesBitmap(@party[startindex].species,@party[startindex].gender,@party[startindex].form,@party[startindex].shiny?) if FeralTankSettings::SHOW_POKEMON
    pbSetSystemFont(@sprites["textlayer"].bitmap)
	party_x = 44
	@party_x_each = 64 + 8
	drawind = 0
	@party.each do |i|
		@sprites["pokemon#{drawind}"] = PokemonIconSprite.new(i, @viewport)
		@sprites["pokemon#{drawind}"].setOffset(PictureOrigin::CENTER)
		@sprites["pokemon#{drawind}"].y = 32
		@sprites["pokemon#{drawind}"].x = (party_x + 32)
		@sprites["pokemon#{drawind}"].z = 6
		if  FeralTankSettings::DEXART_USECUSTOMPOKEMON[0] 
			@sprites["pokemon#{drawind}"].setArtBitmap(FeralTankSettings::DEXART_USECUSTOMPOKEMON[1], i) 
		end
		if drawind == startindex
			@sprites["pselect"].x = party_x
		end
		party_x += @party_x_each
		drawind += 1
	end
	@index = startindex
	@equipindex = 0
	@equip_y = FeralTankSettings::EQUIPMENTSLOTS_Y
	@fullslots = []
	FeralTankSettings::EQUIP_SLOTS.each do |i|
		slotname = i[0]
		allow = true
		collapse = false
		if i[2] != 0 && i[2] != nil
			allow = $game_switches[i[2]]
			collapse = FeralTankSettings::COLLAPSE_UNUSABLE
		end
		if allow == true || allow == false && collapse == false
			@sprites["slot#{slotname}"] = IconSprite.new(0, 0, @viewport)
			selectbox = "Graphics/UI/pluginFeralTank/selectbox"
			selectbox = ftEquipmentCamera(pokemon,"selectbox") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox"))
			@sprites["slot#{slotname}"].setBitmap(selectbox)
			@sprites["slot#{slotname}"].x = FeralTankSettings::EQUIPMENTSLOTS_X
			@sprites["slot#{slotname}"].y = @equip_y 
			@sprites["slot#{slotname}"].z = 6
			@sprites["slot#{slotname}_icon"] = ItemIconSprite.new(0, 0, nil, @viewport)
			@sprites["slot#{slotname}_icon"].setOffset(PictureOrigin::TOP_LEFT)
			@sprites["slot#{slotname}_icon"].z = 7
			@sprites["slot#{slotname}_icon"].x = FeralTankSettings::EQUIPMENTSLOTS_ICON_X
			@sprites["slot#{slotname}_icon"].y = @equip_y 
			if FeralTankSettings::EQUIP_SLOTS[0][0] == i[0] && allow 
				selectbox = "Graphics/UI/pluginFeralTank/selectbox_select"
				selectbox = ftEquipmentCamera(pokemon,"selectbox_select") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox_select"))
				@sprites["slot#{slotname}"].setBitmap(selectbox)
			elsif FeralTankSettings::EQUIP_SLOTS[0][0] == i[0] && allow == false
				selectbox = "Graphics/UI/pluginFeralTank/selectbox_select_lock"
				selectbox = ftEquipmentCamera(pokemon,"selectbox_select_lock") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox_select_lock"))
				@sprites["slot#{slotname}"].setBitmap(selectbox)
			elsif allow == false
				selectbox = "Graphics/UI/pluginFeralTank/selectbox_locked"
				selectbox = ftEquipmentCamera(pokemon,"selectbox_locked") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox_locked"))
				@sprites["slot#{slotname}"].setBitmap(selectbox)
			else 
				selectbox = "Graphics/UI/pluginFeralTank/selectbox"
				selectbox = ftEquipmentCamera(pokemon,"selectbox") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox"))
				@sprites["slot#{slotname}"].setBitmap(selectbox)
			end
			@sprites["slot#{slotname}_category"] = IconSprite.new(0, 0, @viewport)
			caticon = "Graphics/UI/pluginFeralTank/"+i[1].to_s
			caticon = ftEquipmentCamera(pokemon,i[1].to_s) if pbResolveBitmap(ftEquipmentCamera(pokemon,i[1].to_s))
			@sprites["slot#{slotname}_category"].setBitmap(caticon)
			@sprites["slot#{slotname}_category"].x = FeralTankSettings::EQUIPMENTSLOTS_X - FeralTankSettings::EQUIPMENTSLOTS_MENUICON_WIDTH 
			@sprites["slot#{slotname}_category"].y = @equip_y 
			@sprites["slot#{slotname}_category"].z = 5
			@equip_y += FeralTankSettings::EQUIPMENTSLOTS_HEIGHT
			@fullslots.push(slotname)
		end
	end
	if FeralTankSettings::INCLUDE_HELDITEMS
		@sprites["slotHeldItem"] = IconSprite.new(0, 0, @viewport)
		selectbox = "Graphics/UI/pluginFeralTank/selectbox"
		selectbox = ftEquipmentCamera(pokemon,"selectbox") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox"))
		@sprites["slotHeldItem"].setBitmap(selectbox)
		if FeralTankSettings::EQUIP_SLOTS == []
			selectbox = "Graphics/UI/pluginFeralTank/selectbox_select"
			selectbox = ftEquipmentCamera(pokemon,"selectbox_select") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox_select"))
			@sprites["slotHeldItem"].setBitmap(selectbox)
		end
		@sprites["slotHeldItem"].x = FeralTankSettings::EQUIPMENTSLOTS_X
		@sprites["slotHeldItem"].y = @equip_y 
		@sprites["slotHeldItem"].z = 5
		@sprites["slotHeldItem_icon"] = ItemIconSprite.new(0, 0, nil, @viewport)
		@sprites["slotHeldItem_icon"].setOffset(PictureOrigin::TOP_LEFT)
		@sprites["slotHeldItem_icon"].x = FeralTankSettings::EQUIPMENTSLOTS_ICON_X
		@sprites["slotHeldItem_icon"].y = @equip_y 
		@sprites["slotHeldItem_icon"].z = 5
		@sprites["slotHeldItem_category"] = IconSprite.new(0, 0, @viewport)
		@sprites["slotHeldItem_category"].setBitmap("Graphics/UI/pluginFeralTank/icon_held")
		caticon = "Graphics/UI/pluginFeralTank/icon_held"
		caticon = ftEquipmentCamera(pokemon,"icon_held") if pbResolveBitmap(ftEquipmentCamera(pokemon,"icon_held"))
		@sprites["slotHeldItem_category"].setBitmap(caticon)
		@sprites["slotHeldItem_category"].x = FeralTankSettings::EQUIPMENTSLOTS_X - FeralTankSettings::EQUIPMENTSLOTS_MENUICON_WIDTH 
		@sprites["slotHeldItem_category"].y = @equip_y 
		@sprites["slotHeldItem_category"].z = 5
		@fullslots.push("HeldItem")
		@auto = 0
		if FeralTankSettings::ENABLE_AUTOEQUIP
			@auto = 3
		elsif FeralTankSettings::TOGGLESWITCH_AUTOEQUIP != 0 
			if $game_switches[FeralTankSettings::TOGGLESWITCH_AUTOEQUIP]
				@auto = 2
			elsif GameData::Ribbon.try_get(FeralTankSettings::RIBBON_AUTOEQUIP)
				if pokemon.hasRibbon?(FeralTankSettings::RIBBON_AUTOEQUIP)
					@auto = 1
				end
			end
		end
		if FeralTankSettings::ENABLE_AUTOEQUIP
			@sprites["heldauto"] = IconSprite.new(0, 0, @viewport)
			if pokemon.helditemauto && pokemon.hasItem? && pokemon.item_id == pokemon.helditemauto
				@sprites["heldauto"].setBitmap("Graphics/UI/pluginFeralTank/icon_auto")
			else
				@sprites["heldauto"].setBitmap("Graphics/UI/pluginFeralTank/icon_auto_off")
			end
			if pokemon.item_id != pokemon.helditemauto
				pokemon.helditemauto = nil
			end
			@sprites["heldauto"].x = FeralTankSettings::EQUIPMENTSLOTS_ICON_X + 12
			@sprites["heldauto"].y = @equip_y + 34
			@sprites["heldauto"].z = 12
		end
	end
	@description = FeralTankSettings::DESCRIPTION_EMPTYTEXT
	ftUpdateBoxes
	ftDrawEquipment
  end
  
  def ftStartScreen
	loop do
		if Input.trigger?(Input::BACK)
			$player.party[@index].calc_stats
			pbPlayCloseMenuSE
			break
		elsif Input.trigger?(Input::USE)
			pbPlayDecisionSE
			slot = @fullslots[@equipindex]
			continue = true
			FeralTankSettings::EQUIP_SLOTS.each do |i|
				if slot == i[0]
					if i[2] != 0 && i[2] != nil
						continue = $game_switches[i[2]]
					end
					break
				end
			end
			if continue 
				selectitem = ftEquipmentItemSelect(slot,$player.party[@index])
				forget = true
				ability = 0
				form = 0
				if selectitem
					arrayindex = 0
					FeralTankSettings::EQUIP_SLOTS.each do |i|
						if @fullslots[@equipindex] == i[0]
							break
						end
						arrayindex += 1
					end
					originalitem = $player.party[@index].equipment[arrayindex]
					originalitem = $player.party[@index].item.id if  slot == "HeldItem" && $player.party[@index].item
					if GameData::Item.try_get(originalitem.to_s)
						$bag.add(GameData::Item.get(originalitem.to_s))
					end
					$bag.remove(GameData::Item.get(selectitem.to_s))
					if slot == "HeldItem"
						$player.party[@index].item = selectitem
					else
						$player.party[@index].equipment[arrayindex] = GameData::Item.get(selectitem.to_s).id
					end	
					if ftGetMoveFromEquipment(selectitem) == ftGetMoveFromEquipment(originalitem)
						forget = false
					end
					if ftGetAbilityFromEquipment(selectitem) == ftGetMoveFromEquipment(originalitem)
						ability = 0
					elsif ftGetAbilityFromEquipment(selectitem)
						ability = 1
					elsif ftGetAbilityFromEquipment(originalitem)
						ability = 2
					end
					if ftGetFormFromEquipment(selectitem) == ftGetFormFromEquipment(originalitem)
						form = 0
					elsif ftGetFormFromEquipment(selectitem)
						form = 1
					elsif ftGetFormFromEquipment(originalitem)
						form = 2
					end
				end
			else
				pbPlayBuzzerSE
			end
			ftDrawEquipment
			ftUpdateBoxes
			ftEquipmentMoves($player.party[@index],originalitem,false) if 
				selectitem && forget
			ftEquipmentMoves($player.party[@index],selectitem,true)		
			ftEquipmentForm($player.party[@index],selectitem,form)		
			ftEquipmentAbility($player.party[@index],selectitem,ability)	
			ftDrawEquipment
			ftUpdateBoxes
		elsif Input.trigger?(Input.const_get(FeralTankSettings::BUTTONS[0])) 
				pbSEPlay("GUI storage put down", 80)
				if @fullslots[@equipindex] == "HeldItem"
					if $player.party[@index].hasItem?
						continue = true
						originalitem = $player.party[@index].item_id
						$bag.add(GameData::Item.get(originalitem.to_s))
						$player.party[@index].item = nil
						ftEquipmentMoves($player.party[@index],originalitem,false)		
					else
						pbPlayBuzzerSE
					end
				else
					arrayindex = 0
					FeralTankSettings::EQUIP_SLOTS.each do |i|
						if @fullslots[@equipindex] == i[0]
							break
						end
						arrayindex += 1
					end
					continue = true
					if FeralTankSettings::EQUIP_SLOTS[arrayindex][2] != 0
						if $game_switches[2] != true
							continue = false
						end
					end
					if continue == true
						originalitem = $player.party[@index].equipment[arrayindex]
						if GameData::Item.try_get(originalitem.to_s)
							$bag.add(GameData::Item.get(originalitem.to_s))
						else
							pbPlayBuzzerSE
						end
						$player.party[@index].equipment[arrayindex] = 0
					end
				end
				ftEquipmentForm($player.party[@index],originalitem,2)	
				ftEquipmentAbility($player.party[@index],originalitem,2)	
				ftDrawEquipment
				ftUpdateBoxes
				ftEquipmentMoves($player.party[@index],originalitem,false) if continue 	
		elsif Input.trigger?(Input.const_get(FeralTankSettings::BUTTONS[1]))
				pbSEPlay("GUI party switch", 80)
				if @auto >= 1
					if $player.party[@index].helditemauto 
						if $player.party[@index].item_id == $player.party[@index].helditemauto 
							$player.party[@index].helditemauto = nil
						end
					elsif $player.party[@index].hasItem?
						$player.party[@index].helditemauto = $player.party[@index].item_id
					end
				end
				ftDrawEquipment
		elsif Input.trigger?(Input.const_get(FeralTankSettings::BUTTONS[2])) && FeralTankSettings::HELP_COMMONEVENT[0] == true  
			pbSEPlay("GUI trainer card open", 80)
			pbCommonEvent(FeralTankSettings::HELP_COMMONEVENT[1])
		elsif Input.trigger?(Input.const_get(FeralTankSettings::BUTTONS[3])) 
			ftUnequipAll($player.party[@index])
			ftUpdateBoxes
			ftDrawEquipment
		elsif Input.trigger?(Input::LEFT)
			pbSEPlay("GUI summary change page", 80)
			$player.party[@index].calc_stats
			pokemon = @party[@index]
			if @index == 0
				@index = (@party.length - 1)
				@sprites["pselect"].x = 44 + (@party_x_each * @index)
			else
				@index -= 1
				@sprites["pselect"].x = 44 + (@party_x_each * @index)
			end
			loop do
				pokemon = @party[@index]
				if pokemon.egg?
					@index -= 1
					if @index < 0
						@index = (@party.length - 1)
					end
					pokemon = @party[@index]
					@sprites["pselect"].x = 44 + (@party_x_each * @index)
				else
					break
				end
			end
			camera = ftEquipmentCamera(pokemon,"camera")
			@sprites["camera"].setBitmap(camera)
			menupane = ftEquipmentCamera(pokemon,"menupane")
			@sprites["menupane"].setBitmap(menupane)
			if @auto <= 1
				if GameData::Ribbon.try_get(FeralTankSettings::RIBBON_AUTOEQUIP)
					if pokemon.hasRibbon?(FeralTankSettings::RIBBON_AUTOEQUIP)
						@auto = 1
					else
						@auto = 0
					end
				end
			end
			ftUpdateBoxes
			ftDrawEquipment
		elsif Input.trigger?(Input::RIGHT)
			pbSEPlay("GUI summary change page", 80)
			$player.party[@index].calc_stats
			pokemon = @party[@index]
			if @index == (@party.length - 1)
				@index = 0
				@sprites["pselect"].x = 44 + (@party_x_each * @index)
			else
				@index += 1
				@sprites["pselect"].x = 44 + (@party_x_each * @index)
			end
			loop do
				pokemon = @party[@index]
				if pokemon.egg?
					@index += 1
					if @index > (@party.length - 1)
						@index = 0
					end
					pokemon = @party[@index]
					@sprites["pselect"].x = 44 + (@party_x_each * @index)
				else
					break
				end
			end
			pokemon = @party[@index]
			camera = ftEquipmentCamera(pokemon,"camera")
			@sprites["camera"].setBitmap(camera)
			menupane = ftEquipmentCamera(pokemon,"menupane")
			@sprites["menupane"].setBitmap(menupane)
			if @auto <= 1
				if GameData::Ribbon.try_get(FeralTankSettings::RIBBON_AUTOEQUIP)
					if pokemon.hasRibbon?(FeralTankSettings::RIBBON_AUTOEQUIP)
						@auto = 1
					else
						@auto = 0
					end
				end
			end
			ftUpdateBoxes
			ftDrawEquipment
		elsif Input.trigger?(Input::UP)
			pbPlayCursorSE
			if @equipindex == 0
				@equipindex = @fullslots.length - 1
			else 
				@equipindex -=1
			end
			ftUpdateBoxes
			ftDrawEquipment
		elsif Input.trigger?(Input::DOWN)
			pbPlayCursorSE
			if @equipindex == @fullslots.length - 1
				@equipindex = 0
			else 
				@equipindex +=1
			end
			ftUpdateBoxes
			ftDrawEquipment
		end
		pbWait(0.0001)
	end
	ftEndScene
  end
  
  def ftUpdateBoxes
	slotname = @fullslots[@equipindex]
	currentbanslot = false
	bandex = 0
	pokemon = @party[@index]
	FeralTankSettings::EQUIP_SLOTS.each do |i|
		if slotname == i[0]
			break
		end
		bandex += 1
	end
	if slotname != "HeldItem"
		if FeralTankSettings::BAN_SLOTS[bandex].include?([pokemon.species,pokemon.form]) || FeralTankSettings::BAN_SLOTS[bandex].include?([pokemon.species,-1])
			currentbanslot = true
		end
	end
	confirm = 0
	selection = "Graphics/UI/pluginFeralTank/selection"
	selection = ftEquipmentCamera(pokemon,"selection") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selection"))
	@sprites["pselect"].setBitmap(selection)
	realindex = 0
	currentindex = 0
	FeralTankSettings::EQUIP_SLOTS.each do |i|
		if i[0] == slotname
			realindex = currentindex
		end
		selectbox = "Graphics/UI/pluginFeralTank/selectbox"
		selectbox = ftEquipmentCamera(pokemon,"selectbox") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox"))
		caticon = "Graphics/UI/pluginFeralTank/"+i[1].to_s
		caticon = ftEquipmentCamera(pokemon,i[1].to_s) if pbResolveBitmap(ftEquipmentCamera(pokemon,i[1].to_s))
		slotbanned = false
		if FeralTankSettings::BAN_SLOTS[currentindex].include?([pokemon.species,pokemon.form])  || FeralTankSettings::BAN_SLOTS[currentindex].include?([pokemon.species,-1])
			slotbanned = true
		end
		@sprites["slot#{i[0].to_s}_category"].setBitmap(caticon) if @sprites["slot#{i[0].to_s}_category"]
		@sprites["slot#{i[0]}"].setBitmap(selectbox) if @sprites["slot#{i[0]}"]
		if i[0] == slotname
			confirm = i[2]
		end
		if i[2] != 0 && i[2] != nil
			if $game_switches[i[2]]
				selectbox = "Graphics/UI/pluginFeralTank/selectbox"
				selectbox = ftEquipmentCamera(pokemon,"selectbox") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox"))
				@sprites["slot#{i[0]}"].setBitmap(selectbox) if @sprites["slot#{i[0]}"]
			else 
				selectbox = "Graphics/UI/pluginFeralTank/selectbox_locked"
				selectbox = ftEquipmentCamera(pokemon,"selectbox_locked") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox_locked"))
				@sprites["slot#{i[0]}"].setBitmap(selectbox) if @sprites["slot#{i[0]}"]
			end
		elsif FeralTankSettings::BAN_SLOTS_SHOWLOCKED && slotbanned && pokemon.equipment[currentindex] == 0
				selectbox = "Graphics/UI/pluginFeralTank/selectbox_banned"
				selectbox = ftEquipmentCamera(pokemon,"selectbox_banned") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox_banned"))
				@sprites["slot#{i[0]}"].setBitmap(selectbox) if @sprites["slot#{i[0]}"]
		else
				selectbox = "Graphics/UI/pluginFeralTank/selectbox"
				selectbox = ftEquipmentCamera(pokemon,"selectbox") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox"))
				@sprites["slot#{i[0]}"].setBitmap(selectbox) if @sprites["slot#{i[0]}"]
		end
		currentindex += 1
	end
	if confirm != 0 && confirm != nil
		if $game_switches[confirm] && !currentbanslot
			selectbox = "Graphics/UI/pluginFeralTank/selectbox_select"
			selectbox = ftEquipmentCamera(pokemon,"selectbox_select") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox_select"))
			@sprites["slot#{slotname}"].setBitmap(selectbox) if @sprites["slot#{slotname}"]
		else
			selectbox = "Graphics/UI/pluginFeralTank/selectbox_select_lock"
			selectbox = ftEquipmentCamera(pokemon,"selectbox_select_lock") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox_select_lock"))
			@sprites["slot#{slotname}"].setBitmap(selectbox) if @sprites["slot#{slotname}"]
		end		
	elsif FeralTankSettings::BAN_SLOTS_SHOWLOCKED && currentbanslot && pokemon.equipment[realindex] == 0
		selectbox = "Graphics/UI/pluginFeralTank/selectbox_select_banned"
		selectbox = ftEquipmentCamera(pokemon,"selectbox_select_banned") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox_select_banned"))
		@sprites["slot#{slotname}"].setBitmap(selectbox) if @sprites["slot#{slotname}"]
	else
		selectbox = "Graphics/UI/pluginFeralTank/selectbox_select"
		selectbox = ftEquipmentCamera(pokemon,"selectbox_select") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox_select"))
		@sprites["slot#{slotname}"].setBitmap(selectbox) if @sprites["slot#{slotname}"]
	end
	if slotname != "HeldItem"
		selectbox = "Graphics/UI/pluginFeralTank/selectbox"
		selectbox = ftEquipmentCamera(pokemon,"selectbox") if pbResolveBitmap(ftEquipmentCamera(pokemon,"selectbox"))
		@sprites["slotHeldItem"].setBitmap(selectbox) 
	end
	caticon = "Graphics/UI/pluginFeralTank/icon_held"
	caticon = ftEquipmentCamera(pokemon,"icon_held") if pbResolveBitmap(ftEquipmentCamera(pokemon,"icon_held"))
	@sprites["slotHeldItem_category"].setBitmap(caticon) if @sprites["slotHeldItem"]
  end
  
  def ftDrawEquipment
	ftDefaultEquipment($player.party[@index])
	$player.party[@index].calc_stats
	if FeralTankSettings::SHOW_POKEMON
		if  FeralTankSettings::DEXART_USECUSTOMPOKEMON[0] 
			@sprites["pokemon"].setArtBitmap(FeralTankSettings::DEXART_USECUSTOMPOKEMON[1], @party[@index].species,@party[@index].gender,@party[@index].form,@party[@index].shiny?) 
		else
			@sprites["pokemon"].setSpeciesBitmap(@party[@index].species,@party[@index].gender,@party[@index].form,@party[@index].shiny?) 
		end
	end
	textlayer = @sprites["textlayer"].bitmap
	@fullslots.each do |i|
		@sprites["slot#{i}_icon"].opacity = 0
	end
	tb = FeralTankSettings::TEXT_COLOR
	ts = FeralTankSettings::TEXT_SHADOW
	baseColor   = Color.new(tb[0],tb[1],tb[2])
	shadowColor = Color.new(ts[0],ts[1],ts[2])
	nb = FeralTankSettings::NAME_TEXT_COLOR
	ns = FeralTankSettings::NAME_TEXT_SHADOW
	nbaseColor   = Color.new(nb[0],nb[1],nb[2])
	nshadowColor = Color.new(ns[0],ns[1],ns[2])
    textlayer.clear
	if @auto == 1
		if GameData::Ribbon.try_get(FeralTankSettings::RIBBON_AUTOEQUIP)
			if pokemon.hasRibbon?(FeralTankSettings::RIBBON_AUTOEQUIP)
				@auto = 1
			else
				@auto = 0
			end
		else
			@auto = 0
		end
	end
	name = []
	pname = $player.party[@index].name
	equipment = $player.party[@index].equipment
	pgender = $player.party[@index].gender
	plevel = $player.party[@index].level.to_s
	getgender = ""
	if pgender == 0
		getgender = _INTL("♂")
	elsif pgender == 1
		getgender = _INTL("♀")
	end
	getname = _INTL(pname)
	getdetail = _INTL(getgender+ " Lv." + plevel)
	name.push([getname,FeralTankSettings::NAME_X,FeralTankSettings::NAME_Y,:left, nbaseColor, nshadowColor])
	name.push([getdetail,FeralTankSettings::NAME_X,FeralTankSettings::NAME_Y+28,:left, nbaseColor, nshadowColor])
	textDef = []
	existcheck = []
	FeralTankSettings::EQUIP_SLOTS.each do |i|
		if i[2] != 0 && i[2] != nil && FeralTankSettings::COLLAPSE_UNUSABLE
			existcheck.push($game_switches[i[2]])
		else
			existcheck.push(true)
		end
	end
	pushindex = 0
	pos_x = FeralTankSettings::EQUIPMENTSLOTS_TEXT_X
	pos_y = FeralTankSettings::EQUIPMENTSLOTS_TEXT_Y
	spacing = FeralTankSettings::EQUIPMENTSLOTS_HEIGHT
	$player.party[@index].equipment.each do |i|
		if existcheck[pushindex] == true 
			if !GameData::Item.try_get(i.to_s)
				textDef.push([" ",pos_x,pos_y,:left, baseColor, shadowColor])
			else
				textDef.push([GameData::Item.get(i.to_s).name.to_s,pos_x,pos_y,:left, baseColor, shadowColor])
				slotname = FeralTankSettings::EQUIP_SLOTS[pushindex][0]
				@sprites["slot#{slotname}_icon"].item = GameData::Item.get(i.to_s).id
				@sprites["slot#{slotname}_icon"].opacity = 255
			end
			pos_y += spacing
		end
		pushindex += 1
	end
	if FeralTankSettings::INCLUDE_HELDITEMS
		item = $player.party[@index].item
		if item
			textDef.push([GameData::Item.get(item).name.to_s,pos_x,pos_y,:left, baseColor, shadowColor])
			@sprites["slotHeldItem_icon"].item = GameData::Item.get(item).id
			@sprites["slotHeldItem_icon"].opacity = 255
			if @equipindex == @fullslots.length - 1
				description = GameData::Item.get(item).description
				desccheck = ftEquipmentDescriptions(item)
				description = ftEquipmentDescriptions(item) if desccheck != -1
			end
		else
			textDef.push([" ",pos_x,pos_y,:left, baseColor, shadowColor])
		end
		if $player.party[@index].helditemauto != $player.party[@index].item_id
			$player.party[@index].helditemauto = nil
		end
		if @auto >= 1
			@sprites["heldauto"].opacity = 255
			pokemon = @party[@index]
			if $player.party[@index].helditemauto != nil
				icon_auto = "Graphics/UI/pluginFeralTank/icon_auto"
				icon_auto = ftEquipmentCamera(pokemon,"icon_auto") if pbResolveBitmap(ftEquipmentCamera(pokemon,"icon_auto"))
				@sprites["heldauto"].setBitmap(icon_auto)
			else 
				icon_auto = "Graphics/UI/pluginFeralTank/icon_auto_off"
				icon_auto = ftEquipmentCamera(pokemon,"icon_auto_off") if pbResolveBitmap(ftEquipmentCamera(pokemon,"icon_auto_off"))
				@sprites["heldauto"].setBitmap(icon_auto)
			end
		else
			@sprites["heldauto"].opacity = 0
		end
	end
	pos_x = FeralTankSettings::STATS_X
	pos_y = FeralTankSettings::STATS_Y
	spacing = FeralTankSettings::STATS_SPACING
	tb = FeralTankSettings::STATS_TEXT_COLOR
	ts = FeralTankSettings::STATS_TEXT_SHADOW
	baseColor   = Color.new(tb[0],tb[1],tb[2])
	shadowColor = Color.new(ts[0],ts[1],ts[2])
	statindex = 0
	FeralTankSettings::STATS_ORDER.each do |i|
		if i == "hp"
			textDef.push([$player.party[@index].totalhp.to_s,pos_x,pos_y,:right, baseColor, shadowColor])
		elsif i == "attack"
			textDef.push([$player.party[@index].attack.to_s,pos_x,pos_y,:right, baseColor, shadowColor])
		elsif i == "defense"
			textDef.push([$player.party[@index].defense.to_s,pos_x,pos_y,:right, baseColor, shadowColor])
		elsif i == "spattack"
			textDef.push([$player.party[@index].spatk.to_s,pos_x,pos_y,:right, baseColor, shadowColor])
		elsif i == "spdefense"
			textDef.push([$player.party[@index].spdef.to_s,pos_x,pos_y,:right, baseColor, shadowColor])
		elsif i == "speed"
			textDef.push([$player.party[@index].speed.to_s,pos_x,pos_y,:right, baseColor, shadowColor])
		end
		if [0,2,4,6,8,10,12,14].include?(statindex)
			pos_x += FeralTankSettings::STATS_COLUMN_SPACING
		else 
			pos_x -= FeralTankSettings::STATS_COLUMN_SPACING
			pos_y += spacing
		end
		statindex += 1
	end
	textDef.push([$player.party[@index].ability.name,FeralTankSettings::ABILITY[1],FeralTankSettings::ABILITY[2],:left, baseColor, shadowColor]) if FeralTankSettings::ABILITY[0]
	bandex = 0
	pokemon = $player.party[@index]
	FeralTankSettings::EQUIP_SLOTS.each do |i|
		if @fullslots[@equipindex] == i[0]
			break
		end
		bandex += 1
	end
	if @fullslots[@equipindex] != "HeldItem"
		if FeralTankSettings::BAN_SLOTS[bandex].include?([pokemon.species,pokemon.form]) || FeralTankSettings::BAN_SLOTS[bandex].include?([pokemon.species,-1])
			currentbanslot = true
		end
	end
	if @fullslots[@equipindex] == "HeldItem"
		item = pokemon.item
		if item
			@description = GameData::Item.get(item).description
			desccheck = ftEquipmentDescriptions(item)
			@description = ftEquipmentDescriptions(item) if desccheck != -1
		else
			@description =  FeralTankSettings::DESCRIPTION_EMPTYTEXT
		end
	else
		currentslot = @fullslots[@equipindex]
		slotindex = 0
		locked = false
		FeralTankSettings::EQUIP_SLOTS.each do |i|
			if currentslot == i[0]
				break
			end
			slotindex +=1
		end
		item = pokemon.equipment[slotindex]
		@description = FeralTankSettings::DESCRIPTION_EMPTYTEXT
		if item != 0
			@description = GameData::Item.try_get(item.to_s).description
			desccheck = ftEquipmentDescriptions(item)
			@description = ftEquipmentDescriptions(item) if desccheck != -1
		else
			if FeralTankSettings::EQUIP_SLOTS[slotindex][2] != 0 && FeralTankSettings::EQUIP_SLOTS[slotindex][2] != nil
				locked = !$game_switches[FeralTankSettings::EQUIP_SLOTS[slotindex][2]]
			end
			if locked
				@description = FeralTankSettings::DESCRIPTION_LOCKTEXT
			elsif currentbanslot 
				@description = FeralTankSettings::DESCRIPTION_BANTEXT 
			end
		end
	end
	if @description.length >= 44 && FeralTankSettings::DESCRIPTIONLINES <= 1
		@description = _INTL(@description[0..44] + "...")
	end
	if FeralTankSettings::DESCRIPTIONLINES >= 2
	  @sprites["msgwindow"].text = @description
	else
		textDef.push([@description,4,Graphics.height - 26,:left, baseColor, shadowColor])
	end
	@sprites["pokemon"].setSpeciesBitmap(pokemon.species,pokemon.gender,pokemon.form,pokemon.shiny?) if FeralTankSettings::SHOW_POKEMON
	drawind = 0
	@party.each do |i|
		@sprites["pokemon#{drawind}"].pokemon = i
		drawind += 1
	end
	pbDrawTextPositions(textlayer, textDef)
	pbDrawTextPositions(textlayer, name)
  end

  def ftEndScene
	pbFadeOutIn do
		@viewport.dispose
	end
  end
end

def pbChooseEquipment(game_variable = 0)
  ret = nil
  pbFadeOutIn do
    old_last_pocket       = $bag.last_viewed_pocket
    old_pocket_selections = $bag.last_pocket_selections.clone
    $bag.reset_last_selections
    bag_screen = UI::Bag.new($bag, mode: :choose_item)
    bag_screen.set_filter_proc(proc { |item| GameData::Item.get(item).is_fossil? })
    ret = bag_screen.choose_item
    $bag.last_viewed_pocket     = old_last_pocket
    $bag.last_pocket_selections = old_pocket_selections
  end
  $game_variables[game_variable] = ret || :NONE if game_variable > 0
  return ret
end


def ftEquipmentItemSelect(slot,pkmn)
  ret = nil
	spec = pkmn.species
	form = pkmn.form
	gender = pkmn.gender
	shiny = pkmn.shiny?
	fusion = pkmn.fused ? true : false
	happiness = pkmn.happiness
	type1 = pkmn.types[0]
	type2 = "NONE"
	type2 = pkmn.types[1] if pkmn.types.length >= 2 
	flags_to_check = ["helditem_any","helditem_male","helditem_female","helditem_genderless","helditem_notmale","helditem_notfemale","helditem_notgenderless","helditem_"+spec.to_s,"helditem_shiny","helditem_notshiny","helditem_"+spec.to_s+"_"+form.to_s,"helditem_fused","helditem_notfused","helditem_"+pkmn.poke_ball.to_s,"helditem_obtain_"+pkmn.obtain_method.to_s,"helditem_happy","helditem_veryhappy","helditem_maxhappy","helditem_neutral","helditem_unhappy","helditem_cool","helditem_beauty","helditem_cute","helditem_smart","helditem_tough","helditem_sheen","helditem_type_"+type1.to_s,"helditem_type_"+type2.to_s,"helditem_type1_"+type1.to_s,"helditem_type2_"+type2.to_s] 
		#used to check if either something can be blanket held, is not in the ban list and does *not* have a helditem_flag. If it has a helditem_flag listed here, a second check is done as to whether tha flag is valid.
  if slot == "HeldItem"
	  pbFadeOutIn do
		old_last_pocket       = $bag.last_viewed_pocket
		old_pocket_selections = $bag.last_pocket_selections.clone
		$bag.reset_last_selections
		bag_screen = UI::Bag.new($bag, mode: :choose_item)
		bag_screen.set_filter_proc(proc { |item| 
		next  GameData::Item.get(item).can_hold? &&
		!GameData::Item.get(item).includes_flag?(FeralTankSettings::HOLDITEM_ADDITIONALBANS) && !GameData::Item.get(item).includes_flag?(flags_to_check) || ftFlagPass(item,pkmn)  })
		ret = bag_screen.choose_item
		$bag.last_viewed_pocket     = old_last_pocket
		$bag.last_pocket_selections = old_pocket_selections
	  end
  else
	  slots = FeralTankSettings::EQUIP_SLOTS
	  banned = false
	  slotindex = 0
	  slots.each do |i|
		if i[0] == slot
			break
		end
		slotindex += 1
	  end
	  banslots = FeralTankSettings::BAN_SLOTS[slotindex]
	  banslots.each do  |p|
		if p[0] == spec and ( p[1] == form || p[1] == -1 )
			banned = true
		end
	  end
	  pbFadeOutIn do
		old_last_pocket       = $bag.last_viewed_pocket
		old_pocket_selections = $bag.last_pocket_selections.clone
		$bag.reset_last_selections
		bag_screen = UI::Bag.new($bag, mode: :choose_item)
		bag_screen.set_filter_proc(proc { |item| 
		next (GameData::Item.get(item).has_flag?(slot) && !banned ) || 		ftFlagPass(item,pkmn,slot) && !(GameData::Item.get(item).has_flag?(slot) )  })
		ret = bag_screen.choose_item
		$bag.last_viewed_pocket     = old_last_pocket
		$bag.last_pocket_selections = old_pocket_selections
	  end
  end
  return ret
end

def ftEquipmentCamera(pokemon,object)
	if FeralTankSettings::CAMERA_USESUBFOLDER >= 1
		camera = "Graphics/UI/pluginFeralCamera/FeralTank/" 
	else
		camera = "Graphics/UI/pluginFeralCamera/"
	end
	camera2 = "Graphics/UI/pluginFeralCamera/"
	type = pokemon.types[0].to_s
	species = pokemon.species.to_s
	form = pokemon.form.to_s
	object = object.to_s
	if pbResolveBitmap(_INTL(camera + object+"_" + species + "_" + form))
		ret = _INTL(camera + object+"_" + species + "_" + form)
	elsif pbResolveBitmap(_INTL(camera2 + object+"_" + species + "_" + form)) && FeralTankSettings::CAMERA_USESUBFOLDER == 2
		ret = _INTL(camera2 + object+"_" + species + "_" + form)
	elsif pbResolveBitmap(_INTL(camera + object+"_" + species))
		ret = _INTL(camera + object+"_" + species)
	elsif pbResolveBitmap(_INTL(camera2 + object+"_" + species)) && FeralTankSettings::CAMERA_USESUBFOLDER == 2
		ret = _INTL(camera2 + object+"_" + species)
	elsif pbResolveBitmap(_INTL(camera + object+"_" + type))
		ret = _INTL(camera + object+"_" + type)
	elsif pbResolveBitmap(_INTL(camera2 + object+"_" + type))  && FeralTankSettings::CAMERA_USESUBFOLDER == 2
		ret = _INTL(camera2 + object+"_" + type)
	else
		loop do
			@found = (_INTL(camera + object)) if pbResolveBitmap(_INTL(camera + object)) 
			break if pbResolveBitmap(_INTL(camera + object)) 
			@found = (_INTL(camera2 + object)) if pbResolveBitmap(_INTL(camera2 + object)) && FeralTankSettings::CAMERA_USESUBFOLDER == 2
			break if pbResolveBitmap(_INTL(camera2 + object)) && FeralTankSettings::CAMERA_USESUBFOLDER == 2
			@found = _INTL("Graphics/UI/pluginFeralTank/" + object)
			break
		end
		ret = @found
	end
	return ret
end

def ftFlagPass(item,pkmn,slot = "helditem")
	flagpass = false
	spec = pkmn.species
	form = pkmn.form
	gender = pkmn.gender
	shiny = pkmn.shiny?
	fusion = pkmn.fused ? true : false
	happiness = pkmn.happiness
	type1 = pkmn.types[0]
	type2 = "NONE"
	type2 = pkmn.types[1] if pkmn.types.length >= 2 
	holdable = GameData::Item.get(item).can_hold? 
	bannedhold = GameData::Item.get(item).includes_flag?(FeralTankSettings::HOLDITEM_ADDITIONALBANS)
	if (GameData::Item.get(item).has_flag?(slot) || 
		GameData::Item.get(item).has_flag?(slot+"_any") || 
		GameData::Item.get(item).has_flag?(slot+"_male") && gender == 0 || 
		GameData::Item.get(item).has_flag?(slot+"_female") && gender == 1 || 
		GameData::Item.get(item).has_flag?(slot+"_genderless") && gender == 2 || 
		GameData::Item.get(item).has_flag?(slot+"_notmale") && gender != 0 || 
		GameData::Item.get(item).has_flag?(slot+"_notfemale") && gender != 1 || 
		GameData::Item.get(item).has_flag?(slot+"_notgenderless") && gender != 2 || 
		GameData::Item.get(item).has_flag?(slot+"_"+spec.to_s) || 
		GameData::Item.get(item).has_flag?(slot+"_shiny") && shiny  || 
		GameData::Item.get(item).has_flag?(slot+"_notshiny") && !shiny || 
		GameData::Item.get(item).has_flag?(slot+"_"+spec.to_s+"_"+form.to_s) || 
		GameData::Item.get(item).has_flag?(slot+"_fused") && fusion  || 
		GameData::Item.get(item).has_flag?(slot+"_notfused") && !fusion  || 
		GameData::Item.get(item).has_flag?(slot+"_"+pkmn.poke_ball.to_s) || 
		GameData::Item.get(item).has_flag?(slot+"_obtain_"+pkmn.obtain_method.to_s)  || 
		GameData::Item.get(item).has_flag?(slot+"_happy") && happiness >= 160 || 
		GameData::Item.get(item).has_flag?(slot+"_veryhappy") && happiness >= 220 || 
		GameData::Item.get(item).has_flag?(slot+"_maxhappy") && happiness >= 255 || 
		GameData::Item.get(item).has_flag?(slot+"_neutral") && happiness < 160 || 
		GameData::Item.get(item).has_flag?(slot+"_unhappy") && happiness < 100 || 
		GameData::Item.get(item).has_flag?(slot+"_cool") && pkmn.cool >= 160 || 
		GameData::Item.get(item).has_flag?(slot+"_beauty") && pkmn.beauty >= 160 || 
		GameData::Item.get(item).has_flag?(slot+"_cute") && pkmn.cute >= 160 || 
		GameData::Item.get(item).has_flag?(slot+"_smart") && pkmn.smart >= 160 || 
		GameData::Item.get(item).has_flag?(slot+"_tough") && pkmn.tough >= 160 || 
		GameData::Item.get(item).has_flag?(slot+"_sheen") && pkmn.sheen >= 160 || 
		GameData::Item.get(item).has_flag?(slot+"_type_"+type1.to_s) || 
		GameData::Item.get(item).has_flag?(slot+"_type_"+type2.to_s) || 
		GameData::Item.get(item).has_flag?(slot+"_type1_"+type1.to_s) || 
		GameData::Item.get(item).has_flag?(slot+"_type2_"+type2.to_s) ) && (holdable && !bannedhold || slot != "helditem")
		flagpass = true
	end
	ret = flagpass
end