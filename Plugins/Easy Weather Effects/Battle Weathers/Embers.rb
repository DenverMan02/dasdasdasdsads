#===============================================================================
# Embers                                                        [BATTLE WEATHER]
# Glowing embers rising and flickering out.
# Battle: 1/16 damage per round (Fire/Rock immune), Fire moves x1.5.
#===============================================================================
module CustomWeather
  class EmbersLayer < ParticleLayer
    COUNT = 270

    EMBERS = [   # [width, height, core, glow]
      [4, 4, Color.new(255, 120,  20, 240), Color.new(255, 200,  60, 120)],
      [3, 3, Color.new(255,  80,  10, 220), Color.new(255, 160,  40, 100)],
      [5, 5, Color.new(255, 160,  40, 230), Color.new(255, 220, 100, 110)],
      [3, 4, Color.new(220,  60,   5, 200), Color.new(255, 140,  30,  90)],
      [4, 3, Color.new(255, 200,  80, 250), Color.new(255, 240, 160, 130)]
    ]

    # Core rectangle with a 1px glow border.
    def self.build_bitmaps
      return EMBERS.map do |w, h, core, glow|
        bm = Bitmap.new(w + 2, h + 2)
        bm.fill_rect(0, 0, w + 2, h + 2, glow)
        bm.fill_rect(1, 1, w, h, core)
        bm
      end
    end

    def spawn(p, opacity = rand(140) + 20)
      p.bitmap  = random_bitmap
      p.opacity = opacity
      p.x       = spawn_x
      p.y       = random_y
      p.speed   = rand(3) + 1   # Rise speed
      p.phase   = rand(60)      # Sideways drift
    end

    def update_particle(p)
      p.y -= p.speed
      p.phase = (p.phase + 1) % 60
      p.x -= 1 if p.phase < 15
      p.x += 1 if p.phase >= 45
      p.opacity -= 2
      p.opacity += rand(6) - 2
      if p.opacity <= 0 || sy(p) < -p.height   # Burned out, restart below the screen
        spawn(p, rand(80) + 80)
        p.y = @cam_y + Graphics.height + rand(30)
      elsif panned_away_rising?(p)
        spawn(p, rand(80) + 80)
      end
    end
  end

  battle_weather(:Embers,
    layer:      EmbersLayer,
    name:       "Embers",
    tone:       proc { |s| Tone.new(s / 3, -s / 6, -s / 3, 0) },
    messages:   { start:    "Glowing embers rained down from the sky!",
                  continue: "Embers continued to rain down!",
                  end:      "The embers faded and went cold." },
    damage:     { message:          "{1} is scorched by the falling embers!",
                  immune_types:     [:FIRE, :ROCK],
                  immune_abilities: [:OVERCOAT, :FLASHFIRE, :THICKFAT],
                  immune_items:     [:SAFETYGOGGLES] },
    type_boost: { FIRE: 1.5 }
  )
end
