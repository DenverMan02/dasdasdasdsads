#-------------------------------------------------------------------------------
# Challenge data and the two retained challenge rules.
#-------------------------------------------------------------------------------
class PokemonGlobalMetadata
  attr_accessor :challenge_monotype_type
  attr_accessor :challenge_qued   # Retained for compatibility with older saves.
  attr_accessor :challenge_started
  attr_accessor :challenge_rules
  attr_writer   :challenge_state

  # Keyed by the numbered Hall of Fame entry, not by the capped array index.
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
  # Start and end the challenge immediately after the player confirms the menu.
  # There is no longer any dependency on owning a Poké Ball.
  #-----------------------------------------------------------------------------
  def start
    return false if !$PokemonGlobal
    return false if running?

    selected_rules = select_mode
    return false if selected_rules.nil?   # The player cancelled the selector.

    $PokemonGlobal.challenge_rules   = selected_rules
    $PokemonGlobal.challenge_started = false
    $PokemonGlobal.challenge_qued    = false
    $PokemonGlobal.challenge_monotype_type = nil

    return begin_challenge
  end

  def begin_challenge
    return false if !$PokemonGlobal
    # This method used to be called separately by the old Poké Ball startup
    # hook. Keep it safe for legacy event commands, but never initialize an
    # already-running challenge a second time.
    return false if running?

    $PokemonGlobal.challenge_started = false

    # Choose a type only if this run doesn't already have one. This makes the
    # old CHALLENGEMODE START / begin_challenge script call harmless after the
    # immediate-start flow has already asked the player.
    if rules.include?(:MONOTYPE_MODE) && !$PokemonGlobal.challenge_monotype_type
      if !select_monotype_type
        $PokemonGlobal.challenge_rules = []
        $game_variables[LevelCapsEX::LEVEL_CAP_MODE_VARIABLE] = 0 if level_caps_available?
        return false
      end
    end

    if level_caps_available?
      if rules.include?(:LEVEL_CAP)
        initialize_level_cap
      else
        # Level Caps EX mode 0 is explicitly Off. Leave the cap value itself
        # untouched; the mode variable is what activates/deactivates the cap.
        $game_variables[LevelCapsEX::LEVEL_CAP_MODE_VARIABLE] = 0
        echoln("[Challenge Modes] Level Caps EX set to Off (not selected).")
      end
    end

    return false if rules.empty?

    $PokemonGlobal.challenge_started = true
    $PokemonGlobal.challenge_qued = false

    if on?(:MONOTYPE_MODE)
      type_name = GameData::Type.get($PokemonGlobal.challenge_monotype_type).name
      pbMessage(_INTL("Monotype Challenge activated! You may only use {1}-type Pokémon.", type_name))
    end
    if on?(:LEVEL_CAP)
      pbMessage(_INTL("Level Cap activated! The Hard Cap is enabled."))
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

    # Turn the mode off when a Level Cap challenge ends. Do not erase the
    # actual cap value: Level Caps EX's badge-based progression owns that value.
    if was_active && had_level_cap && level_caps_available? && $game_variables
      $game_variables[LevelCapsEX::LEVEL_CAP_MODE_VARIABLE] = 0
      echoln("[Challenge Modes] Level Caps EX set to Off (challenge ended).")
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

  # A Pokémon can be obtained if it or one of its evolutions has the selected
  # type. Battle eligibility is still checked against its current types.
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
    # Challenge Modes only offers one cap behavior: Hard Cap (mode 1).
    $game_variables[LevelCapsEX::LEVEL_CAP_MODE_VARIABLE] = 1

    # Seed the initial cap only when no positive cap has been configured yet.
    if $game_variables[LevelCapsEX::LEVEL_CAP_VARIABLE] <= 0
      starting_cap = DEFAULT_LEVEL_CAP
      if LevelCapsEX.const_defined?(:BADGE_AUTO_CAP) && LevelCapsEX::BADGE_AUTO_CAP &&
         LevelCapsEX.const_defined?(:BADGE_LEVEL_CAPS)
        starting_cap = LevelCapsEX::BADGE_LEVEL_CAPS[0] || DEFAULT_LEVEL_CAP
      end
      $game_variables[LevelCapsEX::LEVEL_CAP_VARIABLE] = starting_cap
    end

    echoln("[Challenge Modes] Level Caps EX set to Hard Cap (mode 1), cap #{$game_variables[LevelCapsEX::LEVEL_CAP_VARIABLE]}")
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
