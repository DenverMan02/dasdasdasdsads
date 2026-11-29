#===============================================================================
# Rain                                                        [VANILLA OVERRIDE]
# Replaces the particles of Essentials' :Rain with streaks that land at random
# spots on screen and leave a brief puddle ring. Its tone and battle weather
# are unchanged.
#===============================================================================
module CustomWeather
  class RainLayer < ParticleLayer
    COUNT = 200

    def self.build_bitmaps
      color = Color.new(200, 220, 255, 200)
      dim   = Color.new(180, 210, 255, 100)
      streak = Bitmap.new(7, 56)   # Diagonal, slanting down-left
      7.times { |i| streak.fill_rect(6 - i, i * 8, 1, 8, (i < 2) ? dim : color) }
      splash = Bitmap.new(8, 5)
      ring   = Color.new(180, 210, 255, 110)
      bright = Color.new(200, 220, 255, 190)
      splash.fill_rect(1, 0, 6, 1, ring)
      splash.fill_rect(1, 4, 6, 1, ring)
      splash.fill_rect(0, 1, 1, 3, ring)
      splash.fill_rect(7, 1, 1, 3, ring)
      [[1, 0], [0, 1], [6, 0], [7, 1]].each { |x, y| splash.set_pixel(x, y, bright) }
      return { streak: streak, splash: splash }
    end

    PUDDLE_FRAMES = 6   # How long a splash ring stays on the ground

    def reset_drop(p, y)
      p.bitmap  = @bitmaps[:streak]
      p.x       = @cam_x + rand(Graphics.width + 100) - 50
      p.y       = y
      p.opacity = rand(120) + 100
      p.timer   = 0                      # Puddle frames left
      p.base    = random_y - p.height    # Lands where its bottom reaches a random spot on screen
    end

    def spawn(p)
      reset_drop(p, random_y)
    end

    def restart_above(p)
      reset_drop(p, @cam_y - @bitmaps[:streak].height - rand(30))
    end

    def update_particle(p)
      if p.timer > 0   # Puddle
        p.timer -= 1
        p.opacity -= 200 / PUDDLE_FRAMES
        restart_above(p) if p.timer <= 0
        return
      end
      p.x -= 2
      p.y += 16
      p.opacity -= 4
      if p.y >= p.base   # Landed: leave a puddle at the bottom of the streak
        p.bitmap  = @bitmaps[:splash]
        p.x      -= 4
        p.y      += @bitmaps[:streak].height - @bitmaps[:splash].height
        p.opacity = 200
        p.timer   = PUDDLE_FRAMES
      elsif p.opacity <= 0 || sy(p) > Graphics.height
        restart_above(p)
      elsif panned_away_falling?(p)
        spawn(p)
      end
    end
  end

  override_weather(:Rain, layer: RainLayer)
end
