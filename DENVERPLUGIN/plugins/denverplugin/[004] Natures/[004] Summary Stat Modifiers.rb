#===============================================================================
# denverplugin [004] Natures - Summary stat modifier display
#===============================================================================
class UI::PokemonSummaryVisuals
  alias denverplugin_natures_original_draw_stats draw_stats

  def draw_stats
    # Keep the native stat names, values, and raised/lowered coloring.
    denverplugin_natures_original_draw_stats
    return if @pokemon.shadowPokemon? && @pokemon.heartStage > 3
    nature = @pokemon.nature_for_stats
    return if !nature

    modifiers = {}
    nature.stat_changes.each { |change| modifiers[change[0]] = change[1] }
    text_y = 86
    GameData::Stat.each_main do |stat|
      next if stat.id == :HP
      modifier = modifiers[stat.id]
      if modifier && modifier != 0
        theme = (modifier > 0) ? :raised_stat : :lowered_stat
        draw_text(sprintf("%+d%%", modifier), 350, text_y, theme: theme)
      end
      text_y += 32
    end
  end
end
