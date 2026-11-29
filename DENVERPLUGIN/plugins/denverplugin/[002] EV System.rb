#===============================================================================
# denverplugin - EV / EVP Progression System
#===============================================================================
# Battle EV yields are stored as EVPs. Players can convert EVPs into applied
# EVs (and back) on the custom Stats page. Per-stat and total EV limits remain
# enforced, and EV-lowering berries consume EVPs before applied EVs.
#===============================================================================

#===============================================================================
# Pokémon data.
#===============================================================================
class Pokemon
  # EVPs are a separate, persistent resource for each of the six main stats.
  # The lazy initialization also makes older save files safe: Pokémon created
  # before this plugin existed simply start with zero EVPs.
  def evp
    @evp ||= {}
    GameData::Stat.each_main do |stat|
      @evp[stat.id] = 0 if @evp[stat.id].nil?
    end
    return @evp
  end

  def evp=(values)
    @evp = values || {}
    GameData::Stat.each_main do |stat|
      @evp[stat.id] = 0 if @evp[stat.id].nil?
    end
  end

  # Total applied EVs. EVPs are deliberately excluded from the global 510 cap.
  def denverplugin_total_evs
    total = 0
    GameData::Stat.each_main { |stat| total += ev[stat.id].to_i }
    return total
  end

  # Total unspent EVPs across all stats (informational helper).
  def denverplugin_total_evps
    total = 0
    GameData::Stat.each_main { |stat| total += evp[stat.id].to_i }
    return total
  end

  # The native clone method copies several hashes manually. Copy the EVP hash
  # too, so a cloned Pokémon cannot share its resource pool with the original.
  alias denverplugin_native_clone clone
  def clone
    ret = denverplugin_native_clone
    ret.evp = evp.clone
    return ret
  end

  # Keep the Shadow Pokémon purification path compatible with the shared cap.
  # This also safely handles saved EVs carried by older save files.
  def add_evs(added_evs)
    total = denverplugin_total_evs
    GameData::Stat.each_main do |stat|
      stat_id = stat.id
      amount = [added_evs[stat_id].to_i, 0].max
      max_for_stat = Pokemon::EV_STAT_LIMIT - ev[stat_id] - evp[stat_id]
      max_for_total = Pokemon::EV_LIMIT - total
      amount = [amount, [max_for_stat, 0].max].min
      amount = [amount, [max_for_total, 0].max].min
      next if amount <= 0
      ev[stat_id] += amount
      total += amount
    end
    calc_stats
  end
end

#===============================================================================
# Battle EV yields become EVPs.
#===============================================================================
class Battle
  def pbGainEVsOne(idxParty, defeatedBattler)
    pkmn = pbParty(0)[idxParty]
    evYield = defeatedBattler.pokemon.evYield

    # Preserve native held-item EV yield modifiers.
    if !Battle::ItemEffects.triggerEVGainModifier(pkmn.item, pkmn, evYield)
      Battle::ItemEffects.triggerEVGainModifier(initialItem(0, idxParty), pkmn, evYield)
    end

    # Preserve the native Pokérus multiplier.
    if pkmn.pokerusStage >= 1
      evYield.each_key { |stat| evYield[stat] *= 2 }
    end

    # Award the modified yield as EVPs. The applied EVs plus EVPs for an
    # individual stat can never exceed 252. There is no 510 total cap on EVPs.
    GameData::Stat.each_main do |stat|
      stat_id = stat.id
      available = Pokemon::EV_STAT_LIMIT - pkmn.ev[stat_id] - pkmn.evp[stat_id]
      available = [available, 0].max
      amount = [evYield[stat_id].to_i, 0].max
      amount = [amount, available].min
      pkmn.evp[stat_id] += amount
    end
  end
end

#===============================================================================
# Native EV-raising items and helpers must respect the shared EV + EVP cap.
# Vitamins and feathers continue to add applied EVs, but cannot overfill a stat
# or push the applied-EV total beyond 510.
#===============================================================================
def pbJustRaiseEffortValues(pkmn, stat, evGain)
  stat = GameData::Stat.get(stat).id
  evTotal = pkmn.denverplugin_total_evs
  max_for_stat = Pokemon::EV_STAT_LIMIT - pkmn.ev[stat] - pkmn.evp[stat]
  max_for_total = Pokemon::EV_LIMIT - evTotal
  evGain = evGain.clamp(0, [max_for_stat, 0].max)
  evGain = evGain.clamp(0, [max_for_total, 0].max)
  if evGain > 0
    pkmn.ev[stat] += evGain
    pkmn.calc_stats
  end
  return evGain
end

def pbRaiseEffortValues(pkmn, stat, evGain = 10, no_ev_cap = false)
  stat = GameData::Stat.get(stat).id
  return 0 if !no_ev_cap && pkmn.ev[stat] >= 100
  evTotal = pkmn.denverplugin_total_evs
  max_for_stat = Pokemon::EV_STAT_LIMIT - pkmn.ev[stat] - pkmn.evp[stat]
  max_for_stat = [max_for_stat, 0].max
  max_for_stat = [max_for_stat, 100 - pkmn.ev[stat]].min if !no_ev_cap
  max_for_total = [Pokemon::EV_LIMIT - evTotal, 0].max
  evGain = evGain.clamp(0, max_for_stat)
  evGain = evGain.clamp(0, max_for_total)
  if evGain > 0
    pkmn.ev[stat] += evGain
    pkmn.calc_stats
  end
  return evGain
end

def pbMaxUsesOfEVRaisingItem(stat, amt_per_use, pkmn, no_ev_cap = false)
  stat = GameData::Stat.get(stat).id
  max_per_stat = (no_ev_cap) ? Pokemon::EV_STAT_LIMIT : 100
  amt_can_gain = max_per_stat - pkmn.ev[stat]
  amt_can_gain = [amt_can_gain,
                  Pokemon::EV_STAT_LIMIT - pkmn.ev[stat] - pkmn.evp[stat]].min
  amt_can_gain = [amt_can_gain,
                  Pokemon::EV_LIMIT - pkmn.denverplugin_total_evs].min
  return 0 if amt_per_use <= 0 || amt_can_gain <= 0
  return (amt_can_gain.to_f / amt_per_use).ceil
end

#===============================================================================
# EV-lowering berries.
#===============================================================================
# A berry removes up to 10 points per use, consuming the matching stat's EVPs
# first and then applied EVs. Any amount that would exceed the remaining pool
# is discarded. A berry is not usable when both pools for that stat are empty.
def pbMaxUsesOfEVLoweringBerry(stat, pkmn)
  stat = GameData::Stat.get(stat).id
  available = pkmn.evp[stat] + pkmn.ev[stat]
  return 0 if available <= 0
  return (available.to_f / 10).ceil
end

def pbRaiseHappinessAndLowerEV(pkmn, screen, stat, qty, messages)
  stat = GameData::Stat.get(stat).id
  available = pkmn.evp[stat] + pkmn.ev[stat]
  if available <= 0
    screen.show_message(_INTL("It won't have any effect."))
    return false
  end

  h = pkmn.happiness < 255
  if h
    qty.times { |i| pkmn.changeHappiness("evberry") }
  end

  amount_to_remove = [10 * qty, available].min
  evp_removed = [amount_to_remove, pkmn.evp[stat]].min
  pkmn.evp[stat] -= evp_removed
  amount_to_remove -= evp_removed

  ev_removed = [amount_to_remove, pkmn.ev[stat]].min
  pkmn.ev[stat] -= ev_removed
  pkmn.calc_stats if ev_removed > 0

  screen.refresh
  stat_name = GameData::Stat.get(stat).name
  if h
    screen.show_message(_INTL("{1} became more friendly. Its {2} training points decreased!",
                              pkmn.name, stat_name))
  else
    screen.show_message(_INTL("{1}'s {2} training points decreased!",
                              pkmn.name, stat_name))
  end
  return true
end

# Replace the native "usable" checks so berries cannot be consumed just to
# raise happiness when the corresponding stat has no EVPs or applied EVs.
ItemHandlers::UsableOnPokemon.add(:POMEGBERRY, proc { |item, pkmn|
  next (pkmn.evp[:HP] + pkmn.ev[:HP]) > 0
})
ItemHandlers::UsableOnPokemon.add(:KELPSYBERRY, proc { |item, pkmn|
  next (pkmn.evp[:ATTACK] + pkmn.ev[:ATTACK]) > 0
})
ItemHandlers::UsableOnPokemon.add(:QUALOTBERRY, proc { |item, pkmn|
  next (pkmn.evp[:DEFENSE] + pkmn.ev[:DEFENSE]) > 0
})
ItemHandlers::UsableOnPokemon.add(:HONDEWBERRY, proc { |item, pkmn|
  next (pkmn.evp[:SPECIAL_ATTACK] + pkmn.ev[:SPECIAL_ATTACK]) > 0
})
ItemHandlers::UsableOnPokemon.add(:GREPABERRY, proc { |item, pkmn|
  next (pkmn.evp[:SPECIAL_DEFENSE] + pkmn.ev[:SPECIAL_DEFENSE]) > 0
})
ItemHandlers::UsableOnPokemon.add(:TAMATOBERRY, proc { |item, pkmn|
  next (pkmn.evp[:SPEED] + pkmn.ev[:SPEED]) > 0
})
