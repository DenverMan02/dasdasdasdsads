#===============================================================================
#
#===============================================================================
class UI::BerryPotsVisualsPot < UI::SpriteContainer
  attr_reader :berry_plant

  GRAPHICS_FOLDER = "Berry Pots/"

  def initialize(berry_plant, pot_number, viewport)
    @berry_plant = berry_plant
    @pot_number = pot_number
    @moisture = -1
    @growth_stage = @berry_plant.growth_stage
    @current_frame = 0
    super(viewport)
  end

  def initialize_sprites
    # Pot sprite
    add_icon_sprite(:pot, self.x + 4, self.y + 136, graphics_folder + "pot")
    record_values(:pot)
    # Soil sprite
    add_icon_sprite(:soil, self.x + 16, self.y + 166)
    record_values(:soil)
    # Plant sprite
    add_icon_sprite(:plant, self.x + 16, self.y + 124)
    @sprites[:plant].src_rect = Rect.new(0, 0, 32, 64)
    record_values(:plant)
    # Sparkling Animation sprite
    add_icon_sprite(:spark, self.x - 62, self.y + 80, "Graphics/Animations/Overworld dust and grass")
    @sprites[:spark].src_rect = Rect.new(192 * 2, 192, 192, 192)
    @sprites[:spark].z = @sprites[:plant].z + 2
    @sprites[:spark].visible = false
    record_values(:spark)
  end

  #-----------------------------------------------------------------------------

  def refresh
    super
    refresh_soil
    refresh_plant
  end

  def refresh_soil
    # Gen 3 Mechanics
    if !berry_plant.new_mechanics
      if berry_plant.watered_this_stage
        @sprites[:soil].setBitmap("Graphics/Characters/berrytreewet")
      else
        @sprites[:soil].setBitmap("Graphics/Characters/berrytreedry")
      end
      return
    end
    new_moisture = -1
    if berry_plant.is_a?(BerryPlantData) && berry_plant.planted?
      new_moisture = berry_plant.moisture_stage
    end
    if new_moisture != @moisture
      @moisture = new_moisture
      case @moisture
      when -1 then @sprites[:soil].setBitmap("")
      when 0  then @sprites[:soil].setBitmap("Graphics/Characters/berrytreedry")
      when 1  then @sprites[:soil].setBitmap("Graphics/Characters/berrytreedamp")
      when 2  then @sprites[:soil].setBitmap("Graphics/Characters/berrytreewet")
      end
    end
  end

  def refresh_plant
    # Plant Sprites
    case @berry_plant.growth_stage
    when 0
      nama = ""
    when 1
      nama = "berrytreeplanted"   # Common to all berries
    else
      filename = sprintf("berrytree_%s", GameData::Item.get(@berry_plant.berry_id).id.to_s)
      if pbResolveBitmap("Graphics/Characters/" + filename)
        nama = filename
      else
        nama = "Object ball"
      end
    end
    @sprites[:plant].setBitmap("Graphics/Characters/#{nama}")
    if @berry_plant.growth_stage > 1
      stage = (@berry_plant.growth_stage - 2).clamp(0,3)
      @sprites[:plant].src_rect = Rect.new(0, stage * 64, 32, 64)
    else
      @sprites[:plant].src_rect = Rect.new(0, 0, 32, 64)
    end
    return if !@berry_plant.new_mechanics
    return if @growth_stage == @berry_plant.growth_stage
    @growth_stage = @berry_plant.growth_stage
    return if @berry_plant.growth_stage < 2 || @berry_plant.growth_stage > GameData::BerryPlant::NUMBER_OF_GROWTH_STAGES + 1
    # Play spark animation
    start_spark_animation
  end

  #-----------------------------------------------------------------------------

  def update
    super
    # Animation update
    duration = 0.5
    @current_frame = (4 * (System.uptime % duration) / duration).floor
    @sprites[:plant].src_rect.x = @current_frame * 32
    # spark animation
    update_spark_animation
    # Berry update
    @berry_plant.update if @berry_plant.planted?
    refresh_soil if @moisture != @berry_plant.moisture_stage
    refresh_plant if @growth_stage != @berry_plant.growth_stage
  end

  def update_spark_animation
    return if !@spark_timer
    duration = 0.5
    @sprites[:spark].src_rect.x = 192 * ((2 * (System.uptime % duration) / duration).floor + 2)
    if System.uptime - @spark_timer >= duration
      @spark_timer = nil
      @sprites[:spark].visible = false
    end
  end

  #-----------------------------------------------------------------------------

  def start_spark_animation
    @sprites[:spark].visible = true
    @spark_timer = System.uptime
    pbSEPlay("Mining reveal full")
  end
end

#===============================================================================
#
#===============================================================================
class UI::BerryPots < UI::BaseScreen
  ACTIONS = HandlerHash.new

  def initialize_visuals
    @visuals = UI::BerryPotsVisuals.new
  end

  def end_screen
    pbPlayCloseMenuSE
    super
  end

  #-----------------------------------------------------------------------------

  ACTIONS.add(:interact_menu, {
    :effect => proc { |screen|
      screen.berry_interaction
      screen.refresh
    }
  })

  ACTIONS.add(:change_wateringcan, {
    :effect => proc { |screen|
      screen.change_wateringcan
      screen.refresh
    }
  })

  #-----------------------------------------------------------------------------

  def hasPlantableItem
    ret = false
    GameData::Item.each { |item| 
      next if Settings::BERRYPOT_CAN_PLANT_ITEMS && !GameData::BerryPlant.try_get(item.id).nil? ||
              !GameData::Item.get(item.id).is_berry?
      ret = true if $bag.has?(item.id)
      break if ret
    }
    return ret
  end

  def hasMulchItem
    ret = false
    GameData::Item.each { |item| 
      next if !GameData::Item.get(item.id).is_mulch?
      ret = true if $bag.has?(item.id)
      break if ret
    }
    return ret
  end

  #-----------------------------------------------------------------------------

  def berry_interaction
    index = @visuals.index
    berry_plant = @visuals.berry_plant(index)
    berry_plant.update if berry_plant.planted?
    berry = berry_plant.berry_id
    # Interact with the event based on its growth
    if berry_plant.grown?
      berry_plant.reset if pick_berry(berry, berry_plant.berry_yield)
      return
    elsif berry_plant.growing?
      watering_plant
      return
    end
    ask_to_plant = true
    if Settings::NEW_BERRY_PLANT_MECHANICS
      # New mechanics
      if berry_plant.mulch_id
        @visuals.pbMessage(_INTL("{1} has been laid down.", GameData::Item.get(berry_plant.mulch_id).name))
      else
        case @visuals.pbMessage(_INTL("It's soft, earthy soil."),
                      [_INTL("Fertilize"), _INTL("Plant Berry"), _INTL("Exit")], -1)
        when 0   # Fertilize
          if !hasMulchItem
            @visuals.pbMessage(_INTL("You don't have any fertilizer!"))
            return
          end
          mulch = nil
          pbFadeOutIn do
            old_last_pocket       = $bag.last_viewed_pocket
            old_pocket_selections = $bag.last_pocket_selections.clone
            $bag.reset_last_selections
            bag_screen = UI::Bag.new($bag, mode: :choose_item)
            bag_screen.set_filter_proc(proc { |item| GameData::Item.get(item).is_mulch? })
            mulch = bag_screen.choose_item
            $bag.last_viewed_pocket     = old_last_pocket
            $bag.last_pocket_selections = old_pocket_selections
          end
          return if !mulch
          mulch_data = GameData::Item.get(mulch)
          if mulch_data.is_mulch?
            berry_plant.mulch_id = mulch
            $bag.remove(mulch)
            @visuals.pbMessage(_INTL("The {1} was scattered on the soil.", mulch_data.name))
          else
            @visuals.pbMessage(_INTL("That won't fertilize the soil!"))
            return
          end
        when 1   # Plant Berry
          ask_to_plant = false
        else   # Exit/cancel
          return
        end
      end
    else
      # Old mechanics
      return if !@visuals.pbConfirmMessage(_INTL("It's soft, loamy soil. Want to plant a berry?"))
      ask_to_plant = false
    end
    if !ask_to_plant || @visuals.pbConfirmMessage(_INTL("Want to plant a Berry?"))
      if !hasPlantableItem
        @visuals.pbMessage(_INTL("You don't have any Berries!"))
        return
      end
      pbFadeOutIn do
        old_last_pocket       = $bag.last_viewed_pocket
        old_pocket_selections = $bag.last_pocket_selections.clone
        $bag.reset_last_selections
        bag_screen = UI::Bag.new($bag, mode: :choose_item)
        bag_screen.set_filter_proc(
          proc { |item| 
            if Settings::BERRYPOT_CAN_PLANT_ITEMS
              !GameData::BerryPlant.try_get(item).nil?
            else
              GameData::Item.get(item).is_berry? 
            end
          }
        )
        berry = bag_screen.choose_item
        $bag.last_viewed_pocket     = old_last_pocket
        $bag.last_pocket_selections = old_pocket_selections
      end
      if berry
        $stats.berries_planted += 1
        berry_plant.plant(berry)
        $bag.remove(berry)
        if Settings::NEW_BERRY_PLANT_MECHANICS
          @visuals.pbMessage(_INTL("The {1} was planted in the soft, earthy soil.",
                          GameData::Item.get(berry).name))
        elsif GameData::Item.get(berry).name.starts_with_vowel?
          @visuals.pbMessage(_INTL("{1} planted an {2} in the soft loamy soil.",
                          $player.name, GameData::Item.get(berry).name))
        else
          @visuals.pbMessage(_INTL("{1} planted a {2} in the soft loamy soil.",
                          $player.name, GameData::Item.get(berry).name))
        end
      end
    end
  end

  def watering_plant
    index = @visuals.index
    berry_plant = @visuals.berry_plant(index)
    berry = berry_plant.berry_id
    berry_name = GameData::Item.get(berry).name
    case berry_plant.growth_stage
    when 1   # X planted
      if berry_name.starts_with_vowel?
        @visuals.pbMessage(_INTL("An {1} was planted here.", berry_name))
      else
        @visuals.pbMessage(_INTL("A {1} was planted here.", berry_name))
      end
    when 2   # X sprouted
      @visuals.pbMessage(_INTL("The {1} has sprouted.", berry_name))
    when 3   # X taller
      @visuals.pbMessage(_INTL("The {1} plant is growing bigger.", berry_name))
    else     # X flowering
      if Settings::NEW_BERRY_PLANT_MECHANICS
        @visuals.pbMessage(_INTL("This {1} plant is in bloom!", berry_name))
      else
        case berry_plant.watering_count
        when 4
          @visuals.pbMessage(_INTL("This {1} plant is in fabulous bloom!", berry_name))
        when 3
          @visuals.pbMessage(_INTL("This {1} plant is blooming very beautifully!", berry_name))
        when 2
          @visuals.pbMessage(_INTL("This {1} plant is blooming prettily!", berry_name))
        when 1
          @visuals.pbMessage(_INTL("This {1} plant is blooming cutely!", berry_name))
        else
          @visuals.pbMessage(_INTL("This {1} plant is in bloom!", berry_name))
        end
      end
    end
    # Water the growing plant
    return if !@visuals.selected_can
    return if !@visuals.pbConfirmMessage(_INTL("Want to sprinkle some water with the {1}?",
                                    GameData::Item.get(@visuals.selected_can).name))
    @visuals.play_watering_animation(index)
    berry_plant.water
    @visuals.pbMessage(_INTL("{1} watered the plant.\\wtnp[20]", $player.name))
    if Settings::NEW_BERRY_PLANT_MECHANICS
      @visuals.pbMessage(_INTL("There! All happy!"))
    else
      @visuals.pbMessage(_INTL("The plant seemed to be delighted."))
    end
  end

  # Berry pick command
  def pick_berry(berry, qty = 1)
    berry = GameData::Item.get(berry)
    berry_name = (qty > 1) ? berry.name_plural : berry.name
    if qty > 1
      message = _INTL("There are {1} \\c[1]{2}\\c[0]!\nWant to pick them?", qty, berry_name)
    else
      message = _INTL("There is 1 \\c[1]{1}\\c[0]!\nWant to pick it?", berry_name)
    end
    return false if !@visuals.pbConfirmMessage(message)
    if !$bag.can_add?(berry, qty)
      @visuals.pbMessage(_INTL("Too bad...\nThe Bag is full..."))
      return false
    end
    $stats.berry_plants_picked += 1
    if qty >= GameData::BerryPlant.get(berry.id).maximum_yield
      $stats.max_yield_berry_plants += 1
    end
    $bag.add(berry, qty)
    if qty > 1
      @visuals.pbMessage(_INTL("\\me[Berry get]You picked the {1} \\c[1]{2}\\c[0].\\wtnp[30]", qty, berry_name))
    else
      @visuals.pbMessage(_INTL("\\me[Berry get]You picked the \\c[1]{1}\\c[0].\\wtnp[30]", berry_name))
    end
    pocket = berry.pocket
    @visuals.pbMessage(_INTL("{1} put the \\c[1]{2}\\c[0] in the <icon=bagPocket{3}>\\c[1]{4}\\c[0] Pocket.\1",
                    $player.name, berry_name, pocket, PokemonBag.pocket_names[pocket - 1]))
    if Settings::NEW_BERRY_PLANT_MECHANICS
      @visuals.pbMessage(_INTL("The soil returned to its soft and earthy state."))
    else
      @visuals.pbMessage(_INTL("The soil returned to its soft and loamy state."))
    end
    return true
  end

  def change_wateringcan
    olditem = @visuals.get_current_wateringcan
    ret = nil
    available = @visuals.get_available_wateringcan
    index = available.index(olditem)
    @visuals.update_wateringcan_selection(index)
    loop do
      Graphics.update
      Input.update
      update_visuals
      oldindex = index
      sel = available[index]
      if Input.trigger?(Input::BACK)
        pbPlayCloseMenuSE
        ret = nil
        break
      elsif  Input.trigger?(Input::USE)
        pbPlayDecisionSE
        ret = available[index]
        break
      elsif Input.trigger?(Input::UP)
        index -= 1
        index += available.length if index < 0
      elsif Input.trigger?(Input::DOWN)
        index += 1
        index -= available.length if index > available.length - 1
      end
      @visuals.update_wateringcan_selection(index)
      pbSEPlay("GUI sel cursor",80) if oldindex != index
    end
    @visuals.set_wateringcan(ret)
  end
end

#===============================================================================
#
#===============================================================================
class UI::BerryPotsVisuals < UI::BaseVisuals
  attr_reader :index
  attr_reader :selected_can

  GRAPHICS_FOLDER = "Berry Pots/"   # Subfolder in Graphics/UI

  def initialize
    @index = 0
    @available_wateringcan = get_available_wateringcan
    @selected_can = $PokemonGlobal.berrypots_can
    @selected_can = :SQUIRTBOTTLE if !@selected_can && $DEBUG
    super()
    set_index(@index)
  end

  def initialize_sprites
    # Background
    add_icon_sprite(:background, 0, 0, graphics_folder + "bg")
    add_icon_sprite(:can_bg, 412, 172, graphics_folder + "space_watering_can")
    @sprites[:can_bg].visible = (@available_wateringcan.length > 1)
    # Cancel Button
    add_icon_sprite(:cancel_btn, 384, 328, graphics_folder + "cancel_btn")
    @sprites[:cancel_btn].src_rect = Rect.new(0, 0, 124, 48)

    # Pots
    for i in 0...potsCount
      @sprites["pot #{i}"] = create_pot_sprite(i)
    end

    # Watering Can icon
    @sprites[:spray_icon] = ItemIconSprite.new(464, 222, @selected_can, @viewport)
    @sprites[:spray_icon].visible = (@available_wateringcan.length > 1)
    @sprites[:spray_icon].blankzero = true
    
    # Watering Can sprite
    spray_file = graphics_folder + "Watering Cans/" + @selected_can.to_s if @selected_can
    add_icon_sprite(:spray, 0, 0, spray_file)
    @sprites[:spray].src_rect = Rect.new(0, 0, 88, 124)
    @sprites[:spray].visible = false
    
    # Cursors
    add_animated_sprite(:cursor, 0, 150, graphics_folder + "cursor", 2, 5)
    add_animated_sprite(:cursor_wateringcan, 418, 184, graphics_folder + "cursor_watering_can", 2, 5)
    add_animated_sprite(:cursor_cancel, 380, 324, graphics_folder + "cursor_cancel", 2, 5)
    # @sprites[:cursor].visible = false
    @sprites[:cursor_wateringcan].visible = false
    @sprites[:cursor_cancel].visible = false

    # Arrows
    add_animated_sprite(:arrow_up, 452, 178, graphics_folder + "arrowu", 2, 5)
    add_animated_sprite(:arrow_down, 452, 246, graphics_folder + "arrowd", 2, 5)
    @sprites[:arrow_up].visible = false
    @sprites[:arrow_down].visible = false
  end

  def initialize_message_box
    @sprites[:helpwindow] = Window_AdvancedTextPokemon.new("")
    @sprites[:helpwindow].viewport = @viewport
    @sprites[:helpwindow].setSkin( MessageConfig.pbGetSpeechFrame )
    @sprites[:helpwindow].text = _INTL("Choose one of the\nBerry Pots.")
    pbBottomLeftLines(@sprites[:helpwindow], 2, Graphics.width - 128)
  end

  def add_animated_sprite(id, x, y, file, frames, fps)
    @sprites[id] = AnimatedSprite.create(file, frames, fps, @viewport)
    @sprites[id].x = x
    @sprites[id].y = y
    @sprites[id].play
  end

  def create_pot_sprite(pot_index)
    berry_plant = $PokemonGlobal.get_berrypot(pot_index)
    ret = UI::BerryPotsVisualsPot.new(berry_plant, pot_index, @viewport)
    ret.x = xPos(pot_index)
    ret.y = yPos(pot_index)
    ret.refresh
    return ret
  end

  #-----------------------------------------------------------------------------

  def berry_plant(index)
    return @sprites["pot #{index}"].berry_plant
  end

  def potsCount
    return $PokemonGlobal.berrypot_count
  end

  def get_available_wateringcan
    availables = []
    # Check the selected watering can if exist
    selected = $PokemonGlobal.berrypots_can
    # Check available watering can
    GameData::BerryPlant::WATERING_CANS.each_with_index do |item,i|
      next if !$bag.has?(item)
      $PokemonGlobal.berrypots_can = item if !selected
      availables.push(item)
    end
    return availables
  end
  
  def xPos(i)
    pos = 54 * (i % 5) + 24 * ((i / 4).even? ? 1 : 0)
    return pos
  end

  def yPos(i)
    return 0 if potsCount < 5
    return i/5 == 0 ? -28 : 28
  end

  def set_index(index)
    @sprites[:cursor].visible = (index >= 0)
    @sprites[:cursor_wateringcan].visible = (index == -1)
    @sprites[:cursor_cancel].visible = (index == -2)
    @sprites[:cancel_btn].src_rect.y = (index == -2) ? @sprites[:cancel_btn].bitmap.height / 2 : 0
    text = _INTL("Choose one of the\nBerry Pots.")
    text = _INTL("Change the Watering Can.") if index == -1
    text = _INTL("Quit the Berry Pots.")     if index == -2
    @sprites[:helpwindow].text = text
    if index >= 0
      @sprites[:cursor].x = xPos(index)
      @sprites[:cursor].y = yPos(index) + 150
    end
  end

  def get_current_wateringcan
    return @selected_can
  end

  def set_wateringcan(ret)
    @sprites[:arrow_up].visible = false
    @sprites[:arrow_down].visible = false
    if ret
      @selected_can = ret
      $PokemonGlobal.berrypots_can = ret
      @selected_can = ret
      @sprites[:spray].setBitmap(graphics_folder + ret.to_s)
    end
    @sprites[:spray_icon].item = @selected_can
  end

  #-----------------------------------------------------------------------------

  def update_input
    # Check for movement to a new Pokémon/button
    old_index = @index
    update_cursor_movement
    if @index != old_index
      pbPlayCursorSE
      set_index(@index)
    end
    # Check for interaction
    if Input.trigger?(Input::USE)
      return update_interaction(Input::USE)
    elsif Input.trigger?(Input::BACK)
      return update_interaction(Input::BACK)
    elsif Input.trigger?(Input::ACTION)
      return update_interaction(Input::ACTION)
    end
    return nil
  end

  def update_cursor_movement
    y = @index >= 0 ? @index / 5 : 0
    if (Input.trigger?(Input::UP) || Input.trigger?(Input::DOWN))# && potsCount > 5
      if @index >= 0
        add = y == 0 ? 5 : -5
        add = 0 if @index+add >= potsCount 
        @index += add
      else
        if Input.trigger?(Input::UP) && @index == -2
          @index = -1 if @available_wateringcan.length > 1
          @index = potsCount - y*5 -1 if @available_wateringcan.length == 0
        end
        @index = -2 if Input.trigger?(Input::DOWN) && @index == -1
      end
    elsif Input.trigger?(Input::LEFT)
      if @index > y*5 && @index > 0
        @index -= 1
      elsif @index < 0
        @index = potsCount - y*5 -1
      end
    elsif Input.trigger?(Input::RIGHT)
      if @index >= 0 && ((potsCount <= 4 && @index+1 < potsCount) || (potsCount > 4 && ((y == 0 && @index+1 < 5) || (y == 1 && @index+1 < potsCount))))
        @index +=1
      elsif @index == potsCount-1 || (@index == 4 && potsCount > 5)
        @index = @available_wateringcan.length > 1 ? -1 : -2
      end
    end
  end

  def update_interaction(input)
    case input
    when Input::USE
      if @index == -2
        pbPlayCloseMenuSE
        return :quit
      elsif @index == -1
        pbPlayDecisionSE
        return :change_wateringcan
      end
      pbPlayDecisionSE
      return :interact_menu
    when Input::BACK
      pbPlayCloseMenuSE
      return :quit
    end
    return nil
  end

  def update_wateringcan_selection(index)
    @sprites[:spray_icon].item = @available_wateringcan[index]
    @sprites[:arrow_up].visible = (index > 0 && @available_wateringcan.length > 1)
    @sprites[:arrow_down].visible = (index < @available_wateringcan.length - 1 && @available_wateringcan.length > 1)
  end

  #-------------------------------------------------------------------------------
  
  def pbMessage(message, commands = nil, cmdIfCancel = 0, skin = nil, defaultCmd = 0, &block)
    ret = 0
    msgwindow = pbCreateMessageWindow(nil, skin)
    if commands
      ret = pbMessageDisplay(msgwindow, message, true,
         proc { |msgwindow|
           next Kernel.pbShowCommands(msgwindow, commands, cmdIfCancel, defaultCmd){ update_visuals }
         }){ update_visuals }
    else
      pbMessageDisplay(msgwindow, message){ update_visuals }
    end
    pbDisposeMessageWindow(msgwindow)
    Input.update
    return ret
  end
  
  def pbConfirmMessage(message)
    return (pbMessage(message, [_INTL("Yes"), _INTL("No")], 2) == 0)
  end

  #-------------------------------------------------------------------------------
    
  def play_watering_animation(index)
    charwidth  = @sprites[:spray].src_rect.width
    @sprites[:cursor].visible = false
    # wait
    @sprites[:spray].x = xPos(index)
    @sprites[:spray].y = 80 + yPos(index)
    @sprites[:spray].src_rect.x = 0
    @sprites[:spray].visible = true
    pbSEPlay("Water berry plant")
    timer = System.uptime
    duration = 0.2
    loop do
      Graphics.update
      Input.update
      update_visuals
      break if System.uptime - timer >= duration
    end

    # watering
    timer = System.uptime
    duration = 1.0
    counter = 0
    loop do
      Graphics.update
      Input.update
      update_visuals
      if System.uptime - timer >= duration / 4
        timer = System.uptime
        counter += 1
        @sprites[:spray].src_rect.x = charwidth * ((counter % 2) + 1)
      end
      break if counter == 4
    end

    # wait
    @sprites[:spray].src_rect.x = 0
    timer = System.uptime
    duration = 0.4
    loop do
      Graphics.update
      Input.update
      update_visuals
      break if System.uptime - timer >= duration
    end
    @sprites[:spray].visible = false
    @sprites[:cursor].visible = true
  end
end