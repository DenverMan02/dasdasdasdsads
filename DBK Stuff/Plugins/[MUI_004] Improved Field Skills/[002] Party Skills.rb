#===============================================================================
# Custom party field skills, adapted for the Essentials v22 UI::Party screen.
#===============================================================================
module ImprovedFieldSkills
  # Register an action in UI::Party for a healing/custom move. The built-in
  # hidden-move actions are already registered by Essentials v22.
  def self.register_party_skill_action(skill, category)
    action = action_for(skill, category)
    UI::Party::ACTIONS.add(action, {
      :effect => proc { |screen|
        if category == :heal
          use_healing_skill(screen, skill)
        else
          use_custom_skill(screen, skill)
        end
      }
    })
  end

  def self.show_party_skill_message(screen, message)
    screen.show_message(message)
    screen.refresh
  end

  def self.finish_party_target_selection(screen, old_index)
    screen.end_switching
    screen.set_index(old_index)
    screen.refresh
  end

  # Heal another party member by spending 20% of the user's maximum HP.
  def self.use_healing_skill(screen, skill)
    pokemon = screen.pokemon
    return if !pokemon
    move_name = GameData::Move.get(skill).name
    hp_cost = [(pokemon.totalhp / 5).floor, 1].max
    if pokemon.hp <= hp_cost
      show_party_skill_message(screen, _INTL("Not enough HP..."))
      return
    end

    old_index = screen.index
    screen.set_help_text(_INTL("Use on which Pokémon?"))
    screen.start_switching(old_index)
    begin
      loop do
        target_index = screen.choose_pokemon_core
        break if target_index < 0
        target = screen.party[target_index]
        if target_index == old_index
          screen.show_message(_INTL("{1} can't use {2} on itself!", pokemon.name, move_name))
        elsif target.egg?
          screen.show_message(_INTL("{1} can't be used on an Egg!", move_name))
        elsif target.fainted? || target.hp >= target.totalhp
          screen.show_message(_INTL("{1} can't be used on that Pokémon.", move_name))
        else
          pokemon.hp -= hp_cost
          hp_gain = pbItemRestoreHP(target, hp_cost)
          screen.show_message(_INTL("{1}'s HP was restored by {2} points.", target.name, hp_gain))
          screen.refresh
          screen.set_help_text(_INTL("Use on which Pokémon?"))
        end
        break if pokemon.hp <= hp_cost
      end
    ensure
      finish_party_target_selection(screen, old_index)
    end
  end

  def self.find_skill_move(pokemon, skill)
    return pokemon.moves.index { |move| move.id == skill }
  end

  def self.consume_custom_skill_pp(screen, pokemon, skill, move_index, used_count)
    return if !Settings::CUSTOM_SKILLS_REQUIRE_MOVE || !move_index || used_count <= 0
    move = pokemon.moves[move_index]
    return if !move || move.id != skill
    reduction = [used_count, move.pp].min
    return if reduction <= 0
    move.pp -= reduction
    if move.pp <= 0
      text = _INTL("ran out of PP...")
    else
      text = _INTL("had its PP reduced by {1}!", reduction)
    end
    screen.show_message(_INTL("{1}'s {2} {3}", pokemon.name, move.name, text))
  end

  # Recover: restore one quarter of the user's maximum HP.
  def self.use_recover_skill(screen, pokemon)
    if pokemon.hp <= 0 || pokemon.hp >= pokemon.totalhp
      show_party_skill_message(screen, _INTL("It won't have any effect."))
      return 0
    end
    amount = [(pokemon.totalhp / 4).floor, 1].max
    hp_gain = pbItemRestoreHP(pokemon, amount)
    screen.show_message(_INTL("{1}'s HP was restored by {2} points.", pokemon.name, hp_gain))
    return 1
  end

  # Life Dew: restore one quarter of each able party member's maximum HP.
  def self.use_life_dew_skill(screen, pokemon)
    if pokemon.hp <= 0
      show_party_skill_message(screen, _INTL("It won't have any effect."))
      return 0
    end
    healed_count = 0
    screen.party.each do |member|
      next if !member || member.hp <= 0 || member.hp >= member.totalhp
      amount = [(member.totalhp / 4).floor, 1].max
      pbItemRestoreHP(member, amount)
      healed_count += 1
    end
    if healed_count == 0
      screen.show_message(_INTL("It won't have any effect."))
    else
      screen.show_message(_INTL("{1} restored the party's HP!", pokemon.name))
    end
    return healed_count
  end

  # Heal Bell/Aromatherapy: cure the status conditions of all party members.
  def self.use_status_skill(screen, pokemon)
    if pokemon.hp <= 0
      show_party_skill_message(screen, _INTL("It won't have any effect."))
      return 0
    end
    cured_count = 0
    screen.party.each do |member|
      next if !member || member.status == :NONE
      member.heal_status
      cured_count += 1
    end
    if cured_count == 0
      screen.show_message(_INTL("It won't have any effect."))
    else
      screen.show_message(_INTL("{1} restored the party's condition!", pokemon.name))
    end
    return cured_count
  end

  # Sketch: copy one of another Pokémon's moves into the user's Sketch slot.
  def self.use_sketch_skill(screen, pokemon)
    old_index = screen.index
    screen.set_help_text(_INTL("Sketch from which Pokémon?"))
    screen.start_switching(old_index)
    begin
      loop do
        target_index = screen.choose_pokemon_core
        break if target_index < 0
        target = screen.party[target_index]
        if target_index == old_index
          screen.show_message(_INTL("{1} can't use Sketch on itself!", pokemon.name))
          screen.set_help_text(_INTL("Sketch from which Pokémon?"))
          next
        elsif target.egg?
          screen.show_message(_INTL("Sketch can't be used on an Egg."))
          screen.set_help_text(_INTL("Sketch from which Pokémon?"))
          next
        end
        sketch_index = find_skill_move(pokemon, :SKETCH)
        if !sketch_index
          screen.show_message(_INTL("{1} doesn't know Sketch.", pokemon.name))
          break
        end
        move_names = target.moves.map { |move| move.name }
        move_names << _INTL("Cancel")
        chosen_move = screen.show_menu(_INTL("Sketch which of {1}'s moves?", target.name), move_names, align: :vertical)
        next if chosen_move < 0 || chosen_move >= target.moves.length
        move = target.moves[chosen_move]
        if pokemon.hasMove?(move.id)
          screen.show_message(_INTL("{1} already knows {2}.", pokemon.name, move.name))
          screen.set_help_text(_INTL("Sketch from which Pokémon?"))
          next
        elsif move.type == :SHADOW
          screen.show_message(_INTL("{1} can't be sketched.", move.name))
          screen.set_help_text(_INTL("Sketch from which Pokémon?"))
          next
        elsif screen.show_confirm_message(_INTL("Sketch {1}?", move.name))
          pokemon.moves[sketch_index] = Pokemon::Move.new(move.id)
          screen.show_message(_INTL("{1} learned {2}!", pokemon.name, move.name))
          return 1
        end
      end
    ensure
      finish_party_target_selection(screen, old_index)
    end
    return 0
  end

  # Future Sight: reveal an egg's species or the next level-up move of a
  # Pokémon. Each successful reveal consumes one PP when configured to do so.
  def self.show_egg_future(screen, user, target, target_index)
    old_steps = target.steps_to_hatch
    old_hatched_map = target.hatched_map
    old_time_hatched = target.instance_variable_get(:@timeEggHatched)
    old_name = target.instance_variable_get(:@name)
    begin
      target.steps_to_hatch = 0
      target.name = target.speciesName
      target.hatched_map = 0
      target.timeEggHatched = pbGetTimeNow
      screen.show_message(_INTL("{1} caught a glimpse of this Egg's future...", user.name))
      pbFadeOutInWithUpdate(screen.sprites) do
        UI::PokemonSummary.new(screen.party, target_index).main
      end
    ensure
      target.steps_to_hatch = old_steps
      target.hatched_map = old_hatched_map
      target.instance_variable_set(:@timeEggHatched, old_time_hatched)
      target.instance_variable_set(:@name, old_name)
      screen.refresh
    end
    return 1
  end

  def self.use_future_sight_skill(screen, pokemon, move_index)
    old_index = screen.index
    pp_limit = (Settings::CUSTOM_SKILLS_REQUIRE_MOVE && move_index) ? pokemon.moves[move_index].pp : nil
    used_count = 0
    screen.set_help_text(_INTL("Use on which Pokémon?"))
    screen.start_switching(old_index)
    begin
      loop do
        break if pp_limit && used_count >= pp_limit
        target_index = screen.choose_pokemon_core
        break if target_index < 0
        target = screen.party[target_index]
        if target.egg?
          used_count += show_egg_future(screen, pokemon, target, target_index)
          screen.set_help_text(_INTL("Use on which Pokémon?"))
        elsif target.level < GameData::GrowthRate.max_level
          next_move = target.getMoveList.find do |move_data|
            move_data[0] >= target.level && !target.hasMove?(move_data[1])
          end
          if next_move
            move_name = GameData::Move.get(next_move[1]).name
            screen.show_message(_INTL("{1} may learn {2} at level {3}.", target.name, move_name, next_move[0]))
            used_count += 1
          else
            screen.show_message(_INTL("{1}'s future is too vast to read.", target.name))
          end
        else
          screen.show_message(_INTL("{1}'s future is too vast to read.", target.name))
        end
      end
    ensure
      finish_party_target_selection(screen, old_index)
    end
    return used_count
  end

  def self.use_custom_skill(screen, skill)
    pokemon = screen.pokemon
    return if !pokemon
    move_name = GameData::Move.get(skill).name
    move_index = find_skill_move(pokemon, skill)
    if Settings::CUSTOM_SKILLS_REQUIRE_MOVE
      if !move_index
        show_party_skill_message(screen, _INTL("{1} doesn't know {2}.", pokemon.name, move_name))
        return
      elsif pokemon.moves[move_index].pp <= 0
        show_party_skill_message(screen, _INTL("Not enough PP..."))
        return
      end
    end

    used_count = case skill
    when :RECOVER
      use_recover_skill(screen, pokemon)
    when :LIFEDEW
      use_life_dew_skill(screen, pokemon)
    when :HEALBELL, :AROMATHERAPY
      use_status_skill(screen, pokemon)
    when :SKETCH
      use_sketch_skill(screen, pokemon)
    when :FUTURESIGHT
      use_future_sight_skill(screen, pokemon, move_index)
    else
      show_party_skill_message(screen, _INTL("This move can't be used right now."))
      0
    end

    consume_custom_skill_pp(screen, pokemon, skill, move_index, used_count)
    screen.refresh
  end
end

# Register custom actions after the UI::Party class has been defined by v22.
Settings::HEAL_SKILLS.each do |skill|
  ImprovedFieldSkills.register_party_skill_action(skill, :heal)
end
Settings::CUSTOM_SKILLS.each do |skill|
  ImprovedFieldSkills.register_party_skill_action(skill, :custom)
end