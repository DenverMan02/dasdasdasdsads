#===============================================================================
# Diamond Dust                                                  [BATTLE WEATHER]
# Slowly drifting, glinting ice crystals.
# Battle: 1/16 damage per round (Rock/Ice immune).
#===============================================================================
module CustomWeather
  class DiamondDustLayer < ParticleLayer
    COUNT  = 320
    FRAMES = 5
    WRAP   = 60   # Particles wrap around the screen with this margin

    COLOURS = [   # [dim, bright, core]
      [Color.new(200, 230, 255,  80), Color.new(230, 245, 255, 160), Color.new(255, 255, 255, 220)],
      [Color.new(180, 215, 255,  70), Color.new(210, 235, 255, 150), Color.new(245, 252, 255, 210)],
      [Color.new(220, 240, 255,  90), Color.new(240, 250, 255, 170), Color.new(255, 255, 255, 240)]
    ]

    # Bitmaps are [colour * FRAMES + frame].
    def self.build_bitmaps
      ret = []
      COLOURS.each do |dim, bright, core|
        bm = Bitmap.new(3, 3)        # 0: faint dot
        bm.set_pixel(1, 1, dim)
        ret.push(bm)
        bm = Bitmap.new(3, 3)        # 1: dot
        bm.set_pixel(1, 1, bright)
        ret.push(bm)
        bm = Bitmap.new(5, 5)        # 2: small plus
        Paint.cross(bm, 2, 2, 1, bright)
        bm.set_pixel(2, 2, core)
        ret.push(bm)
        bm = Bitmap.new(9, 9)        # 3: glint
        Paint.cross(bm, 4, 4, 4, dim)
        Paint.cross(bm, 4, 4, 3, bright)
        Paint.cross(bm, 4, 4, 2, core)
        [[2, 2], [6, 2], [2, 6], [6, 6]].each { |x, y| bm.set_pixel(x, y, dim) }
        ret.push(bm)
        bm = Bitmap.new(5, 5)        # 4: faint plus
        Paint.cross(bm, 2, 2, 1, dim)
        bm.set_pixel(2, 2, bright)
        ret.push(bm)
      end
      return ret
    end

    def screen_x(p)
      return ((sx(p) + WRAP) % (Graphics.width + (WRAP * 2))) - WRAP
    end

    def screen_y(p)
      return ((sy(p) + WRAP) % (Graphics.height + (WRAP * 2))) - WRAP
    end

    def spawn(p)
      p.family  = rand(COLOURS.size)
      p.frame   = rand(FRAMES)
      p.bitmap  = @bitmaps[(p.family * FRAMES) + p.frame]
      p.opacity = rand(180) + 40
      p.x       = random_x
      p.y       = random_y
      p.timer   = rand(20) + 8
      p.speed   = rand(20) + 8   # Frames per twinkle frame
      p.delay   = rand(4) + 1    # Falls 1px every delay frames
    end

    def update_particle(p)
      p.y += 1 if every?(p, p.delay)
      p.x += 1 if every?(p, p.delay * 3)
      p.x -= 1 if every?(p, p.delay * 5)
      p.timer -= 1
      return if p.timer > 0
      p.frame  = (p.frame + 1) % FRAMES
      p.bitmap = @bitmaps[(p.family * FRAMES) + p.frame]
      p.timer  = p.speed
      p.opacity = case p.frame
                  when 3 then rand(80) + 160
                  when 0 then rand(60) + 20
                  else        rand(100) + 80
                  end
    end
  end

  battle_weather(:DiamondDust,
    layer:    DiamondDustLayer,
    name:     "Diamond Dust",
    category: :Hail,
    tone:     proc { |s| Tone.new(s / 5, s / 5, s / 3, s / 5) },
    messages: { start:    "There is a crystalline fog!",
                continue: "The crystals hang in the air!",
                end:      "The diamond dust settled." },
    damage:   { message:          "{1} is hit by the hard crystals!",
                immune_types:     [:ROCK, :ICE],
                immune_abilities: [:OVERCOAT, :IMMUNITY, :ICEBODY, :SNOWCLOAK, :MAGICGUARD],
                immune_items:     [:SAFETYGOGGLES] }
  )
end
