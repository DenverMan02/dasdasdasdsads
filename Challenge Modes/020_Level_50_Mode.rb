#===============================================================================
# Level 50 Challenge Mode
#===============================================================================
module ChallengeModes
  RULES[:LEVEL_50] = {
    :name  => _INTL("Level 50 Mode"),
    :desc  => _INTL("All Pokémon (yours and opponent's) are set to Level 50 during battles."),
    :order => 20
  }
end

#===============================================================================
# Level Adjustment Handler
#===============================================================================
class ChallengeModeLevel50Adjustment
  def initialize
    @level = 50
  end

  # Returns array of old EXP values for safe restoration
  def adjust_levels(party1, party2)
    old_exp1 = party1.map { |p| p.exp }
    old_exp2 = party2.map { |p| p.exp }

    echoln "[Level 50 Mode] Starting adjustment loop..."
    
    [party1, party2].each_with_index do |party, team_index|
      party.each_with_index do |pkmn, pkmn_index|
        next if !pkmn || pkmn.egg?
        
        # Log initial state
        # echoln "[Level 50 Mode] Team #{team_index} Slot #{pkmn_index}: Lvl #{pkmn.level} Exp #{pkmn.exp}"
        
        # Force level to 50
        if pkmn.level != @level
          # Ensure we set an INTEGER. 
          # Some plugins might return floats for calculations, so we force .to_i
          pkmn.level = @level.to_i 
          pkmn.calc_stats
        end
      end
    end

    echoln "[Level 50 Mode] All Pokémon adjusted to Level 50."
    return [old_exp1, old_exp2]
  end

  # Restores original EXP and Levels
  def unadjust_levels(party1, party2, old_data)
    return if !old_data
    
    restore_party(party1, old_data[0])
    restore_party(party2, old_data[1])
    
    echoln "[Level 50 Mode] Pokémon levels restored."
  end
  
  def restore_party(party, old_exps)
    return if !party || !old_exps
    party.each_with_index do |pkmn, i|
      next if !pkmn || pkmn.egg?
      next if !old_exps[i]
      
      if pkmn.exp != old_exps[i]
        pkmn.exp = old_exps[i].to_i # Ensure integer restoration
        pkmn.calc_stats
      end
    end
  end
end

#===============================================================================
# Hook into Battle to apply/unapply adjustments
#===============================================================================
class Battle
  attr_accessor :level_adjustment_mode
  attr_accessor :level_adjustment_data

  alias level50_initialize initialize
  def initialize(*args)
    level50_initialize(*args)
    return if !ChallengeModes.respond_to?(:on?) || !ChallengeModes.on?(:LEVEL_50)
    
    @level_adjustment_mode = ChallengeModeLevel50Adjustment.new
    echoln "[Level 50 Mode] Initialized. Waiting to apply levels..."
  end

  # Hook into pbStartBattle to apply levels before the battle starts
  alias level50_pbStartBattle pbStartBattle
  def pbStartBattle
    if @level_adjustment_mode
      # 0 = Player Party, 1 = Opponent Party
      party1 = pbParty(0)
      party2 = pbParty(1)
      
      echoln "[Level 50 Mode] Applying Level 50 adjustment..."
      begin
        @level_adjustment_data = @level_adjustment_mode.adjust_levels(party1, party2)
      rescue => e
        echoln "[Level 50 Mode] ERROR during adjustment: #{e.message}"
        echoln e.backtrace.join("\n")
      end
    end

    begin
      ret = level50_pbStartBattle
    rescue => e
      echoln "[Level 50 Mode] CRASH inside pbStartBattle: #{e.message}"
      echoln e.backtrace.join("\n")
      raise e # Re-raise to let the game handle it (or crash)
    ensure
      # Ensure levels are restored even if battle crashes or ends abruptly
      if @level_adjustment_mode && @level_adjustment_data
        echoln "[Level 50 Mode] Restoring levels..."
        begin
          party1 = pbParty(0)
          party2 = pbParty(1)
          @level_adjustment_mode.unadjust_levels(party1, party2, @level_adjustment_data)
        rescue => e
           echoln "[Level 50 Mode] ERROR during restoration: #{e.message}"
        end
        @level_adjustment_data = nil
      end
    end

    return ret
  end
end
