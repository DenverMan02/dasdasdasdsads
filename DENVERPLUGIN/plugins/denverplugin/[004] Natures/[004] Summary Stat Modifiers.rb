#===============================================================================
# denverplugin [004] Natures - Summary stat colour intensity
#===============================================================================
class UI::PokemonSummaryVisuals
  # Returns a text theme whose intensity is proportional to the nature change.
  # The native raised/lowered themes are preserved exactly at +/-10%.
  def denverplugin_nature_stat_theme(modifier)
    return :white if !modifier || modifier == 0
    direction = (modifier > 0) ? :raised_stat : :lowered_stat
    return direction if modifier.abs == 10

    neutral_colors = get_text_color_theme(:white)
    nature_colors  = get_text_color_theme(direction)
    strength = modifier.abs.to_f / 10.0
    base_color = denverplugin_scale_nature_color(
      neutral_colors[0], nature_colors[0], strength
    )
    shadow_color = denverplugin_scale_nature_color(
      neutral_colors[1], nature_colors[1], strength
    )

    # Once the modifier exceeds 10%, tint the main text as well as deepening
    # its shadow. This keeps +/-10% identical to the native colors while
    # making larger changes progressively bolder.
    if strength > 1.0
      extra_strength = strength - 1.0
      tint = (modifier > 0) ? [-12, -42, -64] : [-64, -24, -8]
      base_color = Color.new(
        (base_color.red   + tint[0] * extra_strength).round.clamp(0, 255),
        (base_color.green + tint[1] * extra_strength).round.clamp(0, 255),
        (base_color.blue  + tint[2] * extra_strength).round.clamp(0, 255),
        base_color.alpha
      )
    end

    theme_id = :"denverplugin_nature_#{modifier}"
    @sprites[:overlay].add_text_theme(theme_id, base_color, shadow_color)
    return theme_id
  end

  def denverplugin_scale_nature_color(from_color, to_color, strength)
    channels = [:red, :green, :blue, :alpha].map do |channel|
      from = from_color.send(channel)
      to   = to_color.send(channel)
      (from + ((to - from) * strength)).round.clamp(0, 255)
    end
    return Color.new(*channels)
  end

  # Draw the native stats list, but use a different color intensity for each
  # nature modifier. No numeric percentage labels are added.
  def draw_stats
    stat_modifiers = {}
    show_nature = (!@pokemon.shadowPokemon? || @pokemon.heartStage <= 3)
    if show_nature
      @pokemon.nature_for_stats&.stat_changes&.each do |change|
        stat_modifiers[change[0]] = change[1]
      end
    end
    text_y = 86
    GameData::Stat.each_main do |stat|
      next if stat.id == :HP
      theme = denverplugin_nature_stat_theme(stat_modifiers[stat.id])
      draw_text(stat.name_semi_brief, 238, text_y, theme: theme)
      draw_text(@pokemon.stat(stat.id), 458, text_y, align: :right, theme: :black)
      text_y += 32
    end
  end
end
