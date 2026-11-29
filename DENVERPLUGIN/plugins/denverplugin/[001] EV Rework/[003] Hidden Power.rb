#===============================================================================
# denverplugin - Independent Hidden Power Type
#===============================================================================
# Stores Hidden Power's type on each Pokémon instead of deriving it from IVs.
# Its existing power calculation is preserved for older mechanics generations.
#===============================================================================

class Pokemon
  # Returns this Pokémon's Hidden Power type. Pokémon from older saves won't
  # have this value yet, so assign them a standard Hidden Power type on demand.
  # Existing valid values (including pseudo-types) are deliberately preserved.
  def hidden_power_type
    type_data = GameData::Type.try_get(@hidden_power_type)
    if type_data
      @hidden_power_type = type_data.id
      return @hidden_power_type
    end

    available_types = []
    GameData::Type.each do |type|
      next if type.pseudo_type || [:NORMAL, :SHADOW].include?(type.id)
      available_types.push(type)
    end
    raise "No valid default Hidden Power types are registered." if available_types.empty?
    @hidden_power_type = available_types.sample.id
    return @hidden_power_type
  end

  # Sets the stored Hidden Power type. Any registered type is allowed here,
  # including pseudo-types, so intentional special assignments can be made.
  def hidden_power_type=(value)
    if value.nil?
      @hidden_power_type = nil
      return
    end
    type_data = GameData::Type.try_get(value)
    return if !type_data
    @hidden_power_type = type_data.id
  end

  # Convenience method for items and other scripts. Returns false if the type
  # doesn't exist; valid standard and pseudo-types are both accepted.
  def set_hidden_power_type(value)
    type_data = GameData::Type.try_get(value)
    return false if !type_data
    self.hidden_power_type = type_data.id
    return true
  end
end

# Retain Essentials' native Hidden Power base-power calculation, but replace
# its IV-derived type with the Pokémon's independently stored type.
alias denverplugin_native_pbHiddenPower pbHiddenPower
def pbHiddenPower(pkmn)
  native_result = denverplugin_native_pbHiddenPower(pkmn)
  return [pkmn.hidden_power_type, native_result[1]]
end
