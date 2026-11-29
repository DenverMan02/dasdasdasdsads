#===============================================================================
# Pokémon debug integration.
#===============================================================================

MenuHandlers.add(:pokemon_debug_menu, :mementos_menu, {
  "name"   => _INTL("Mementos..."),
  "parent" => :cosmetic
})

MenuHandlers.add(:pokemon_debug_menu, :set_ribbons, {
  "name"   => _INTL("Set Ribbons/Marks"),
  "parent" => :mementos_menu,
  "effect" => proc { |pkmn, party_index, setting_up_battle, screen|
    command = nil
    loop do
      commands = {}
      GameData::Ribbon.each do |memento_data|
        state = (pkmn.hasMemento?(memento_data.id)) ? "[Y]" : "[  ]"
        commands[memento_data.id] = _INTL("{1} {2}", state, memento_data.name)
      end
      commands[:give_all] = _INTL("Give all")
      commands[:clear_all] = _INTL("Clear all")
      commands[:cancel] = _INTL("Cancel")
      command = screen.show_menu(_INTL("Mementos: {1}", pkmn.numMementos),
                                 commands, commands.keys.index(command) || 0)
      break if command == :cancel
      case command
      when :give_all
        GameData::Ribbon.each { |memento_data| pkmn.giveMemento(memento_data.id) }
      when :clear_all
        pkmn.clearAllMementos
      else
        if pkmn.hasMemento?(command)
          pkmn.takeMemento(command)
        else
          pkmn.giveMemento(command)
        end
      end
      screen.refresh
    end
    next false
  }
})

MenuHandlers.add(:pokemon_debug_menu, :set_memento, {
  "name"   => _INTL("Set Memento/Title"),
  "parent" => :mementos_menu,
  "effect" => proc { |pkmn, party_index, setting_up_battle, screen|
    title_ids = pkmn.ribbons.select do |ribbon_id|
      data = GameData::Ribbon.try_get(ribbon_id)
      data && !nil_or_empty?(data.real_title)
    end
    if title_ids.empty?
      screen.show_message(_INTL("{1} doesn't have any mementos that may grant it a title.", pkmn.name))
      next false
    end
    commands = {}
    title_ids.each do |ribbon_id|
      commands[ribbon_id] = GameData::Ribbon.get(ribbon_id).name
    end
    commands[:random] = _INTL("[Random]")
    commands[:remove] = _INTL("[Remove]")
    commands[:cancel] = _INTL("Cancel")
    command = nil
    loop do
      active_name = (pkmn.memento) ? GameData::Ribbon.get(pkmn.memento).name : _INTL("None")
      command = screen.show_menu(_INTL("Memento: {1}", active_name),
                                 commands, commands.keys.index(command) || 0)
      break if command == :cancel
      case command
      when :random
        pkmn.memento = title_ids.sample
      when :remove
        pkmn.memento = nil
        screen.show_message(_INTL("Cleared {1}'s memento and title.", pkmn.name))
      else
        if pkmn.memento == command
          screen.show_message(_INTL("{1} already has the title granted by that memento.", pkmn.name))
        else
          pkmn.memento = command
        end
      end
      if pkmn.memento
        screen.show_message(_INTL("{1} will now be known as {2}.", pkmn.name, pkmn.name_title))
      end
      screen.refresh
    end
    next false
  }
})

MenuHandlers.add(:pokemon_debug_menu, :set_scale, {
  "name"   => _INTL("Set size"),
  "parent" => :cosmetic,
  "effect" => proc { |pkmn, party_index, setting_up_battle, screen|
    params = ChooseNumberParams.new
    params.setRange(0, 255)
    params.setDefaultValue(pkmn.scale)
    new_value = screen.choose_number(_INTL("Scale the Pokémon's size (max. 255)."), params)
    if new_value != pkmn.scale
      pkmn.scale = new_value
      screen.refresh
      size = case pkmn.scale
             when 255      then "XXXL"
             when 242..254 then "XXL"
             when 196..241 then "XL"
             when 161..195 then "Large"
             when 100..160 then "Medium"
             when 61..99   then "Small"
             when 31..60   then "XS"
             when 1..30    then "XXS"
             when 0        then "XXXS"
             end
      screen.show_message(_INTL("{1} is now considered {2} in size.", pkmn.name, size))
    end
    next false
  }
})

#===============================================================================
# Player debug.
#===============================================================================
MenuHandlers.add(:debug_menu, :debug_birthday, {
  "name"        => _INTL("Set player birthday"),
  "parent"      => :player_menu,
  "description" => _INTL("Sets the month and day of the player's birthday."),
  "effect"      => proc {
    if pbSetPlayerBirthday
      birthday = $player.birthdate
      pbMessage(_INTL("The player's birthdate was set to {1} {2}.",
                      birthday.strftime("%B"), birthday.day))
    end
  }
})
