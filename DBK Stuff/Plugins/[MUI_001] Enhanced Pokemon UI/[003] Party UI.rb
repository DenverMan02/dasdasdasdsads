#===============================================================================
# Party Menu UI edits - Essentials v22.
#===============================================================================
# The v22 party screen uses UI::PartyVisualsPanel and a ChangelingSprite for
# the Poké Ball graphic. Add EPUI's per-ball artwork to that sprite.
#===============================================================================

if Settings::SHOW_PARTY_BALL
  class UI::PartyVisualsPanel
    alias epui_v22_initialize_other_sprites initialize_other_sprites
    def initialize_other_sprites
      epui_v22_initialize_other_sprites
      @epui_ball_bitmaps = {}
      GameData::Item.each do |ball|
        next if !ball.is_poke_ball?
        base_path = Settings::POKEMON_UI_GRAPHICS_PATH + "Party Ball/#{ball.id}"
        next if !pbResolveBitmap(base_path)
        normal_key = ("epui_#{ball.id}_desel").to_sym
        selected_key = :sel
        @sprites[:ball].add_bitmap(normal_key, base_path)
        if pbResolveBitmap(base_path + "_sel")
          selected_key = ("epui_#{ball.id}_sel").to_sym
          @sprites[:ball].add_bitmap(selected_key, base_path + "_sel")
        end
        @epui_ball_bitmaps[ball.id] = [normal_key, selected_key]
      end
    end

    alias epui_v22_refresh_ball_graphic refresh_ball_graphic
    def refresh_ball_graphic
      epui_v22_refresh_ball_graphic
      return if !@pokemon || !@epui_ball_bitmaps
      keys = @epui_ball_bitmaps[@pokemon.poke_ball]
      return if !keys
      @sprites[:ball].change_bitmap((@selected) ? keys[1] : keys[0])
    end
  end
end
