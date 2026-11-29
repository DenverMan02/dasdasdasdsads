#===============================================================================
# Poison Fog                                                    [BATTLE WEATHER]
# Rising green/purple bubbles.
# Battle: 1/16 damage per round (Poison/Steel immune), Poison moves x1.5.
#===============================================================================
module CustomWeather
  class PoisonFogLayer < ParticleLayer
    COUNT = 180

    PALETTES = [   # [bright, mid, outer]
      [Color.new(180, 255,  80, 200), Color.new(120, 200,  40, 150), Color.new( 60, 130,  10,  70)],
      [Color.new(200, 255, 100, 190), Color.new(140, 210,  60, 140), Color.new( 80, 150,  20,  60)],
      [Color.new(180,  80, 230, 200), Color.new(130,  40, 180, 150), Color.new( 70,  10, 110,  70)],
      [Color.new(210, 120, 255, 190), Color.new(160,  70, 210, 140), Color.new( 90,  20, 140,  60)],
      [Color.new(100, 220, 140, 185), Color.new( 60, 165,  90, 135), Color.new( 20, 100,  40,  65)]
    ]
    SIZES = [   # [canvas, outer radius, mid radius, core radius]
      [6,  2, 1, 0],
      [10, 4, 3, 1],
      [14, 6, 4, 2],
      [18, 8, 6, 3]
    ]
    HIGHLIGHT = Color.new(255, 255, 255, 80)

    def self.build_bitmaps
      ret = []
      PALETTES.each do |bright, mid, outer|
        SIZES.each do |canvas, r_outer, r_mid, r_core|
          bm = Bitmap.new(canvas, canvas)
          c = canvas / 2
          Paint.disc(bm, c, c, r_outer, outer)
          Paint.disc(bm, c, c, r_mid, mid)
          Paint.disc(bm, c, c, r_core, bright)
          bm.set_pixel([c - r_mid + 1, 0].max, [c - r_mid + 1, 0].max, HIGHLIGHT) if r_outer >= 2
          ret.push(bm)
        end
      end
      return ret
    end

    def spawn(p, opacity = rand(140) + 50)
      p.bitmap  = random_bitmap
      p.opacity = opacity
      p.x       = spawn_x
      p.y       = random_y
      p.delay   = rand(4)   # Rises 1px every delay+1 frames
      p.phase   = rand(100) # Sideways drift
      p.phase2  = rand(60)  # Opacity pulse
    end

    def update_particle(p)
      p.y -= 1 if every?(p, p.delay + 1)
      p.phase = (p.phase + 1) % 100
      p.x -= 1 if p.phase < 25
      p.x += 1 if p.phase >= 75
      p.phase2 = (p.phase2 + 1) % 60
      p.opacity += (p.phase2 < 20) ? 2 : -1
      p.opacity = p.opacity.clamp(20, 220)
      if sy(p) < -p.height - 2   # Floated off the top, restart below the screen
        spawn(p, rand(60) + 20)
        p.y = @cam_y + Graphics.height + p.height + rand(40)
      elsif panned_away_rising?(p)
        spawn(p, rand(80) + 40)
      end
    end
  end

  battle_weather(:PoisonFog,
    layer:      PoisonFogLayer,
    name:       "Poison Fog",
    tone:       proc { |s| Tone.new(-s / 4, -s / 2, s / 3, s / 4) },
    messages:   { start:    "A toxic fog rolled in!",
                  continue: "The toxic fog continues to choke the battlefield.",
                  end:      "The toxic fog dispersed." },
    damage:     { message:          "{1} is choked by the toxic fog!",
                  immune_types:     [:POISON, :STEEL],
                  immune_abilities: [:OVERCOAT, :IMMUNITY],
                  immune_items:     [:SAFETYGOGGLES] },
    type_boost: { POISON: 1.5 }
  )
end
