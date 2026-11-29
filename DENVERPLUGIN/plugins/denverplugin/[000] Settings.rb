#===============================================================================
# denverplugin settings
#===============================================================================
module Settings
  #-----------------------------------------------------------------------------
  # Summary EVS Page
  #-----------------------------------------------------------------------------
  # Enables the additional EVS page in the Pokémon Summary screen.
  # Switch 65 is retained from the original EPUI implementation.
  #-----------------------------------------------------------------------------
  DENVERPLUGIN_STATS_SWITCH = 65

  # Stat-name, applied-EV, and available-EVP column positions on the EVS page.
  # The available EVP column is on the left; applied EVs are on the right.
  DENVERPLUGIN_STATS_LABEL_X = 238
  DENVERPLUGIN_STATS_EVP_X   = 426
  DENVERPLUGIN_STATS_EV_X    = 496

  # Vertical position of the first row (Attack) and distance between rows.
  DENVERPLUGIN_STATS_FIRST_ROW_Y = 86
  DENVERPLUGIN_STATS_ROW_SPACING = 32

  # Hidden Power label/icon placement below the EV total row.
  DENVERPLUGIN_STATS_HIDDEN_POWER_Y_OFFSET = 10
  DENVERPLUGIN_STATS_HIDDEN_POWER_ICON_X = 376
  DENVERPLUGIN_STATS_HIDDEN_POWER_ICON_Y_OFFSET = -2

  # Selection highlight geometry. The Y offset is relative to the selected row.
  DENVERPLUGIN_STATS_SELECTOR_Y_OFFSET = -6
  DENVERPLUGIN_STATS_SELECTOR_WIDTH    = 272
end
