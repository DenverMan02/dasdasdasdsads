#===============================================================================
# Storage UI edits - Essentials v22.
#===============================================================================
# The native v22 side pane already draws the Pokémon's name, level, gender,
# markings, types and held item. EPUI adds only the shiny leaf and IV ratings.
#===============================================================================

class UI::PokemonStorageVisualsSidePane
  alias epui_v22_refresh_overlay refresh_overlay
  def refresh_overlay
    epui_v22_refresh_overlay
    return if !@pokemon || @pokemon.egg?
    overlay = @sprites[:overlay].bitmap
    if Settings::STORAGE_SHINY_LEAF
      pbDisplayShinyLeaf(@pokemon, overlay, 158, 50)
    end
    if Settings::STORAGE_IV_RATINGS
      pbDisplayIVRatings(@pokemon, overlay, 8, 198, true)
    end
    # The native v22 pane already displays the held item at y=316. Keep the
    # old EPUI ability information in the lower part of the updated pane.
    ability = @pokemon.ability
    if ability
      draw_text(ability.name, 86, 340, align: :center, theme: :gray)
    else
      draw_text(_INTL("No ability"), 86, 340, align: :center, theme: :no_item)
    end
  end
end
