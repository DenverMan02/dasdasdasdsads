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
  end
end
