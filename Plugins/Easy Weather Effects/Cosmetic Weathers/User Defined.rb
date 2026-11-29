#===============================================================================
# User Defined                                                [COSMETIC WEATHER]
# Weather made from your own pictures in Graphics/Pictures/. Set it up with:
#
#   pbSetUserWeather(["leaf_1", "leaf_2"], dx: -2, dy: 3, fade: 1,
#                    animated: true, strength: 9)
#
#   images:   picture names; each particle uses a random one
#   dx, dy:   pixels moved per frame (+x right, +y down)
#   fade:     opacity lost per frame (0 = none); particles reappear elsewhere
#             once below 64
#   animated: true = each particle cycles through all the images
# The settings are saved with the game. Based on Zer0 Advanced Weather.
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :user_weather
end

module CustomWeather
  class UserDefinedLayer < ClassicLayer
    COUNT = 60

    def self.build_bitmaps; return []; end

    def self.settings
      return $PokemonGlobal&.user_weather || {}
    end

    def setup
      @settings = self.class.settings
      @own_bitmaps = (@settings[:images] || []).filter_map do |name|
        path = pbResolveBitmap("Graphics/Pictures/" + name)
        next nil if !path
        Bitmap.new(path)
      end
      @bitmaps = @own_bitmaps
    end

    def dispose
      super
      @own_bitmaps.each { |bm| bm.dispose }
    end

    def reset(p)
      return if @bitmaps.empty?
      p.frame  = rand(@bitmaps.size)
      p.bitmap = @bitmaps[p.frame]
      p.timer  = rand(15)
    end

    def move(p)
      if @settings[:animated] && !@bitmaps.empty?
        p.timer = (p.timer + 1) % 15
        if p.timer == 0
          p.frame  = (p.frame + 1) % @bitmaps.size
          p.bitmap = @bitmaps[p.frame]
        end
      end
      p.x += @settings[:dx] || 0
      p.y += @settings[:dy] || 0
      p.opacity -= @settings[:fade] || 0
    end
  end

  cosmetic_weather(:UserDefined, layer: UserDefinedLayer)

  # Rebuilds the User Defined layer if it's showing, so new settings apply.
  def self.refresh_user_weather
    LayerManager.remove(:UserDefined)
  end
end

def pbSetUserWeather(images, dx: 0, dy: 1, fade: 0, animated: false, strength: 9, duration: 0)
  $PokemonGlobal.user_weather = { images: Array(images), dx: dx, dy: dy, fade: fade, animated: animated }
  CustomWeather.refresh_user_weather
  $game_screen.weather(:UserDefined, strength, duration)
end
