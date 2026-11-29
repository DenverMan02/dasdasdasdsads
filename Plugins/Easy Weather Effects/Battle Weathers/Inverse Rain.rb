#===============================================================================
# Inverse Rain                                                  [BATTLE WEATHER]
# Purple rain falling upwards, splashing at the top of the screen.
# Battle: 1/16 damage per round (Water immune), Water moves x1.5.
#===============================================================================
module CustomWeather
  class InverseRainLayer < ParticleLayer
    COUNT = 180

    def self.build_bitmaps
      color = Color.new(220, 200, 255, 200)
      dim   = Color.new(200, 180, 255, 100)
      streak = Bitmap.new(7, 56)   # Diagonal, slanting the opposite way to rain
      7.times { |i| streak.fill_rect(i, i * 8, 1, 8, (i < 2) ? dim : color) }
      splash = Bitmap.new(8, 5)
      ring = Color.new(200, 180, 255, 110)
      splash.fill_rect(1, 0, 6, 1, ring)
      splash.fill_rect(1, 4, 6, 1, ring)
      splash.fill_rect(0, 1, 1, 3, ring)
      splash.fill_rect(7, 1, 1, 3, ring)
      splash.set_pixel(1, 4, Color.new(220, 200, 255, 190))
      splash.set_pixel(0, 3, Color.new(220, 200, 255, 190))
      return { streak: streak, splash: splash }
    end

    def reset_drop(p, y)
      p.bitmap  = @bitmaps[:streak]
      p.x       = @cam_x + rand(Graphics.width + 100) - 50
      p.y       = y
      p.opacity = rand(120) + 100
      p.timer   = 0   # Splash frames left
    end

    def spawn(p)
      reset_drop(p, random_y)
    end

    def restart_below(p)
      reset_drop(p, @cam_y + Graphics.height + @bitmaps[:streak].height + rand(30))
    end

    def update_particle(p)
      if p.timer > 0   # Splashing
        p.timer -= 1
        p.opacity -= 30
        restart_below(p) if p.timer <= 0 || p.opacity <= 0
        return
      end
      p.x += 2
      p.y -= 16
      p.opacity -= 8
      if sy(p) < -p.height && rand(3) == 0   # Splash on the top edge
        p.bitmap  = @bitmaps[:splash]
        p.y       = @cam_y
        p.opacity = 200
        p.timer   = 3
      elsif sy(p) < -p.height || p.opacity <= 0
        restart_below(p)
      elsif panned_away_rising?(p)
        spawn(p)
      end
    end
  end

  battle_weather(:InverseRain,
    layer:      InverseRainLayer,
    name:       "Inverse Rain",
    category:   :Rain,
    tone:       proc { |s| Tone.new(-s / 6, -s / 8, s / 4, s / 8) },
    messages:   { start:    "Rain began falling upward!",
                  continue: "Rain continues to defy gravity!",
                  end:      "The inverse rain subsided." },
    damage:     { message:          "{1} is pelted by the rising rain!",
                  immune_types:     [:WATER],
                  immune_abilities: [:DRYSKIN, :WATERABSORB, :STORMDRAIN, :OVERCOAT],
                  immune_items:     [:SAFETYGOGGLES] },
    type_boost: { WATER: 1.5 }
  )
end
