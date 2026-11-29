#===============================================================================
# denverplugin settings
#===============================================================================
module Settings
  #-----------------------------------------------------------------------------
  # Summary Stats Page
  #-----------------------------------------------------------------------------
  # Enables the additional STATS page in the Pokémon Summary screen.
  # Switch 65 is retained from the original EPUI implementation.
  #-----------------------------------------------------------------------------
  DENVERPLUGIN_STATS_SWITCH = 65

  # Stat-name, applied-EV, and available-EVP column positions on the Stats page.
  DENVERPLUGIN_STATS_LABEL_X = 238
  DENVERPLUGIN_STATS_EV_X    = 426
  DENVERPLUGIN_STATS_EVP_X   = 496

  # Vertical position of the first row (Attack) and distance between rows.
  DENVERPLUGIN_STATS_FIRST_ROW_Y = 86
  DENVERPLUGIN_STATS_ROW_SPACING = 32
end
