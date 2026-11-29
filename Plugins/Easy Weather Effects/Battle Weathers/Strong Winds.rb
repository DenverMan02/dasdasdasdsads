#===============================================================================
# Strong Winds                                                  [BATTLE WEATHER]
# Fast white wind streaks blowing left to right.
# Battle: Flying moves x1.3. Shares its ID with Essentials' Strong Winds (Delta
# Stream), so it also gets that weather's built-in Flying-type protection.
#===============================================================================
module CustomWeather
  class StrongWindsLayer < ParticleLayer
    COUNT = 120

    STREAKS = [   # [width, height, colour]
      [18, 1, Color.new(255, 255, 255,  50)],
      [24, 1, Color.new(235, 240, 255,  60)],
      [12, 1, Color.new(255, 255, 255,  40)],
      [40, 1, Color.new(255, 255, 255,  80)],
      [50, 1, Color.new(220, 230, 255,  70)],
      [35, 2, Color.new(255, 255, 255,  55)],
      [70, 1, Color.new(255, 255, 255, 110)],
      [90, 2, Color.new(255, 255, 255,  90)],
      [60, 2, Color.new(240, 245, 255, 100)]
    ]

    def self.build_bitmaps
      return STREAKS.map { |w, h, c| Paint.tapered_line(w, h, c, [w / 4, 8].min) }
    end

    def reset(p, opacity)
      p.bitmap  = random_bitmap
      p.opacity = opacity
      p.speed   = rand(12) + 8
      p.phase   = rand(4)   # Frames until the next wobble
    end

    def spawn(p)
      reset(p, rand(180) + 40)
      p.x = @cam_x + rand(Graphics.width + p.width) - p.width
      p.y = random_y
    end

    def update_particle(p)
      p.x += p.speed
      p.phase += 1
      if p.phase >= 6
        p.y += rand(3) - 1
        p.phase = 0
      end
      p.opacity -= 1
      p.opacity += rand(4) if rand(20) == 0
      if sx(p) > Graphics.width || p.opacity <= 0 || off_top?(p) || off_bottom?(p)
        reset(p, rand(160) + 60)   # Restart off the left edge
        p.x = @cam_x - p.width - rand(80)
        p.y = random_y
      end
    end
  end

  battle_weather(:StrongWinds,
    layer:      StrongWindsLayer,
    name:       "Strong Winds",
    tone:       proc { |s| Tone.new(s / 8, s / 8, s / 8, s / 10) },
    messages:   { start:    "A fierce wind began to blow across the battlefield!",
                  continue: "The fierce wind continues to blow!",
                  end:      "The wind died down." },
    type_boost: { FLYING: 1.3 }
  )
end
