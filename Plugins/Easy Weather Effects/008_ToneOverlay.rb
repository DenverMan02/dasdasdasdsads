#===============================================================================
# Overlay matching $game_screen.tone, so particle layers (which sit above the
# map) are darkened/brightened too. Toggle with SCREEN_TONE_OVERLAY.
#===============================================================================
module CustomWeather
  module ToneOverlay
    def self.update
      return if !$game_screen
      tone = $game_screen.tone
      if tone.red == 0 && tone.green == 0 && tone.blue == 0 && tone.gray == 0
        @sprite.opacity = 0 if @sprite && !@sprite.disposed?
        return
      end
      create if !@viewport || @viewport.disposed?
      avg = (tone.red + tone.green + tone.blue) / 3.0
      if avg < 0
        @sprite.bitmap     = @black
        @sprite.blend_type = 0
        @sprite.opacity    = (-avg).clamp(0, 255).round
      else
        @sprite.bitmap     = @white
        @sprite.blend_type = 1
        @sprite.opacity    = avg.clamp(0, 255).round
      end
    end

    def self.create
      @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
      @viewport.z = 999
      @black = Bitmap.new(Graphics.width, Graphics.height)
      @black.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(0, 0, 0))
      @white = Bitmap.new(Graphics.width, Graphics.height)
      @white.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(255, 255, 255))
      @sprite = Sprite.new(@viewport)
      @sprite.opacity = 0
    end

    def self.dispose
      @sprite&.dispose
      @black&.dispose
      @white&.dispose
      @viewport&.dispose
      @sprite = @black = @white = @viewport = nil
    end
  end
end
