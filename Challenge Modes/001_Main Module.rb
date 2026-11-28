#-------------------------------------------------------------------------------
# Challenge data and the two retained challenge rules.
#-------------------------------------------------------------------------------
class PokemonGlobalMetadata
  attr_accessor :challenge_monotype_type
  attr_accessor :challenge_qued
  attr_accessor :challenge_started
  attr_accessor :challenge_rules
  attr_writer   :challenge_state

  # This is keyed by the numbered Hall of Fame entry, not by the current
  # position in the capped Hall of Fame array. It therefore remains stable when
  # old Hall of Fame teams are removed to enforce the entry limit.
  def challenge_state
    @challenge_state = {} if !@challenge_state.is_a?(Hash)
    return @challenge_state
  end
end

module ChallengeModes
  module_function

  #-----------------------------------------------------------------------------
  # Challenge state
  #-----------------------------------------------------------------------------
  def running?
    return !!($PokemonGlobal && $PokemonGlobal.challenge_started)
  end

  def on?(rule = nil)
    return false if !running?
    return rule.nil? ? true : rules.include?(rule)
  end

  def rules
    return ($PokemonGlobal && $PokemonGlobal.challenge_rules) || []
  end

  def level_caps_available?
    return !!defined?(LevelCapsEX)
  end

  def level_cap_active?
    return on?(:LEVEL_CAP) && level_caps_available?
  end

  #-----------------------------------------------------------------------------
  # Starting and ending a challenge
  #-----------------------------------------------------------------------------
  def has_poke_ball?
    return false if !$bag
    GameData::Item.each do |item|
      return true if item.is_poke_ball? && $bag.has?(item)
    end
    return false
  end

  def start
    return false if !$PokemonGlobal
    return false if running? || $PokemonGlobal.challenge_qued

    selected_rules = select_mode
    return false if selected_rules.empty?

    $PokemonGlobal.challenge_rules = selected_rules
    $PokemonGlobal.challenge_qued  = true
    $PokemonGlobal.challenge_started = false
    # Clear the previous run's selection even when the next run is not Monotype.
    $PokemonGlobal.challenge_monotype_type = nil

    if has_poke_ball?
      return begin_challenge
    end

    pbMessage(_INTL("Your challenge will begin once you obtain your first Poké Ball."))
    return true
  end

  def begin_challenge
    return false if !$PokemonGlobal || !$PokemonGlobal.challenge_qued

    if rules.include?(:MONOTYPE_MODE) && !select_monotype_type
      reset
      return false
    end

    $PokemonGlobal.challenge_started = true
    $PokemonGlobal.challenge_qued = false

    initialize_level_cap if rules.include?(:LEVEL_CAP) && level_caps_available?

    if on?(:MONOTYPE_MODE)
      type_name = GameData::Type.get($PokemonGlobal.challenge_monotype_type).name
      pbMessage(_INTL("Monotype Challenge activated! You may only use {1}-type Pokémon.", type_name))
    end
    pbMessage(_INTL("Your Challenge has begun! Good Luck!"))
    return true
  end

  def reset
    return if !$PokemonGlobal
    was_active = running?
    had_level_cap = rules.include?(:LEVEL_CAP)
    $PokemonGlobal.challenge_started = false
    $PokemonGlobal.challenge_qued = false

    # Mode 0 is Level Caps EX's Off setting. Keep the completed run's rules and
    # Monotype type in the save so its Hall of Fame record can still be queried.
    # Don't touch Level Caps EX if the challenge never actually began.
    if was_active && had_level_cap && level_caps_available? && $game_variables
      $game_variables[LevelCapsEX::LEVEL_CAP_VARIABLE] = 0
      $game_variables[LevelCapsEX::LEVEL_CAP_MODE_VARIABLE] = 0
    end
  end

  #-----------------------------------------------------------------------------
  # Hall of Fame victory tracking
  #-----------------------------------------------------------------------------
  def set_victory(should_reset = false)
    return false if !on?(:MONOTYPE_MODE)
    hall_number = $PokemonGlobal.hallOfFameLastNumber
    return false if hall_number <= 0
    $PokemonGlobal.challenge_state[hall_number] = [
      :VICTORY,
      rules.clone,
      $PokemonGlobal.challenge_monotype_type
    ]
    reset if should_reset
    return true
  end

  def won?(hall_number = -1)
    return false if !$PokemonGlobal
    if hall_number == -1
      return $PokemonGlobal.challenge_state.values.any? do |entry|
        entry.is_a?(Array) && entry[0] == :VICTORY &&
          entry[1].is_a?(Array) && entry[1].include?(:MONOTYPE_MODE)
      end
    end
    entry = $PokemonGlobal.challenge_state[hall_number]
    return false if !entry.is_a?(Array) || entry[0] != :VICTORY
    return entry[1].is_a?(Array) && entry[1].include?(:MONOTYPE_MODE)
  end

  def monotype_victories
    return {} if !$PokemonGlobal
    ret = {}
    $PokemonGlobal.challenge_state.each do |hall_number, entry|
      next if !entry.is_a?(Array) || entry[0] != :VICTORY
      next if !entry[1].is_a?(Array) || !entry[1].include?(:MONOTYPE_MODE)
      ret[hall_number] = entry[2]
    end
    return ret
  end

  #-----------------------------------------------------------------------------
  # Monotype rules
  #-----------------------------------------------------------------------------
  def select_monotype_type
    type_ids = MONOTYPE_TYPES.select { |type| GameData::Type.exists?(type) }
    type_names = type_ids.map { |type| GameData::Type.get(type).name }
    type_names.push(_INTL("Cancel"))

    selected = pbMessage(_INTL("Choose your Monotype:"), type_names, type_ids.length)
    return false if selected < 0 || selected >= type_ids.length

    $PokemonGlobal.challenge_monotype_type = type_ids[selected]
    return true
  end

  def valid_monotype_battle?(pokemon)
    return true if !on?(:MONOTYPE_MODE)
    return false if !$PokemonGlobal.challenge_monotype_type || !pokemon
    species_data = pokemon.is_a?(Pokemon) ? pokemon.species_data : GameData::Species.get(pokemon)
    return species_data.types.include?($PokemonGlobal.challenge_monotype_type)
  end

  # Preserve the original plugin's evolution-family eligibility rule: a
  # Pokémon is obtainable if any connected member of its evolution family has
  # the selected type.
  def valid_monotype_catch?(pokemon)
    return true if !on?(:MONOTYPE_MODE)
    return false if !$PokemonGlobal.challenge_monotype_type || !pokemon
    species_id = pokemon.is_a?(Pokemon) ? pokemon.species : GameData::Species.get(pokemon).species
    return check_monotype_recursive(species_id, $PokemonGlobal.challenge_monotype_type, [])
  end

  def check_monotype_recursive(species_id, type, checked)
    return false if checked.include?(species_id)
    checked.push(species_id)
    species_data = GameData::Species.get(species_id)
    return true if species_data.types.include?(type)
    species_data.evolutions.each do |evolution|
      next_species = evolution[0]
      return true if check_monotype_recursive(next_species, type, checked)
    end
    return false
  end

  def allow_received_pokemon?(pokemon)
    return true if !pokemon
    return true if valid_monotype_catch?(pokemon)
    chosen_type = $PokemonGlobal&.challenge_monotype_type
    type_name = chosen_type ? GameData::Type.get(chosen_type).name : _INTL("your chosen")
    species_name = pokemon.is_a?(Pokemon) ? pokemon.species_data.name : GameData::Species.get(pokemon).name
    pbMessage(_INTL("The Monotype Challenge prevents you from obtaining {1}. You can only obtain Pokémon that are {2}-type or can evolve into that type.",
                    species_name, type_name))
    return false
  end

  #-----------------------------------------------------------------------------
  # Level Caps EX integration
  #-----------------------------------------------------------------------------
  def initialize_level_cap
    return if !level_caps_available?
    mode = select_level_cap_mode
    $game_variables[LevelCapsEX::LEVEL_CAP_MODE_VARIABLE] = mode
    if $game_variables[LevelCapsEX::LEVEL_CAP_VARIABLE] <= 0
      $game_variables[LevelCapsEX::LEVEL_CAP_VARIABLE] = DEFAULT_LEVEL_CAP
    end
    mode_name = case mode
                when 1 then _INTL("Hard Cap")
                when 2 then _INTL("EXP Cap")
                when 3 then _INTL("Obedience Cap")
                else _INTL("Unknown")
                end
    echoln("[Challenge Modes] Level Cap activated: #{mode_name}, cap #{$game_variables[LevelCapsEX::LEVEL_CAP_VARIABLE]}")
  end

  def select_level_cap_mode
    commands = [
      _INTL("Hard Cap"),
      _INTL("EXP Cap"),
      _INTL("Obedience Cap")
    ]
    selected = pbMessage(_INTL("Choose how the Level Cap behaves:"), commands, 0)
    return 1 if selected < 0 || selected >= commands.length
    return selected + 1
  end

  def update_level_cap(new_cap)
    return if !level_cap_active?
    $game_variables[LevelCapsEX::LEVEL_CAP_VARIABLE] = new_cap
    echoln("[Challenge Modes] Level Cap updated to #{new_cap}")
    if LevelCapsEX.const_defined?(:LOG_LEVEL_CAP_CHANGES) && LevelCapsEX::LOG_LEVEL_CAP_CHANGES
      pbMessage(_INTL("The level cap has been raised to {1}!", new_cap))
    end
  end
end
