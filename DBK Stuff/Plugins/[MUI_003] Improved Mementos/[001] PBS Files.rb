#===============================================================================
# PBS compiler integration.
#===============================================================================
# Validates ranked mementos and supports optional trainer-owned Pokémon size and
# title assignments in trainers.txt.
#-------------------------------------------------------------------------------

# Add Pokémon-specific Trainer PBS properties.
GameData::Trainer::SUB_SCHEMA["Size"]    = [:size,    "u"]
GameData::Trainer::SUB_SCHEMA["Memento"] = [:memento, "e", :Ribbon]

module Compiler
  alias improved_mementos_validate_all_compiled_ribbons validate_all_compiled_ribbons
  def validate_all_compiled_ribbons
    improved_mementos_validate_all_compiled_ribbons
    titles = []
    GameData::Ribbon.each do |memento|
      memento.prev_ranks.each do |previous_id|
        next if GameData::Ribbon.exists?(previous_id)
        raise _INTL("'{1}' is not a defined memento ({2}, PreviousRanks).",
                    previous_id.to_s, memento.id) + "\n" + FileLineData.linereport
      end
      titles.push(memento.real_title)
    end
    MessageTypes.setMessagesAsHash(MessageTypes::MEMENTO_TITLES, titles)
  end

  alias improved_mementos_validate_compiled_trainer validate_compiled_trainer
  def validate_compiled_trainer(hash)
    improved_mementos_validate_compiled_trainer(hash)
    hash[:pokemon].each do |pkmn|
      next if pkmn[:size].nil?
      if pkmn[:size] > 255
        raise _INTL("Invalid Pokémon size {1} (must be 0-255).", pkmn[:size]) +
              "\n" + FileLineData.linereport
      end
    end
  end
end

class GameData::Trainer
  alias improved_mementos_to_trainer to_trainer
  def to_trainer
    trainer = improved_mementos_to_trainer
    pokemon.each_with_index do |pkmn_data, i|
      pkmn = trainer.party[i]
      next if !pkmn
      pkmn.scale = pkmn_data[:size] if !pkmn_data[:size].nil?
      pkmn.memento = (pkmn.shadowPokemon?) ? nil : pkmn_data[:memento]
    end
    return trainer
  end
end
