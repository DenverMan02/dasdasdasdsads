#===============================================================================
# Field Skill species compatibility.
# Ported to the native Essentials v22 party UI.
#===============================================================================
module GameData
  class Species
    # Returns whether this species can learn the given move by level-up, TM/tutor
    # or breeding. A Pokémon that already knows the move is also considered
    # compatible by Pokemon#has_field_skill?.
    def has_skill?(skill)
      skill = skill.upcase.to_sym if skill.is_a?(String)
      return true if @moves.any? { |move_data| move_data[1] == skill }
      return true if @tutor_moves.include?(skill)
      return true if @egg_moves.include?(skill)
      return false
    end
  end
end

#===============================================================================
# Miscellaneous field-skill checks.
#===============================================================================
def pbBadgeFromSkill(skill)
  case skill
  when :CUT       then return Settings::BADGE_FOR_CUT
  when :FLY       then return Settings::BADGE_FOR_FLY
  when :DIVE      then return Settings::BADGE_FOR_DIVE
  when :FLASH     then return Settings::BADGE_FOR_FLASH
  when :ROCKSMASH then return Settings::BADGE_FOR_ROCKSMASH
  when :STRENGTH  then return Settings::BADGE_FOR_STRENGTH
  when :SURF      then return Settings::BADGE_FOR_SURF
  when :WATERFALL then return Settings::BADGE_FOR_WATERFALL
  end
  return -1
end

module ImprovedFieldSkills
  # The action key used by the v22 party screen for a custom field skill.
  def self.action_for(skill, category)
    return "improved_field_skill_#{category}_#{skill}".to_sym
  end

  def self.species_or_move_compatible?(pokemon, skill)
    return pokemon.species_data.has_skill?(skill) || pokemon.hasMove?(skill)
  end

  # Essentials v22 registers actions for its own field moves when UI::Party is
  # defined. Add the same action for configured add-on field moves, too.
  def self.register_hidden_move_action(skill)
    action = "use_#{skill}".to_sym
    return if UI::Party::ACTIONS[action]
    UI::Party::ACTIONS.add(action, {
      :effect => proc { |screen| screen.use_field_move(skill) }
    })
  end

  def self.available_skills(pokemon)
    ret = []
    return ret if !pokemon || pokemon.egg?
    seen = []
    add = proc do |skill, action, usable|
      next if seen.include?(skill)
      seen << skill
      move_name = GameData::Move.get(skill).name
      color_tag = (usable) ? "0050A0,80C0F0" : "808080,B0B0B0"
      ret << [action, "<c3=#{color_tag}>#{move_name}</c3>"]
    end

    # HM-style skills. These still use Essentials' own hidden-move handlers.
    Settings::HM_SKILLS.each do |skill|
      next if !GameData::Move.exists?(skill)
      next if !HiddenMoveHandlers.hasHandler(skill)
      register_hidden_move_action(skill)
      next if !species_or_move_compatible?(pokemon, skill)
      badge = pbBadgeFromSkill(skill)
      badge_ok = pbCheckHiddenMoveBadge(badge, false)
      next if Settings::HM_SKILLS_REQUIRE_BADGE && badge > 0 && !badge_ok
      usable = pbCanUseHiddenMove?(pokemon, skill, false) && badge_ok
      add.call(skill, "use_#{skill}".to_sym, usable)
    end

    # Miscellaneous skills (e.g. Dig, Teleport and Sweet Scent).
    Settings::MISC_SKILLS.each do |skill|
      next if !GameData::Move.exists?(skill)
      next if !HiddenMoveHandlers.hasHandler(skill)
      register_hidden_move_action(skill)
      next if Settings::MISC_SKILLS_REQUIRE_MOVE && !pokemon.hasMove?(skill)
      next if !species_or_move_compatible?(pokemon, skill)
      usable = pbCanUseHiddenMove?(pokemon, skill, false)
      add.call(skill, "use_#{skill}".to_sym, usable)
    end

    # Healing skills use the Pokémon's HP rather than a hidden-move handler.
    Settings::HEAL_SKILLS.each do |skill|
      next if !GameData::Move.exists?(skill)
      next if Settings::HEAL_SKILLS_REQUIRE_MOVE && !pokemon.hasMove?(skill)
      next if !species_or_move_compatible?(pokemon, skill)
      hp_cost = [(pokemon.totalhp / 5).floor, 1].max
      usable = pokemon.hp > hp_cost
      add.call(skill, action_for(skill, :heal), usable)
    end

    # Custom party skills (Recover, Life Dew, Sketch, Future Sight, etc.).
    Settings::CUSTOM_SKILLS.each do |skill|
      next if !GameData::Move.exists?(skill)
      next if Settings::CUSTOM_SKILLS_REQUIRE_MOVE && !pokemon.hasMove?(skill)
      next if !species_or_move_compatible?(pokemon, skill)
      move_index = pokemon.moves.index { |move| move.id == skill }
      usable = !Settings::CUSTOM_SKILLS_REQUIRE_MOVE || !move_index || pokemon.moves[move_index].pp > 0
      add.call(skill, action_for(skill, :custom), usable)
    end
    return ret
  end
end

#===============================================================================
# Pokémon field skill availability.
#===============================================================================
class Pokemon
  def has_field_skill?
    return false if egg?
    Settings::HM_SKILLS.each do |skill|
      next if !GameData::Move.exists?(skill) || !HiddenMoveHandlers.hasHandler(skill)
      if Settings::HM_SKILLS_REQUIRE_BADGE
        badge = pbBadgeFromSkill(skill)
        next if badge > 0 && !pbCheckHiddenMoveBadge(badge, false)
      end
      return true if ImprovedFieldSkills.species_or_move_compatible?(self, skill)
    end
    Settings::MISC_SKILLS.each do |skill|
      next if !GameData::Move.exists?(skill) || !HiddenMoveHandlers.hasHandler(skill)
      next if Settings::MISC_SKILLS_REQUIRE_MOVE && !hasMove?(skill)
      return true if ImprovedFieldSkills.species_or_move_compatible?(self, skill)
    end
    Settings::HEAL_SKILLS.each do |skill|
      next if !GameData::Move.exists?(skill)
      next if Settings::HEAL_SKILLS_REQUIRE_MOVE && !hasMove?(skill)
      return true if ImprovedFieldSkills.species_or_move_compatible?(self, skill)
    end
    Settings::CUSTOM_SKILLS.each do |skill|
      next if !GameData::Move.exists?(skill)
      next if Settings::CUSTOM_SKILLS_REQUIRE_MOVE && !hasMove?(skill)
      return true if ImprovedFieldSkills.species_or_move_compatible?(self, skill)
    end
    return false
  end
end

#===============================================================================
# Trainer field skill lookup. Essentials' field move event scripts call this
# method, so species-compatible Pokémon must be returned here as well.
#===============================================================================
class Trainer
  def get_pokemon_with_move(move)
    pokemon_party.each do |pokemon|
      return pokemon if pokemon.hasMove?(move) || pokemon.species_data.has_skill?(move)
    end
    return nil
  end

  def get_pokemon_with_skill(skill)
    pokemon_party.each do |pokemon|
      return pokemon if pokemon.species_data.has_skill?(skill)
    end
    return nil
  end
end

#===============================================================================
# v22 party-screen integration.
# Replace the native per-move list with a single Skills submenu.
#===============================================================================
MenuHandlers.remove(:party_screen_interact, :field_moves)

(Settings::HM_SKILLS + Settings::MISC_SKILLS).uniq.each do |skill|
  next if !HiddenMoveHandlers.hasHandler(skill)
  ImprovedFieldSkills.register_hidden_move_action(skill)
end

UI::Party::ACTIONS.add(:field_skills, {
  :menu         => :party_screen_skills,
  :menu_message => proc { |screen| _INTL("Use which skill?") }
})

MenuHandlers.add(:party_screen_interact, :field_skills, {
  "name"      => _INTL("Skills"),
  "order"     => 30,
  "condition" => proc { |screen| next screen.pokemon && screen.pokemon.has_field_skill? },
  "action"    => :field_skills
})

MenuHandlers.add(:party_screen_skills, :available_skills, {
  "order" => 10,
  "multi_options" => proc { |screen|
    next ImprovedFieldSkills.available_skills(screen.pokemon)
  }
})

#===============================================================================
# Ready Menu compatibility.
#===============================================================================
def pbUseKeyItem
  real_moves = []
  seen_moves = []

  Settings::HM_SKILLS.each do |skill|
    next if !GameData::Move.exists?(skill) || !HiddenMoveHandlers.hasHandler(skill)
    next if seen_moves.include?(skill)
    $player.party.each_with_index do |pokemon, index|
      next if !pokemon || pokemon.egg?
      next if !ImprovedFieldSkills.species_or_move_compatible?(pokemon, skill)
      if Settings::HM_SKILLS_REQUIRE_BADGE
        badge = pbBadgeFromSkill(skill)
        next if badge > 0 && !pbCheckHiddenMoveBadge(badge, false)
      end
      next if !pbCanUseHiddenMove?(pokemon, skill, false)
      real_moves << [skill, index]
      seen_moves << skill
      break
    end
  end

  Settings::MISC_SKILLS.each do |skill|
    next if !GameData::Move.exists?(skill) || !HiddenMoveHandlers.hasHandler(skill)
    next if seen_moves.include?(skill)
    $player.party.each_with_index do |pokemon, index|
      next if !pokemon || pokemon.egg?
      next if Settings::MISC_SKILLS_REQUIRE_MOVE && !pokemon.hasMove?(skill)
      next if !ImprovedFieldSkills.species_or_move_compatible?(pokemon, skill)
      next if !pbCanUseHiddenMove?(pokemon, skill, false)
      real_moves << [skill, index]
      seen_moves << skill
      break
    end
  end

  real_items = []
  $bag.registered_items.each do |item_id|
    item = GameData::Item.get(item_id).id
    real_items << item if $bag.has?(item)
  end

  if real_items.empty? && real_moves.empty?
    pbMessage(_INTL("An item in the Bag can be registered to this key for instant use."))
    return
  end

  $game_temp.in_menu = true
  begin
    $game_map.update
    scene = PokemonReadyMenu_Scene.new
    screen = PokemonReadyMenu.new(scene)
    screen.pbStartReadyMenu(real_moves, real_items)
  ensure
    $game_temp.in_menu = false
  end
end


#===============================================================================
# Essentials v22 field-move compatibility.
# The native UI::Party#use_field_move assumes the Pokémon knows the move and
# unconditionally reads move.name. Species-based skills intentionally allow a
# Pokémon to use a move it can learn without having it in a move slot.
#===============================================================================
module ImprovedFieldSkillsV22PartyFieldMovePatch
  def use_field_move(move_id)
    pkmn = pokemon
    return if !pkmn
    move = pkmn.moves.find { |known_move| known_move.id == move_id }
    return super if move

    # Use the move's database name when this is a species-compatible skill.
    move_name = GameData::Move.get(move_id).name
    case move_id
    when :SOFTBOILED, :MILKDRINK
      heal_amt = [(pkmn.totalhp / 5).floor, 1].max
      if pkmn.hp <= heal_amt
        show_message(_INTL("Not enough HP..."))
        return
      end
      old_party_idx = index
      start_switching(old_party_idx)
      loop do
        set_help_text(_INTL("Use on which Pokémon?"))
        new_party_idx = choose_pokemon_core
        if new_party_idx < 0 || new_party_idx == old_party_idx
          end_switching
          break
        end
        new_pkmn = party[new_party_idx]
        if new_party_idx == old_party_idx
          show_message(_INTL("{1} can't use {2} on itself!", pkmn.name, move_name))
        elsif new_pkmn.egg?
          show_message(_INTL("{1} can't be used on an Egg!", move_name))
        elsif new_pkmn.fainted? || new_pkmn.hp == new_pkmn.totalhp
          show_message(_INTL("{1} can't be used on that Pokémon.", move_name))
        else
          pkmn.hp -= heal_amt
          hp_gain = pbItemRestoreHP(new_pkmn, heal_amt)
          show_message(_INTL("{1}'s HP was restored by {2} points.", new_pkmn.name, hp_gain))
          refresh
        end
        break if pkmn.hp <= heal_amt
      end
      end_switching
      set_index(old_party_idx)
    else
      if pbCanUseHiddenMove?(pkmn, move_id) && pbConfirmUseHiddenMove(pkmn, move_id)
        if move_id == :FLY
          pbFadeOutInWithUpdate(sprites) do
            town_map_screen = UI::TownMap.new(mode: :fly)
            town_map_screen.main
            if town_map_screen.result
              $game_temp.field_move_to_use = move_id
              $game_temp.field_move_user = pkmn
              $game_temp.fly_destination = town_map_screen.result
              silent_end_screen
            end
          end
        else
          $game_temp.field_move_to_use = move_id
          $game_temp.field_move_user = pkmn
          end_screen
        end
      end
    end
  end
end

UI::Party.prepend(ImprovedFieldSkillsV22PartyFieldMovePatch)
