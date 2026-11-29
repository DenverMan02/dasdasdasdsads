#===============================================================================
# denverplugin [004] Natures - Rarity-based default nature generation
#===============================================================================
module DenverPlugin
  module NatureGeneration
    class << self
      # Rolls the rarity bracket first, then selects uniformly from natures in
      # that bracket. Empty brackets fall back to Common.
      def roll_nature
        brackets = Settings::DENVERPLUGIN_NATURE_RARITY_BRACKETS
        roll = rand(100)
        cumulative_weight = 0
        selected_rarity = nil
        brackets.each do |rarity, data|
          cumulative_weight += data[:weight]
          if roll < cumulative_weight
            selected_rarity = rarity
            break
          end
        end

        nature_ids = GameData::Nature.keys.select do |nature_id|
          GameData::Nature.get(nature_id).rarity == selected_rarity
        end
        if nature_ids.empty?
          nature_ids = GameData::Nature.keys.select do |nature_id|
            GameData::Nature.get(nature_id).rarity == :COMMON
          end
        end
        nature_ids = GameData::Nature.keys if nature_ids.empty?
        raise RuntimeError, "No natures are registered." if nature_ids.empty?
        return nature_ids.sample
      end

      def validate_stat_changes!(nature_id, changes)
        unless changes.is_a?(Array)
          raise ArgumentError, "Stat changes for nature #{nature_id} must be an Array."
        end
        seen_stats = []
        changes.each do |change|
          unless change.is_a?(Array) && change.length == 2
            raise ArgumentError, "Invalid stat change for nature #{nature_id}: #{change.inspect}."
          end
          stat_id = change[0]
          modifier = change[1]
          unless GameData::Stat.exists?(stat_id)
            raise ArgumentError, "Invalid stat #{stat_id} in nature #{nature_id}."
          end
          unless modifier.is_a?(Integer)
            raise ArgumentError, "Nature #{nature_id} modifier for #{stat_id} must be an integer percentage."
          end
          if seen_stats.include?(stat_id)
            raise ArgumentError, "Nature #{nature_id} has more than one modifier for #{stat_id}."
          end
          seen_stats.push(stat_id)
        end
      end

      def validate_settings!
        brackets = Settings::DENVERPLUGIN_NATURE_RARITY_BRACKETS
        unless brackets.is_a?(Hash) && brackets.key?(:COMMON)
          raise ArgumentError, "Nature rarity brackets must define :COMMON."
        end
        total_weight = 0
        brackets.each do |rarity, data|
          unless data.is_a?(Hash) && data[:weight].is_a?(Integer) && data[:weight] >= 0
            raise ArgumentError, "Nature rarity #{rarity} must have a non-negative integer :weight."
          end
          total_weight += data[:weight]
        end
        unless total_weight == 100
          raise ArgumentError, "Nature rarity bracket weights must total 100 (currently #{total_weight})."
        end
        if brackets[:COMMON][:weight] < 75
          raise ArgumentError, "Common nature rarity must have a weight of at least 75."
        end
        Settings::DENVERPLUGIN_NATURE_RARITY_OVERRIDES.each do |nature_id, rarity|
          unless GameData::Nature.exists?(nature_id)
            raise ArgumentError, "Nature rarity override references unknown nature #{nature_id}."
          end
          unless brackets.key?(rarity.to_s.upcase.to_sym)
            raise ArgumentError, "Nature #{nature_id} uses undefined rarity #{rarity}."
          end
        end
        Settings::DENVERPLUGIN_NATURE_STAT_OVERRIDES.each do |nature_id, changes|
          unless GameData::Nature.exists?(nature_id)
            raise ArgumentError, "Stat override references unknown nature #{nature_id}."
          end
          validate_stat_changes!(nature_id, changes)
        end
        GameData::Nature.keys.each do |nature_id|
          nature = GameData::Nature.get(nature_id)
          unless brackets.key?(nature.rarity)
            raise ArgumentError, "Nature #{nature_id} uses undefined rarity #{nature.rarity}."
          end
          validate_stat_changes!(nature_id, nature.stat_changes)
        end
      end
    end
  end
end

DenverPlugin::NatureGeneration.validate_settings!

# A Pokémon with no explicitly assigned nature receives one when its nature is
# first requested. This covers wild Pokémon, eggs, gifts, trainer Pokémon and
# other generated Pokémon, without replacing an explicit assignment (e.g.
# Synchronize or a trainer PBS nature).
module DenverPlugin::NatureGeneration::PokemonDefaultNature
  def nature
    @nature = DenverPlugin::NatureGeneration.roll_nature if !@nature
    return super
  end
end
Pokemon.prepend(DenverPlugin::NatureGeneration::PokemonDefaultNature)
