#-------------------------------------------------------------------------------
# Small rule selector for the two supported challenge modifiers.
#-------------------------------------------------------------------------------
module ChallengeModes
  module_function

  def select_mode
    available_rules = [:MONOTYPE_MODE]
    available_rules.push(:LEVEL_CAP) if level_caps_available?
    selected_rules = []

    loop do
      commands = available_rules.map do |rule|
        state = selected_rules.include?(rule) ? _INTL("ON") : _INTL("OFF")
        _INTL("{1}: {2}", RULES[rule][:name], state)
      end
      confirm_index = commands.length
      cancel_index  = confirm_index + 1
      commands.push(_INTL("Confirm"))
      commands.push(_INTL("Cancel"))

      choice = pbMessage(_INTL("Choose your challenge modifiers:"), commands, cancel_index)
      return nil if choice == cancel_index || choice < 0
      break if choice == confirm_index

      rule = available_rules[choice]
      next if !rule
      if selected_rules.include?(rule)
        selected_rules.delete(rule)
      else
        selected_rules.push(rule)
      end
    end

    # An empty array means the player deliberately confirmed no modifiers.
    # nil is reserved for cancelling the selection without changing settings.
    return selected_rules
  end
end
