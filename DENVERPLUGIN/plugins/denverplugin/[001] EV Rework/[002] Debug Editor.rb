#===============================================================================
# denverplugin - EV / EVP Debug Editor
#===============================================================================
# Adds a Pokémon Debug menu editor for the reworked EV and EVP values.
# Accessible from Debug > Pokémon > Level/stats... > EV / EVP editor...
#===============================================================================

MenuHandlers.add(:pokemon_debug_menu, :ev_rework_editor, {
  "name"   => _INTL("EV / EVP editor..."),
  "parent" => :level_stats,
  "effect" => proc { |pkmn, party_index, setting_up_battle, screen|
    stat_ids = []
    GameData::Stat.each_main { |stat| stat_ids.push(stat.id) }
    stat_command = stat_ids.first
    loop do
      # Show both values for each stat, along with the overall resource totals.
      stat_commands = {}
      stat_ids.each do |stat_id|
        stat_name = GameData::Stat.get(stat_id).name
        stat_commands[stat_id] = _INTL("{1} (EV: {2}, EVP: {3})",
                                       stat_name, pkmn.ev[stat_id], pkmn.evp[stat_id])
      end
      stat_commands[:clear_all] = _INTL("Clear all EVs and EVPs")
      status = _INTL("Applied EVs: {1} | Available EVPs: {2}",
                     pkmn.denverplugin_total_evs, pkmn.denverplugin_total_evps)
      stat_command = screen.show_menu(
        status, stat_commands, stat_commands.keys.index(stat_command) || 0
      )
      break if stat_command.nil?

      if stat_command == :clear_all
        if screen.show_confirm_message(_INTL("Clear all EVs and EVPs for this Pokémon?"))
          stat_ids.each do |stat_id|
            pkmn.ev[stat_id] = 0
            pkmn.evp[stat_id] = 0
          end
          pkmn.calc_stats
          screen.refresh
        end
        stat_command = stat_ids.first
        next
      end

      edit_command = nil
      loop do
        current_ev  = pkmn.ev[stat_command]
        current_evp = pkmn.evp[stat_command]
        stat_name = GameData::Stat.get(stat_command).name
        edit_commands = {
          :set_ev     => _INTL("Set applied EVs ({1})", current_ev),
          :set_evp    => _INTL("Set available EVPs ({1})", current_evp),
          :clear_stat => _INTL("Clear this stat's EVs and EVPs")
        }
        edit_command = screen.show_menu(
          _INTL("{1}\nCombined EVs + EVPs: {2}/252",
                stat_name, current_ev + current_evp),
          edit_commands, edit_commands.keys.index(edit_command) || 0
        )
        break if edit_command.nil?

        case edit_command
        when :set_ev
          # Keep this stat's EV + EVP total at 252 or less, and also respect
          # the 510 total limit for applied EVs across all stats.
          other_total = pkmn.denverplugin_total_evs - current_ev
          max_value = [
            Pokemon::EV_STAT_LIMIT - current_evp,
            Pokemon::EV_LIMIT - other_total
          ].min
          max_value = 0 if max_value < 0
          params = ChooseNumberParams.new
          params.setRange(0, max_value)
          params.setDefaultValue([current_ev, max_value].min)
          params.setCancelValue(current_ev)
          new_value = screen.choose_number(
            "\\se[]" + _INTL("Set applied EVs for {1} (max. {2}).",
                               stat_name, max_value),
            params
          )
          if new_value != current_ev && new_value >= 0 && new_value <= max_value
            pkmn.ev[stat_command] = new_value
            pkmn.calc_stats
            screen.refresh
          end
        when :set_evp
          # EVPs do not count toward the global 510 applied-EV limit.
          max_value = Pokemon::EV_STAT_LIMIT - current_ev
          max_value = 0 if max_value < 0
          params = ChooseNumberParams.new
          params.setRange(0, max_value)
          params.setDefaultValue([current_evp, max_value].min)
          params.setCancelValue(current_evp)
          new_value = screen.choose_number(
            "\\se[]" + _INTL("Set available EVPs for {1} (max. {2}).",
                               stat_name, max_value),
            params
          )
          if new_value != current_evp && new_value >= 0 && new_value <= max_value
            pkmn.evp[stat_command] = new_value
            screen.refresh
          end
        when :clear_stat
          if current_ev > 0 || current_evp > 0
            if screen.show_confirm_message(
              _INTL("Clear all EVs and EVPs for {1}?", stat_name)
            )
              pkmn.ev[stat_command] = 0
              pkmn.evp[stat_command] = 0
              pkmn.calc_stats
              screen.refresh
            end
          else
            screen.show_message(_INTL("This stat has no EVs or EVPs to clear."))
          end
        end
      end
    end
    next false
  }
})
