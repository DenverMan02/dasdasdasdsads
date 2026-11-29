#===============================================================================
# Sakura Petals                                                 [BATTLE WEATHER]
# Small pink petals drifting down.
# Battle: messages only.
#===============================================================================
module CustomWeather
  class SakuraPetalsLayer < ParticleLayer
    COUNT      = 220
    VIEWPORT_Z = 180
    SPRITE_Z   = 900

    PETALS = [   # [width, height, outer, inner]
      [6, 4, Color.new(255, 182, 193, 180), Color.new(255, 220, 230, 230)],
      [5, 3, Color.new(255, 160, 180, 170), Color.new(255, 210, 220, 220)],
      [7, 5, Color.new(255, 200, 185, 160), Color.new(255, 240, 220, 200)],
      [4, 4, Color.new(255, 230, 200, 190), Color.new(255, 255, 240, 220)],
      [5, 4, Color.new(255, 175, 170, 175), Color.new(255, 220, 215, 210)]
    ]

    # Rounded rectangle with a lighter top-left quarter.
    def self.build_bitmaps
      return PETALS.map do |w, h, outer, inner|
        bm = Bitmap.new(w + 2, h + 2)
        bm.fill_rect(1, 0, w, 1, outer)
        bm.fill_rect(0, 1, w + 2, h, outer)
        bm.fill_rect(1, h + 1, w, 1, outer)
        bm.fill_rect(1, 1, w / 2, h / 2, inner)
        bm
      end
    end

    def reset_look(p)
      p.bitmap  = random_bitmap
      p.opacity = rand(120) + 80
      p.sprite.zoom_x = p.sprite.zoom_y = [0.6, 0.8, 1.0].sample
      p.speed   = (rand(3) % 2) + 1   # Fall speed (1 twice as likely as 2)
      p.phase   = rand(80)      # Sway
    end

    def spawn(p)
      reset_look(p)
      p.x = spawn_x
      p.y = random_y
    end

    def update_particle(p)
      p.y += p.speed
      p.phase = (p.phase + 1) % 80
      p.x -= 1 if p.phase < 20
      p.x += 1 if p.phase >= 60
      p.opacity -= 1
      p.opacity += rand(3) - 1
      if p.opacity <= 0 || sy(p) > Graphics.height + p.height   # Restart above the screen
        reset_look(p)
        p.x = spawn_x
        p.y = @cam_y - p.height - rand(40)
      elsif panned_away_falling?(p)
        spawn(p)
      end
    end
  end

  battle_weather(:SakuraPetals,
    layer:    SakuraPetalsLayer,
    name:     "Sakura Petals",
    tone:     proc { |s| Tone.new(s / 8, -s / 16, -s / 8, 0) },
    messages: { start:    "Sakura petals began to fall!",
                continue: "Petals continued to drift through the air.",
                end:      "The sakura petals settled." }
  )
end
