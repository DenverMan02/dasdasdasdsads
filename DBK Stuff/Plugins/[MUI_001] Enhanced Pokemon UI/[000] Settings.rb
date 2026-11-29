#===============================================================================
# Settings
#===============================================================================
module Settings
  #-----------------------------------------------------------------------------
  # Graphics path
  #-----------------------------------------------------------------------------
  # Stores the path name for the graphics utilized by this plugin.
  #-----------------------------------------------------------------------------
  POKEMON_UI_GRAPHICS_PATH = "Graphics/Plugins/Enhanced Pokemon UI/"
  
  #-----------------------------------------------------------------------------
  # Party Ball
  #-----------------------------------------------------------------------------
  # Enables the Party menu display of ball icons that match each Pokemon's ball.
  #-----------------------------------------------------------------------------
  SHOW_PARTY_BALL = true
  
  #-----------------------------------------------------------------------------
  # Happiness Meter
  #-----------------------------------------------------------------------------
  # Enables the display of a happiness meter in the Pokemon's Summary screen.
  #-----------------------------------------------------------------------------
  SUMMARY_HAPPINESS_METER = true
  
  #-----------------------------------------------------------------------------
  # Shiny Leaf
  #-----------------------------------------------------------------------------
  # Enables the display of a Pokemon's collected Shiny Leaves in the Summary/Storage screens.
  #-----------------------------------------------------------------------------
  SUMMARY_SHINY_LEAF = true
  
  #-----------------------------------------------------------------------------
  # Legacy Data
  #-----------------------------------------------------------------------------
  # Enables the option to open the Legacy Data menu in the Summary.
  #-----------------------------------------------------------------------------
  SUMMARY_LEGACY_DATA = true
  
  #-----------------------------------------------------------------------------
  # IV Ratings
  #-----------------------------------------------------------------------------
  # Enables the display of ratings for a Pokemon's IV's in the Summary/Storage screens.
  #-----------------------------------------------------------------------------
  SUMMARY_IV_RATINGS = true
  IV_DISPLAY_STYLE   = 0  # 0 = Stars, 1 = Letters
  
  #-----------------------------------------------------------------------------
  # Summary UI Layout
  #-----------------------------------------------------------------------------
  # Page IDs: :info, :skills, :moves, :ribbons, :memo, :egg_memo
  # Set a page to nil to disable that element.
  # Coordinates are [X, Y] on the summary overlay.
  #-----------------------------------------------------------------------------
  EPUI_SUMMARY_HAPPINESS_PAGE     = :memo
  EPUI_SUMMARY_HAPPINESS_POSITION = [230, 320+20]

  EPUI_SUMMARY_IV_PAGE = :skills
  EPUI_SUMMARY_IV_POSITIONS = {
    :HP              => [164, 366-1],
    :ATTACK          => [480, 90-3],
    :DEFENSE         => [480, 122-3],
    :SPECIAL_ATTACK  => [480, 154-3],
    :SPECIAL_DEFENSE => [480, 186-3],
    :SPEED           => [480, 218-3]
  }

  # The native HP number ends at X=182, Y=366. These offsets apply only
  # on the selected page. Keep the HP star position aligned with the number.
  EPUI_SUMMARY_HP_NUMBER_PAGE              = :skills
  EPUI_SUMMARY_HP_NUMBER_HORIZONTAL_OFFSET = -26
  EPUI_SUMMARY_HP_NUMBER_VERTICAL_OFFSET   = 0

  #-----------------------------------------------------------------------------
  # Custom Stats Page
  #-----------------------------------------------------------------------------
  # Switch 65 reveals the additional purple stats page after the native Skills page.
  # The page uses six rows. HP is drawn after Speed.
  #-----------------------------------------------------------------------------
  ENHANCED_STATS_SWITCH = 65

  # The stat label starts at this X coordinate. The three value columns are
  # right-aligned to their respective X coordinates, with no column headings.
  EPUI_ENHANCED_STATS_LABEL_X = 238
  EPUI_ENHANCED_STATS_VALUE_X = 356
  EPUI_ENHANCED_STATS_EV_X    = 426
  EPUI_ENHANCED_STATS_IV_X    = 496

  # Vertical position of the first row (Attack) and distance between rows.
  EPUI_ENHANCED_STATS_FIRST_ROW_Y = 86
  EPUI_ENHANCED_STATS_ROW_SPACING = 32
end
